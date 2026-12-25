from Ged import *
import re
# ---- ccl_cpp.pl
p='library/ccl_cpp.pl'
t=rd(p); m=list(C.finditer(t)); print(len(m))
o=m[0].group(1); a="cpp_text_units(Units0k, Units0x), cpp_ref_targs"; assert o.count(a)==1
conf(p,1,o.replace(a,"cpp_text_units(Units0k, Units0y), cpp_anon_braces(Units0y, Units0x), cpp_ref_targs"))
conf(p,1,'ours')
# ---- ccl_cpp_expr.pl
p='library/ccl_cpp_expr.pl'
t=rd(p); m=list(C.finditer(t)); assert len(m)==6
conf(p,6,'both')
conf(p,5,'ours')
x=m[3].group(1); a="( catch(cpp_default_ctor_fault(PT, init(Items), W0), error(not_lowered(_), _), fail) -> W = W0 ;"; assert x.count(a)==1
conf(p,4,x.replace(a,"( cpp_ab_here(PT, A, A1) -> true ; A1 = A ), ( catch(cpp_default_ctor_fault(PT, A1, W0), error(not_lowered(_), _), fail) -> W = W0 ;").replace("cpp_cand_arg(call, fn, PT1, A, V, _), cpp_cand_arg_word(V, PT1, A, W) ).   % ... a braced list","cpp_cand_arg(call, fn, PT1, A1, V, _), cpp_cand_arg_word(V, PT1, A1, W) ).   % ... a braced list"))
g=m[2].group(2); lazy=[l for l in m[2].group(1).split('\n') if l.startswith('cpp_nx_lazy_holds')][0]
i=g.index("%% ... A LIBRARY FUNCTION'S CONDITION OF TYPE TRAITS ALONE IS EVALUATED"); conf(p,3,g[:i]+lazy+'\n'+g[i:])
conf(p,2,'ours'); conf(p,1,'both')
t=rd(p); assert '<<<<<<<' not in t
# G's second refusal of <=> with no <compare>
l=line(p,"cpp_scalar_ordering(A, B, _) :- nb_getval('$cpp_in_lib', no), !, ("); r(p,l+'\n','')
# G's list assigned to a plain struct: the trunk's clause has it (cpp_list_target/2)
l=line(p,"cpp_expr(Ctx, assign('=', A, init(Items)), E) :- cpp_expr(Ctx, A, A1), catch(ccl_type_of(A1, TA0), _, fail), nonvar(TA0), TA0 \\== unknown, ccl_unref(TA0, TA), cpp_plain_aggregate(TA), !,"); r(p,l+'\n','')
# the empty bases' items: the trunk's walk (cpp_list_sans_empty/4)
r(p,"cpp_bases_deep(T, V, V2), V1 = compound_lit(T, V2)","cpp_list_sans_empty(drop, T, V, V2), V1 = compound_lit(T, V2)")
r(p,"cpp_bases_members(base([], [typedef(T)]), Items0, Items), cpp_set_items(init(Items), base([], [typedef(T)]), IS)","cpp_list_sans_empty(keep, base([], [typedef(T)]), init(Items0), IL), cpp_set_items(IL, base([], [typedef(T)]), IS)")
r(p,"cpp_bases_members(T, Items0, Items), cpp_set_items(init(Items), T, IS), E = compound_lit(T, IS)","cpp_list_sans_empty(keep, T, init(Items0), IL), cpp_set_items(IL, T, IS), E = compound_lit(T, IS)")
r(p,"cpp_agg_skip_bases(C, Items0, Items1), cpp_bases_members(T, Items1, Items), cpp_list_sans_empty(keep, T, init(Items), IL)","cpp_agg_skip_bases(C, Items0, Items), cpp_list_sans_empty(keep, T, init(Items), IL)")
r(p,"findall(item([], A), member(A, As), Items0), cpp_bases_members(T, Items0, Items), cpp_set_items(init(Items), T, IS), ccl_gensym('$new', P)","findall(item([], A), member(A, As), Items0), cpp_list_sans_empty(keep, T, init(Items0), IL), cpp_set_items(IL, T, IS), ccl_gensym('$new', P)")
r(p,"findall(item([], A), member(A, As), Is0), cpp_bases_members(T, Is0, Is), cpp_set_items(init(Is), T, IS).","findall(item([], A), member(A, As), Is0), cpp_list_sans_empty(keep, T, init(Is0), IL), cpp_set_items(IL, T, IS).")
# ---- ccl_cpp_init.pl
p='library/ccl_cpp_init.pl'
t=rd(p); assert len(C.findall(t))==5
for k in range(5,0,-1): conf(p,k,'ours')
r(p,"cpp_dyn_record_value(T, init(Is0), '$cpp_dyn_record'(T, I)) :- !, cpp_bases_deep(T, init(Is0), I).","cpp_dyn_record_value(T, init(Is), '$cpp_dyn_record'(T, init(Is))) :- !.")
r(p,"cpp_paren_agg_inits(L, Data0, Inits0), cpp_ref_member_lists","cpp_ref_member_lists")
for s in ("cpp_base_list([init(Items)], _, Items) :- !.","cpp_base_list(As, T, Items) :- cpp_aggregate_args(As, T),","    ;   BArgs = [_|_], BT = base([], [typedef(B)]), cpp_list_member(BT), cpp_base_list(BArgs, BT, Items) -> cpp_member_from(BT, arrow(this, Slot)",
          "%% ... AND ONE ITEM OF A MEMBER OF A CLASS THAT IS AN AGGREGATE IS ITS LIST ([dcl.init.list]/3.4; 1.6.196): `m{ k }'","%% const; }' was `no viable overloaded '='', the item assigned; a value of the class itself is its copy",
          "cpp_braced_args(N, [init([item([], X)])], [X]) :- X \\= init(_), nb_current('$cpp_class_ctx', C), atom(C),","cpp_braced_args(N, ['$braced'(X)], [init([item([], X)])]) :- nb_current('$cpp_class_ctx', C), atom(C),"):
    r(p,line(p,s)+'\n','')
