from Ged import *
p='library/ccl_driver.pl'
conf(p,1,'ours')
r(p,"nb_setval('$ccl_macro_file', no), ( memberchk(ast, Options) -> nb_setval('$pp_cut', off), nb_setval('$pp_cut_err', none) ; pp_cut_start(F) ),","nb_setval('$ccl_macro_file', no),")
r(p,"""        (   nb_setval('$ccl_goon', no), dr_cut_err(EC) -> dr_words_before(F, AST, all), dr_report(F, EC), Objs = Objs1   % a header's lost #include, after the words of what stands before it (1.6.196, pp_fatal_stop/1)
        ;   dr_missing_first(F, AST, ML),""","""        (   nb_setval('$ccl_goon', no), dr_missing_first(F, AST, ML),""")
r(p,"( dr_cut_err(EC) -> dr_report(F, EC) ; dr_stop_then_missing(E) )","dr_stop_then_missing(E)")
