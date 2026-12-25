exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_syntax.pl'
r(p,"%% ... a name that a namespace of the program declares, by its path's end\nccl_ns_declares(P, N) :- nb_current('$ccl_prog_nsdecl', Ds), member(Q-N0, Ds), N0 == N, append(_, P, Q), !.\n","")
p='library/ccl_driver.pl'
r(p,"[tok(kw, namespace, _)|R1] ; R1 = R ), dr_syn_ns_open(R1, L).\n","[tok(kw, namespace, _)|R1] ; R1 = R ), dr_syn_ns_brace(R1, L).\n")
r(p,"dr_syn_ns_open([tok(p, '{', L)|_], L) :- !.\ndr_syn_ns_open([tok(K, W, _)|R], L) :- ( K == id ; W == '::' ; W == inline ), !, dr_syn_ns_open(R, L).\n","dr_syn_ns_brace([tok(p, '{', L)|_], L) :- !.\ndr_syn_ns_brace([tok(K, W, _)|R], L) :- ( K == id ; W == '::' ; W == inline ), !, dr_syn_ns_brace(R, L).\n")
