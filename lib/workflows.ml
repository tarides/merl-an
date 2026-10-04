open! Import

let analyze ~backend ~repeats ~cache_workflow ~merlin_path ~proj_dirs ~data_dir
    ~per_file_samples ~total_samples ~query_types ~filter_outliers ~extensions
    ~force_yes ~verbose =
  let merlin_path = Fpath.v merlin_path in
  let merlin = Merlin.make merlin_path cache_workflow in
  let proj_path dir =
    let path = Fpath.v dir in
    match backend with
    | Data.Commands -> Fpath.(normalize (v (Sys.getcwd ()) // path))
    | Performance | Behavior _ | Benchmark -> path
  in
  let open Result.Syntax in
  let* data_dir =
    match data_dir with
    | Some dir -> Ok (Fpath.v dir)
    | None ->
        let+ proj_name =
          match proj_dirs with
          | [] ->
              Error (`Msg "Expected at least one file or project to analyze")
          | [ proj_dir ] -> Ok (Fpath.basename @@ proj_path proj_dir)
          | proj_dir :: l ->
              let num = List.length l in
              let base = Fpath.basename @@ proj_path proj_dir in
              Ok (Format.sprintf "%s+%iothers" base num)
        in
        let ts = Int.to_string @@ Int.of_float @@ Unix.time () in
        Fpath.v ("data/" ^ proj_name ^ "+" ^ ts)
  in
  let proj_paths = List.map proj_path proj_dirs in
  let* all_files = File.get_files ~extensions proj_paths in
  let files =
    match total_samples with
    | None -> all_files
    | Some total ->
        let num_files = total / per_file_samples in
        let random_state = Reservoir.Random_state.make "chocolate" in
        let reservoir =
          Reservoir.init ~placeholder:(List.hd all_files) ~random_state
            num_files
        in
        let () =
          List.iter (Reservoir.update ~random_state reservoir) all_files
        in
        let make_sample ~id:_ file = file in
        Reservoir.get_samples ~make_sample ~id_counter:1 reservoir
  in
  let total_files = List.length files in
  let progress = Progress.create ~total_files () in
  Fun.protect
    ~finally:(fun () ->
      if Merlin.is_server merlin then Merlin.stop_server merlin else ())
    (fun () ->
      Data.with_data ~backend ~force_yes ~merlin ~data_dir ~proj_paths
        (fun data ->
          let* () =
            match files with
            | [] -> Ok ()
            | sample_file :: _ -> (
                match Merlin.check_setup ~verbose sample_file merlin with
                | Ok () -> Ok ()
                | Error err ->
                    let warning_msg =
                      Format.asprintf "Merlin reported an error on %a:\n%s"
                        File.pp sample_file err
                    in
                    Format.eprintf "[WARNING] %s\n%!" warning_msg;
                    Data.persist_logs ~log:(Logs.Warning warning_msg) data;
                    if (not force_yes) && Unix.(isatty stdin) then
                      let question =
                        "Do you want to proceed with running merl-an anyway?"
                      in
                      if not (Prompt.ask_yn ~question ~default:No ~force_yes)
                      then Error (`Msg "Operation cancelled.\n")
                      else Ok ()
                    else Ok ())
          in
          let init_cache = Data.init_cache data in
          let run_queries = Data.run_queries data in
          let stream_query_data ~write id_counter (file, query_type) =
            if Merlin.Query_type.is_global query_type then
              let () =
                let d =
                  let* cmd = Merlin.Cmd.make ~query_type ~file merlin in
                  if run_queries then
                    let+ responses = Merlin.Cmd.run ~verbose ~repeats cmd in
                    (cmd, responses)
                  else (
                    if verbose then
                      Format.printf "%s\n%!" (Merlin.Cmd.to_string cmd);
                    Ok (cmd, []))
                in
                match d with
                | Error log -> Data.persist_logs ~log data
                | Ok (cmd, responses) ->
                    write
                      {
                        Data.id = id_counter;
                        responses;
                        cmd;
                        file;
                        loc = Location.none;
                        query_type;
                      }
              in
              id_counter + 1
            else
              match
                Samples.generate ~per_file_samples ~id_counter file query_type
              with
              | None ->
                  let log =
                    Logs.Warning
                      (Format.sprintf
                         "File %s couldn't be parsed and was ignored.\n"
                         (Yojson.Safe.to_string @@ File.yojson_of_t file))
                  in
                  Data.persist_logs ~log data;
                  id_counter
              | Some (samples, new_id_counter) -> (
                  match
                    Samples.analyze ~run_queries ~init_cache ~merlin ~repeats
                      ~stream:write ~filter_outliers ~verbose samples
                  with
                  | Ok () -> new_id_counter
                  | Error log ->
                      Data.persist_logs ~log data;
                      new_id_counter)
          in
          let _last_sample_id, _ =
            List.fold_left
              (fun (id_counter, file_idx) file ->
                let files_left = total_files - file_idx in
                let queries_in_file = ref 0 in
                let write sample =
                  Data.write data sample;
                  incr queries_in_file;
                  Progress.update progress ~file_idx ~file
                    ~queries:!queries_in_file
                in
                let new_id_counter =
                  List.fold_left
                    (fun id_counter query_type ->
                      stream_query_data ~write id_counter (file, query_type))
                    id_counter query_types
                in
                Progress.finish_file progress ~file ~queries:!queries_in_file
                  ~files_left;
                (new_id_counter, file_idx + 1))
              (0, 1) files
          in
          Ok ()))
