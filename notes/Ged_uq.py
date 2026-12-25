exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_check.pl'; t=rd(p); a=t.index("ck_unqual(arr(N, T), arr(M, U)) :- !, ( ( N == none"); b=t.index("\n",a); print(t[a:b]); wr(p,t[:a]+"ck_unqual(arr(N, T), arr(N, U)) :- !, ck_unqual(T, U)."+t[b:])
