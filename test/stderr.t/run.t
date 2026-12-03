  $ INSIDE_DUNE= dune build @check 2>/dev/null || true
  $ merl-an -r 1 -s 1 -p a.ml -q complete-prefix --data=test-data
  $ cat test-data/merlin_stderr.log
  Fatal error: exception Invalid_argument("Ppxlib.Longident.parse(empty string): \"\"")
  Fatal error: exception Invalid_argument("Ppxlib.Longident.parse(empty string): \"\"")
  Fatal error: exception Invalid_argument("Ppxlib.Longident.parse(empty string): \"\"")
