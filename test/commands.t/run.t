  $ dune build
  $ merl-an commands -p a.ml --data=test-data 
  $ cat test-data/commands.txt
  ocamlmerlin server case-analysis -start '1:11' -end '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server case-analysis -start '1:11' -end '1:11'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server case-analysis -start '1:15' -end '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server case-analysis -start '1:17' -end '1:17'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server case-analysis -start '1:15' -end '1:15'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server case-analysis -start '1:19' -end '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server type-enclosing -position '1:19' -index 0  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server type-enclosing -position '1:19' -index 0  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server type-enclosing -position '1:17' -index 0  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server type-enclosing -position '1:15' -index 0  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server type-enclosing -position '1:19' -index 0  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server occurrences -identifier-at '1:17'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server occurrences -identifier-at '1:15'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server occurrences -identifier-at '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server complete-prefix -prefix '( *' -position '1:17'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server complete-prefix -prefix 'x' -position '1:15'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server complete-prefix -prefix 'x' -position '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server expand-prefix -prefix '( *' -position '1:17'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server expand-prefix -prefix 'x' -position '1:15'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server expand-prefix -prefix 'x' -position '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server locate -look-for ml -position '1:17'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server locate -look-for ml -position '1:15'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server locate -look-for ml -position '1:19'  -file $TESTCASE_ROOT/a.ml
  ocamlmerlin server errors   -file $TESTCASE_ROOT/a.ml
