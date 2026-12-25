from Ged import *
import re
p='library/ccl_syntax.pl'
conf(p,3,'ours'); conf(p,2,'ours'); conf(p,1,'ours')
t=rd(p)
a=t.index("%% AN ALIGNMENT OF AN ENUMERATOR'S VALUE THAT IS NO POWER OF 2, AND ONE BELOW THE TYPE'S OWN (1.6.196;"); b=t.index("ccl_unaligned(arr(N, T), arr(N, T1)) :- ccl_unaligned(T, T1).\n")+len("ccl_unaligned(arr(N, T), arr(N, T1)) :- ccl_unaligned(T, T1).\n"); assert b-a<4000,b-a
t=t[:a]+t[b:]; wr(p,t)
r(p,"nb_setval('$ccl_mode', none), nb_setval('$ccl_alignas', []), ccl_layout_clear","nb_setval('$ccl_mode', none), ccl_layout_clear")
r(p,"{ ccl_vec_open(Scope, VO), ccl_run_notes_start(Scope), ccl_tagdeps_open(TD0) }, ccl_comma_here(T0), ccl_specs(Env, Scope, [], [], [], Sto0, Quals0, Specs00), { ccl_vec_specs(VO, Specs00, Specs) }, ccl_comma_here(T1),","{ ccl_run_notes_start(Scope), ccl_tagdeps_open(TD0) }, ccl_comma_here(T0), ccl_specs(Env, Scope, [], [], [], Sto0, Quals0, Specs), ccl_comma_here(T1),")
r(p,"ccl_as_object(T0a, ML, field, N), ccl_underaligned(T0a), ccl_layout_take","ccl_as_object(T0a, ML, field, N), ccl_layout_take")
r(p,"ccl_as_object(T00, NL0, local, N0), ccl_underaligned(T00) }","ccl_as_object(T00, NL0, local, N0) }")
r(p,"( R = [tok(_, _, GL)|_] -> ccl_align_enum_note(gnu, E, GL), ccl_comma_at(GL, E, R)","( R = [tok(_, _, GL)|_] -> ccl_comma_at(GL, E, R)")
r(p,"ccl_vec_type(K, E, _, base(Q, S), base(Q, [vector(K, E, base([], S))])) :- !.","ccl_vec_type(K, E, _, base(Q, S), base(Q, [vector(K, E, base([], S))])) :- !, nb_setval('$ccl_vecs', yes).   % a unit that has a vector: its operators ask their operands' types (1.6.196)")
p='library/ccl_driver.pl'
r(p,"( memberchk(N-V, Es) -> true ; catch(ccl_lang(cpp), _, fail), catch(ccl_enum_value(N, V), _, fail) ), integer(V), !.   % C's of a header the read says (1.6.196, ccl_align_enum_note/3)","( memberchk(N-V, Es) -> true ; catch(ccl_enum_value(N, V), _, fail) ), integer(V), !.")
t=rd(p); a=t.index("%% ... and an alignment's word that the scan of the file's tokens said, the read's note of it (1.6.196, ccl_align_enum_note/3)"); b=t.index("\n",t.index("\ndr_align_said(",a)+1)+1; print(t[a:b]); wr(p,t[:a]+t[b:])
r(p,"exclude(dr_macho_said(GWs), Ws11, Ws10a), exclude(dr_align_said(GWs), Ws10a, Ws10)","exclude(dr_macho_said(GWs), Ws11, Ws10)")
