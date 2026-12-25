exec(open('/tmp/claude-0/-home-user-cicili-lang/6160c171-71c3-5db9-9478-a20a639d4e51/scratchpad/m/end/Ged.py').read())
p='library/ccl_infer.pl'
r(p,"max_list(Is, Max), keysort(Slots, Sorted), ccl_init_fill(0, Max, Sorted, Out) ).","max_list(Is, Max), keysort(Slots, Sorted), ccl_init_fill(0, Max, Sorted, Out0), ( T1 = base(_, [struct(_, _)]), ccl_members_of(T1, SMs), memberchk(member(_, anon, _), SMs) -> ccl_init_named(Out0, SMs, Out) ; Out = Out0 ) ).")
r(p,"%% the value of the place I and the slots after it: of two slots","""%% ... an unnamed bit-field takes no item, nor a hole of the list (1.6.196; C17 6.7.9/9): `struct { int a; long : 0; int b, d; } g = { 1, 2, .d = 4 };'
%% at file scope had one item more than its members, `excess elements in struct initializer', and its d the zero
ccl_init_named([], _, []) :- !.
ccl_init_named([I|Is], [M|Ms], Out) :- !, ( M = member(_, anon, W), W \\== none -> Out = Out1 ; Out = [I|Out1] ), ccl_init_named(Is, Ms, Out1).
ccl_init_named(Is, _, Is).
%% the value of the place I and the slots after it: of two slots""")
p='library/ccl_cpp_stmt.pl'
r(p,"catch(cpp_lse(Top, T, Is0, Is), _, fail), Is \\== Is0, !.","catch(cpp_lse(Top, T, Is0, Is), B, true), ( B == '$cpp_lse_past' -> cpp_refuse_prog(excess_elements(struct)) ; var(B) ), Is \\== Is0, !.")
r(p,"    cpp_lse_split(K, [member(T, N, A)|Ms], G, Ms1), cpp_lse_mem(G, Gs1, Sub, P, Js), cpp_lse_mem(Ms1, Gs1, Is0, yes, Ks), append(Js, Ks, Is).",
"""    cpp_lse_split(K, [member(T, N, A)|Ms], G, Ms1), append(G, ['$end'], G1), cpp_lse_mem(G1, Gs1, Sub, P, Js), cpp_lse_mem(Ms1, Gs1, Is0, yes, Ks), append(Js, Ks, Is).
cpp_lse_mem(['$end'], _, _, _, _) :- !, throw('$cpp_lse_past').   % an item past the anonymous struct's own members (1.6.196): `{ 1, { 2, 3, 4 }, 5 }' over `int a; struct { int b, c; }; int d;' had the 4 as d's, then the 5, with no word""")
p='library/ccl_cpp.pl'
r(p,"    ->  (   V = init(Sub) -> ( cpp_agg_ref_fault(MT, Sub, W0)","    ->  (   V == '$no_item' -> cpp_agg_elide_take([member(MT, N, none)|Ds], Defs, C, [], _, W1), ( W1 == none -> cpp_agg_elide_take(Ds, Defs, C, Vs, Rest, W) ; W = W1, Rest = [] )   % an anonymous struct's member past its own braces' items (1.6.196)\n        ;   V = init(Sub) -> ( cpp_agg_ref_fault(MT, Sub, W0)")
