exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_pp.pl'
t=rd(p); a=t.index("pp_directive_(error, Rest, _, L, _, [], Out, Out) :- "); b=t.index("\n",a); print(t[a:b])
r(p,"[error(F, L, M)|Es]), pp_ws(Rest, R1), atom_codes(M1, R1), pp_miss_note(F, L, error(M1)).   % the file stops here, and its includer's run says it (1.6.196, pp_hdr_missing/3)","[error(F, L, M)|Es]).")
r(p,"( Spec = error(M) -> K = error ; pp_missing_words(Spec, From, K, M) ), pp_current_file(F)","pp_missing_words(Spec, From, K, M), pp_current_file(F)")
