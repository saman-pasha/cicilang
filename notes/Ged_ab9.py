exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp.pl'
r(p,"cpp_agg_elide_take([member(MT, N, none)|Ds], Defs, C, [], _, W1)","cpp_agg_elide_take([member(MT, N, none)], Defs, C, [], _, W1)")
r(p,"findall(V, member(item(_, V), Items), Vs0), cpp_list_grouped(T0, Vs0, Vs), arg(1, Cls, Cn),","findall(V, member(item(_, V), Items), Vs0), cpp_list_holed(T0, Vs0, Vs), arg(1, Cls, Cn),")
p='library/ccl_cpp_expr.pl'
r(p,"""cpp_list_grouped(T, Vs0, Vs) :- member(V0, Vs0), nonvar(V0), V0 = init(_), catch(( cpp_class_of_type(T, C), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)) ), _, fail), !, cpp_grp_values(Data, Vs0, Vs1),
    findall(V, ( member(V1, Vs1), ( V1 == '$no_item' -> V = init([]) ; V = V1 ) ), Vs).
cpp_list_grouped(_, Vs, Vs).
""","""cpp_list_grouped(T, Vs0, Vs) :- cpp_list_holed(T, Vs0, Vs1), ( Vs1 == Vs0 -> Vs = Vs0 ; findall(V, ( member(V1, Vs1), ( V1 == '$no_item' -> V = init([]) ; V = V1 ) ), Vs) ).
cpp_list_holed(T, Vs0, Vs) :- member(V0, Vs0), nonvar(V0), V0 = init(_), catch(( cpp_class_of_type(T, C), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)) ), _, fail), !, cpp_grp_values(Data, Vs0, Vs).
cpp_list_holed(_, Vs, Vs).
""")
