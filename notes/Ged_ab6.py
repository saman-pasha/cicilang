exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp_expr.pl'
r(p,"cpp_list_excess(T, Vs) :- \\+ cpp_list_based(T),","cpp_list_excess(T, Vs0) :- cpp_list_grouped(T, Vs0, Vs), \\+ cpp_list_based(T),")
r(p,"cpp_list_misfit(T, Vs) :- Vs = [_|_], catch((","cpp_list_misfit(T, Vs0) :- Vs0 = [_|_], cpp_list_grouped(T, Vs0, Vs), catch((")
r(p,"%% ... a class of bases, whose first items are theirs\ncpp_list_based(T)","""%% ... an anonymous struct's own braces hold its members' items (1.6.196, cpp_grp_values/3): `s = { 1, { 2 }, 4 }' over `struct S { int a; struct {
%% int b, c; }; int d; };', in an assignment and an argument, was `no viable overloaded '='', the inner list held to b and the 4 to c
cpp_list_grouped(T, Vs0, Vs) :- memberchk(init(_), Vs0), catch(( cpp_class_of_type(T, C), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)) ), _, fail), !, cpp_grp_values(Data, Vs0, Vs1),
    findall(V, ( member(V1, Vs1), ( V1 == '$no_item' -> V = init([]) ; V = V1 ) ), Vs).
cpp_list_grouped(_, Vs, Vs).
%% ... a class of bases, whose first items are theirs
cpp_list_based(T)""")