r(p,"( cpp_designated_items(Items) -> true ; cpp_list_member(MT) ), !,","cpp_designated_items(Items), !,")
r(p,"Args = [_|_], ( ccl_std_at_least(20) -> true ; Args = [_, _|_] ), cpp_class_of_type(MT, _), cpp_paren_aggregate(MT, Args), !,   % ... AND FROM A BRACED LIST OF SEVERAL ITEMS AT EVERY LEVEL (1.6.196; [dcl.init.list]/3.4): `M() : m{ 9, 8 }' over a class with a member function was built with m never set, and no word   % AN","Args = [_|_], ccl_std_at_least(20), cpp_class_of_type(MT, _), cpp_paren_aggregate(MT, Args), !,   % AN")
# a mem-initializer's parentheses at their own line
r(p,"cpp_member_inits([member(MT, N, _)|_], Inits, _, L, _, _) :- \\+ ccl_std_at_least(20), nb_getval('$cpp_in_lib', no), memberchk(init(N, Args), Inits), Args = [_|_], cpp_paren_agg_early(L, MT, Args), !.","cpp_member_inits([member(MT, N, _)|_], Inits, _, L, _, _) :- \\+ ccl_std_at_least(20), nb_getval('$cpp_in_lib', no), memberchk(init(N, Args), Inits), Args = [_|_], cpp_paren_init_line(N, L, PL), cpp_paren_agg_early(PL, MT, Args), !.")
r(p,"( ccl_std_at_least(20) -> true ; cpp_paren_agg_early(L, BT, Args) -> true ; true )","( ccl_std_at_least(20) -> true ; cpp_paren_init_line(B, L, PL), cpp_paren_agg_early(PL, BT, Args) -> true ; true )")
r(p,"cpp_paren_list_vars([var(N, T0, ctor([init(Is)]))|Vs], [var(N, T0, init(Is))|Vs]) :- cpp_paren_list_agg(T0), !.","%% ... at the line of its parentheses, a mem-initializer's on a later line than its constructor's (1.6.196; the reader's note, ccl_einit_note/4)\ncpp_paren_init_line(N, L, PL) :- integer(L), nb_current('$ccl_minits', Es), findall(X, ( member(m(N, X), Es), X >= L ), Xs), Xs \\== [], !, min_list(Xs, PL).\ncpp_paren_init_line(_, L, L).\ncpp_paren_list_vars([var(N, T0, ctor([init(Is)]))|Vs], [var(N, T0, init(Is))|Vs]) :- cpp_paren_list_agg(T0, Is), !.")
r(p,"cpp_paren_list_agg(T0) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), cpp_aggregate_class(C), !.","cpp_paren_list_agg(T0, _) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), cpp_aggregate_class(C), !.\ncpp_paren_list_agg(T0, Is) :- cpp_paren_list(T0, Is).   % ... a plain struct's too (1.6.196)")
p='library/ccl_syntax.pl'
l=line(p,"ccl_einit_note(N, As, L, K) :- As = [_, _|_], atom(N),")
r(p,l,"ccl_einit_note(N, [_|_], L, paren) :- atom(N), integer(L), ccl_lang(cpp), \\+ nb_current('$ccl_lib_unit', yes), \\+ ccl_std_at_least(20), !, ( nb_current('$ccl_minits', E0) -> true ; E0 = [] ), nb_setval('$ccl_minits', [m(N, L)|E0]).   % ... and of parentheses below C++20, where they are no aggregate's (1.6.196, cpp_paren_init_line/3)")
# ---- ccl_cpp_stmt.pl
p='library/ccl_cpp_stmt.pl'
t=rd(p); assert len(C.findall(t))==2
conf(p,2,'ours'); conf(p,1,'ours')
r(p,"[var(N, T0, ctor([init(Items)]))|Vs], Pieces) :- cpp_paren_list_agg(T0), !,","[var(N, T0, ctor([init(Items)]))|Vs], Pieces) :- cpp_paren_list_agg(T0, Items), !,")
r(p,"findall(item(D, V1), ( nth0(K, Items, item(D, V0)), cpp_nested_bases(ET, V0, V), once(cpp_raw_sub","findall(item(D, V1), ( nth0(K, Items, item(D, V)), once(cpp_raw_sub")
r(p,"cpp_init_convs_([MT|MTs], [item(D, V0)|Is], T, K, Rs, [item(D, V1)|Is1]) :- !, cpp_nested_bases(MT, V0, V), cpp_item_at","cpp_init_convs_([MT|MTs], [item(D, V)|Is], T, K, Rs, [item(D, V1)|Is1]) :- !, cpp_item_at")
t=rd(p); a=t.index("%% ... A NESTED LIST OF A CLASS WITH EMPTY BASES GIVES EACH ITS ITEM (1.6.196;"); b=t.index("%% ... A NESTED LIST HAS ITS OWN WRITTEN ITEMS (1.6.122)"); assert 0<b-a<4000; wr(p,t[:a]+t[b:])
r(p,"cpp_class_l(MC, cls(_, Data00, _, Defs, _)), cpp_agg_values(Data00, Items, Vs00), cpp_agg_skip_bases(MC, Vs00, Vs0), cpp_agg_with_bases(MC, Data00, Data0), ( '$cpp_union'(MC)","cpp_class_l(MC, cls(_, Data0, _, Defs, _)), cpp_agg_values(Data0, Items, Vs0), ( '$cpp_union'(MC)")
r(p,"cpp_member_from(MT, Place, init(Items0), L, [expr(L, assign('=', P1, compound_lit(MT, init(Items))))|Rest], Rest) :- ( cpp_plain_aggregate(MT) ; cpp_vector_member(MT) ), !, cpp_bases_members(MT, Items0, Items), cpp_init_place(MT, Place, P1).","cpp_member_from(MT, Place, init(Items0), L, [expr(L, assign('=', P1, compound_lit(MT, I1)))|Rest], Rest) :- ( cpp_plain_aggregate(MT) ; cpp_vector_member(MT) ), !, cpp_list_sans_empty(keep, MT, init(Items0), I1), cpp_init_place(MT, Place, P1).")
t=rd(p); a=t.index("%% ... WHOSE ELEMENTS' BRACES ARE ELIDED ([dcl.init.aggr]/15; 1.6.196): `A() : s{ 1, 2, 3, 4 }'"); b=t.index("cpp_array_items([], _, _, _, _, Inits, Inits)."); assert 0<b-a<1500; wr(p,t[:a]+t[b:])
r(p,"cpp_il_item(ET, E1, E2a), cpp_bases_deep(ET, E2a, E2)","cpp_il_item(ET, E1, E2a), cpp_list_sans_empty(drop, ET, E2a, E2)")
# ---- layout, class, mangle, template
p='library/ccl_cpp_layout.pl'; conf(p,1,'ours')
r(p,"cpp_defaulted_ordering(L, Ret0, Pieces, Ret, RetC)","cpp_defaulted_ordering(Ret0, Pieces, Ret, RetC)")
p='library/ccl_cpp_class.pl'
r(p,"(   cpp_defaulted_ordering(L, Ret0, Pieces, Ret, RetC), cpp_ordering_body","(   cpp_at_line(L, cpp_defaulted_ordering(Ret0, Pieces, Ret, RetC)), cpp_ordering_body")
p='library/ccl_cpp_mangle.pl'; conf(p,1,'ours')
t=rd(p); a=t.index("%% ... A CLASS TEMPLATE'S PACK IS ONE ARGUMENT, `J ... E' (1.6.196;"); b=t.index("cpp_ita_targs_t(N, Args, Subs0, Canon, Text, Subs) :- ( atom(N), catch('$cpp_tmplh'"); wr(p,t[:a]+t[b:])
t=rd(p); a=t.index("%% the arguments before the template's pack and the pack's, VT how a value's type is known;"); b=t.index("cpp_ita_vtypes([], [])."); assert 0<b-a<1500; wr(p,t[:a]+t[b:])
p='library/ccl_cpp_template.pl'; conf(p,2,'ours'); conf(p,1,'ours')
t=rd(p); a=t.index("%% ... NOR AN ALIGNMENT THAT IS NO POWER OF 2 (1.6.196;"); b=t.index("cpp_neg_bound_type(arr(B, E)) :-"); assert 0<b-a<2000; wr(p,t[:a]+t[b:])
r(p,"cpp_inst_expr_fault(X, W), !.\n%% ... and a member of another instance's type whose own body is refused","cpp_inst_expr_fault(X, W), !.\ncpp_inst_member_fault(M, _, fault(['requested alignment is not a power of 2'])) :- ( M = align_as(E) ; M = member(T, _, _), cpp_inst_quals(T, Q), member(aligned(E), Q) ), catch(ccl_const_eval(E, V), _, fail), integer(V), ( V < 0 ; V /\\ (V - 1) =\\= 0 ), !.   % ([dcl.align]/2; 1.6.196): `template <int N> struct T { alignas(N) int a; };' over 5 and `struct alignas(N) T'; a function template's local is the lowering's (ir_align_inst/1)\ncpp_inst_quals(base(Q, _), Q) :- !.\ncpp_inst_quals(ptr(_, T), Q) :- !, cpp_inst_quals(T, Q).\ncpp_inst_quals(arr(_, T), Q) :- cpp_inst_quals(T, Q).\n%% ... and a member of another instance's type whose own body is refused")
p='library/ccl_driver.pl'
for s in ("dr_value_text(no_ordering(K, C), [W,","dr_value_text(no_ordering(use, C),"): r(p,line(p,s)+'\n','')
