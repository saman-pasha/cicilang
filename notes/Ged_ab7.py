exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp_expr.pl'
r(p,"""cpp_list_grouped(T, Vs0, Vs) :- memberchk(init(_), Vs0), catch(( cpp_class_of_type(T, C), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)) ), _, fail), !, cpp_grp_values(Data, Vs0, Vs1),
""","""cpp_list_grouped(T, Vs0, Vs) :- member(V0, Vs0), nonvar(V0), V0 = init(_), catch(( cpp_class_of_type(T, C), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)) ), _, fail), !, cpp_grp_values(Data, Vs0, Vs1),
""")
p='library/ccl_cpp.pl'
r(p,"( K == object -> cpp_agg_parts(Cls, Data, Defs), findall(V, member(item(_, V), Items), Vs), arg(1, Cls, Cn),".replace('( K','(   K'),"(   K == object -> cpp_agg_parts(Cls, Data, Defs), findall(V, member(item(_, V), Items), Vs0), cpp_list_grouped(T0, Vs0, Vs), arg(1, Cls, Cn),")
r(p,"    findall(V, member(item(_, V), Items), Vs), cpp_agg_ptr_walk(Data, Vs, W), !.","    findall(V, member(item(_, V), Items), Vs0), cpp_list_grouped(T0, Vs0, Vs), cpp_agg_ptr_walk(Data, Vs, W), !.")
r(p,"D \\== none ), findall(V, member(item(_, V), Items), Vs), cpp_agg_hidden_walk(Data, Vs, W) ).","D \\== none ), findall(V, member(item(_, V), Items), Vs0), cpp_list_grouped(T0, Vs0, Vs), cpp_agg_hidden_walk(Data, Vs, W) ).")
