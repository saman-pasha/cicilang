from Ged import *
p='library/ccl_pp.pl'
conf(p,2,'ours'); conf(p,1,'ours')
r(p,"( nb_current('$pp_cut', C0), ( C0 == on(Path) ; C0 = cut(_) ) -> pp_cut_end ; true ), ","")
r(p,"(   Late \\== [] -> pp_cut_again(Path), pp_prescan_ready","(   Late \\== [] -> pp_prescan_ready")
r(p,"( K == fatal -> pp_fatal_stop(error(pp_fatal(M, here(From, L)), _)), Out0 = Out ; throw(error(refusal(M, here(From, L)), _)) )","( K == fatal -> throw(error(pp_fatal(M, here(From, L)), _)) ; throw(error(refusal(M, here(From, L)), _)) )")
r(p,"( K == fatal -> pp_fatal_stop(error(pp_fatal(M, here(From, ML)), _)) ; throw","( K == fatal, pp_streaming, ccl_rc_on -> pp_cut(From, ML, M, []) ; K == fatal -> throw(error(pp_fatal(M, here(From, ML)), _)) ; throw")
t=rd(p); a=t.index("%% THE WORDS BEFORE SUCH A STOP ARE SAID (1.6.196;"); b=t.index("%% THE PROGRAM'S OWN HEADER'S DIRECTIVES RUN IN THE FILE'S RUN (0.298;"); assert b-a<3000; wr(p,t[:a]+t[b:])
r(p,"( pp_is_cut -> true ;  nb_current('$pp_cut', cut(_)) -> true ; nb_current('$pp_conds'","( pp_is_cut -> true ; nb_current('$pp_conds'")
