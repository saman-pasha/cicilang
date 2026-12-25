exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_cpp.pl'
r(p,"cpp_agg_ref_fault(T0, Items, W) :- \\+ ( member(item(Ds, _), Items), Ds \\== [], Ds \\== none ), cpp_object_class(T0, R, K, Cls),","cpp_agg_ref_fault(T0, Items, W) :- cpp_object_class(T0, R, K, Cls), ( K == object -> true ; \\+ cpp_designated(Items) ),")
r(p,"findall(V, member(item(_, V), Items), Vs0), cpp_list_holed(T0, Vs0, Vs), arg(1, Cls, Cn),","cpp_agg_placed(T0, Data, Items, Vs), arg(1, Cls, Cn),")
r(p,"cpp_agg_parts(struct(_, Ms), Data, Defs) :-","""%% ... each member's item, `'$no_item'' where the list gives it none before one that it gives: a designated list's too (1.6.196), `R r{ .a = 1 };' over
%% `struct R { int a; int &r; };' was built, the reference bound to nothing
cpp_agg_placed(_, Data0, Items, Vs) :- cpp_designated(Items), !, ccl_initialized_members(Data0, Data), cpp_agg_slots(Items, Data, 0, [], Slots), findall(I, member(I-_, Slots), Is), max_list(Is, Max), cpp_agg_holes(0, Max, Slots, Vs).
cpp_agg_placed(T0, _, Items, Vs) :- findall(V, member(item(_, V), Items), Vs0), cpp_list_holed(T0, Vs0, Vs).
cpp_agg_parts(struct(_, Ms), Data, Defs) :-""")
