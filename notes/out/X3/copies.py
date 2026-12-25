COPIES = [
 ('X3_1', 'library/ccl_driver.pl', "    ;   S0 \\== '' -> findall(s(X), ( ( S0 == gsl ->", "    ;   S0 == nosuch -> findall(s(X), ( ( S0 == gsl ->", ['test/c/group207/R/attrscope1.cpp'], "a name of another scope fails the file's walk"),
 ('X3_2', 'library/ccl_driver.pl', "    ;   S0 == gsl, N0 == suppress, dr_uattr_iwords(", "    ;   S0 == nosuch, N0 == suppress, dr_uattr_iwords(", ['test/c/group207/R/attrscope1.cpp'], "gsl::suppress has not suppress's words"),
 ('X3_3', 'library/ccl_driver.pl', "dr_uattr_msg_name(Pre, W, W1) :- ( sub_atom(Pre, 0, _, _, 'expected string literal')", "dr_uattr_msg_name(Pre, W, W1) :- ( sub_atom(Pre, 0, _, _, 'nosuch')", ['test/c/group207/R/attrscope2.cpp'], "a string's word names the attribute with its scope"),
 ('X3_4', 'library/ccl_driver.pl', "( memberchk(N, [btf_type_tag, '__btf_type_tag__']) -> Ts0 = [t(W)] ; Ts0 = [s(W)] )", "Ts0 = [s(W)]", ['test/c/group207/R/attrscope3.cpp'], "a type tag's word of each declarator"),
 ('X3_5', 'library/ccl_driver.pl', "dr_uattr_initprio(Sub, W, s, LT, [s(X)]) :- ccl_lang(cpp),", "dr_uattr_initprio(Sub, W, s, LT, [s(X)]) :- fail, ccl_lang(cpp),", ['test/c/group207/R/attrscope3.cpp'], "init_priority of a string on a block's object"),
 ('X3_6', 'library/ccl_driver.pl', "N == init_priority, ccl_lang(cpp) -> dr_attr_in(args(local, Fm, I), N, Key)", "N == init_priority, ccl_lang(cpp) -> fail", ['test/c/group207/R/attrscope3.cpp'], "a block's extern object under init_priority has no word of its arguments"),
 ('X3_7', 'library/ccl_driver.pl', "dr_pos_key(_, '<command line>', L, [0, L]) :- !.", "dr_pos_key(_, '<nosuch>', L, [0, L]) :- !.", ['test/c/group207/R/cmdfirst.c', 'test/c/group207/R/cmdfirst2.cpp'], "the command line's words by their own lines among the file's (its LIST lines' flags, -DN=1 -DM=1 -DN=3, are needed)"),
 ('X3_8', 'library/ccl_driver.pl', "dr_flag_near(F, N) :- sub_atom(F, B, 1, A, '='), !, A > 0,", "dr_flag_near(F, N) :- sub_atom(F, B, 1, A, '='), !, fail, A > 0,", ['test/c/group207/R/flagnear.c'], "no nearest name of a flag with a value (its LIST line's flags are needed)"),
 # held by the driver gate's checks alone, no LIST line has two command lines or a flag's error:
 #   ccl_cmdline_said/2 (case [6] of the command line's names defined again), dr_flag_said/1's -mcpu= (a CPU flag's fault), the clash of
 #   Fl2 in dr_cpu_table/1 (Apple's other systems, x86_64h), dr_arm_exts_net/4's second part (x86-64's feature flags and aarch64's extensions)
]
