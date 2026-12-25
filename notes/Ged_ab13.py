exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
r('library/ccl_cpp_init.pl',"( I0 = init(N, [B]), ( member(member(T, N, _), Data) -> true ; atom(N), T = base([], [typedef(N)]) ), cpp_own_braces(T, B, E)","( I0 = init(N, [B]), member(member(T, N, _), Data), cpp_own_braces(T, B, E)")
r('library/ccl_cpp_init.pl',"cpp_own_inits(Is0, Data, Is).   % ... a base's too, `B(const V &v) : V({ v }) {}'","cpp_own_inits(Is0, Data, Is).")
r('RULES.md',"its copy, a base's too (`cpp_own_inits/3`).","its copy, a base's too.") if "its copy, a base's too (`cpp_own_inits/3`)." in rd('RULES.md') else print('rules line wrapped')
