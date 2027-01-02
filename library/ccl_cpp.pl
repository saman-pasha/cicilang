%% ccl_cpp.pl -- M6's C++ forms desugared to the C the check and the lowering
%% have, before either runs (cicilang_ir calls ccl_cpp_units/2 in cpp mode).
%%
%% A class is a struct of its data members, its base (one) the first member,
%% '$base'; every method is a function over `this' (C.m.k, k the arity, an
%% operator by its word), a constructor `C.C.k' returning void, run at the
%% declaration of every local of the class (a '$splice' of the declaration,
%% the call, and -- when the class has a destructor -- a defer of `C.dtor.0'
%% over its address: the scope's exits run it, last declared first, as C++
%% has it); a static member is the global `C.N'; `new C(args)' constructs
%% into malloc's block and `delete p' destroys before free; a call `o.m(a)'
%% is `C.m.k(&o, a)' with the default arguments filled, `p->m(a)' passes p,
%% an unqualified `m(a)' inside a method passes this, `Counter(v)' builds a
%% temporary; `o += v', `o[i]', `a + b' go to the class's or a free operator.
%% Inside a method an unqualified data member is `this->n', an inherited one
%% through '$base'. The walk keeps the symbol table's scopes as the check
%% does, so ccl_type_of/2 tells a class-typed operand; the functions it makes
%% are declared as it goes, so their calls have types too.
%%
%% virtual, the third step: a polymorphic class carries `$vptr' (the first
%% member of the class that introduces it, after `$base' when it has one), a
%% pointer to a struct `C.vt' of function pointers, one per virtual method
%% in the order they were introduced (the base's first, an override in its
%% base's slot, `$dtor' for a virtual destructor); every class has its own
%% table, the global `C.vtable', filled with the most derived
%% implementations, and every constructor stores its address after the
%% base's constructor ran; a call through a pointer or a reference goes
%% `p->$vptr->m(p)', a call on a value straight to the function; `delete p'
%% destroys through the slot. Single inheritance puts the base at offset 0,
%% so `this' is never adjusted.
%%
%% Templates, the fourth step: instantiated on use, a copy of the item with
%% the parameters substituted (cpp_subst/3), named `N.key.key' by its
%% arguments (`Buf.int.4', `max2.double'); a class template at every
%% template-id type met by the walk (cpp_type/2, the hook every type goes
%% through), registered and desugared like a class written out; a function
%% template at a call, its type arguments explicit or deduced from the
%% arguments' types (cpp_match/5), declared and walked like a function
%% written out; the instances join the unit's items at its end, the
%% template item itself is nothing. The program's own headers, read whole,
%% give their templates and classes; a library header's summary has no
%% body to copy, and its template is refused: libc++'s containers await
%% the forms their bodies use (the standard library is libc++'s, never the
%% compiler's own -- the owner's rule).
%%
%% Lambdas, the fifth step: a lambda is a class `lambda.K' of its captures
%% -- a member per capture, by value a copy, by reference a reference
%% member (the lowering reads a reference member through, as a reference
%% variable) -- with `operator()' its body, made and desugared like a class
%% written out; the expression is a compound literal of the captures'
%% values (`&t' for a reference), `auto f = ...' takes its type, and a call
%% `f(a)' of a local of such a class goes to `lambda.K.op.call.n(&f, a)'.
%% A default capture takes every enclosing local the body names; the
%% result type is deduced from the first return when not given.
%%
%% Then, over classes of the program's own: overloads by type (a name
%% carries its parameters' types, a call picks by the arguments'), the rule
%% that a class with a destructor is never copied but moved (`std::move' is
%% Cicili's move, a struct moved whole empties its owners behind it, a
%% by-value argument hands its owners to the callee), the explicit
%% destructor call `x.~T()', and a member of class type constructed and
%% destroyed with its holder.
%%
%% Not this step (refused by name): more than one base, a member of class
%% type with a constructor, an array of a class, a global of a class with a
%% constructor, a temporary's destructor, operator= and copy constructors
%% (a struct copies), a pure virtual method, partial and explicit
%% specializations, a template's non-type argument deduced, `[this]' in a
%% lambda, a lambda in a template's body before its instantiation.
%%
%% THE PARTS (0.223): the desugaring is this file and sixteen others, each one or two regions of what was this one
%% file, its rules in their order, a predicate whole in one of them: _namespace, the program's namespaces and the
%% library's keyed names; _mangle, the Itanium mangler; _library, the library's functions and classes; _class, a
%% class's registration; _layout, its layout and tables; _overload, a call's candidates and their ranking; _virtual,
%% the tables and RTTI; _init, the initialization of globals, members and bases; _stmt, statements; _expr,
%% expressions and calls; _eval, the constant evaluator; _template, templates and instances; _deduce, deduction and
%% substitution; _traits; _lambda; _concept, concepts and the function's own name. One namespace: a part calls
%% another's predicates freely.
:- use_module(library(ccl_cpp_namespace)).
:- use_module(library(ccl_cpp_mangle)).
:- use_module(library(ccl_cpp_library)).
:- use_module(library(ccl_cpp_class)).
:- use_module(library(ccl_cpp_layout)).
:- use_module(library(ccl_cpp_overload)).
:- use_module(library(ccl_cpp_ics)).
:- use_module(library(ccl_cpp_lookup)).
:- use_module(library(ccl_cpp_virtual)).
:- use_module(library(ccl_cpp_init)).
:- use_module(library(ccl_cpp_stmt)).
:- use_module(library(ccl_cpp_expr)).
:- use_module(library(ccl_cpp_eval)).
:- use_module(library(ccl_cpp_template)).
:- use_module(library(ccl_cpp_deduce)).
:- use_module(library(ccl_cpp_traits)).
:- use_module(library(ccl_cpp_lambda)).
:- use_module(library(ccl_cpp_concept)).

%% A PROGRAM THAT OVERLOADS THE UNARY `&' (1.6.214; [over.oper], [over.unary]): each `&x' that its text writes is '$addr_op'(x) from here on, whose walk asks the
%% operator, and the addresses that the desugaring takes for its own calls stay the objects'. `&o' of a class with `int operator&()' was o's address, with no word
cpp_addr_ops(Us0, Us) :- ( nb_current('$ccl_addr_op', yes), member(unit(Is), Us0), member(I, Is), I \= include(_, _, file(_, _, _)), cpp_addr_op_in(I) -> cpp_addr_units(Us0, Us) ; Us = Us0 ).
cpp_addr_op_in(I) :- ck_sub_term(X, I), compound(X), ( X = method(_, _, _, operator(O), [], _, _) ; X = friend(_, Fs), is_list(Fs), member(method(_, _, _, operator(O), [_], _, _), Fs) ; X = function(_, _, _, operator(O), [_], _, _) ; X = function(_, _, _, scoped(_, operator(O)), Ps, _, _), Ps = [_] ), O == '&', !.
cpp_addr_units([], []).
cpp_addr_units([unit(Is0)|Us0], [unit(Is)|Us]) :- !, findall(I, ( member(I0, Is0), ( I0 = include(_, _, file(_, _, _)) -> I = I0 ; cpp_addr_mark(I0, I) ) ), Is), cpp_addr_units(Us0, Us).
cpp_addr_units([U|Us0], [U|Us]) :- cpp_addr_units(Us0, Us).
cpp_addr_mark(X, X) :- \+ compound(X), !.
cpp_addr_mark(addr(X0), Y) :- !, cpp_addr_mark(X0, X), ( X0 = scoped(_, _) -> Y = addr(X) ; Y = '$addr_op'(X) ).
cpp_addr_mark(X0, X) :- X0 =.. [F|As0], cpp_addr_marks(As0, As), X =.. [F|As].
cpp_addr_marks([], []).
cpp_addr_marks([A0|As0], [A|As]) :- cpp_addr_mark(A0, A), cpp_addr_marks(As0, As).
%% AN ENUMERATION THAT THE UNIT DECLARES AND NEVER DEFINES IS A COMPLETE TYPE (1.6.273; [dcl.enum]/3, /6: an opaque-enum-declaration): `enum class T; struct P { std::string s(T); T k; };'
%% was `unknown type name 'T'', a valid program refused -- ZiguratIP's `parser.hpp'. The first declaration is given the underlying type that it names, an int for a scoped one, and no enumerators
cpp_opaque_enums(Us, Us) :- \+ catch('$ccl_opaque'(_, _), _, fail), !.
cpp_opaque_enums(Us0, Us) :- findall(N-B, ( '$ccl_opaque'(N, B), \+ ( ck_sub_term(E, Us0), nonvar(E), ( E = enum_class(N1, Es) ; E = enum(N1, Es) ), N1 == N, is_list(Es) ) ), Os), cpp_opaque_given(Os, Us0, Us).
cpp_opaque_given([], Us, Us).
cpp_opaque_given([N-B|Os], Us0, Us) :- ( cpp_opaque_put(Us0, N, B, Us1) -> true ; Us1 = Us0 ), cpp_opaque_given(Os, Us1, Us).
%% ... the first declaration alone: a second one declares it again, as one beside a definition does
cpp_opaque_put(E, _, _, _) :- var(E), !, fail.
cpp_opaque_put(enum_class(N1, none), N, B, enum_class(N, [enum_base(B)])) :- N1 == N, !.
cpp_opaque_put(enum(N1, none), N, B, enum(N, [enum_base(B)])) :- N1 == N, !.
cpp_opaque_put([A|As], N, B, As1) :- !, cpp_opaque_puts([A|As], N, B, As1).
cpp_opaque_put(E, N, B, E1) :- compound(E), E =.. [F|As], cpp_opaque_puts(As, N, B, As1), E1 =.. [F|As1].
cpp_opaque_puts([A|As], N, B, [A1|As]) :- cpp_opaque_put(A, N, B, A1), !.
cpp_opaque_puts([A|As], N, B, [A|As1]) :- cpp_opaque_puts(As, N, B, As1).
%% A CONDITIONAL WITH ONE THROW ARM IS ITS OTHER ARM, AFTER THE TEST (1.6.300; [expr.cond]/2.1: the result is of the type and value category of the other): `c ? throw X : E' is `(c ? throw X : (void)0), E',
%% whose value, place, elided copy and extended lifetime are E's. Asked as a conditional, `T a = c ? throw 1 : T(2);' copied the temporary's bytes and both were destroyed, `const T &r = c ? throw 1 : T(2);' kept
%% a dead temporary, `c ? throw 1 : x' bound a const reference to a copy, all with no word, and `(c ? throw 1 : T(6)).v()', `int &r = c ? throw 1 : y;' were refused. One whose value nothing takes stays as written
cpp_throw_arms(Us0, Us) :- ( nb_current('$ccl_throw_arm', yes) -> cpp_ta_units(Us0, Us) ; Us = Us0 ).
cpp_ta_units([], []).
cpp_ta_units([U0|Us0], [U|Us]) :- ( U0 = unit(Is0), is_list(Is0) -> cpp_ta_items(Is0, Is), U = unit(Is) ; U = U0 ), cpp_ta_units(Us0, Us).
cpp_ta_items([], []).
cpp_ta_items([I0|Is0], [I|Is]) :-
    (   I0 = include(A, B, F0) -> ( F0 = file(F, raw, unit(Js0)), is_list(Js0) -> cpp_ta_items(Js0, Js), I = include(A, B, file(F, raw, unit(Js))) ; I = I0 )
    ;   ck_sub_term(X, I0), compound(X), X = cond(_, A1, B1), ccl_cond_throws(A1, B1) -> cpp_ta(I0, I)
    ;   I = I0 ), cpp_ta_items(Is0, Is).
cpp_ta(X, X) :- \+ compound(X), !.
cpp_ta(cond(C0, A0, B0), comma(cond(C, A, B), E)) :- ccl_cond_throws(A0, B0), !, cpp_ta(C0, C), cpp_ta(A0, A1), cpp_ta(B0, B1), ( ccl_throw_expr(A0) -> A = A1, B = cast(base([], [void]), int(0)), E = B1 ; B = B1, A = cast(base([], [void]), int(0)), E = A1 ).
cpp_ta(expr(L, E0), expr(L, E)) :- !, cpp_ta_dropped(E0, E).
cpp_ta(comma(A0, B0), comma(A, B)) :- !, cpp_ta_dropped(A0, A), cpp_ta(B0, B).
cpp_ta(X0, X) :- X0 =.. [F|As0], cpp_tas(As0, As), X =.. [F|As].
cpp_tas([], []).
cpp_tas([A0|As0], [A|As]) :- cpp_ta(A0, A), cpp_tas(As0, As).
cpp_ta_dropped(E0, E) :- nonvar(E0), ( E0 = cond(C0, A0, B0) -> cpp_ta(C0, C), cpp_ta_dropped(A0, A), cpp_ta_dropped(B0, B), E = cond(C, A, B) ; E0 = comma(A0, B0) -> cpp_ta_dropped(A0, A), cpp_ta_dropped(B0, B), E = comma(A, B) ; E0 = paren(X0) -> cpp_ta_dropped(X0, X), E = paren(X) ; cpp_ta(E0, E) ).
ccl_cpp_units(UnitsT, Units) :- cpp_throw_arms(UnitsT, Units0), cpp_plh_check(Units0), cpp_outs_note(Units0), cpp_rc_begin, cpp_ginit_reset, nb_setval('$cpp_anon_objs', []), nb_setval('$cpp_bwritten', []), nb_setval('$cpp_own_zeros', []), cpp_addr_ops(Units0, Units0k), cpp_text_units(Units0k, Units0x), cpp_ref_targs(Units0x, Units0t), cpp_qual_defs(Units0t, Units0v), cpp_vt_outs(Units0v, Units0r), cpp_split_class_objs(Units0r, Units0s), cpp_ool_defaults(Units0s, Units0q), cpp_ool_dargs(Units0q, Units0d), cpp_friend_decls(Units0d, Units0f), cpp_redefinitions(Units0f), cpp_ns_fwds_note(Units0f), cpp_error_attr_units(Units0f, Units0a), cpp_alloc_units(Units0a, Units00), cpp_ns_resolve(Units00, Units1),
    cpp_td_outer(Units1, Units1o), catch(( cpp_redef_lib_drops(Units1o, Units2), nb_setval('$cpp_fns_walked', no), nb_setval('$cpp_late', []), cpp_early_fns(Units2), cpp_register_units(Units2), nb_setval('$cpp_fns_walked', yes), cpp_nd_enums(Units2), cpp_redef_lib_units(Units2), cpp_tmpl_names(Units2), cpp_nx_note_protos(Units2), cpp_static_places(Units0x), cpp_using_words(Units0x), cpp_rc_ndsts(Units2), ( member(unit(TdI), Units2), catch(cpp_tdef_in(TdI, [], Units2, _, _, _, _, _, _, _), _, fail) -> nb_setval('$cpp_tdef_any', yes) ; nb_setval('$cpp_tdef_any', no) ), cpp_units(Units2, Units10z), cpp_rc_asserts_left(Units10z, Units10), cpp_late_end, cpp_deleg_units(Units10, Units10d), cpp_unev_units(Units10d, Units10a), cpp_slk_units(Units10a, Units11), cpp_tc_used(Units11, Units8), cpp_rc_defs_in(Units8, Units9) ), Err, ( cpp_kept_assert_failure, throw(Err) )), cpp_kept_assert_failure, cpp_member_itas, ( catch(cpp_ce_words(Units2), _, fail) -> true ; true ), cpp_tdefs(Units2), cpp_reset('$cpp_kept'/2), nb_setval('$cpp_bef_cls', []), cpp_auto_protos(Units9, Units9a), cpp_tls_units(Units9a, Units).   % ... and each template's own text, for its words (1.6.196)
%% (a thread's objects through their accessors (1.6.196))
%% ... and a declaration of a function whose result is deduced is no declaration for the passes after this one, the definition's is
cpp_auto_protos([], []).
cpp_auto_protos([unit(Is)|Us], [unit(Js)|Vs]) :- !, cpp_auto_protos_(Is, Js), cpp_auto_protos(Us, Vs).
cpp_auto_protos([U|Us], [U|Vs]) :- cpp_auto_protos(Us, Vs).
cpp_auto_protos_([], []).
cpp_auto_protos_([I0|Is], Js) :- ( cpp_tc_block(I0, H, Bs) -> cpp_auto_protos_(Bs, Cs), H =.. HL, append(HL, [Cs], IL), I =.. IL, Js = [I|Js1] ; I0 = declaration(_, _, _, [var(_, T, _)]), nonvar(T), T = fn(R, _, _), nonvar(R), cpp_auto_result(R) -> Js = Js1 ; Js = [I0|Js1] ), cpp_auto_protos_(Is, Js1).
%% A MEMBER FUNCTION OF A CLASS TEMPLATE'S CLASS IS DEFINED WHERE THE PROGRAM USES IT ([temp.inst]/4 and /11; 1.6.214): the reader makes the class of a template
%% over an instance's type whole (library(ccl_syntax)'s ccl_tc_make/6), and `T last() const { return v[len(v) - 1]; }' of a `box<string>' that no code
%% calls refused the program by the rule of an element that owns. A member function that nothing which is kept names is taken out; an
%% explicit instantiation keeps each
cpp_tc_used(Us, Us) :- \+ nb_current('$ccl_tc_made', [_|_]), !.
cpp_tc_used(Us0, Us) :- nb_getval('$ccl_tc_made', Ds), ( nb_current('$ccl_tc_expl', Xs) -> true ; Xs = [] ),
    findall(P, ( member(tcm(_, _, F), Ds), atom(F), \+ memberchk(F, Xs), atom_concat(F, '.', P) ), Ps), ccl_nm_open('$cpp_tcu'),
    findall(N-I, ( member(unit(Is), Us0), cpp_tc_item(Is, I), I = function(_, _, _, N, _, _, _), atom(N), cpp_tc_member(N, Ps) ), Cs),
    (   Cs == [] -> Us = Us0
    ;   forall(member(N1-_, Cs), ccl_nm_put('$cpp_tcu', N1, no)),
        forall(( member(unit(Is1), Us0), cpp_tc_item(Is1, I1), \+ ( cpp_tc_names(I1, N2), ccl_nm_get('$cpp_tcu', N2, _) ) ), cpp_tc_mark(I1, Cs)),
        findall(unit(Js), ( member(unit(Is2), Us0), cpp_tc_kept(Is2, Js) ), Us) ).
%% the function that an item defines, or declares alone: the prototype of a member that is defined out of its class is no use of it (1.6.218)
cpp_tc_names(function(_, _, _, N, _, _, _), N) :- atom(N).
cpp_tc_names(declaration(_, _, _, [var(N, fn(_, _, _), _)]), N) :- atom(N).
cpp_tc_item(Is, I) :- member(I0, Is), ( cpp_tc_block(I0, _, Js) -> cpp_tc_item(Js, I) ; I = I0 ).
%% A FILE'S TYPEDEF THAT A CLASS OF THE PROGRAM HAS A TYPE OF ITS OWN BESIDE (1.6.214; [basic.scope.class]/1): a type is its typedef's name in the tree, so with `typedef In V; V gv;' and
%% `struct A { typedef Out V; int m() { auto x = gv; } };' x was an Out in m, valid C++ refused, or the wrong object's bytes read. The file's objects, its functions' types and the members of the classes
%% that have no such type of their own are given what the name means there, before any class is walked
cpp_td_outer(Us0, Us) :- cpp_td_file_names(Us0, B0), B0 \== [], findall(N-T, ( member(N-T, B0), cpp_td_in_class(Us0, N) ), B1), B1 \== [], !, cpp_td_close(B1, B1, B), cpp_td_outer_units(Us0, B, Us).
cpp_td_outer(Us, Us).
cpp_td_file_names(Us, B) :- findall(N-T, ( member(unit(Is), Us), cpp_td_file_item(Is, typedef(_, Vs)), is_list(Vs), member(var(N, T, _), Vs), atom(N), \+ ( ck_sub_term(S, T), compound(S), functor(S, F, 2), memberchk(F, [struct, union, enum, enum_class]), arg(1, S, M), M == N ) ), B).
cpp_td_file_item(Is, J) :- member(I, Is), nonvar(I), ( cpp_tc_block(I, H, Bs), \+ functor(H, namespace, _) -> cpp_td_file_item(Bs, J) ; J = I ).
cpp_td_in_class(Us, N) :- member(unit(Is), Us), member(I, Is), ck_sub_term(C, I), compound(C), cpp_td_class_types(C, Vs), member(var(M, _, _), Vs), M == N, !.
cpp_td_class_types(class(_, _, _, Ms), Vs) :- !, is_list(Ms), member(typedef(_, Vs), Ms), is_list(Vs).
cpp_td_class_types(C, Vs) :- C =.. [K, _, Ms], memberchk(K, [struct, union]), is_list(Ms), member(typedef(_, Vs), Ms), is_list(Vs).
%% ... each target with no such name left in it
cpp_td_close(_, [], []).
cpp_td_close(B, [N-T0|Bs], [N-T|Cs]) :- cpp_td_close_(6, B, T0, T), cpp_td_close(B, Bs, Cs).
cpp_td_close_(0, _, T, T) :- !.
cpp_td_close_(K, B, T0, T) :- cpp_subst(T0, B, T1), ( T1 == T0 -> T = T0 ; K1 is K - 1, cpp_td_close_(K1, B, T1, T) ).
cpp_td_outer_units([], _, []).
cpp_td_outer_units([unit(Is)|Us], B, [unit(Js)|Vs]) :- !, cpp_td_outer_items(Is, B, Js), cpp_td_outer_units(Us, B, Vs).
cpp_td_outer_units([U|Us], B, [U|Vs]) :- cpp_td_outer_units(Us, B, Vs).
cpp_td_outer_items([], _, []).
cpp_td_outer_items([I|Is], B, [J|Js]) :- ( cpp_td_outer_item(I, B, J) -> true ; J = I ), cpp_td_outer_items(Is, B, Js).
cpp_td_outer_item(I, B, J) :- cpp_tc_block(I, H, Bs), !, H =.. HL, cpp_td_outer_items(Bs, B, Cs), append(HL, [Cs], JL), J =.. JL.
cpp_td_outer_item(declaration(L, S, T0, Vs0), B, declaration(L, S, T, Vs)) :- cpp_subst(T0, B, T), findall(var(N, U, X), ( member(var(N, U0, X), Vs0), cpp_subst(U0, B, U) ), Vs), length(Vs0, K), length(Vs, K), forall(( member(var(N, U, _), Vs), atom(N), \+ memberchk(var(N, U, _), Vs0) ), ccl_gdeclare([N-U])).
cpp_td_outer_item(function(L, S, R0, N, Ps0, V, Bd), B, function(L, S, R, N, Ps, V, Bd)) :- atom(N), cpp_subst(R0, B, R), cpp_td_outer_params(Ps0, B, Ps), ( R == R0, Ps == Ps0 -> true ; ccl_gdeclare([N-fn(R, Ps, V)]) ).
cpp_td_outer_item(declare(L, base(Q, [C0])), B0, declare(L, base(Q, [C]))) :- compound(C0), ( C0 = class(K, N, Bs, Ms0) -> C = class(K, N, Bs, Ms) ; C0 =.. [K, N, Ms0], memberchk(K, [struct, union]), C =.. [K, N, Ms], Bs = [] ), is_list(Ms0),
    findall(M-T, ( member(M-T, B0), \+ ( ck_sub_term(X, Ms0), nonvar(X), X = typedef(_, Vs), is_list(Vs), memberchk(var(M, _, _), Vs) ) ), B), B \== [], Bs == [], findall(J, ( member(I, Ms0), ( I = member(T0, N1, X1) -> cpp_subst(T0, B, T1), J = member(T1, N1, X1) ; J = I ) ), Ms).
cpp_td_outer_params(Ps0, B, Ps) :- findall(P, ( member(P0, Ps0), ( P0 = param(T0, N) -> cpp_subst(T0, B, T), P = param(T, N) ; P0 = param(T0, N, D) -> cpp_subst(T0, B, T), P = param(T, N, D) ; P = P0 ) ), Ps).
cpp_tc_block('$splice'(Js), '$splice', Js) :- is_list(Js).
cpp_tc_block(namespace(L, N, Js), namespace(L, N), Js) :- is_list(Js).
cpp_tc_block(extern_c(L, Js), extern_c(L), Js) :- is_list(Js).
cpp_tc_kept([], []).
cpp_tc_kept([I0|Is], Js) :- ( cpp_tc_block(I0, H, Bs) -> cpp_tc_kept(Bs, Cs), H =.. HL, append(HL, [Cs], IL), I =.. IL, Js = [I|Js1] ; I0 = function(_, _, _, N, _, _, _), atom(N), ccl_nm_get('$cpp_tcu', N, no) -> Js = Js1 ; Js = [I0|Js1] ), cpp_tc_kept(Is, Js1).
cpp_tc_member(N, Ps) :- member(P, Ps), sub_atom(N, B, _, _, P), ( B =:= 0 ; B1 is B - 1, sub_atom(N, B1, 1, _, '.') ), !.
%% ... what a kept item names is kept, and what that names
cpp_tc_mark(T, Cs) :- atom(T), !, ( ccl_nm_get('$cpp_tcu', T, no) -> ccl_nm_put('$cpp_tcu', T, yes), forall(member(T-I, Cs), cpp_tc_mark_args(I, Cs)) ; true ).
cpp_tc_mark(T, Cs) :- ( compound(T) -> cpp_tc_mark_args(T, Cs) ; true ).
cpp_tc_mark_args(T, Cs) :- T =.. [_|As], forall(member(A, As), cpp_tc_mark(A, Cs)).
%% A NAME THAT NOTHING DECLARES IN A TEMPLATE IS THE DEFINITION'S ERROR, WHETHER AN INSTANCE IS MADE OR NOT (1.6.196;
%% [temp.res.general]/6 and /8, two-phase lookup): `template <class T> int t() { return nope; }' was taken, the instances' bodies alone
%% being walked, where clang++ says `use of undeclared identifier 'nope'' at the definition. It is asked of the program's function
%% templates, class templates and classes' member templates, at file scope or in a namespace: a value's name, or a call's whose
%% arguments are all literals -- another call waits for its arguments' types --, that no declaration of the unit, no class, template
%% or namespace names and that stands in the whole item in no other place than as a value: a declarator's, a member's, a parameter's,
%% a binding's, a capture's and a label's name are the item's own. A class with a base that is no template-id of its own parameters
%% is not asked, the name may be the base's, a local one's among them
cpp_tmpl_names(Units) :- findall(L-Q, ( member(unit(Is), Units), findall(I, ( member(I, Is), I \= include(_, _, _) ), Js), cpp_tmpl_text(Js, [], P, T, L0), cpp_tmpl_unknown(P, T, L0, Q, L) ), Us), Us \== [], !, ( ir_rc_on -> forall(member(U, Us), cpp_tmpl_say(U, pend)) ; Us = [U|_], cpp_tmpl_say(U, throw) ).   % each one, where the build goes on
cpp_tmpl_names(_).
cpp_tmpl_say(L-Q, pend) :- ( ccl_line_plain(L, F, L1) -> true ; nb_current('$ccl_src_file', F), L1 = L ), nb_current('$ccl_soft', Es), atomic_list_concat(['use of undeclared identifier \'', Q, '\''], W),
    member(error(refusal(W0, here(_, _)), _), Es), dr_same_text(W0, W), catch(dr_en_toks(F, Ts), _, fail), \+ memberchk(tok(id, Q, L1), Ts), !.   % a capture's name, which the read has refused at its line (1.6.214)
cpp_tmpl_say(L-Q, K) :- nb_setval('$cpp_line', L), ( ccl_line_plain(L, H, L1) -> nb_setval('$ir_fail_file', H) ; L1 = L ), E = error(not_lowered(undeclared_use(Q)), where(file, line(L1))), ( K == throw -> throw(E) ; ir_rc_pend(E, file), nb_getval('$ir_rc_tmpl', Ss), nb_setval('$ir_rc_tmpl', [L-Q|Ss]), nb_setval('$ir_fail_file', none) ).
cpp_tmpl_text(Is, P0, P, T, L) :- member(I, Is),
    (   I = namespace(_, N, Js), is_list(Js) -> ( atom(N) -> append(P0, [N], P1) ; P1 = P0 ), cpp_tmpl_text(Js, P1, P, T, L)
    ;   I = extern_c(_, Js), is_list(Js) -> cpp_tmpl_text(Js, P0, P, T, L)
    ;   I = template(L, _, function(_, _, _, N, _, _, B)), atom(N), compound(B) -> P = P0, T = I
    ;   I = template(L, [_|_], declaration(_, _, _, [var(scoped(_, _), VT, E)])), compound(E), \+ VT = fn(_, _, _) -> P = P0, T = I   % a static data member's definition (1.6.214)
    ;   ( I = template(L, _, declare(_, base(_, Ss))) ; I = declare(L, base(_, Ss)), ck_sub_term(template(_, _, _), Ss) ), \+ \+ member(class(_, _, _, _), Ss) -> P = P0, ( I = template(_, [], declare(L2, base(Q2, Ss2))) -> cpp_spec_bodiless(Ss2, Ss3), T = template(L, [], declare(L2, base(Q2, Ss3))) ; T = I ) ).   % an explicit specialization's member functions are walked as a class's are, their bodies not asked here (1.6.214)
cpp_spec_bodiless(Ss0, Ss) :- maplist(cpp_spec_bodiless_, Ss0, Ss).
cpp_spec_bodiless_(class(K, N, Bs, Ms0), class(K, N, Bs, Ms)) :- is_list(Ms0), !, findall(M, ( member(M0, Ms0), ( M0 = method(L, Qs, R, F, Ps, V, B), B \== none -> M = method(L, Qs, R, F, Ps, V, none) ; M0 = ctor(L, Qs, Ps, _, _) -> M = ctor(L, Qs, Ps, [], none) ; M0 = dtor(L, Qs, _) -> M = dtor(L, Qs, none) ; M = M0 ) ), Ms).
cpp_spec_bodiless_(S, S).
cpp_tmpl_unknown(P, T, L0, Q, L) :- \+ ( ck_sub_term(class(_, _, Bs, _), T), member(base(_, B), Bs), \+ ( B = tmpl(_, As), ck_sub_term(typedef(V), As), T = template(_, Ps, _), member(tparam(_, V, _), Ps) ) ),
    ( T = template(_, _, X) -> true ; findall(X0, ( ck_sub_term(template(_, _, X0), T) ), Xs), member(X, Xs) ), findall(L1-N, cpp_tmpl_value(X, L0, N, L1), Vs), findall(N, member(_-N, Vs), Ns0), sort(Ns0, Ns),
    findall(N, ( member(N, Ns), \+ cpp_tmpl_own(T, N), \+ cpp_tmpl_class_own(T, N), cpp_declared_nowhere(P, N) ), Qs), Qs \== [],
    member(L-Q, Vs), memberchk(Q, Qs).
%% ... a static data member's definition stands in its class's scope ([basic.scope.class]/1), whose names are its own, and a base's may be: `template <class T> T Q<T>::o = n;'
%% of a `static const int n' of Q was `use of undeclared identifier 'n''
cpp_tmpl_class_own(template(_, _, declaration(_, _, _, [var(scoped(P, _), _, _)])), N) :- is_list(P), last(P, S), ( S = tmpl(C, _) -> true ; C = S ), atom(C), catch(cpp_template(C, _, I), _, fail),
    ck_sub_term(K, I), compound(K), ( K = class(_, C1, Bs, Ms) -> true ; K = struct(C1, Ms) -> Bs = [] ; K = union(C1, Ms), Bs = [] ), C1 == C, ( Bs \== [] -> true ; cpp_tmpl_own(Ms, N) ), !.   % (a plain struct's too, 1.6.294: `template <class T> T G<T>::t = c;' over one of data members alone was refused)
%% ... the names that stand as values, each with its statement's line
cpp_tmpl_value(T, L0, N, L) :- compound(T), arg(1, T, A1), ( integer(A1), A1 > 0, T \= int(_) -> L1 = A1 ; L1 = L0 ),
    (   T = id(N0) -> atom(N0), N = N0, L = L0, \+ sub_atom(N, 0, _, _, '_'), \+ sub_atom(N, 0, _, _, '$'), \+ sub_atom(N, _, _, _, '.')
    ;   T = call(id('__builtin_offsetof'), _) -> fail                  % a member's name
    ;   T = call(id(_), As), is_list(As), \+ forall(member(A, As), ccl_use_lit_arg(A)) -> member(A, As), cpp_tmpl_value(A, L1, N, L)
    ;   T = class(_, _, Bs, Ms), is_list(Ms) -> ( member(default_init(M, X), Ms), ( memberchk(dmi_line(M, ML0), Ms), integer(ML0) -> ML = ML0 ; ML = L1 ), cpp_tmpl_value(X, ML, N, L) ; member(Y, [Bs|Ms]), Y \= default_init(_, _), cpp_tmpl_value(Y, L1, N, L) )   % a default member initializer at its line (1.6.214)
    ;   arg(_, T, A), cpp_tmpl_value(A, L1, N, L) ).
cpp_tmpl_own(T, Q) :- compound(T), T \= id(_), ( arg(_, T, A), A == Q -> true ; arg(_, T, A), cpp_tmpl_own(A, Q) ), !.
%% ONE OF SEVERAL OVERLOADS DECLARED noexcept AND DEFINED IN ANOTHER UNIT (1.6.196; [except.spec]/5): `int f(int) noexcept; int f(double);' -- a call of
%% f(int) where a destructor waits was an invoke, clang++'s a call: the reader's set holds a name alone (`'$ccl_nxs''), so each declaration's
%% name and parameters are kept (`'$ccl_nxkeys'') and its emitted name joins the functions that throw nothing
cpp_nx_note_protos(Units) :- nb_current('$ccl_nxkeys', Ks), Ks \== [], nb_current('$cpp_throws', yes), !, forall(( member(unit(Is), Units), cpp_nx_proto(Is, N, Ps), catch(cpp_names_overloads(N), _, fail), cpp_bare_name(N, B), ccl_nothrow_key(B, Ps, K), memberchk(K, Ks) ),
    ( catch(cpp_fn_name(N, Ps, no, Name), _, fail) -> ccl_set_add('$cpp_nxfns', Name) ; true )).
cpp_nx_note_protos(_).
cpp_nx_proto(Is, N, Ps) :- member(I, Is), ( I = declaration(_, _, _, Vs), member(var(N, fn(_, Ps, _), _), Vs), atom(N) ; I = namespace(_, _, Js), is_list(Js), cpp_nx_proto(Js, N, Ps) ).
%% two macro files' C headers that define one name (1.6.196; ccl_plh_clash/3), C's rule of the reader's walk (ccl_redef_item/2)
cpp_plh_check(Units) :- ( member(unit(Is), Units), ccl_plh_clash(Is, [], c(N, P, L, P0, L0)) -> nb_setval('$ir_fail_file', P), nb_setval('$ir_fail_note', prev_at(definition, here(P0, L0))), throw(error(not_lowered(redefinition(N)), where(file, line(L)))) ; true ).
%% C++20'S USING-DECLARATIONS OF ENUMERATIONS BELOW C++20 (1.6.196; [enum.udecl], [namespace.udecl]/8; clang's -Wc++20-extensions): `using enum E;' is
%% clang++'s `using enum declaration is a C++20 extension' and `using E::a;' of a scoped enumeration's enumerator `using declaration naming a
%% scoped enumerator is a C++20 extension', in a namespace, a block and a class, each at its line; they said nothing. In the program's text,
%% where the reader met such a using (`'$ccl_prog_using'')
cpp_using_words(Units) :- \+ ccl_std_at_least(20), ( nb_current('$ccl_ue_mlines', MLs) -> true ; MLs = [] ), ( nb_current('$ccl_prog_using', yes) -> true ; MLs \== [] ), !, forall(member(ML, MLs), cpp_at_line(ML, cpp_warn(cxx20_using(enum)))),
    findall(L-W, ( member(unit(Is), Units), member(I, Is), I \= include(_, _, _), cpp_using_word(I, L, W) ), Ws), forall(member(L-W, Ws), cpp_at_line(L, cpp_warn(cxx20_using(W)))).
cpp_using_words(_).
cpp_using_word(T, L, W) :- compound(T), ( T = using(L, U), integer(L) -> ( U = enum(_) -> W = enum ; U = name(scoped(P, N)), atom(N), last(P, E), cpp_scoped_enum_of(E, N), W = name ) ; arg(_, T, A), cpp_using_word(A, L, W) ).
cpp_scoped_enum_of(E, N) :- atom(E), ccl_scoped_enum(E), catch(ccl_tag(E, Es), _, fail), is_list(Es), memberchk(enumerator(N, _), Es), !.
%% A STATIC DATA MEMBER OF A LOCAL CLASS OR OF AN UNNAMED ONE (1.6.196; [class.local]/3, [class.static.data]/2) is clang++'s `static data member
%% 'x' not allowed in local struct 'q'' or `... in anonymous struct', each at its line: `struct { static const int x = 4; } a;' built. The scope
%% that decides is the innermost of a function and a class of no name, a typedef's among them; asked where the reader noted a static data
%% member of the program's ('$ccl_mlines'), over the program's text, a template's body once
cpp_static_places(Units) :- nb_setval('$cpp_static_said', []), nb_current('$ccl_mlines', Ls), member(m(_, T0, _), Ls), cpp_static_typed(T0), !,
    findall(k(N, T)-W, ( member(unit(Is), Units), member(I, Is), I \= include(_, _, _), cpp_static_place(I, file, N, T, W) ), Ps), cpp_static_lines(Ps, [], Ls, Fs00), findall(F, ( append(A, [F|_], Fs00), \+ memberchk(F, A) ), Fs0), keysort(Fs0, Fs),
    forall(member(L-W, Fs), ( ccl_line_plain(L, H, L1) -> nb_setval('$ir_fail_file', H), cpp_static_say(L1, W), nb_setval('$ir_fail_file', none) ; cpp_static_say(L, W) )).
cpp_static_places(_).
%% ... each with its line: the k-th static member of a name and a type stands at the k-th line that the reader noted for them
cpp_static_lines([], _, _, []).
cpp_static_lines([k(N, T)-W|Ps], Seen, Ls, Fs) :- findall(x, ( member(k(N, T1), Seen), T1 =@= T ), Xs), length(Xs, K), findall(X, ( member(m(N, T2, X), Ls), T2 =@= T ), Ls0), sort(Ls0, Ls1),
    ( W \== ok, Ls1 \== [] -> ( nth0(K, Ls1, L) -> true ; last(Ls1, L) ), Fs = [L-W|Fs1] ; Fs = Fs1 ), cpp_static_lines(Ps, [k(N, T)|Seen], Ls, Fs1).
cpp_static_say(L, W) :- ( arg(1, W, N) -> ( nb_current('$cpp_static_said', Ss) -> true ; Ss = [] ), nb_setval('$cpp_static_said', [N|Ss]) ; true ), E = error(not_lowered(W), where(file, line(L))), ( ir_rc_on -> ir_rc_pend(E, file) ; throw(E) ).
cpp_static_place(T, C, N, MT, W) :- compound(T),
    (   ( T = class(K, CN, Bs, Ms) -> true ; T =.. [K, CN, Ms], memberchk(K, [struct, union]), Bs = [] ), is_list(Ms) -> ( ( CN == anon ; ccl_td_tag(CN, _) ) -> C1 = anon(K) ; C1 = C ),
        (   member(M, Ms), ( M = member(MT0, N0, _), atom(N0), cpp_static_typed(MT0) -> MT = MT0, N = N0, ( C1 == file -> W = ok ; C1 = anon(K1) -> W = static_unnamed(N, K1) ; W = static_local(N, K, CN) ) ; cpp_static_place(M, C1, N, MT, W) )
        ;   member(M, Bs), cpp_static_place(M, C1, N, MT, W) )
    ;   functor(T, F, _), memberchk(F, [function, method, ctor, dtor, lambda]) -> arg(_, T, A), cpp_static_place(A, local, N, MT, W)
    ;   arg(_, T, A), cpp_static_place(A, C, N, MT, W) ).
%% THE PROGRAM'S OWN HEADERS ARE THE UNIT'S TEXT (1.6.196; [cpp.include]/2, the directive's replacement by the header's contents): each
%% include item of a header whose tokens the file's run gave (ccl_stream_item/5, `'$ccl_text_paths'') is its items where it stands, at any
%% depth, so every pass has one list of the program's items, in their order, each line with its file (ccl_line_code/3). A header's items
%% were walked before the file's by a road of their own (cpp_register_header/1, cpp_include_fns/1): of `int over(int)' and `int
%% over(double)' in a header the first alone had a body, an undefined symbol at the link; a function with no `inline' was `linkonce_odr',
%% and gone where the unit does not call it; `main' in a file that another includes was no `main' of the link; a header's use of a name
%% before its declaration built; and its walks of a second definition were its own. The road stays for a header that the reader reads
%% alone: a macro file's C header, a header unit that `import' names
cpp_text_units(Us0, Us) :- ( nb_current('$ccl_text_paths', Ps), Ps \== [] -> maplist(cpp_text_unit(Ps), Us0, Us) ; Us = Us0 ).
cpp_text_unit(Ps, unit(Is0), unit(Is)) :- !, cpp_text_items(Is0, Ps, Is, []).
cpp_text_unit(_, U, U).
cpp_text_items([], _, Is, Is).
cpp_text_items([I|Is0], Ps, Is, T) :- ( I = include(_, _, file(P, raw, unit(Js))), memberchk(P, Ps) -> cpp_text_items(Js, Ps, Is, T1) ; I = extern_c(X, Js), is_list(Js) -> cpp_text_items(Js, Ps, Js1, []), Is = [extern_c(X, Js1)|T1] ; Is = [I|T1] ), cpp_text_items(Is0, Ps, T1, T).
%% THE PROGRAM'S OWN FAILED STATIC ASSERTION IS ITS ERROR WHEREVER IT WAS ASKED (0.221; [dcl.pre]/10, [temp.inst]/3: a class template's
%% instance asserts as it is made, in no immediate context of a deduction): the failure is kept ('$cpp_assert_failed', the first one)
%% and reported once the units are desugared, or before a later error -- a probe that made the instance caught the throw, and the
%% program compiled. A library header's failure is reported only where its throw comes out: what this compiler instantiates beyond
%% what clang does is no error of the program's.
cpp_kept_assert_failure :- ( '$cpp_assert_failed'(Err, L) -> throw(error(Err, here(none, L))) ; true ).   % Err: static_assert_failed(Text), or static_assert_unfolded (0.257)
%% A CLASS DEFINED BY ITS QUALIFIED NAME AT FILE SCOPE, ITS SCOPE A NAMESPACE OF THE PROGRAM'S (1.6.101; [class.pre]/3), `struct q::I {
%% int a; };' after `namespace q { struct I; }', is the namespace's own definition, `namespace q { struct I { int a; }; }', at its
%% line: it was no class of the namespace's, `variable has incomplete type 'I'' and a member's `field has incomplete type 'q::I''
%% where clang++ builds it. One that the namespace declared not before it is clang++'s `no struct named 'I' in namespace 'q'' (a
%% class's, a union's by its key). A scope that is a class's, a nested class defined out of its class, stays as it was.
%% ... ITS SCOPE A NAMESPACE, THEN A CLASS OF IT (1.6.102), `struct q::A::B { ... };' after `namespace q { struct A { struct B; }; }',
%% is the namespace's nested definition, `namespace q { struct A::B { ... }; }' at its line, which the namespace's own road takes:
%% it was `not lowered yet: typedef('A.B')'. The longest head of the name that is a namespace's path is the namespace. A path goes
%% through an inline namespace written or not, `struct q::I' over `namespace q { inline namespace v1 { struct I; } }' the
%% definition of `q::v1::I' ([namespace.def]/7): it was `no struct named 'I' in namespace 'q'', and `struct q::v1::I { ... };'
%% `variable has incomplete type 'I''
cpp_qual_defs([], []).
cpp_qual_defs([unit(Is)|Us], [unit(Js)|Vs]) :- !, findall(P, cpp_qd_nspath(Is, [], P), Ps0), sort(Ps0, Ps), findall(d(P, T, L), cpp_qd_tagdecl(Is, [], P, T, L), Ds),
    cpp_qd_items(Is, c(Ps, Ds, Is), Js0), cpp_qd_faults(Js0, Js0, []), cpp_qd_nested(Js0, Js), cpp_qual_defs(Us, Vs).
cpp_qual_defs([U|Us], [U|Vs]) :- cpp_qual_defs(Us, Vs).
%% A MEMBER VARIABLE TEMPLATE DEFINED OUT OF ITS CLASS (1.6.282; [temp.mem]/1, [temp.expl.spec]/2), `struct B { template <class T> static T tv; };' then `template <class T> T B::tv = T(3);' and `template <> long B::tv<long> = 9;', is defined
%% where its class declares it, its parameters by the class's names: the class's declaration alone had no value, and a use ended the build with a `type_error'
%% ... of a member class template too, `template <class T> template <class U> template <class V> int O<T>::M<U>::v = 1;', its heads in their order (1.6.285), and an instance's own, `template <> template <>
%% int O<int>::v<char> = 9;' and `template <> template <class V> int O<char>::v = 5;', which no declaration of the class's text is: '$cpp_vt_es'(Path, Name, Parameters, Pattern, Type, Init, Line), taken where that
%% instance has its member templates (cpp_vt_especs/3). The first had no definition at the link, and the second and third were passed over, a wrong value with no word
cpp_vt_outs(Us, Vs) :- cpp_reset('$cpp_vt_es'/7), findall(D, ( member(unit(Is), Us), cpp_vt_out(Is, [], D) ), Ds0), partition(cpp_vt_es, Ds0, Es, Ds), forall(member(es(P, N, TPs, Pat, T, I, L), Es), assertz('$cpp_vt_es'(P, N, TPs, Pat, T, I, L))), ( Ds == [] -> Vs = Us ; cpp_vt_out_units(Us, Ds, Vs) ).
cpp_vt_es(es(_, _, _, _, _, _, _)).
cpp_vt_out_units([], _, []).
cpp_vt_out_units([U|Us], Ds, [V|Vs]) :- ( U = unit(Is) -> cpp_vt_out_items(Is, [], Ds, Js), V = unit(Js) ; V = U ), cpp_vt_out_units(Us, Ds, Vs).
cpp_vt_out(Is, P0, D) :- member(I, Is), nonvar(I),
    (   I = namespace(_, N0, Js), is_list(Js), cpp_qd_seg(N0, N) -> cpp_vt_seg(N, N1), append(P0, [N1], P1), cpp_vt_out(Js, P1, D)
    ;   I = template(L, _, _), cpp_vt_heads(I, Hs, Y), Y = declaration(_, _, _, [var(scoped(Q, N), T, Init)]), Init \== none, is_list(Q), findall(S, ( member(S0, Q), cpp_vt_seg(S0, S) ), Q1), \+ memberchk(global, Q1), append(CTs, [TPs], Hs),
        findall(S2, ( member(S2, Q), S2 = tmpl(_, _) ), Ss), length(Ss, K), ( CTs \== [], \+ ( member(H, CTs), H \== [] ) -> length(CTs, K), ( N = tmpl(N1, Pat) -> true ; N1 = N, Pat = none ), append(P0, Q, Pth), D = es(Pth, N1, TPs, Pat, T, Init, L) ; length(CTs, K), \+ memberchk([], CTs), D = vd(P0, Q1, N, CTs, TPs, T, Init, L) ) ).
cpp_vt_heads(template(_, TPs, X), [TPs|Hs], Y) :- nonvar(X), !, ( X = template(_, _, _) -> cpp_vt_heads(X, Hs, Y) ; Hs = [], Y = X ).
cpp_vt_seg(S, N) :- ( S = tmpl(N0, _) -> N = N0 ; S = inline(N0) -> N = N0 ; N = S ).
cpp_vt_out_items([], _, _, []).
cpp_vt_out_items([I|Is], P, Ds, [J|Js]) :-
    (   I = namespace(L, N0, Ks), is_list(Ks), cpp_qd_seg(N0, N) -> cpp_vt_seg(N, N1), append(P, [N1], P1), cpp_vt_out_items(Ks, P1, Ds, Ks1), J = namespace(L, N0, Ks1)
    ;   I = declare(L, base(Q, [C])), cpp_vt_out_class(C, P, [], Ds, C1) -> J = declare(L, base(Q, [C1]))
    ;   I = template(L, CT, declare(L1, base(Q, [C]))), cpp_vt_out_class(C, P, [CT], Ds, C1) -> J = template(L, CT, declare(L1, base(Q, [C1])))
    ;   J = I ), cpp_vt_out_items(Is, P, Ds, Js).
cpp_vt_out_class(class(K, C, Bs, Ms), P, CT, Ds, class(K, C, Bs, Ms1)) :- atom(C), is_list(Ms), append(P, [C], P1), member(vd(P0, Q, _, _, _, _, _, _), Ds), cpp_vt_out_at(P0, Q, P1, Rest), ( Rest == [] -> true ; Rest = [_|_] ), !, cpp_vt_out_members(Ms, P1, CT, Ds, Ms1).
%% the class of the path P1 is the definition's Q as the namespace P0 sees it, or holds it, Rest the segments after
cpp_vt_out_at(P0, Q, P1, Rest) :- append(Pre, _, P0), append(Pre, Q, A), append(P1, Rest, A), !.
cpp_vt_out_members([], _, _, _, []).
cpp_vt_out_members([M|Ms], P, CT, Ds, Js) :-
    (   M = template(L, TPs, member(MT, N, none)), atom(N), findall(D, ( member(D, Ds), D = vd(P0, Q, N0, _, _, _, _, _), ( N0 == N -> true ; N0 = tmpl(N1, _), N1 == N ), cpp_vt_out_at(P0, Q, P, []) ), Us), Us \== []
    ->  ( member(vd(_, _, N2, CT2, TPs2, _, I2, _), Us), N2 == N, cpp_vt_out_params(TPs, TPs2, TPs3, Map1), cpp_vt_out_heads(CT, CT2, Map2) -> append(Map1, Map2, Map), ( Map == [] -> I3 = I2 ; cpp_rename_names(I2, Map, I3) ), J = template(L, TPs3, member(MT, N, vt_init(I3))) ; J = M ),
        findall(template(L4, TPs4, member(T4, tmpl(N, Pat), vt_init(I4))), ( member(vd(_, _, tmpl(N3, Pat), _, TPs4, T3, I4, L4), Us), N3 == N, cpp_vt_out_static(T3, T4) ), Ss), append([J|Ss], Js1, Js)
    ;   M = nested(base(Q5, [C])), cpp_vt_out_class(C, P, CT, Ds, C1) -> Js = [nested(base(Q5, [C1]))|Js1]
    ;   M = template(L, TPs, nested(base(Q5, [C]))), append(CT, [TPs], CT1), cpp_vt_out_class(C, P, CT1, Ds, C1) -> Js = [template(L, TPs, nested(base(Q5, [C1])))|Js1]
    ;   Js = [M|Js1] ), cpp_vt_out_members(Ms, P, CT, Ds, Js1).
cpp_vt_out_heads([], [], []).
cpp_vt_out_heads([H|Hs], [K|Ks], Map) :- cpp_vt_out_params(H, K, _, M1), cpp_vt_out_heads(Hs, Ks, M2), append(M1, M2, Map).
%% the class's parameters, one of no name with the definition's, and the names of the definition's that differ
cpp_vt_out_params([], [], [], []).
cpp_vt_out_params([tparam(K, N, D)|Ps], [tparam(_, N2, _)|Qs], [tparam(K, N1, D)|Rs], Map) :- ( N == anon -> N1 = N2, Map = Map1 ; N2 == N -> N1 = N, Map = Map1 ; N2 == anon -> N1 = N, Map = Map1 ; N1 = N, Map = [N2-N|Map1] ), cpp_vt_out_params(Ps, Qs, Rs, Map1).
cpp_vt_out_static(base(Q, S), base([static|Q], S)) :- !.
cpp_vt_out_static(T, T1) :- T =.. [F, X, T0], memberchk(F, [ptr, arr, ref, rref]), cpp_vt_out_static(T0, T2), T1 =.. [F, X, T2].
cpp_qd_nspath(Is, P0, P) :- member(namespace(_, N0, Js), Is), is_list(Js), cpp_qd_seg(N0, N), append(P0, [N], P1), ( P = P1 ; cpp_qd_nspath(Js, P1, P) ).
%% a path's segment: a named namespace's name, an inline one's inline(Name)
cpp_qd_seg(N, N) :- atom(N), N \== anon, !.
cpp_qd_seg(inline(N), inline(N)) :- atom(N).
%% the names written, Qs, name the path P: each its segment, an inline one's written or not
cpp_qd_match([], []).
cpp_qd_match(Qs, [inline(_)|P]) :- cpp_qd_match(Qs, P).
cpp_qd_match([Q|Qs], [S|P]) :- ( S == Q -> true ; S == inline(Q) ), cpp_qd_match(Qs, P).
cpp_qd_items([], _, []).
cpp_qd_items([I|Is], C, [J|Js]) :- ( cpp_qd_item(I, C, J0) -> J = J0 ; J = I ), cpp_qd_items(Is, C, Js).
cpp_qd_item(declare(L, base(Q, [S])), c(Ps, Ds, _), J) :- compound(S), cpp_qd_split(S, Qs, T, S1), is_list(Qs), Qs \== [], atom(T), member(P, Ps), cpp_qd_match(Qs, P), !,
    ( member(d(Pd, T, Ld), Ds), cpp_qd_match(Qs, Pd), integer(Ld), integer(L), ( ccl_line_before(Ld, L) -> true ; Ld =:= L ) -> cpp_qd_wrap(Pd, L, declare(L, base(Q, [S1])), J), cpp_qd_note(S1)
    ; cpp_qd_key(S, K), atomic_list_concat(Qs, '::', NsN), throw(error(not_lowered(qual_def_undeclared(K, T, NsN)), where(file, line(L)))) ).   % before the walk, whose trace is not open
cpp_qd_item(declare(L, base(Q, [S])), c(Ps, _, Is), J) :- compound(S), cpp_qd_split(S, Qs, T, _), is_list(Qs), atom(T),
    findall(N-P-Rest, ( append(Q1, Rest, Qs), Q1 \== [], Rest = [A|_], member(P, Ps), cpp_qd_match(Q1, P), length(Q1, N0), ( cpp_qd_class_at(Is, P, A, _) -> N = N0-1 ; N = N0-0 ) ), Cs),
    Cs \== [], msort(Cs, Cs1), last(Cs1, _-P-Rest), !, cpp_qd_rescope(S, Rest, S2), cpp_qd_wrap(P, L, declare(L, base(Q, [S2])), J).   % the longest namespace's head, where its class is
cpp_qd_note(S) :- ( ( S = struct(T, Ms) ; S = union(T, Ms) ), \+ catch(ccl_tag(T, _), _, fail) -> ccl_slim_members(Ms, Ms1), ccl_tab_add('$ccl_tags', [T-Ms1]), ccl_tables_changed ; true ).   % the read has no tag of it (1.6.218): a member of its object was `member access into incomplete type 'q::I''
cpp_qd_tagdecl(Is, P0, P, T, L) :- member(I, Is), ( I = namespace(_, N0, Js), is_list(Js), cpp_qd_seg(N0, N) -> append(P0, [N], P1), cpp_qd_tagdecl(Js, P1, P, T, L)
    ; I = declare(L, base(_, [S])), P0 \== [], compound(S), cpp_ns_fwd_tag(S, T, _), atom(T), P = P0 ).
cpp_qd_rescope(struct(scoped(_, T), Ms), Qs, struct(scoped(Qs, T), Ms)).
cpp_qd_rescope(union(scoped(_, T), Ms), Qs, union(scoped(Qs, T), Ms)).
cpp_qd_rescope(class(K, scoped(_, T), Bs, Ms), Qs, class(K, scoped(Qs, T), Bs, Ms)).
%% the class A of the path P, a list of members, in any block of the path
cpp_qd_class_at(Is, [], A, Ms) :- cpp_qd_class_item(Is, A, Ms).
cpp_qd_class_at(Is, [N|P], A, Ms) :- member(namespace(_, N0, Js), Is), is_list(Js), cpp_qd_seg(N0, N), cpp_qd_class_at(Js, P, A, Ms), !.
cpp_qd_key(struct(_, _), struct).
cpp_qd_key(union(_, _), union).
cpp_qd_key(class(K, _, _, _), K).
cpp_qd_split(struct(scoped(Qs, T), Ms), Qs, T, struct(T, Ms)) :- Ms \== none.
cpp_qd_split(union(scoped(Qs, T), Ms), Qs, T, union(T, Ms)) :- Ms \== none.
cpp_qd_split(class(K, scoped(Qs, T), Bs, Ms), Qs, T, class(K, T, Bs, Ms)) :- Ms \== none.
%% ... AND A NESTED CLASS DEFINED OUT OF ITS CLASS (1.6.101; [class.nest]/3), `struct A { struct B; };' then `struct A::B { int x; };',
%% its class a file-scope class that declares it: the definition stands where the class declared it, and its item is gone; `A::B b;'
%% was `not lowered yet: no_member_type('A','B')' where clang++ builds it. One that the class declared not is `no struct named 'C'
%% in 'A'', and one that it defined `redefinition of 'B'' (cpp_qd_faults/3), in a namespace too, `no struct named 'C' in 'q::A''
%% (1.6.102: a namespace's built). IN A NAMESPACE TOO (1.6.102): the definition stands where its class declared it, in any block of the
%% namespace -- `struct q::A::B' becomes a block of its own, above -- and a union's as a struct's: `namespace q { struct A { union U;
%% }; union A::U { ... }; }' was `variable has incomplete type 'union A.U'', since the class's road takes a struct's alone
%% ... whose own members may hold the class, complete at the definition (1.6.214): `class O { struct I; }; struct O::I { O o; };' was `field has incomplete type 'O''
%% ... AT ITS OWN PLACE WHERE IT NAMES WHAT STANDS BETWEEN THE TWO (1.6.283; [class.nest]/3, [basic.lookup.unqual]/7), the private implementation's common form: `struct W { struct I; I *p; }; template <class T> struct K { ... }; struct W::I { K<int> k; };'
%% was `template_without_body('K')', and a base class, a function template and an overload between them were not seen either. The registration makes the nested class where the item stands (cpp_nested_def/3)
cpp_qd_nested(Is, Js) :- findall(nd(P, A, T, S1), ( cpp_qd_def_at(Is, [], P, S), cpp_qd_split(S, [A], T, S1), atom(A), atom(T),
        cpp_qd_class_at(Is, P, A, Ms), cpp_qd_has_nested(Ms, T), \+ cpp_qd_stays(Is, P, A, T, S1) ), NDs),
    ( NDs == [] -> Js = Is ; cpp_qd_nest_items(Is, [], NDs, Js) ).
%% a definition by a qualified name, S, at the path P: at file scope or in a namespace's block
cpp_qd_def_at(Is, P0, P, S) :- member(I, Is),
    (   I = namespace(_, N0, Js), is_list(Js), cpp_qd_seg(N0, N) -> append(P0, [N], P1), cpp_qd_def_at(Js, P1, P, S)
    ;   I = declare(_, base(_, [S])), compound(S), P = P0 ).
cpp_qd_stays(Is, P, A, T, S1) :- cpp_qd_flat(P, Is, Fs), append(_, [declare(_, base(_, [C]))|Rest], Fs), compound(C), cpp_qd_class_of(C, A, _, _, _), append(Mid, [declare(_, base(_, [S]))|_], Rest), compound(S), cpp_qd_split(S, [A], T, _), !,
    findall(N, ( member(X, Mid), ( X = declare(_, base(_, [S2])), compound(S2), cpp_qd_split(S2, [A], T2, S3) -> atom(T2), cpp_qd_stays(Is, P, A, T2, S3), N = T2 ; cpp_ns_declares_now(X, N) ), N \== A, N \== T ), Ns0),   % (another nested class of A that goes into it is there, 1.6.284)
    sort(Ns0, Ns), Ns \== [], cpp_qd_names_any(S1, Ns), !.
cpp_qd_flat([], Is, Is) :- !.
cpp_qd_flat([N|P], Is, Fs) :- findall(Gs, ( member(namespace(_, N0, Js), Is), is_list(Js), cpp_qd_seg(N0, N), cpp_qd_flat(P, Js, Gs) ), Gss), append(Gss, Fs).
cpp_qd_names_any(X, Ns) :- atom(X), !, memberchk(X, Ns).
cpp_qd_names_any(X, Ns) :- compound(X), X =.. [_|As], member(A, As), cpp_qd_names_any(A, Ns), !.
cpp_qd_class_item(Is, A, Ms) :- member(declare(_, base(_, [C])), Is), cpp_qd_class_of(C, A, Ms, _, _), !.
cpp_qd_has_nested(Ms, T) :- member(nested(base(_, [F])), Ms), compound(F), cpp_ns_fwd_tag(F, T, none), !.
cpp_qd_nest_items([], _, _, []).
cpp_qd_nest_items([I|Is], P, NDs, Js) :-
    (   I = declare(_, base(_, [S])), compound(S), cpp_qd_split(S, [A], T, _), memberchk(nd(P, A, T, _), NDs) -> Js = Js1
    ;   I = declare(L, base(Q, [C])), cpp_qd_class_of(C, A, Ms, C1, Ms1), memberchk(nd(P, A, _, _), NDs) -> cpp_qd_fill(Ms, P, A, NDs, Ms1), Js = [declare(L, base(Q, [C1]))|Js1]
    ;   I = namespace(L, N0, Ks), is_list(Ks), cpp_qd_seg(N0, N) -> append(P, [N], P1), cpp_qd_nest_items(Ks, P1, NDs, Ks1), Js = [namespace(L, N0, Ks1)|Js1]
    ;   Js = [I|Js1] ), cpp_qd_nest_items(Is, P, NDs, Js1).
cpp_qd_class_of(class(K, A, Bs, Ms), A, Ms, class(K, A, Bs, Ms1), Ms1) :- atom(A), is_list(Ms).
cpp_qd_class_of(struct(A, Ms), A, Ms, struct(A, Ms1), Ms1) :- atom(A), is_list(Ms).
cpp_qd_fill([], _, _, _, []).
cpp_qd_fill([M|Ms], P, A, NDs, [M1|Ms1]) :- ( M = nested(base(Q, [F])), compound(F), cpp_ns_fwd_tag(F, T, none), memberchk(nd(P, A, T, S1), NDs) -> M1 = nested(base(['$after'|Q], [S1])) ; M1 = M ), cpp_qd_fill(Ms, P, A, NDs, Ms1).
cpp_qd_wrap([], _, I, I).
cpp_qd_wrap([N|Ns], L, I, namespace(L, N, [J])) :- cpp_qd_wrap(Ns, L, I, J).
%% the faults of a nested class defined out of its class, at file scope and in each namespace's block, its class found in any block of
%% the namespace (a qualified definition's own, above)
cpp_qd_faults(Is0, Is, P) :- forall(member(I, Is), cpp_qd_fault(Is0, P, I)).
cpp_qd_fault(Is0, P, namespace(_, N0, Js)) :- is_list(Js), cpp_qd_seg(N0, N), !, append(P, [N], P1), cpp_qd_faults(Is0, Js, P1).
cpp_qd_fault(Is0, P, declare(L, base(_, [S]))) :- compound(S), cpp_qd_split(S, [A], T, _), atom(A), atom(T), cpp_qd_class_at(Is0, P, A, Ms), !, cpp_qd_key(S, K),
    (   \+ ( member(nested(base(_, [F])), Ms), compound(F), cpp_ns_fwd_tag(F, T, _) )
    ->  findall(X, ( member(X0, P), ( X0 = inline(X) -> true ; X = X0 ) ), Xs), append(Xs, [A], Cs), atomic_list_concat(Cs, '::', CN),
        throw(error(not_lowered(qual_def_undeclared_in(K, T, CN)), where(file, line(L))))   % one that the class declared not, `no struct named 'C' in 'A''
    ;   member(nested(base(_, [F])), Ms), compound(F), cpp_ns_fwd_tag(F, T, B), B \== none
    ->  throw(error(not_lowered(with_notes(redefinition(T), [n(any_decl(T, L), ['previous definition is here'])])), where(file, line(L))))   % ... and one that the class defined, `redefinition of 'B''
    ;   true ).
cpp_qd_fault(_, _, _).
%% A NAMED CLASS DEFINED IN ITS OBJECT'S DECLARATION AT FILE SCOPE (1.6.69; [dcl.dcl]/1, [class.pre]/1), `struct Gm { int get()
%% const; } gm, gm2;', in a namespace, an `extern "C"' block or the program's own header too, is the class, then the declaration of
%% its objects by its name, as a block's is since 1.6.22 (cpp_stmts/3): `gm.get()' was `not lowered yet: no_member(get, ...)' and
%% `fo(1)' over an `operator()' `class('Fo')', where clang++ builds them
cpp_split_class_objs([], []).
cpp_split_class_objs([unit(Is)|Us], [unit(Js)|Vs]) :- !, cpp_sco_items(Is, Js), cpp_split_class_objs(Us, Vs).
cpp_split_class_objs([U|Us], [U|Vs]) :- cpp_split_class_objs(Us, Vs).
cpp_sco_items([], []).
cpp_sco_items([declaration(L, Sto, base(Q, [C0]), Vs0)|Is], Js) :- cpp_sco_body(C0, C), C \== C0, !,
    cpp_subst_term(C0, C, Vs0, Vs), cpp_sco_items([declaration(L, Sto, base(Q, [C]), Vs)|Is], Js).
cpp_sco_items([declare(L, base(Q, [C0]))|Is], [declare(L, base(Q, [C]))|Js]) :- cpp_sco_body(C0, C), C \== C0, !, cpp_sco_items(Is, Js).
cpp_sco_items([declaration(L, Sto, B, Vs)|Is], [declare(L, base([], [C])), declaration(L, Sto, B1, Vs1)|Js]) :- B = base(_, [C]), C = class(K, N, _, _), atom(N), N \== anon,
    is_list(Vs), Vs \== [], !, cpp_sco_tag(K, N, E), cpp_subst_term(C, E, B, B1), cpp_subst_term(C, E, Vs, Vs1),
    cpp_sco_types(Vs1),
    cpp_sco_items(Is, Js).
%% A CLASS THAT A TYPEDEF OF AN ARRAY OR OF A POINTER DEFINES (1.6.274), `typedef struct T { T(int = 7); ~T(); } R[2];': the class first, then the typedefs by its name; it was `not lowered yet: class('T')'
cpp_sco_items([typedef(L, Vs)|Is], Js) :- cpp_td_apart(Vs, C, Vs1), !, cpp_sco_items([declare(L, base([], [C])), typedef(L, Vs1)|Is], Js).
cpp_sco_items([typedef(L, [var(N, base([], [C0]), I)|Vs])|Is], Js) :- compound(C0), atom(N), ( C0 \= struct(anon, _), cpp_sco_holding(C0, C1) -> true ; C0 = struct(N8, _), atom(N8), cpp_sco_body(C0, C1) ), C1 = class(_, _, _, _), !,   % ... AND A TYPEDEF'S UNNAMED STRUCT THAT HOLDS A CLASS WITH A MEMBER FUNCTION (1.6.196): `typedef struct { struct { int a; int f(); } in; } T;' was `no_member(f, ...)'
    cpp_subst_term(C0, C1, Vs, Vs1), cpp_sco_items([typedef(L, [var(N, base([], [C1]), I)|Vs1])|Is], Js).
%% ... AND ONE OF A TAG WITH AN ARRAY WHOSE BOUND IS A FUNCTION'S CALL (1.6.214): the tag's definition first, as a class's (cpp_late_bounds/1): `typedef struct T1 { int a[f(2)]; } T1;' had
%% no element, sizeof(T1) 0, with no word
cpp_sco_items([typedef(L, Vs)|Is], [declare(L, base([], [C0])), typedef(L, Vs1)|Js]) :- is_list(Vs), member(var(_, base(_, [C0]), _), Vs), compound(C0), C0 =.. [K, Tag, Ms], memberchk(K, [struct, union]), atom(Tag), Tag \== anon, is_list(Ms), member(member(T, _, _), Ms), cpp_unfolded_bound(T, _), !,
    E =.. [K, Tag, none], cpp_subst_term(C0, E, Vs, Vs1), forall(member(var(TN, TT, _), Vs1), ( atom(TN) -> ccl_tab_del('$ccl_typedefs', TN), ccl_tab_add1('$ccl_typedefs', TN-TT) ; true )), ccl_tables_changed, cpp_sco_items(Is, Js).
cpp_sco_items([typedef(L, [var(N, base(Q, [C0]), I)|Vs])|Is], [declare(L, base([], [C]))|Js]) :- compound(C0), ( C0 = class(K, N0, Bs, Ms) -> true ; C0 = union(N0, Ms8), is_list(Ms8), ( cpp_sco_members(Ms8, Ms9), Ms9 \== Ms8 -> Ms = [method(L, [], base([], [void]), '__ccl_holds', [], false, none)|Ms9] ; Ms = Ms8, cpp_union_class_decl(Ms) ) ), Q == [], atom(N0), atom(N), is_list(Ms), !, ( N0 == anon -> N1 = N ; N1 = N0 ), ( C0 = union(_, _) -> C9 = union(N1, Ms) ; C9 = class(K, N1, Bs, Ms) ), ( cpp_sco_body(C9, C) -> true ; C = C9 ),   % `typedef struct { int k; int dbl(); } Td;' is the class Td ([dcl.typedef]/4: its name for linkage; 1.6.193)
    cpp_subst_term(C0, typedef(N1), Vs, Vs1), ( N1 == N -> Vs2 = Vs1 ; Vs2 = [var(N, base([], [typedef(N1)]), I)|Vs1] ), ( Vs2 == [] -> Js = Js1 ; Js = [typedef(L, Vs2)|Js1] ),   % ... and `typedef struct Nm { ... int g(); } Nm2, *P;' the class Nm and its names
    ( N1 == N -> ccl_tab_del('$ccl_typedefs', N) ; true ), forall(member(var(TN, TT, _), Vs2), ( atom(TN) -> ccl_tab_del('$ccl_typedefs', TN), ccl_tab_add1('$ccl_typedefs', TN-TT) ; true )), ccl_tables_changed, cpp_sco_items(Is, Js1).
cpp_sco_items([declaration(L, Sto, base(Q, [C0]), Vs)|Is], Js) :- compound(C0), C0 = union(N0, Ms0), atom(N0), is_list(Ms0), cpp_union_decl_members(Ms0, Ms), is_list(Vs), Vs = [var(V, _, _)|_], !,   % ... AND A UNION WITH A MEMBER FUNCTION, named or not (1.6.193): `union U { int i; int g(); } un;' was `no member named 'g' in 'union U''
    ( N0 == anon -> cpp_anon_name(V, Ms0, N9), ( nb_current('$cpp_anon_objs', AO) -> true ; AO = [] ), cpp_sco_fresh(N9, AO, N), nb_setval('$cpp_anon_objs', [C0-N|AO]) ; N = N0 ), CE = union(N, none), cpp_subst_term(C0, CE, Vs, Vs1), cpp_sco_types(Vs1), findall(declaration(L, Sto, base(Q, [CE]), [V1]), member(V1, Vs1), Ds), append(Ds, Is, Is1),
    Js = [declare(L, base([], [union(N, Ms)]))|Js1], cpp_sco_items(Is1, Js1).
cpp_sco_items([declaration(L, Sto, base(Q, [C0]), Vs)|Is], Js) :- compound(C0), C0 = class(_, anon, _, _), is_list(Vs), Vs = [var(V, _, _)|_], ( nb_current('$cpp_anon_objs', AO) -> true ; AO = [] ), ( member(C1-N1, AO), C1 == C0 -> C = seen(N1) ; cpp_sco_named(C0, V, K9, N9, class(_, _, Bs9, Ms9)), cpp_sco_fresh(N9, AO, N2), C = class(K9, N2, Bs9, Ms9), nb_setval('$cpp_anon_objs', [C0-N2|AO]) ), !,   % ... AND AN UNNAMED CLASS WITH A MEMBER FUNCTION, `struct { int a; int get(); } ob;' (1.6.193): named after its first object, as a member's is; `ob.get()' was `no_member(get, ...)'
    (   C = seen(N3) -> arg(1, C0, K3), cpp_sco_tag(K3, N3, CE3), cpp_subst_term(C0, CE3, Vs, Vs3), cpp_sco_types(Vs3), Js = [declaration(L, Sto, base(Q, [CE3]), Vs3)|Js3], cpp_sco_items(Is, Js3)   % `auto c = ob;' over such an object: its type, by the name that it has
    ;   cpp_sco_anon(L, Sto, Q, C0, C, Vs, Is, Js) ).
cpp_sco_items([declaration(L, Sto, B, Vs)|Is], [declare(L, base([], [C])), declaration(L, Sto, B1, Vs1)|Js]) :- B = base(_, [C]), C = enum_class(N, Es), atom(N), N \== anon, is_list(Es),   % ... AND A SCOPED ENUMERATION (1.6.172; [dcl.enum]/5): `enum class F : char { X } f1 = F::X;' was an int, four bytes, where its type is a char's -- the enumeration, then its objects by its name, the name that a namespace's key renames
    is_list(Vs), Vs \== [], !, cpp_subst_term(C, typedef(N), B, B1), cpp_subst_term(C, typedef(N), Vs, Vs1), cpp_sco_items(Is, Js).
cpp_sco_items([namespace(L, N, Is0)|Is], [namespace(L, N, Js0)|Js]) :- is_list(Is0), !, cpp_sco_items(Is0, Js0), cpp_sco_items(Is, Js).
cpp_sco_items([extern_c(X, Is0)|Is], [extern_c(X, Js0)|Js]) :- is_list(Is0), !, cpp_sco_items(Is0, Js0), cpp_sco_items(Is, Js).
cpp_sco_items([include(L, K, file(F, X, unit(Is0)))|Is], [include(L, K, file(F, X, unit(Js0)))|Js]) :- is_list(Is0), !, cpp_sco_items(Is0, Js0), cpp_sco_items(Is, Js).
cpp_sco_items([template(L, Ps, D0)|Is], [template(L, Ps, D)|Js]) :- ( D0 = declare(_, _) ; D0 = function(_, _, _, _, _, _, _) ), cpp_sco_items([D0], [D]), D \== D0, !, cpp_sco_items(Is, Js).   % a class template's body (1.6.108), and a function template's (1.6.131)
cpp_sco_items([function(L, Sto, R, N, Ps, V, B0)|Is], [function(L, Sto, R, N, Ps, V, B)|Js]) :- cpp_sco_local(B0, B), B \== B0, !, cpp_sco_items(Is, Js).   % a local class's (1.6.108)
cpp_sco_items([I|Is], [I|Js]) :- cpp_sco_items(Is, Js).
%% ... an unnamed class's name is its first object's; two namespaces' objects of one name have classes of two (1.6.193)
cpp_sco_fresh(N, AO, N1) :- ( member(_-N0, AO), N0 == N -> length(AO, K), atomic_list_concat([N, '_', K], N1) ; N1 = N ).
%% ... its objects' types by that name in the table, where the read noted the unnamed struct (1.6.194): `nest.in.f()' of a class in
%% `struct { struct { int a; int f(); } in; } nest;' was `no_member(f, ...)'
cpp_sco_types(Vs) :- findall(N-T, ( member(var(N, T, _), Vs), atom(N) ), NTs), ccl_gdeclare(NTs), ccl_tables_changed.
cpp_sco_anon(L, Sto, Q, C0, C, Vs, Is, Js) :-
    cpp_subst_term(C0, C, Vs, [V1|Vs1]), arg(1, C, CK), arg(2, C, CN), cpp_sco_tag(CK, CN, CE), cpp_subst_term(C, CE, Vs1, Vs2), cpp_sco_types(Vs2), findall(declaration(L, Sto, base(Q, [CE]), [V2]), member(V2, Vs2), Ds), append(Ds, Is, Is1),   % each other object a declaration of its own, whose initializer sees the first's type
    cpp_sco_items([declaration(L, Sto, base(Q, [C]), [V1])|Is1], Js).
cpp_td_apart([var(N, T, I)|Vs], C, Vs1) :- nonvar(T), T \= base(_, _), ck_sub_term(C, T), compound(C), C = class(_, N1, _, Ms), is_list(Ms), atom(N1), N1 \== anon, !, cpp_subst_term(C, typedef(N1), [var(N, T, I)|Vs], Vs1).
%% ... a local class of a function's body, at any depth of its blocks (1.6.108)
cpp_sco_local(X, X) :- \+ compound(X), !.
cpp_sco_local(declare(L, base(Q, [C0])), declare(L, base(Q, [C]))) :- cpp_sco_body(C0, C), !.
cpp_sco_local(declaration(L, Sto, base(Q, [C0]), Vs0), declaration(L, Sto, base(Q, [C]), Vs)) :- cpp_sco_body(C0, C), C \== C0, !, cpp_subst_term(C0, C, Vs0, Vs).   % ... and one defined in its objects' declaration (1.6.131): `struct In { struct Deep { int d; } deep; } in;' in a body -- `in.deep' was `no member named 'deep' in 'In''
cpp_sco_local(typedef(L, [var(N, base([], [C0]), I)|Vs]), typedef(L, [var(N, base([], [C1]), I)|Vs1])) :- compound(C0), C0 = struct(anon, _), cpp_sco_body(C0, C1), C1 = class(_, _, _, _), !, cpp_subst_term(C0, C1, Vs, Vs1).   % a block's typedef of one (1.6.196)
cpp_sco_local(X, Y) :- X =.. [F|As], cpp_sco_local_l(As, Bs), Y =.. [F|Bs].
cpp_sco_local_l([], []).
cpp_sco_local_l([A|As], [B|Bs]) :- cpp_sco_local(A, B), cpp_sco_local_l(As, Bs).
%% ... AND IN A CLASS'S MEMBERS (1.6.108): `struct A { struct In { int k = 4; } in, in2; };' is the nested class `In', then the
%% members `in' and `in2' of the type `struct In', at every depth, an array's and a pointer's too; `in' was no member of `A' (`no
%% member named 'in' in 'A'') and
%% `In::P' in A's member `undeclared('In.P')', where clang++ builds them
cpp_sco_members([], []).
cpp_sco_members([member(T, V, I)|Ms], [nested(base(Q, [C])), M1|Ns]) :- cpp_sco_decl_class(T, Q, C0), compound(C0), cpp_sco_named(C0, V, K, N, C00),
    cpp_sco_body(C00, C), !, cpp_sco_tag(K, N, E), cpp_subst_term(C0, E, [member(T, V, I)|Ms], [M1|Ms1]), cpp_sco_members(Ms1, Ns).
cpp_sco_members([member(T, V, I)|Ms], [nested(base([], [C0]))|Ns]) :- cpp_sco_decl_class(T, _, C0), compound(C0), ( C0 = enum(N, Es) ; C0 = enum_class(N, Es) ), atom(N), N \== anon, is_list(Es), !,   % ... and an enumeration with a name (1.6.214): `struct Event { enum Kind { Start, Tick } kind; };' and `Event::Tick' was `undeclared('Event.Tick')'
    cpp_subst_term(C0, typedef(N), [member(T, V, I)|Ms], Ms1), cpp_sco_members(Ms1, Ns).
cpp_sco_members([M0|Ms], Ns) :- M0 = member(T, V0, _), \+ ( atom(V0), sub_atom(V0, 0, _, _, '$anon') ), cpp_sco_decl_class(T, _, C0), compound(C0), C0 = struct(anon, _), cpp_sco_body(C0, C1), C1 \== C0, !, cpp_subst_term(C0, C1, M0, M1), cpp_sco_members([M1|Ms], Ns).   % ... an unnamed struct that holds such a class is one too (1.6.194)
cpp_sco_members([nested(base(Q, [C0]))|Ms], Ns) :- compound(C0), C0 = union(anon, Ms0), is_list(Ms0), cpp_sco_members(Ms0, Ms1), Ms1 \== Ms0, !,   % ... and an unnamed union's own such class is the enclosing class's (1.6.196)
    findall(X, ( member(X, Ms1), X = nested(_) ), Xs), findall(X, ( member(X, Ms1), X \= nested(_) ), Ms2), cpp_sco_members(Ms, Ns1), append(Xs, [nested(base(Q, [union(anon, Ms2)]))|Ns1], Ns).
cpp_sco_members([typedef(L, Vs0)|Ms], Ns) :- Vs0 = [var(_, T, _)|_], cpp_sco_decl_class(T, _, C0), cpp_sco_holding(C0, C1), !, cpp_subst_term(C0, C1, Vs0, Vs1), cpp_sco_members([typedef(L, Vs1)|Ms], Ns).   % (1.6.219)
cpp_sco_members([typedef(L, Vs0)|Ms], [nested(base([], [C]))|Ns]) :- Vs0 = [var(N, T, _)|_], atom(N), cpp_sco_decl_class(T, _, C0), compound(C0), ( C0 = class(K, N0, Bs, Ms0), is_list(Ms0) -> true ; C0 = union(N0, Ms0), is_list(Ms0), cpp_union_class_decl(Ms0) ), atom(N0),
    ( N0 == anon -> T = base(_, _), N1 = N ; N1 = N0 ), !, ( C0 = union(_, _) -> C1 = union(N1, Ms0) ; C1 = class(K, N1, Bs, Ms0) ), cpp_sco_body(C1, C),   % ... and one that the class's typedef defines (1.6.214): `struct H { typedef struct K { int b; int g(); } *KP; K k; };' was `no member named 'k' in 'H''
    cpp_subst_term(C0, typedef(N1), Vs0, Vs1), exclude(cpp_sco_self_td, Vs1, Vs), ( Vs == [] -> Ns = Ns1 ; Ns = [typedef(L, Vs)|Ns1] ), cpp_sco_members(Ms, Ns1).
cpp_sco_members([typedef(L, Vs0)|Ms], [nested(base([], [enum(N, Es)]))|Ns]) :- Vs0 = [var(N1, T, _)|_], cpp_sco_decl_class(T, _, C0), compound(C0), C0 = enum(N0, Es), atom(N0), is_list(Es), ( N0 \== anon -> N = N0 ; T = base(_, _), atom(N1), N = N1 ), !,   % ... an enumeration too, whose enumerators are the class's: `H::e1' of `typedef enum { e1 = 3 } E;' was undeclared
    cpp_subst_term(C0, typedef(N), Vs0, Vs1), exclude(cpp_sco_self_td, Vs1, Vs), ( Vs == [] -> Ns = Ns1 ; Ns = [typedef(L, Vs)|Ns1] ), cpp_sco_members(Ms, Ns1).
cpp_sco_members([nested(base(Q, [C0]))|Ms], [nested(base(Q, [C]))|Ns]) :- cpp_sco_body(C0, C), !, cpp_sco_members(Ms, Ns).
cpp_sco_members([M|Ms], [M1|Ns]) :- compound(M), M \= member(_, _, _), M \= nested(_), !, cpp_sco_local(M, M1), cpp_sco_members(Ms, Ns).   % a member function's body, a constructor's, a destructor's and a member template's (1.6.131): a local class of it, `cpp_sco_local/2'
cpp_sco_members([M|Ms], [M|Ns]) :- cpp_sco_members(Ms, Ns).
cpp_sco_self_td(var(N, base([], [typedef(N1)]), _)) :- N1 == N.
%% A RECORD OF C'S FORM THAT HOLDS A CLASS'S OBJECT IS A CLASS (1.6.219; [class.default.ctor], [class.dtor]/8): `typedef struct N { T x; int y; } TD;' and
%% `struct { T x; } q;', a member, a file's and a block's, made no T and destroyed none, with no word, where `struct N { T x; };' has both. A record of plain
%% data keeps C's form
cpp_sco_holding(C0, class(struct, N, [], Ms)) :- compound(C0), C0 = struct(N, Ms), atom(N), is_list(Ms), cpp_sco_holds_obj(Ms, 0).
cpp_sco_holds_obj(Ms, D) :- D < 8, D1 is D + 1, member(member(T, _, _), Ms), cpp_sco_obj_type(T, D1), !.
cpp_sco_obj_type(arr(_, E), D) :- !, cpp_sco_obj_type(E, D).
cpp_sco_obj_type(base(_, [S]), D) :- compound(S), cpp_sco_obj_spec(S, D), !.
cpp_sco_obj_spec(class(_, _, _, _), _).
cpp_sco_obj_spec(struct(_, Ms), D) :- is_list(Ms), cpp_sco_holds_obj(Ms, D).
cpp_sco_obj_spec(typedef(scoped(_, N)), D) :- ( atom(N), catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]) -> cpp_sco_obj_type(R, D) ; true ).
cpp_sco_obj_spec(typedef(N), _) :- atom(N), catch('$cpp_cls'(N, _), _, fail), !.
cpp_sco_obj_spec(typedef(N), D) :- atom(N), catch(ccl_resolve_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(_)]), cpp_sco_obj_type(R, D).
%% ... a class's body in its forms: C++'s, and C's struct, which a class with no method and no base is; a union class's
%% members; a union of data members alone as it is, a C union's struct of its own being right already
cpp_sco_body(C0, C) :- compound(C0), C0 = class(K, N, Bs, Ms0), K \== union, is_list(Ms0), !, cpp_sco_members(Ms0, Ms), C = class(K, N, Bs, Ms).
cpp_sco_body(C0, C) :- compound(C0), C0 = struct(N, Ms0), is_list(Ms0), !, cpp_sco_members(Ms0, Ms),
    ( Ms \== Ms0 -> C = class(struct, N, [], Ms) ; N == anon, cpp_sco_holding(C0, C1) -> C = C1 ; C = C0 ).   % C's form with a nested class among its members is C++'s
cpp_sco_body(C0, C) :- compound(C0), C0 = union(N, Ms0), is_list(Ms0), cpp_union_class_decl(Ms0), !, cpp_sco_members(Ms0, Ms), C = union(N, Ms).   % A UNION CLASS'S (1.6.131), one with a constructor, a destructor, a method or a default member initializer: `union U { struct In { int a, b; } in; long l; int f() const; };' -- `U::In x;' was `no_member_type('U','In')'
cpp_sco_body(C0, C) :- compound(C0), C0 = union(N, Ms0), is_list(Ms0), cpp_union_decl_members(Ms0, Ms), !, C = union(N, Ms).   % ... and one that holds a class with a member function (1.6.214)
cpp_sco_body(C0, C0) :- compound(C0), C0 = union(_, Ms), is_list(Ms).   % a union of data members alone stays C's, its braces, copies and `new' the plain union's
%% ... the class that a declarator's type defines: the type's, an array's element's, a pointer's pointee's
cpp_sco_decl_class(base(Q, [C]), Q, C) :- !.
cpp_sco_decl_class(arr(_, X), Q, C) :- !, cpp_sco_decl_class(X, Q, C).
cpp_sco_decl_class(ptr(_, X), Q, C) :- cpp_sco_decl_class(X, Q, C).
%% ... a named class that a member's type defines, in either form, and its key; an unnamed one of C++'s form named after the member
cpp_sco_named(class(K, N, Bs, Ms), _, K, N, class(K, N, Bs, Ms)) :- atom(N), N \== anon, is_list(Ms), !.
cpp_sco_named(class(K, anon, Bs, Ms), V, K, N, class(K, N, Bs, Ms)) :- atom(V), V \== anon, is_list(Ms), !, cpp_anon_name(V, Ms, N).   % an unnamed class of C++'s form, named after its member
cpp_sco_named(union(anon, Ms0), V, union, N, union(N, Ms)) :- atom(V), V \== anon, is_list(Ms0), cpp_union_decl_members(Ms0, Ms), !, cpp_anon_name(V, Ms0, N).   % ... and an unnamed union with a member function (1.6.194)
cpp_sco_named(X, _, K, N, X) :- X =.. [K, N, Ms], memberchk(K, [struct, union]), atom(N), N \== anon, is_list(Ms).
%% ... the name that an unnamed class takes of its object or its member; one that holds, at any depth, an unnamed class of the same member's name has
%% their count in it (1.6.214): `struct { struct { int a = 7; } in; } in;' had two classes `__anon_in', the one in the other, `field has incomplete type'
cpp_anon_name(V, Ms, N) :- cpp_anon_same(Ms, V, K), ( K =:= 0 -> atom_concat('__anon_', V, N) ; atomic_list_concat(['__anon_', V, '_', K], N) ).
cpp_anon_same([], _, 0) :- !.
cpp_anon_same([M|Ms], V, K) :- ( ( M = member(T, V0, _), cpp_sco_decl_class(T, _, C) -> true ; M = nested(base(_, [C])), V0 = none ), compound(C), C =.. [_|As], ( As = [N, Ks] -> true ; As = [_, N, _, Ks] ), is_list(Ks)
    -> cpp_anon_same(Ks, V, K1), ( ( N == anon -> V0 == V ; atom(N), atom_concat('__anon_', V, N1), ( N == N1 ; atom_concat(N1, '_', N2), sub_atom(N, 0, _, _, N2) ) ) -> K2 is K1 + 1 ; K2 = K1 ) ; K2 = 0 ), cpp_anon_same(Ms, V, K3), K is K2 + K3.
%% ... a union class's members, and those of a union of data that holds, at any depth, a class with a member function (1.6.214): `union { struct { struct {
%% int a; int f(); } d; } in; } nest;' was `no_member(f, ...)'; a declared function of no use makes it a union class, as a typedef's
cpp_union_decl_members(Ms, Ms) :- cpp_union_class_decl(Ms), !.
cpp_union_decl_members(Ms0, [method(0, [], base([], [void]), '__ccl_holds', [], false, none)|Ms]) :- cpp_sco_members(Ms0, Ms), ( Ms \== Ms0, cpp_holds_fn(Ms) -> true ; member(nested(base(_, [C])), Ms), compound(C), ( C = enum(N, Es) ; C = enum_class(N, Es) ), atom(N), N \== anon, is_list(Es) ), !.   % ... or has an enumeration of its own, `Un::U1' (1.6.214)
cpp_holds_fn(Ms) :- is_list(Ms), member(M, Ms), ( M = nested(base(_, [C])) ; M = member(base(_, [C]), _, _) ), compound(C), ( C = class(_, _, _, Ks), member(method(_, _, _, _, _, _, _), Ks) -> true ; arg(I, C, Ks1), I >= 2, cpp_holds_fn(Ks1) ), !.
%% ... ITS OBJECTS' TYPE ELABORATED, as the program wrote it (1.6.71): `struct Fo { ... } fo;' is `struct Fo fo;' after the class,
%% which clang++ names `'struct Fo'', where the bare name was `'Fo''
cpp_sco_tag(struct, N, struct(N, none)) :- !.
cpp_sco_tag(class, N, class(N, none)) :- !.
cpp_sco_tag(union, N, union(N, none)) :- !.
cpp_sco_tag(_, N, typedef(N)).
%% GCC'S `error("msg")' IN C++ NAMES ITS FUNCTION AS CLANG++ NAMES IT (1.6.44): the mark of a function's result,
%% `error_attr(M)' (ccl_error_attr_note/1, the reader), is `error_attr(M, S)' before the desugaring names the functions
%% otherwise, S the function's name after its namespaces and classes and before its parameters' types, `S::n(int)',
%% `q::h()', `g(int)' -- a free function's, a namespace's, a class's member's, a nested class's and an own header's --,
%% which the lowering's words take (ir_error_attr_call/1): clang++'s `call to 'S::n(int)' declared with 'error'
%% attribute: no n'. A call of one built, and met the link where nothing defined it
cpp_error_attr_units([], []).
cpp_error_attr_units([unit(Is)|Us], [unit(Js)|Vs]) :- !, cpp_ea_items(Is, '', Js), cpp_error_attr_units(Us, Vs).
cpp_error_attr_units([U|Us], [U|Vs]) :- cpp_error_attr_units(Us, Vs).
cpp_ea_items([], _, []).
cpp_ea_items([I|Is], P, [J|Js]) :- cpp_ea_item(I, P, J), cpp_ea_items(Is, P, Js).
cpp_ea_item(namespace(L, N, Is), P, namespace(L, N, Js)) :- is_list(Is), !, ( atom(N), N \== anon -> atomic_list_concat([P, N, '::'], P1) ; N = inline(N1), atom(N1) -> atomic_list_concat([P, N1, '::'], P1) ; atom_concat(P, '(anonymous namespace)::', P1) ), cpp_ea_items(Is, P1, Js).
cpp_ea_item(extern_c(X, Is), _, extern_c(X, Js)) :- is_list(Is), !, cpp_ea_items(Is, '$c', Js).   % C linkage: the symbol is the bare name
cpp_ea_item(include(L, K, file(F, X, unit(Is))), P, include(L, K, file(F, X, unit(Js)))) :- is_list(Is), !, cpp_ea_items(Is, P, Js).
cpp_ea_item(function(L, Sto, R, N, Ps, V, B), P, function(L, Sto, R1, N, Ps, V, B)) :- atom(N), cpp_ea_ret(R, P, N, Ps, V, '', R1), !.
cpp_ea_item(declaration(L, Sto, B, Vs), P, declaration(L, Sto, B1, Vs1)) :- is_list(Vs), !, cpp_ea_base(B, P, B1), cpp_ea_vars(Vs, P, Vs1).
cpp_ea_item(declare(L, B), P, declare(L, B1)) :- !, cpp_ea_base(B, P, B1).
cpp_ea_item(method(L, Qs, R, N, Ps, V, B), P, method(L, Qs, R1, N, Ps, V, B)) :- atom(N), ( memberchk(const, Qs) -> X = ' const' ; X = '' ), cpp_ea_ret(R, P, N, Ps, V, X, R1), !.
cpp_ea_item(nested(B), P, nested(B1)) :- !, cpp_ea_base(B, P, B1).   % a nested class, `A::B::z()'
cpp_ea_item(I, _, I).
cpp_ea_vars([], _, []).
cpp_ea_vars([var(N, fn(R, Ps, V), I)|Vs], P, [var(N, fn(R1, Ps, V), I)|Ws]) :- atom(N), cpp_ea_ret(R, P, N, Ps, V, '', R1), !, cpp_ea_vars(Vs, P, Ws).
cpp_ea_vars([X|Vs], P, [X|Ws]) :- cpp_ea_vars(Vs, P, Ws).
cpp_ea_base(base(Q, [class(K, Tag, Bs, Ms)]), P, base(Q, [class(K, Tag, Bs, Ms1)])) :- atom(Tag), is_list(Ms), !, atomic_list_concat([P, Tag, '::'], P1), cpp_ea_items(Ms, P1, Ms1).
cpp_ea_base(B, _, B).
cpp_ea_ret(base(Q, S), P, N, Ps, V, X, base([error_attr(M, Sp)|Q0], S)) :- is_list(Q), select(error_attr(M), Q, Q0), !,
    ( P == '$c' -> Sp = N ; cpp_ea_params(Ps, V, A), atomic_list_concat([P, N, '(', A, ')', X], Sp) ).
%% ... CLANG++'S SPELLING IS ITS SYMBOL'S, DEMANGLED (its back end names the callee by llvm::demangle): each parameter's type
%% resolved, a top-level qualifier off, a pointee's and a referent's qualifiers after it, `char const*', `S const&',
%% `int&&', a pointer to a function `int (*)(int)', `size_t' as `unsigned long', an ellipsis after them, and a const member's
%% ` const'; a function of C linkage, an `extern "C"' block's, its bare name. A class's name is its tag, where the symbol
%% names its namespace too, and a library class is `?', where the symbol names its template's instance (Not done)
cpp_ea_params(Ps, V, A) :- findall(T, ( member(Pa, Ps), compound(Pa), arg(1, Pa, PT), cpp_ea_type(PT, T) ), Ts0),
    ( ck_c_variadic(V) -> append(Ts0, ['...'], Ts) ; Ts = Ts0 ), atomic_list_concat(Ts, ', ', A).
cpp_ea_type(T, S) :- catch(once(cpp_ea_dm(T, S0)), _, fail), atom(S0), !, S = S0.
cpp_ea_type(_, '?').
cpp_ea_dm(T0, S) :- cpp_ea_res(T0, T), cpp_ea_dm_(T, S).
cpp_ea_res(T0, T) :- ( catch(once(ccl_resolve_type(T0, T1)), _, fail) -> T = T1 ; T = T0 ).
cpp_ea_dm_(ref(_, X), S) :- !, cpp_ea_cv(X, S0), atom_concat(S0, '&', S).
cpp_ea_dm_(rref(_, X), S) :- !, cpp_ea_cv(X, S0), atom_concat(S0, '&&', S).
cpp_ea_dm_(ptr(_, X), S) :- !, cpp_ea_ptr(X, S).
cpp_ea_dm_(arr(_, X), S) :- !, cpp_ea_ptr(X, S).
cpp_ea_dm_(base(_, Sp), S) :- cpp_ea_base_text(Sp, S).
cpp_ea_ptr(X0, S) :- cpp_ea_res(X0, X), ( X = fn(R, Ps, V) -> cpp_ea_dm(R, RS), cpp_ea_params(Ps, V, PS), atomic_list_concat([RS, ' (*)(', PS, ')'], S) ; cpp_ea_cv(X, S0), atom_concat(S0, '*', S) ).
cpp_ea_cv(X0, S) :- cpp_ea_res(X0, X), ( X = base(Q, Sp) -> cpp_ea_base_text(Sp, S0), cpp_ea_quals(Q, S0, S) ; X = ptr(Q, Y) -> cpp_ea_ptr(Y, S0), cpp_ea_quals(Q, S0, S) ; cpp_ea_dm_(X, S) ).
cpp_ea_quals(Q, S0, S) :- ( memberchk(const, Q) -> atom_concat(S0, ' const', S1) ; S1 = S0 ), ( memberchk(volatile, Q) -> atom_concat(S1, ' volatile', S) ; S = S1 ).
cpp_ea_base_text(Sp, S) :- member(X, Sp), compound(X), ( X = struct(Tag, _) ; X = union(Tag, _) ; X = class(_, Tag, _, _) ; X = enum(Tag, _) ; X = enum_class(Tag, _) ), atom(Tag), !, S = Tag.
cpp_ea_base_text(Sp, S) :- ir_type_text(base([], Sp), S0), atom(S0), S = S0.
%% A NAME OF THE FILE SCOPE OR OF A NAMESPACE DECLARED AGAIN AS ANOTHER KIND OF SYMBOL is the reader's in C++ too since 1.6.204
%% (ccl_scope_dups/3), with clang++'s note and its words of an enumerator
%% A SECOND DEFINITION (1.6.24; [basic.def.odr]/1: no translation unit holds two definitions of a variable, a
%% function, a class or an enumeration), in clang++'s words, `redefinition of 'f'': a function of one name and one list of
%% parameter types, each its adjusted type ([dcl.fct]/5: an array a pointer, a function a pointer, a top-level qualifier
%% off), its typedefs resolved; an object defined twice -- an object with no `extern' is a definition in C++ --, and one
%% declared again with another type, C's words (ccl_redef_obj_compat/2); a class, a union or an enumeration with two
%% bodies. Each was LLVM's `invalid redefinition of function', or built with the first. An instance's function is passed
%% over (`linkonce'), and a type that does not resolve leaves its function out
cpp_redefinitions([]).
cpp_redefinitions([unit(Is)|Us]) :- !, cpp_redef_walk(Is, [], _), cpp_redefinitions(Us).
cpp_redefinitions([_|Us]) :- cpp_redefinitions(Us).
cpp_redef_walk([], S, S).
cpp_redef_walk([extern_c(_, Js)|Is], S0, S) :- !, cpp_redef_walk(Js, S0, S1), cpp_redef_walk(Is, S1, S).
cpp_redef_walk([namespace(_, Nm, Js)|Is], S0, S) :- is_list(Js), !, cpp_const_walk(Js), cpp_redef_ns(Nm, Js, S0, S1), cpp_redef_walk(Is, S1, S).   % a namespace's const objects (1.6.43), below; its second definitions (1.6.74, cpp_redef_ns/4)
cpp_redef_walk([I|Is], S0, S) :- ( cpp_redef_item(I, S0, S1) -> true ; S1 = S0 ), cpp_redef_walk(Is, S1, S).
cpp_redef_item(function(L, Sto, R, N, Ps, V, block(_)), S0, [fn(N, Sig)|S1]) :- atom(N), Sto \== linkonce, catch(cpp_redef_sig(Ps, V, Sig0), _, fail), ( Sto = treq(Rq, _) -> Sig = req(Rq, Sig0) ; Sig = Sig0 ),   % an abbreviated template's trailing requires-clause is of its signature ([temp.over.link]/7; 1.6.214)
   
    cpp_redef_ret(N, Sig, R, L, S0, S1), ( memberchk(fn(N, Sig), S0) -> cpp_redef_throw(redefinition(N), L) ; true ).   % ... another result's first (1.6.214): `int f() {...} void f() {}'
cpp_redef_item(declare(L, B), S0, S) :- cpp_redef_tags(B, L, S0, S).
cpp_redef_item(declaration(L, Sto, B, Vs), S0, S) :- Sto \== typedef, Sto \== linkonce, cpp_const_defaults(B, Sto, L, Vs), cpp_redef_tags(B, L, S0, S1), cpp_redef_vars(Vs, Sto, L, S1, S).
cpp_redef_tags(base(_, Specs), L, S0, S) :- ( member(Sp, Specs), cpp_redef_tag_def(Sp, Tag), functor(Sp, K0, _), ( K0 == class -> K = struct ; K = K0 ) -> ( memberchk(tag(Tag, K1), S0) -> ( K1 == K -> cpp_redef_throw(redefinition(Tag), L) ; S = S0 ) ; S = [tag(Tag, K)|S0] ) ; S = S0 ).   % (another key's words are the reader's, ccl_scd_tag/8; 1.6.218)
cpp_redef_unknown(T) :- ( nb_current('$cpp_in_lib', _) -> true ; nb_setval('$cpp_in_lib', no) ), catch(cpp_type_unknown(T, _), _, fail).   % (asked of two objects of one name alone: the walk is before the classes are known)
cpp_redef_no_object(T, _) :- cpp_redef_unknown(T), !.
cpp_redef_no_object(T, def) :- catch(ccl_resolve_type(T, base(_, [S])), _, fail), ( S = struct(_, none) ; S = union(_, none) ; S == void ), !.
cpp_redef_tag_def(struct(Tag, Ms), Tag) :- atom(Tag), Tag \== anon, is_list(Ms).
cpp_redef_tag_def(union(Tag, Ms), Tag) :- atom(Tag), Tag \== anon, is_list(Ms).
cpp_redef_tag_def(class(_, Tag, _, Ms), Tag) :- atom(Tag), Tag \== anon, is_list(Ms).
cpp_redef_tag_def(enum(Tag, Es), Tag) :- atom(Tag), Tag \== anon, is_list(Es).
cpp_redef_tag_def(enum_class(Tag, Es), Tag) :- atom(Tag), is_list(Es).
cpp_redef_vars([], _, _, S, S).
cpp_redef_vars([var(N, _, Init)|Vs], Sto, L, S0, S) :- atom(N), ( nonvar(Init), Init = '$bind_at'(_, _, _, _) -> S1 = [ob(N, '$bound', def)|S0] ; memberchk(ob(N, '$bound', _), S0), S1 = S0 ), !, cpp_redef_vars(Vs, Sto, L, S1, S).   % a structured binding's names, the read's to judge (1.6.214)
cpp_redef_vars([var(N, T, Init)|Vs], Sto, L, S0, S) :- atom(N), \+ ccl_redef_fn_type(T), !, ( Init == none, Sto == extern -> D = decl ; D = def ),
    (   memberchk(ob(N, T0, D0), S0)
    ->  (   ir_rc_on, ( cpp_redef_unknown(T) -> true ; memberchk(later(N), S0), cpp_redef_unknown(T0) ) -> true   % an object of a type that nothing declares is none, and one after it is of no other type (1.6.214): `x9 a; int a;'
        ;   ir_rc_on, cpp_redef_no_object(T0, D0) -> ( D == def, D0 == def -> cpp_redef_throw(redefinition(N), L) ; true )
        ;   \+ ccl_redef_obj_compat(T0, T) -> ( D == decl -> K = redeclaration ; K = redefinition ), ccl_redef_words(T, A), ccl_redef_words(T0, B0), cpp_redef_throw(redef_type(K, N, A, B0), L)
        ;   D == def, D0 == def, Sto == static, \+ memberchk(st(N), S0) -> cpp_redef_throw(static_after(N), L)
        ;   D == def, D0 == def -> cpp_redef_throw(redefinition(N), L)
        ;   true )
    ;   true ),
    ( Sto == static -> S1 = [st(N)|S0] ; S1 = S0 ), findall(later(N1), member(var(N1, _, _), Vs), Ls), append(Ls, [ob(N, T, D)|S1], S2), cpp_redef_vars(Vs, Sto, L, S2, S).
cpp_redef_vars([var(N, fn(_, Ps, V), D)|Vs], Sto, L, S0, S) :- atom(N), nonvar(D), ( D == delete ; D = delete(_) ), catch(cpp_redef_sig(Ps, V, Sig), _, fail), !,   % A DELETED DEFINITION IS A DEFINITION, AND THE FIRST DECLARATION ([dcl.fct.def.delete]/4; 1.6.291)
    ( memberchk(fn(N, Sig), S0) -> cpp_redef_throw(redefinition(N), L) ; memberchk(fr(N, Sig, _), S0) -> cpp_redef_throw(deleted_late(N), L) ; cpp_redef_vars(Vs, Sto, L, [fn(N, Sig)|S0], S) ).
cpp_redef_vars([var(N, fn(R, Ps, V), _)|Vs], Sto, L, S0, S) :- atom(N), catch(cpp_redef_sig(Ps, V, Sig), _, fail), !, cpp_redef_ret(N, Sig, R, L, S0, S2),
    ( ccl_gattr_of(fn(R, Ps, V), alias(_)), \+ ccl_gattr_of(fn(R, Ps, V), weakref(_)) -> ( memberchk(fn(N, Sig), S0) -> cpp_redef_throw(redefinition(N), L) ; true ), S1 = [fn(N, Sig)|S2] ; S1 = S2 ),   % GCC's alias is a definition (1.6.214): `int f() {...}' and `int f() __attribute__((alias("g")));' were taken
    cpp_redef_vars(Vs, Sto, L, S1, S).
cpp_redef_vars([_|Vs], Sto, L, S0, S) :- cpp_redef_vars(Vs, Sto, L, S0, S).
%% FUNCTIONS THAT DIFFER IN THEIR RESULT ALONE (1.6.78; [over.load]/2.1, [basic.link]/11): a declaration or a definition of
%% a name and parameters that an earlier one has, with another result, is clang++'s `functions that differ only in their
%% return type cannot be overloaded' at its line; the state's fr(N, Sig, Key) holds the first result's canonical type
cpp_redef_ret(N, Sig, R, L, S0, S) :- ( catch(( ccl_canon_unown(R, R1), ccl_type_canon(R1, K) ), _, fail) ->   % an attribute's mark of the return type is no part of it (1.6.78, mended after its chain: unavp3.cpp)
    ( memberchk(fr(N, Sig, K0), S0), K0 \== K, \+ ( nb_current('$ccl_cfn_clash', Cl), memberchk(N, Cl) ) -> cpp_redef_throw(ret_only(N), L) ; S = [fr(N, Sig, K)|S0] ) ; S = S0 ).
%% ... IN A NAMESPACE TOO (1.6.74; [basic.def.odr]/1, [namespace.def]/2): `namespace n { int f() {...} }' twice was LLVM's `invalid
%% redefinition of function', and `namespace n { int g = 1; }' twice built with the first; a namespace's items are walked with a
%% state of their own, kept by its name across its bodies -- an inline one's by its name, the unnamed one's as one
cpp_redef_ns(Nm, Js, S0, S) :- ( atom(Nm) -> K = Nm ; compound(Nm), Nm = inline(K0) -> K = K0 ; K = '$anon' ),
    ( select(ns(K, In0), S0, Rest) -> true ; In0 = [], Rest = S0 ), cpp_redef_walk(Js, In0, In), S = [ns(K, In)|Rest].
%% A CONST OBJECT WITH NO INITIALIZER IS DEFAULT-INITIALIZED, WHICH A CONST SCALAR IS NOT (1.6.43; [dcl.init.general]/7: a
%% const object of a type that is no class is not default-initialized): an object of the file, of a namespace or of a
%% block, static or not, whose type is a const scalar, a const pointer, a const enumeration or an array of them, and that
%% no `extern' declares, is clang++'s `default initialization of an object of const type 'const int[3]'', at its line; a
%% file's `const int T[3];' was refused as a second definition where its rows came after it, `int *const p;' built a null
%% pointer, and a block's `const int x;' built. A `constexpr' one of such a type is `constexpr variable 'x' must be
%% initialized by a constant expression' (the declaration's base holds the word); one of a class is its constexpr default
%% constructor's, `constexpr OptBool none;' (1.6.45: 1.6.43 refused it, and the C++ gate's within.cpp and
%% itaniumlayout.cpp with it). A class's object is the desugaring's (cpp_const_class_default/3, 1.6.50)
cpp_const_defaults(B, Sto, L, Vs) :- ( Sto \== extern, member(var(N, T, none), Vs), atom(N), cpp_const_default(B, N, T, W) -> cpp_redef_throw(W, L) ; true ).
cpp_const_default(B, N, T0, W) :- nonvar(T0), catch(once(ccl_resolve_type(T0, R)), _, fail), cpp_const_scalar(R),
    ( nonvar(B), B = base(QB, _), is_list(QB), memberchk(constexpr, QB) -> W = constexpr_uninit(N) ; catch(ir_type_aka(T0, A), _, fail), W = default_const_init(A) ).
cpp_const_scalar(arr(_, E)) :- !, catch(once(ccl_resolve_type(E, R)), _, fail), cpp_const_scalar(R).
cpp_const_scalar(ptr(Q, _)) :- !, memberchk(const, Q).
cpp_const_scalar(memptr(_, Q, _)) :- !, memberchk(const, Q).   % (1.6.285)
cpp_const_scalar(base(Q, S)) :- memberchk(const, Q), ( ccl_is_integer(base([], S)) -> true ; ccl_is_float(base([], S)) -> true ; memberchk(nullptr_t, S) ).
%% ... AND ONE OF A CLASS THAT IS NOT CONST-DEFAULT-CONSTRUCTIBLE IS clang++'s `default initialization of an object of const
%% type 'const P' without a user-provided default constructor' (1.6.50; [dcl.init.general]/7): a class is so where its
%% default constructor is user-provided -- no parameter that needs an argument, not deleted; `= default' in the class is
%% the implicit one, no member of the record ('$cpp_default_ctor') -- or where each of its bases is so and each data member
%% has a default member initializer or is of such a class or an array of one; a plain struct is so by its members alone,
%% and a union where exactly one variant member has a default member initializer. A constexpr object's type is const
%% already. An array of such a class is the words of an array, `... of const type 'const P[2]''. Asked in the desugaring,
%% where the class is registered: the file's and a namespace's objects in cpp_item/2 (cpp_const_class_defaults/3), a
%% block's in cpp_decl_pieces/6. Each built, the object zero or what its storage held
cpp_const_class_defaults(L, Sto, Vs) :- ( Sto \== extern, nb_getval('$cpp_in_lib', no), member(var(N, T, none), Vs), atom(N), cpp_const_class_default(T, W) -> cpp_refuse(L, W) ; true ).
cpp_const_class_default(T0, W) :- nonvar(T0), catch(once(ccl_resolve_type(T0, R)), _, fail),
    ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail), K = array ; E = R, K = object ),
    E = base(Q, S), memberchk(const, Q),   % THE CONST TEST FIRST, AND A CLASS THAT CANNOT BE LOOKED UP YET IS NOT ASKED (1.6.52): a block's `tv<vec>::sent<true> s0;' was
    %% `not lowered yet: template_without_body(sent)', the class of an object that is no const looked up before the member template's out-of-class definition
    ( memberchk(struct(_, _), S) -> true ; memberchk(union(_, _), S) -> true ; catch(cpp_class_of_type(E, _), error(not_lowered(_), _), fail) ),
    \+ catch(cpp_const_constructible(E), error(not_lowered(_), _), true), cpp_const_class_words(T0, E, A),
    ( K == array -> W = default_const_init(A) ; W = default_const_class(A) ).
%% the type as clang++ names it: its own spelling, and a template's instance, which that spelling does not name, by its class
cpp_const_class_words(T0, E, A) :- ( catch(ir_type_aka(T0, A0), _, fail), atom(A0) -> A = A0 ; cpp_class_of_type(E, C), dr_class_spelled(C, A1), atom_concat('const ', A1, A) ).
%% ... AND AN OBJECT OF THE PROGRAM'S CLASS WHOSE DEFAULT CONSTRUCTOR OR DESTRUCTOR IS NOT THERE (1.6.55; cpp_default_fault/2,
%% cpp_dtor_fault/2), each built where clang++ refuses it: `X x;' default-initializes, an array of X's each element, and `X x{}'
%% value-initializes a class that is no aggregate at the level -- from C++20 one that declares a constructor is none
%% ([dcl.init.aggr]/1) -- and that has no initializer-list constructor ([dcl.init.list]/3.5, /3.7); an object is destroyed where
%% its storage ends, whatever its initializer. clang++'s words: `call to deleted constructor of 'T'', `no matching constructor
%% for initialization of 'T'', `call to implicitly-deleted default constructor of 'T'' and, of the destructor, `attempt to use a
%% deleted function', T the object's type as it names it. Asked where 1.6.50's const object is: the file's, a namespace's and a
%% block's objects, of the program's code alone
cpp_default_objects(K, L, Sto, Vs) :- ( Sto \== extern, Sto \== typedef, Sto \== linkonce, nb_getval('$cpp_in_lib', no), member(var(N, T, I), Vs), atom(N), \+ sub_atom(N, 0, 1, _, '$'), cpp_default_object_fault(K, T, I, W) -> cpp_refuse(L, W) ; true ).
%% A CONSTEXPR VARIABLE IS OF A LITERAL TYPE ([dcl.constexpr]/6, [basic.types.general]/10; 1.6.196): `struct S { S(int); }; constexpr S s(3);' and
%% one of a class with a destructor of the program's built, made at run time. The program's class is no literal type where its destructor is
%% user-provided (from C++20 not constexpr), where a base or a data member is of none, and where it is no aggregate and declares constructors of
%% which none but a copy or a move is constexpr; a class of the library's is asked nothing. clang++'s words, and its note of the reason
cpp_literal_objects(L, B, Vs) :- ( nb_getval('$cpp_in_lib', no), member(var(N, T, _), Vs), atom(N), cpp_literal_fault(B, T, W) -> cpp_refuse(L, W) ; cpp_uninit_objects(L, B, Vs) ).
%% ... AND ITS CONSTRUCTOR LEAVES NO PART UNINITIALIZED ([expr.const]/13; 1.6.291): `struct S { constexpr S() { } int v; }; constexpr S s;' built, v zero. Asked of a constructor that the count of its arguments chooses alone: a scalar
%% member that no default initializer, no mem-initializer and no name in the body gives a value, a class member's own default constructor asked so too. Since C++20, before which the constructor is refused
cpp_uninit_objects(L, base(Q, _), Vs) :- ccl_std_at_least(20), is_list(Q), memberchk(constexpr, Q), member(var(N, T, I), Vs), atom(N), cpp_uninit_count(I, K), catch(cpp_literal_class(T, C), _, fail), catch(cpp_uninit_part(C, K, I, 6, M, ML), _, fail), !,
    cpp_refuse(L, with_notes(constexpr_not_constant(N), [n(L, ['subobject \'', M, '\' is not initialized']), n(ML, ['subobject declared here'])])).
%% ... a constinit object of the program's class whose constructor is not constexpr (1.6.291)
cpp_uninit_objects(L, base(Q, _), Vs) :- is_list(Q), memberchk(constinit, Q), member(var(N, T, I), Vs), atom(N), cpp_uninit_count(I, K), catch(cpp_literal_class(T, C), _, fail), \+ cpp_lib_class(C), cpp_class(C, cls(_, _, Ms, _, _, _)),
    findall(CL-CQ, ( member(ctor(CL, CQ, Ps, _, _), Ms), length(Ps, K) ), [CL1-CQ1]), is_list(CQ1), \+ memberchk(constexpr, CQ1), \+ memberchk(consteval, CQ1), \+ member(template(_, _, _), Ms), cpp_class_bare_name(C, S), !,
    cpp_refuse(L, with_notes(fault(['variable does not have a constant initializer']), [n(L, ['required by \'constinit\' specifier here']), n(L, ['non-constexpr constructor \'', S, '\' cannot be used in a constant expression']), n(CL1, ['declared here'])])).
cpp_uninit_objects(_, _, _).
cpp_uninit_count(I, K) :- ( I == none -> K = 0 ; ( I = ctor(As) ; I = init(As) ), is_list(As), \+ ( member(item(D, _), As), D \== [] ), length(As, K) ).
cpp_uninit_part(C, K, I, D, M, ML) :- D > 0, \+ cpp_lib_class(C), \+ '$cpp_union'(C), cpp_class(C, cls(_, _, Ms, _, _, _)), D1 is D - 1, findall(c(Is, B), ( member(ctor(_, _, Ps, Is, B), Ms), length(Ps, K) ), Cs),
    (   Cs = [c(Is, B)] -> compound(B), B = block(_), \+ ( member(init(X0, _), Is), cpp_uninit_self(X0, C) ) ; Cs == [], K =:= 0, \+ member(ctor(_, _, _, _, _), Ms), I \= init(_), I \= ctor(_), Is = [], B = none ),
    member(member(MT, N, W), Ms), atom(N), \+ sub_atom(N, 0, _, _, '$'), ( W == none -> true ; integer(W) -> true ; W = int(_) ), \+ cpp_static_type(MT, _), \+ memberchk(default_init(N, _), Ms), \+ memberchk(init(N, _), Is), \+ ( ck_sub_term(X, B), X == N ), \+ ( ck_sub_term(Y, B), Y == this ),
    catch(ccl_resolve_type(MT, R), _, fail), ( ( ccl_is_arith(R) ; R = ptr(_, _) ) -> M = N, ( cpp_member_line(1, N, MT, ML0), integer(ML0), ML0 > 1 -> ML = ML0 ; cpp_uninit_line(C, Ms, ML) ) ; R = base(_, [struct(_, PMs)]), is_list(PMs), member(member(PT, M, _), PMs), atom(M), catch(ccl_resolve_type(PT, PR), _, fail), ( ccl_is_arith(PR) ; PR = ptr(_, _) ), cpp_member_line(1, M, PT, ML) ; \+ R = base(_, [struct(_, _)]), catch(cpp_class_of_type(R, MC), _, fail), \+ cpp_lib_class(MC), cpp_uninit_part(MC, 0, none, D1, M, ML) ), !.
cpp_nttp_fault(rref(Q, T), _, said(['non-type template parameter has rvalue reference type \'', A, '\'']), none) :- !, ir_type_aka(rref(Q, T), A).
cpp_nttp_fault(base(_, [void]), _, said(['non-type template parameter has incomplete type \'void\'']), none) :- !.
cpp_nttp_fault(K, TPs, W, gnotes(Ns)) :- K = base(_, [S]), S = typedef(N), atom(N), \+ ( member(P, TPs), arg(2, P, N) ), ( catch(cpp_inc_class(K, fwd(_)), _, fail) -> \+ nb_current('$cpp_ns_at', [_|_]), W = said(['non-type template parameter has incomplete type \'', N, '\'']), ( nb_current('$ccl_src_file', F), catch(dr_tag_line(F, class_key, N, FL), _, fail) -> Ns = [n(line(FL), ['forward declaration of \'', N, '\''])] ; Ns = [] )
    ;   cpp_nttp_class(K, C), \+ cpp_lib_class(C), \+ catch('$cpp_inst'(C, _), _, fail), cpp_class_named(C, A),
        (   \+ ccl_std_at_least(20) -> ( ( catch(cpp_nonliteral_notes(C, _), _, fail) ; cpp_nonstructural(C, 6, _) ) -> E = '' ; E = ' before C++20' ), W = said(['a non-type template parameter cannot have type \'', A, '\'', E]), Ns = []   % below C++20 no class type is a parameter's
        ;   catch(cpp_nonliteral_notes(C, Ns0), _, fail) -> findall(n(Pl, Tx), ( member(n(Pl0, Tx), Ns0), ( integer(Pl0) -> Pl = line(Pl0) ; Pl = Pl0 ) ), Ns), W = said(['non-type template parameter has non-literal type \'', A, '\''])
        ;   cpp_nonstructural(C, 6, Ns), W = said(['type \'', A, '\' of non-type template parameter is not a structural type']) ) ).
cpp_nttp_fault(K, TPs, said(['a non-type template parameter cannot have type \'', A, '\' before C++20']), none) :- \+ ccl_std_at_least(20), K = base(_, Ss), ( Ss = [typedef(N)] -> atom(N), \+ ( member(P, TPs), arg(2, P, N) ) ; true ), catch(ccl_resolve_type(K, R), _, fail), ccl_is_float(R), ir_type_aka(K, A).
cpp_nttp_class(K, C) :- ( catch(cpp_literal_class(K, C), _, fail) -> true ; catch(ccl_resolve_type(K, base(_, [S])), _, fail), ( S = struct(C, Ms) ; S = union(C, Ms) ), is_list(Ms), atom(C) ), !.
cpp_nonstructural(C, D, [n(Pl, ['\'', A, '\' is not a structural type because it has ', X])|Ns]) :- D > 0, atom(C), \+ cpp_lib_class(C), ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; catch(ccl_tag(C, Ms), _, fail), is_list(Ms) ), cpp_class_named(C, A), D1 is D - 1,
    (   '$cpp_bacc'(C, _, Ac), Ac \== (public) -> Pl = class(C), X = 'a base class that is not public', Ns = []
    ;   cpp_base_scope(C, B), cpp_nonstructural(B, D1, Ns0) -> Pl = class(C), cpp_class_named(B, BA), atomic_list_concat(['a base class of non-structural type \'', BA, '\''], X), Ns = Ns0
    ;   member(member(T, N, _), Ms), atom(N), \+ cpp_static_type(T, _), cpp_nonstructural_member(C, T, N, Ms, D1, X, Ns0) -> Pl = member(C, N), Ns = Ns0 ), !.
cpp_nonstructural_member(_, _, N, Ms, _, 'a mutable non-static data member', []) :- memberchk(mutable(N), Ms), !.
cpp_nonstructural_member(C, _, N, _, _, 'a non-static data member that is not public', []) :- '$cpp_acc'(C, N, A), A \== (public), !.
cpp_nonstructural_member(_, T, _, _, _, 'a non-static data member of rvalue reference type', []) :- ( T = rref(_, _) -> true ; catch(ccl_resolve_type(T, rref(_, _)), _, fail) ), !.
cpp_nonstructural_member(_, T, _, _, D, X, Ns) :- cpp_nttp_class(T, C1), cpp_nonstructural(C1, D, Ns), ir_type_aka(T, TA), atomic_list_concat(['a non-static data member of non-structural type \'', TA, '\''], X).
cpp_uninit_self(X0, C) :- ( X0 == C -> true ; atom(X0), cpp_class_bare_name(C, X0) ).
cpp_uninit_line(_, Ms, ML) :- once(( member(M, Ms), compound(M), functor(M, F, _), memberchk(F, [ctor, method, dtor]), arg(1, M, ML), integer(ML) )).
cpp_literal_fault(base(Q, _), T, with_notes(nonliteral_type(A), N)) :- is_list(Q), memberchk(constexpr, Q), nb_getval('$cpp_in_lib', no), nonvar(T), catch(cpp_literal_class(T, C), _, fail), catch(cpp_nonliteral_notes(C, N), _, fail), cpp_const_words(T, A), !.
%% ... with the reason of a destructor that is not trivial, below C++20 (1.6.214)
cpp_nonliteral_notes(C, Ns) :- cpp_nonliteral(C, 6, N0), !, ( N0 = two(N1, N2) -> Ns = [N1, N2] ; Ns = [N0] ).
cpp_literal_class(T, C) :- ccl_resolve_type(T, R), ( R = arr(_, E) -> cpp_literal_class(E, C) ; \+ R = ref(_, _), \+ R = rref(_, _), cpp_class_of_type(R, C) ).
cpp_const_words(T, A) :- ( catch(ir_type_aka(T, A0), _, fail), atom(A0) -> true ; cpp_literal_class(T, C), dr_class_spelled(C, A0) ), ( sub_atom(A0, 0, _, _, 'const ') -> A = A0 ; atom_concat('const ', A0, A) ).
cpp_literal_name(C, S) :- dr_class_spelled(C, S0), ( atomic_list_concat(Ps, '::', S0), Ps = [_, _|_], \+ sub_atom(S0, _, _, _, '<') -> last(Ps, S) ; S = S0 ).
cpp_nonliteral(C, D, N) :- D > 0, atom(C), \+ cpp_lib_class(C), \+ sub_atom(C, 0, _, _, 'lambda.'), cpp_class(C, cls(_, Data, Ms, _, _, _)), cpp_literal_name(C, S), D1 is D - 1,
    (   member(dtor(L, Qs, Bd), Ms), Bd \== default, \+ memberchk(defaulted, Qs), \+ ( ccl_std_at_least(20), ( memberchk(constexpr, Qs) ; memberchk(consteval, Qs) ) ) -> ( ccl_std_at_least(20) -> W = ''' is not literal because its destructor is not constexpr' ; W = ''' is not literal because it has a user-provided destructor' ), N = n(L, ['''', S, W])
    ;   \+ ccl_std_at_least(20), member(dtor(L, Qs, _), Ms), memberchk(virtual, Qs) -> N = two(n(L, ['''', S, ''' is not literal because it has a non-trivial destructor']), n(L, ['destructor for ''', S, ''' is not trivial because it is virtual']))   % (1.6.214)
    ;   \+ cpp_aggregate_class(C), \+ cpp_polymorphic(C), findall(Ct, ( member(Ct, Ms), Ct = ctor(_, _, _, _, _) ), Cts), Cts \== [], \+ '$cpp_default_ctor'(C), \+ ( member(template(_, _, TC), Ms), compound(TC), functor(TC, ctor, _) ), \+ ( member(ctor(_, CQs, CPs, _, CB), Cts), ( memberchk(constexpr, CQs) ; memberchk(consteval, CQs) ; memberchk(inherited, CQs) ; CB == default ), \+ cpp_copy_or_move(C, CPs) ) ->
            N = n(class(C), ['''', S, ''' is not literal because it is not an aggregate and has no constexpr constructors other than copy or move constructors'])
    ;   cpp_base_scope(C, BC), cpp_nonliteral(BC, D1, _) -> cpp_literal_name(BC, BS), N = n(class(C), ['''', S, ''' is not literal because it has base class ''', BS, ''' of non-literal type'])
    ;   member(member(MT, M, _), Data), atom(M), cpp_literal_class(MT, MC), cpp_nonliteral(MC, D1, _), ir_type_aka(MT, MA), N = n(member(C, M), ['''', S, ''' is not literal because it has data member ''', M, ''' of non-literal type ''', MA, '''']) ), !.
%% the constructor's fault before 1.6.50's words, the destructor's after them, as clang++ asks them
cpp_default_object_fault(ctor, T0, I, W) :- cpp_default_ctor_fault(T0, I, W).
cpp_default_object_fault(dtor, T0, _, W) :- cpp_object_class(T0, _, _, class(C)), cpp_unreached(C, dtor, '$dtor', W), !.
cpp_default_object_fault(dtor, T0, I, deleted_use) :- cpp_object_class(T0, _, _, Cls), ( I = init(_), cpp_agg_parts(Cls, Ds, _), member(member(MT, _, _), Ds), cpp_object_class(MT, _, _, Cls1), cpp_object_dtor_gone(Cls1) -> true ; cpp_object_dtor_gone(Cls) ).   % an aggregate's braces ask each member's (1.6.214)
%% the constructor's fault, which a new-expression asks alone (cpp_new_fault/2): its object is destroyed by a delete, if ever
cpp_default_ctor_fault(T, init([item([], V)]), _) :- nonvar(V), V \= init(_), catch(( cpp_type(T, T1), cpp_class_of_type(T1, C) ), _, fail), cpp_value_related(V, C), !, fail.   % one item of the class itself is copied ([dcl.init.list]/3.2; 1.6.214): `f(E{e})' and `new E{e}' over a member with no default constructor were refused. (`q::some<int> n{3};' asked for an instance of the bare name, which a function template `some' then had not)
cpp_default_ctor_fault(T0, I, access(A, C, ctor(L, Im))) :- cpp_object_class(T0, _, K, class(C)), cpp_default_init_form(K, I, C), catch('$cpp_ctor_acc'(C, L, [], A, Im), _, fail), cpp_acc_closed(C, A), !.   % a private `C() = default' (1.6.214)
cpp_default_ctor_fault(T0, I, W) :- cpp_object_class(T0, R, K, Cls),
    (   Cls = class(C), cpp_closure_bare(C) -> cpp_default_init_form(K, I, C), cpp_object_words(T0, R, C, A), cpp_closure_none_words(C, A, W)
    ;   Cls = class(C) -> cpp_default_init_form(K, I, C), cpp_default_fault(C, F), cpp_object_words(T0, R, C, A), cpp_default_fault_words(F, A, W0), ( F = deleted(_) -> cpp_del_default(C) ; F = implicit(_) -> cpp_gone_note(implicit_default, default, A, C) ; true ), ( F == none -> cpp_ctor_notes(call, C, [], Ns), cpp_noted(W0, Ns, W) ; W = W0 )
    ;   Cls = struct(SN, Ms), ( I == none ; I == paren ), cpp_struct_default_gone(Ms), cpp_object_words(T0, R, SN, A), cpp_gone_note(implicit_default, default, A, SN), W = deleted_call(implicit_default, A, none)   % a plain struct: an aggregate, which braces initialize member by member
    ;   Cls = union(SN, Ms), ( I == none ; I == paren ), ( cpp_union_default_gone(Ms) -> true ; member(member(DT, _, _), Ms), cpp_part_class(DT, DC), cpp_dtor_fault(DC, _) ), cpp_object_words(T0, R, SN, A), cpp_gone_note(implicit_default, default, A, SN), W = deleted_call(implicit_default, A, none) ), !.   % ... and a plain union (1.6.62)
%% ... AND ONE WHOSE DEFAULT CONSTRUCTOR OR DESTRUCTOR IS THERE AND THE CODE CANNOT REACH (1.6.214): `calling a private constructor of class 'Pr'' of a global too
cpp_default_ctor_fault(T0, I, W) :- cpp_object_class(T0, _, K, class(C)), cpp_default_init_form(K, I, C), cpp_unreached(C, default, '$ctor', W), !.
%% ... AND AN OBJECT THAT AN IMPLICIT DEFAULT CONSTRUCTOR MAKES, WHERE THAT CONSTRUCTOR TAKES A DEFAULT WHICH BINDS A REFERENCE
%% MEMBER TO A TEMPORARY (1.6.134; [class.base.init]/11, CWG 1696): `Ag h;', `Ag()', `new Ag', an array's elements, a static
%% object and a member of a plain struct or of a class with no constructor of its own, over `struct Ag { int x; const int &c =
%% 5; }', are clang++'s `reference member 'c' binds to a temporary object ...' at the CLASS's line -- its implicit
%% constructor's --; each built, the member dangling. `Ag h{};' and `Ag h{3};' initialize the aggregate member by member, and
%% the temporary lives as long as the object. The word carries the class's line (the driver's clause of it)
cpp_default_ctor_fault(T0, I, W) :- cpp_object_class(T0, _, K, class(C)), cpp_default_init_form(K, I, C), cpp_implicit_default_temp(C, N, CL, Ch), !, ( cpp_closure_line(L) -> true ; L = 0 ), cpp_default_temp_word(N, CL, Ch, L, W).
%% ... AND A BRACED LIST OF AN AGGREGATE WHOSE REFERENCE MEMBER IT GIVES NO ITEM ([dcl.init.aggr]/5, /11; 1.6.62): such a
%% member has no default member initializer, and no list initializes a reference of nothing -- `Y y{};', `Y{}', `new Y{}' and
%% `Z z{1}' over `struct Z { int a; Y y; }', a nested aggregate's member from its empty list, are clang++'s `reference member
%% of type 'int &' uninitialized', the type as it names it. Each built, the reference's slot zero
cpp_default_ctor_fault(T0, init(Items), W) :- cpp_agg_ref_fault(T0, Items, W).
cpp_default_ctor_fault(T0, init(Items), W) :- cpp_agg_ptr_fault(T0, Items, W).   % ... and its pointer member's item of another pointer (1.6.64), below
%% ... AND A BRACED LIST WITH ITEMS FOR A CLASS THAT IS NO AGGREGATE FOR A PRIVATE OR PROTECTED PART ALONE, AND HAS NO CONSTRUCTOR (1.6.196;
%% [dcl.init.aggr]/1.2, [dcl.init.list]/3.7; cpp_agg_hidden_part/1): `P p{1, 2}', `return {1, 2};', `new P{1, 2}', an argument, an array's
%% element and an aggregate's member are clang++'s `no matching constructor for initialization of 'P''. One item of the class's own type copies
cpp_default_ctor_fault(T0, init(Items), W) :- Items \== [], cpp_agg_hidden_fault(T0, Items, W).
cpp_agg_hidden_fault(T0, Items, W) :- cpp_object_class(T0, _, array, class(_)), !, cpp_object_resolved(T0, arr(_, E)), member(item(_, V), Items), nonvar(V), V = init(Sub), Sub \== [], cpp_agg_hidden_fault(E, Sub, W), !.
cpp_agg_hidden_fault(T0, Items, W) :- cpp_object_class(T0, _, object, Cls),
    (   Cls = class(C), cpp_no_agg_implicit(C) -> \+ cpp_agg_one_own(Items), length(Items, N), W = no_constructor(C, N)
    ;   cpp_agg_parts(Cls, Data, _), \+ ( member(item(D, _), Items), D \== [], D \== none ), findall(V, member(item(_, V), Items), Vs0), cpp_list_grouped(T0, Vs0, Vs), cpp_agg_hidden_walk(Data, Vs, W) ).
%% ... the class is an aggregate but for such a part, or has a virtual function or a virtual base and declares no constructor (1.6.196): its
%% words at a file's object were those of the walk after them
cpp_no_agg_implicit(C) :- atom(C), \+ cpp_lib_class(C), \+ cpp_aggregate_class(C), \+ '$cpp_udecl_ctor'(C), \+ '$cpp_mt'(C, ctor, _, _), \+ ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, _, _, _), Ms), is_list(Qs), memberchk(inherited, Qs) ).
cpp_agg_hidden_walk([member(MT, _, _)|Ds], [V|Vs], W) :- ( nonvar(V), V = init(Sub), Sub \== [], cpp_agg_hidden_fault(MT, Sub, W) -> true ; cpp_agg_hidden_walk(Ds, Vs, W) ).
%% ... an item whose type is not known, of a class, or a list of its own copies, or is not judged here
cpp_agg_one_own([item(_, V)]) :- ( var(V) -> true ; V = init(_) -> true ; catch(cpp_arg_type(V, VT), _, fail), VT \== unknown, ccl_unref(VT, VT1) -> ( cpp_class_of_type(VT1, _) -> true ; catch(cpp_record_type(VT1), _, fail) ) ; true ), !.
%% the class's own noted fault, or a data member's class's where the class declares no constructor and gives the member no default
%% (and the classes whose implicit constructors ask one another, from C's to the member's own)
cpp_implicit_default_temp(C, N, CL, [C]) :- catch('$cpp_default_temp'(C, N, CL), _, fail), !.
cpp_implicit_default_temp(C, N, CL, [C|Ch]) :- atom(C), \+ '$cpp_udecl_ctor'(C), catch(cpp_class_l(C, cls(_, Data, _, Defaults, _)), _, fail),
    ( catch(cpp_direct_bases(C, Bs), _, fail), member(MC, Bs), atom(MC) ; member(member(MT, M, _), Data), \+ memberchk(M-_, Defaults), cpp_part_class(MT, MC) ), MC \== C, cpp_implicit_default_temp(MC, N, CL, Ch), !.
%% ... its word with clang++'s notes (1.6.196): `in implicit default constructor for 'M' first required here', the innermost first, each at the
%% class whose constructor asks it, the last at the object's line or the constructor's, and `initializing field 'r' with default member initializer'
cpp_default_temp_word(N, CL, Ch, L, with_notes(ref_member_temp_at(N, CL), Ns)) :- cpp_default_temp_notes(Ch, L, [], Ns0), last(Ch, C), append(Ns0, [n(member(C, N), ['initializing field ''', N, ''' with default member initializer'])], Ns).
cpp_default_temp_notes([], _, Ns, Ns).
cpp_default_temp_notes([C|Cs], P, Ns0, Ns) :- ( catch(dr_class_spelled(C, S), _, fail) -> true ; S = C ), cpp_default_temp_notes(Cs, class(C), [n(P, ['in implicit default constructor for ''', S, ''' first required here'])|Ns0], Ns).
%% the class of an object of type T0, or of its array's element: a registered class, or a plain struct by its members
cpp_object_class(T0, R, K, Cls) :- nonvar(T0), cpp_object_resolved(T0, R), R \= ref(_, _), R \= rref(_, _), R \= ptr(_, _), R \= fn(_, _, _),
    ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail), K = array ; E = R, K = object ),
    ( catch(cpp_class_of_type(E, C), error(not_lowered(_), _), fail), atom(C) -> Cls = class(C) ; E = base(_, S), member(struct(SN, Ms), S), is_list(Ms), atom(SN) -> Cls = struct(SN, Ms)
    ; E = base(_, S), member(union(SN, Ms), S), is_list(Ms), atom(SN) -> Cls = union(SN, Ms) ).   % a plain union by its members (1.6.62)
%% ... A QUALIFIED NAME OR A TEMPLATE-ID BY THE DESUGARING'S TYPE OF IT (1.6.65): `n::P p;' and `B<int>' resolve to no class by
%% the inference's tables, which name the class by its flat name
cpp_object_resolved(T0, R) :- catch(once(ccl_resolve_type(T0, R0)), _, fail), ( R0 = base(_, [typedef(X)]), compound(X), catch(once(cpp_type(R0, T1)), E, cpp_assert_through(E)), T1 \== R0 -> catch(once(ccl_resolve_type(T1, R)), _, fail) ; R = R0 ), !.
%% ... its instance made as clang++ makes it: a static assertion of the class that fails comes out, where it was caught and the
%% instance kept, so no later use asked it again (`std::optional<int &> o;', libassert2.cpp); another error fails, no type of the name
cpp_assert_through(error(E, W)) :- ( E = static_assert_failed(_) ; E == static_assert_unfolded ; E = static_assert_unfolded(_) ), !, throw(error(E, W)).
cpp_assert_through(error(not_lowered(F), W)) :- nonvar(F), cpp_spec_fault_word(F), !, throw(error(not_lowered(F), W)).   % ... and a member's specifier fault of the program's template's instance (1.6.98)
cpp_spec_fault_word(F) :- functor(F, N, _), memberchk(N, [final_base, base_flexible, base_union, base_twice, static_const, virtual_place, explicit_place, pure_nonvirtual, override_none, override_nonvirtual, final_nonvirtual, overrides_final, mutable_const, xtor_returns, xtor_list, override_hides, constexpr_virtual, enum_narrowed, enum_past]), !.
cpp_spec_fault_word(with_notes(W, _)) :- ( W = override_result(_, _) -> true ; cpp_spec_fault_word(W) ).
cpp_object_dtor_gone(class(C)) :- cpp_dtor_fault(C, _), cpp_del_dtor(C).
cpp_object_dtor_gone(struct(SN, Ms)) :- cpp_struct_dtor_gone(Ms), cpp_gone_note(use, dtor, SN, SN).
cpp_object_dtor_gone(union(SN, Ms)) :- cpp_union_dtor_gone(Ms), cpp_gone_note(use, dtor, SN, SN).
%% the forms that run the default constructor: none, default-initialization; `paren', `T()' and `new T()', which
%% VALUE-INITIALIZE whatever the class ([dcl.init]/9: a class whose default constructor is deleted, implicitly or as declared,
%% or is not there, is default-initialized; 1.6.62: the reader writes `T{}' and `new T{}' apart since its version 224, and
%% C++17's aggregate `struct X { X() = delete; }' built `X()'); `value', a temporary's empty braces that reach the call road,
%% of a class that is no aggregate at the level; `{}' of a declaration and of `new T{}' likewise, where no initializer-list
%% constructor takes the list
cpp_default_init_form(_, none, _).
cpp_default_init_form(_, paren, _).
cpp_default_init_form(_, value, C) :- \+ cpp_agg_at_level(C).   % an aggregate's empty braces initialize it member by member
cpp_default_init_form(object, init([]), C) :- \+ cpp_agg_at_level(C), \+ cpp_il_ctor(C, _).
cpp_agg_at_level(C) :- cpp_aggregate_class(C), ( ccl_std_at_least(20) -> \+ '$cpp_udecl_ctor'(C) ; \+ '$cpp_sdecl_line'(C, ctor0x, _, _) ).
%% a closure that nothing makes: its two implicit constructors at the lambda's line
cpp_closure_none_words(C, A, fault(['no matching constructor for initialization of \'', A, '\''])) :- ( '$cpp_closure_at'(C, _, L), integer(L) -> true ; L = 0 ),
    findall(n(line(L), ['candidate constructor (the implicit ', W, ' constructor) not viable: requires 1 argument, but 0 were provided']), member(W, [copy, move]), Ns), nb_setval('$ir_fail_note', gnotes(Ns)).
cpp_default_fault_words(deleted(Why), A, deleted_call(ctor, A, Why)).
cpp_default_fault_words(none, A, no_matching_ctor(A)).
cpp_default_fault_words(implicit(_), A, deleted_call(implicit_default, A, none)).
%% the object's type as clang++ names it: its own spelling, else its class's, its const and its bound after
cpp_object_words(T0, _, C, A) :- cpp_closure_bare(C), cpp_closure_spelled(C, CS), !, ( T0 = base(_, [X]), cpp_closure_written(X, N) -> char_code(K, 1), atomic_list_concat([N, '\' (aka \'', CS, K], A) ; A = CS ).   % a closure by the name that the program gives it (1.6.287)
cpp_object_words(T0, _, _, A) :- catch(ir_type_aka(T0, A0), _, fail), atom(A0), \+ sub_atom(A0, _, _, _, '.'), !, A = A0.
cpp_object_words(_, R, C, A) :- dr_class_spelled(C, S0), ( R = arr(N, E) -> true ; E = R ),
    ( E = base(Q, _), memberchk(const, Q) -> atom_concat('const ', S0, S1) ; S1 = S0 ),
    ( R = arr(N, _), cpp_bound_text(N, NT) -> atomic_list_concat([S1, '[', NT, ']'], A) ; A = S1 ).
cpp_closure_written(typedef(T), N) :- atom(T), \+ cpp_closure_class(T), ( sub_atom(T, B, _, _, '.blktd') -> sub_atom(T, 0, B, _, N) ; N = T ).
cpp_closure_written(decltype(id(V)), N) :- atom(V), atomic_list_concat(['decltype(', V, ')'], N).
cpp_bound_text(N, N) :- integer(N), !.
cpp_bound_text(int(N), N) :- integer(N), !.
cpp_bound_text(none, '').
%% the walk of a braced list over an aggregate's members (cpp_default_ctor_fault/3's second clause): a plain struct, or a
%% registered aggregate class at the level with no base; a list with a designator is not asked. A member with an item is
%% asked of that item's braces where it has them, and a member that is an aggregate and takes an item with no braces ends
%% the walk -- the braces are elided there ([dcl.init.aggr]/16), which this walk does not follow; a member with no item is
%% its default member initializer's, else asked of the empty list, and a reference's fault
%% A DEFAULT ARGUMENT'S TEMPORARY IS ASKED WHERE THE FUNCTION DECLARES IT ([dcl.fct.default]/5; 1.6.62): `int f(X x = X())'
%% over a class whose `X()' or `X{}' has no constructor to run is clang++'s words at the declaration's line, whether a call
%% takes the default or not -- each call that took it was refused, and one that gave its argument built. A free function's
%% definition and a file's prototype, of the program's code
cpp_default_arg_check(L, Ps) :- ( nb_getval('$cpp_in_lib', no), is_list(Ps), member(param(_, _, D), Ps), D \== none, cpp_value_form_in(D, W) -> cpp_refuse(L, W) ; cpp_default_users_check(L, Ps) ).
%% ... AND A MEMBER FUNCTION'S, A STATIC'S AND A CONSTRUCTOR'S, WHERE THE CLASS DECLARES IT (1.6.65): `int m(X x = X())', `static
%% int m(X x = X())', `int m(X x = X{})' and `S(X x = X())' over `X() = delete' are clang++'s `call to deleted constructor of
%% 'X'' at the member's line; each built, the call that gave its argument. A member template's are its instances'
%% ... a class template's instance's where a call takes it (1.6.214; [temp.inst]/14, cpp_dflt_inst_refs/4): `template <class T> struct U { int f(T &r = 5); };' was refused by `U<int> u;', valid;
%% and one that the class's words have said is none again (cpp_class_fault_/7)
%% ... an array of functions, by the name that is declared (1.6.300): `int s[2](int);' had the words of a type that an instance forms since 1.6.291
cpp_fn_array_decl(L, Sto, Vs) :- ( Sto \== typedef, nb_getval('$cpp_in_lib', no), is_list(Vs), member(var(N, T, _), Vs), atom(N), nonvar(T), T = arr(_, _), cpp_fn_array_elem(T, E), cpp_inst_declared(N, ' declared as array of functions of type \'', E, W) -> cpp_refuse(L, W) ; true ).
cpp_fn_array_elem(arr(_, T), E) :- ( T = arr(_, _) -> cpp_fn_array_elem(T, E) ; catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), E = T ), !.
cpp_members_defaults_check(C0, Ms) :- ( catch(cpp_class_item_name(C0, C), _, fail) -> true ; C = C0 ), ( is_list(Ms), \+ cpp_class_is_inst(C) -> forall(( member(M, Ms), cpp_member_line_params(M, ML, Ps), member(param(_, _, D), Ps), D \== none, \+ ( nb_current('$cpp_rec', item), cpp_default_misfit(C, [], Ps, ML, _) ) ), ( cpp_default_arg_check(ML, Ps), cpp_at_line(ML, cpp_param_default_refs(Ps)) )) ; true ).   % ... and a reference parameter's default argument (1.6.133, cpp_param_default_refs/1)
cpp_class_is_inst(C) :- catch('$cpp_inst'(C, inst(_, _)), _, fail), !.
cpp_member_line_params(method(L, _, _, _, Ps, _, _), L, Ps).
cpp_member_line_params(ctor(L, _, Ps, _, _), L, Ps).
%% A REFERENCE MEMBER'S DEFAULT MEMBER INITIALIZER IS JUDGED AS A DECLARATION'S IS, at the member's line (1.6.133; [dcl.init.ref]/5,
%% [class.mem]/10; cpp_ref_init_check/2): `int &r = 5;' and `double &r = gi;' in a class built, the reference bound to a
%% temporary where a constructor took the default -- clang++'s `non-const lvalue reference to type 'int' cannot bind to a
%% temporary of type 'int'' and `... cannot bind to a value of unrelated type 'int'', whether a constructor takes it or not
cpp_ref_default_members_check(L, Ms) :-
    ( nb_getval('$cpp_in_lib', no), is_list(Ms) -> forall(( member(default_init(N, I), Ms), atom(N), member(member(T, N, _), Ms), \+ cpp_auto_result(T) ), ( cpp_member_line(L, N, T, ML), cpp_at_line(ML, cpp_ref_init_check(T, I)) )) ; true ).
%% ... AND ONE OF TWO USER CONVERSIONS ([dcl.fct.default]/1, [over.best.ics]/4; 1.6.114): `void f(Plain p = Tag{6})' and `void
%% f(const Plain &p = Tag{6})' over `Plain(int)' and `Tag::operator int()' are clang++'s `no viable conversion from 'Tag' to
%% 'Plain'' (or `'const Plain'') at the declaration's line, the default walked unevaluated (cpp_copy_init_users/4); each built
cpp_default_users_check(L, Ps) :- nb_getval('$cpp_in_lib', no), is_list(Ps), member(param(T0, _, D), Ps), D \== none,
    catch(( cpp_type(T0, T1), ( T1 = ref(_, RT) -> true ; T1 = rref(_, RT) -> true ; RT = T1 ), cpp_class_of_type(RT, C), ( cpp_class_ctx(Cx) -> true ; Cx = none ),
            cpp_unevaluated(cpp_expr(Cx, D, A)), cpp_copy_init_misfit(C, A) ), _, fail), !,
    cpp_dflt_bad_note(D), cpp_copy_init_users(initializing, RT, A, L).   % ... once: a call that fills it says no more (1.6.214, cpp_dflt_told/2)
cpp_default_users_check(_, _).
cpp_value_form_in(call(F, []), W) :- cpp_paren_value_fault(F, W), !.
cpp_value_form_in(braced_temp(call(F, Vs)), W) :- !, ( cpp_value_called_type(F, T), findall(item([], V), member(V, Vs), Items), cpp_default_ctor_fault(T, init(Items), W) -> true ; member(V, Vs), cpp_value_form_in(V, W) ), !.   % braces are no parenthesized `T()'
cpp_value_form_in(X, W) :- compound(X), X =.. [_|As], member(A, As), compound(A), cpp_value_form_in(A, W), !.
cpp_agg_ref_fault(T0, Items, W) :- cpp_object_class(T0, R, K, Cls), ( K == object -> true ; \+ cpp_designated(Items) ),
    (   K == object -> cpp_agg_parts(Cls, Data, Defs), cpp_agg_placed(T0, Data, Items, Vs), arg(1, Cls, Cn), cpp_agg_ref_walk(Cn, Data, Defs, Vs, W)
    ;   R = arr(N, E), cpp_bound_text(N, B), integer(B), length(Items, NI),   % AN ARRAY'S ELEMENTS, each by its item's braces, and those past the items by the empty list
        ( member(item(_, init(Sub)), Items), cpp_agg_ref_fault(E, Sub, W) -> true ; NI < B, cpp_agg_ref_fault(E, [], W0), ( cpp_closure_line(L) -> true ; L = 0 ), cpp_note_after(W0, n(L, ['in implicit initialization of array element ', NI, ' with omitted initializer']), W) ) ), !.
%% ... each member's item, `'$no_item'' where the list gives it none before one that it gives: a designated list's too (1.6.196), `R r{ .a = 1 };' over
%% `struct R { int a; int &r; };' was built, the reference bound to nothing
cpp_agg_placed(_, Data0, Items, Vs) :- cpp_designated(Items), !, ccl_initialized_members(Data0, Data), cpp_agg_slots(Items, Data, 0, [], Slots), findall(I, member(I-_, Slots), Is), max_list(Is, Max), cpp_agg_holes(0, Max, Slots, Vs).
cpp_agg_placed(T0, _, Items, Vs) :- findall(V, member(item(_, V), Items), Vs0), cpp_list_holed(T0, Vs0, Vs).
cpp_agg_parts(struct(_, Ms), Data, Defs) :- findall(member(T, N, X), ( member(member(T, N, X), Ms), atom(N), N \== anon ), Data), findall(N-I, member(default_init(N, I), Ms), Defs).
cpp_agg_parts(class(C), Data, Defs) :- \+ cpp_lib_class(C), cpp_agg_at_level(C), cpp_direct_bases(C, []), cpp_class(C, cls(_, Data0, _, _, Defs, _)), findall(member(T, N, X), ( member(member(T, N, X), Data0), N \== anon ), Data).   % an unnamed bit-field is no element ([dcl.init.aggr]/2; 1.6.196), nor the bound of an anonymous struct that stands as one: the items after it were held to the member before their own
cpp_agg_ref_walk(C, Ds, Defs, Vs, W) :- cpp_agg_elide_take(Ds, Defs, C, Vs, _, W), W \== none.
%% ... ITS ELIDED BRACES FOLLOWED (1.6.65; [dcl.init.aggr]/16): an aggregate member given an item with no braces of its own, no
%% class's value, takes as many of the items as its own members take -- `O o = { 1 };' over `struct O { R a; }' and `struct R {
%% int k; int &r; }' is clang++'s `reference member of type 'int &' uninitialized', where the walk ended at `a' and it built.
%% The items left after the members, and the fault or none; clang++'s notes of it (1.6.214): `uninitialized reference member is here' and, a member
%% or an element that no item names, `in implicit initialization of field 'q' with omitted initializer', the innermost first
cpp_agg_elide_take([], _, _, Vs, Vs, none).
cpp_agg_elide_take([member(MT, N, _)|Ds], Defs, C, Vs0, Rest, W) :- atom(N), \+ sub_atom(N, 0, 1, _, '$'),
    (   Vs0 = [V|Vs]
    ->  (   V == '$no_item' -> cpp_agg_elide_take([member(MT, N, none)], Defs, C, [], _, W1), ( W1 == none -> cpp_agg_elide_take(Ds, Defs, C, Vs, Rest, W) ; W = W1, Rest = [] )   % an anonymous struct's member past its own braces' items (1.6.196)
        ;   V = init(Sub) -> ( cpp_agg_ref_fault(MT, Sub, W0) -> W = W0, Rest = [] ; cpp_agg_elide_take(Ds, Defs, C, Vs, Rest, W) )
        ;   cpp_elides_into(MT, V, C2, D2, Df2) -> cpp_agg_elide_take(D2, Df2, C2, Vs0, Rest1, W1), ( W1 \== none -> W = W1, Rest = [] ; cpp_agg_elide_take(Ds, Defs, C, Rest1, Rest, W) )
        ;   cpp_agg_elide_take(Ds, Defs, C, Vs, Rest, W) )
    ;   memberchk(N-_, Defs) -> cpp_agg_elide_take(Ds, Defs, C, [], Rest, W)
    ;   catch(once(ccl_resolve_type(MT, R)), _, fail), ( R = ref(_, _) ; R = rref(_, _) ) -> ir_type_aka(MT, A), W = with_notes(ref_member_uninit(A), [n(member(C, N), ['uninitialized reference member is here'])]), Rest = []
    ;   cpp_default_ctor_fault(MT, init([]), W0) -> cpp_note_after(W0, n(member(C, N), ['in implicit initialization of field ''', N, ''' with omitted initializer']), W), Rest = []   % a member of no item, its empty list's (1.6.65: `h({})' over `struct R { X x; }' and `X() = delete')
    ;   cpp_agg_elide_take(Ds, Defs, C, [], Rest, W) ).
cpp_note_after(W0, N, W) :- ( W0 = with_notes(W1, Ns) -> append(Ns, [N], Ns1), W = with_notes(W1, Ns1) ; W = with_notes(W0, [N]) ).
cpp_elides_into(MT, V, C2, D2, Df2) :- cpp_object_class(MT, _, object, Cls), arg(1, Cls, C2), cpp_agg_parts(Cls, D2, Df2), \+ ( catch(cpp_arg_type(V, VT), _, fail), VT \== unknown, ccl_unref(VT, VT1), ( cpp_class_of_type(VT1, _) -> true ; cpp_rec_tag(MT, G), cpp_rec_tag(VT1, G) ) ), !.   % a plain struct's own value too (1.6.219): `H h{mp(1), T(2)};' over `struct H { Pl p; T t; }' was `no matching constructor for initialization of 'T''
%% A BRACED LIST'S ITEM FOR A POINTER MEMBER, OF ANOTHER POINTER (1.6.64; [dcl.init.aggr]/4.2, [conv.ptr], [conv.qual]): an
%% aggregate's member is copy-initialized from its item, so `S s = { &l };' of `struct S { int *m; }' over a long, and `S s =
%% { v };' over a void pointer in the program's C++, are clang++'s `cannot initialize a member subobject of type 'int *' with an
%% rvalue of type 'long *''; each built. An item of its own braces is its member's list; a designator stops the walk
cpp_agg_ptr_fault(T0, Items, W) :- \+ ( member(item(Ds, _), Items), Ds \== [], Ds \== none ), cpp_object_class(T0, _, object, Cls), cpp_agg_parts(Cls, Data, _),
    findall(V, member(item(_, V), Items), Vs0), cpp_list_grouped(T0, Vs0, Vs), cpp_agg_ptr_walk(Data, Vs, W), !.
cpp_agg_ptr_walk([member(MT, N, _)|Ds], [V|Vs], W) :- atom(N), \+ sub_atom(N, 0, 1, _, '$'),
    (   V = init(Sub) -> ( cpp_agg_ptr_fault(MT, Sub, W) -> true ; cpp_agg_ptr_walk(Ds, Vs, W) )
    ;   cpp_item_ptr_misfit(MT, V, W) -> true
    ;   cpp_agg_ptr_walk(Ds, Vs, W) ).
cpp_item_ptr_misfit(MT, V, member_init_mismatch(SA, Cat, SB)) :- catch(once(ccl_resolve_type(MT, ptr(_, P0))), _, fail), \+ cpp_lit_own(V, P0),
    ( cpp_string_literal(V, TB0) -> true ; catch(cpp_arg_type(V, TB0), _, fail) ), TB0 \== unknown, ccl_unref(TB0, TB), catch(once(ccl_resolve_type(TB, RB)), _, fail), ( RB = ptr(_, B0) ; RB = arr(_, B0) ),
    ccl_resolve_type(P0, P), ccl_resolve_type(B0, B), ( cpp_pointees_misfit(P, B) -> true ; cpp_strict_misfit(P, B, _) ),
    ir_type_aka(MT, SA), ir_type_aka(TB, SB), ( ( cpp_lvalue(V) ; cpp_string_literal(V, _) ) -> Cat = lvalue ; Cat = rvalue ).
%% C++: A TYPE NAME THAT NOTHING DECLARES, WHEREVER THE PROGRAM WRITES A TYPE (1.6.63; [dcl.type.simple]/2, [basic.lookup]/1,
%% [namespace.qual]/1, [temp.arg]/1): behind a pointer, a reference or an array, in a function's signature, a class's member, a
%% typedef or an alias, a cast, a new-expression and a lambda's parameter, as the program wrote it -- `U *p = 0;', `int f(U *p)',
%% `struct S { U *m; };', `typedef U *UP;' and `new U' are clang++'s `unknown type name 'U'', a C-style cast's `(U *) &a' its
%% `use of undeclared identifier 'U'' (an expression in parentheses to it), a template's argument and a scope's name, `B<U>' and
%% `U::V', the same, and a program's namespace that declares no such name, `n::U', `no type named 'U' in namespace 'n''. Each
%% built where the lowering asks no type: 1.6.60 refused a base type alone. A name names nothing where no table holds it -- no
%% typedef, class, tag, template, class's member type of any class, namespace's or library's name, local -- and the type the
%% desugaring makes of it here is that name still; `_' first is the implementation's. The program's code alone, the class's own
%% nested names and aliases beside its members
cpp_unknown_decl_check(L, Vs) :- ( nb_getval('$cpp_in_lib', no), member(var(_, T, _), Vs), cpp_type_unknown(T, W) -> cpp_unknown_refuse(L, W, Vs) ; true ).
%% ... with each name of its initializer that nothing declares (1.6.214): `nosuch a = zz;' said the type alone
cpp_unknown_refuse(L, W, Vs) :- ( cpp_rc_on, findall(L-undeclared_use(M), ( member(var(_, _, I), Vs), I \== none, cpp_rc_free_names(I, Ns0, []), member(M, Ns0), \+ cpp_rc_known(M), \+ ( nb_getval('$cpp_poison', Ps), memberchk(M, Ps) ) ), Xs), Xs \== [] -> cpp_refuse(L, faults([L-W|Xs])) ; cpp_refuse(L, W) ).
%% A VARIABLE WHOSE TYPE IS DEDUCED BY `auto' ([dcl.spec.auto.general]/4, [dcl.type.auto.deduct]/2.1, /4; 1.6.73): one with no
%% initializer is clang++'s `declaration of variable 'a' with deduced type 'auto' requires an initializer', one whose initializer
%% names it, a lambda's body aside, `variable 'x' declared with deduced type 'auto' cannot appear in its own initializer' -- each
%% was `not lowered yet: auto(a)' --, and a braced list of two element types, `auto a = {1, 2.0};', `deduced conflicting types
%% ('int' vs 'double') for initializer list element type', where it built; a block's in cpp_decl_pieces/6
cpp_auto_decl_check(L, Sto, Vs) :- ( Sto \== typedef, nb_getval('$cpp_in_lib', no), member(var(N, T, I), Vs), atom(N), cpp_auto_var_fault(N, T, I, W) -> cpp_refuse(L, W) ; true ).
%% AN OBJECT OF AN ABSTRACT CLASS (1.6.76; [class.abstract]/3), in the program's code at the declaration's line: a variable's,
%% `variable type 'A' is an abstract class', an array's, `array of abstract class type 'A''; a construction elsewhere -- a
%% temporary, `new' -- is `allocating an object of abstract class type 'A'' (cpp_not_abstract/1)
cpp_abstract_decl_check(L, Sto, Vs) :- Sto \== typedef, nb_getval('$cpp_in_lib', no), member(var(N, T, _), Vs), atom(N), cpp_abstract_var(T, W), !, cpp_refuse(L, W).
cpp_abstract_decl_check(_, _, _).
%% ... and a record's member, `field type 'A' is an abstract class', at its own line (1.6.90, cpp_member_line/4: it was the record's)
cpp_abstract_members_check(L, R, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), member(member(T, N, _), Ms), atom(N), ( cpp_static_type(T, _) -> St = yes, \+ ( T = base(_, [typedef(X)]), cpp_template_id(X, _, _) ) ; St = no ), cpp_abstract_member(R, T, W0), !,   % (a static one is a variable, and its instance is not made, 1.6.246)
    ( St == yes -> W = W0 ; W0 = abstract_var(C) -> W = abstract_field(C) ; W0 = abstract_var(C, C1) -> W = abstract_field(C, C1) ; W = W0 ), cpp_member_line(L, N, T, ML), cpp_refuse(ML, W).
cpp_abstract_members_check(_, _, _).
%% ... one of a class that the record or a holder of it nests, by the name as it is written (1.6.214): `struct Shp { struct A { virtual void f() = 0; };
%% struct B { A a; }; A b; };' was `allocating an object of abstract class type 'A'' at the record's line
cpp_abstract_member(R, T, W) :- atom(R), T = base(_, [typedef(N)]), atom(N), catch(cpp_class_typedef(R, N, base(_, [typedef(K)]), _), _, fail), atom(K), K \== N, !, catch(cpp_class_l(K, _), _, fail), cpp_abstract_class(K), W = abstract_var(N, K).
cpp_abstract_member(R, T, W) :- cpp_in_holder(R, cpp_abstract_var(T, W)).
%% ... a member's type in the class that holds it (1.6.219; [basic.lookup.unqual]/8): `std::vector<Node> ns;' over the class's own Node was asked in no class, and an instance over a Node
%% that nothing declares was made beside the member's own: `arithmetic on a pointer to an incomplete type 'Node'' at the library's line, a valid program refused at C++20
cpp_in_holder(R, G) :- ( atom(R), R \== none, catch(cpp_class_l(R, _), _, fail) -> cpp_in_class(R, G) ; call(G) ).
%% ... AND A MEMBER OF A CLASS THAT IS NOT COMPLETE THERE (1.6.90; [class.mem]/7, [basic.types]/5): a class that the program
%% declares and has not defined yet, its own record's among them (ir_cpp_incomplete_name/1), is clang++'s `field has incomplete
%% type 'I'' at the member's line, an array of one too; a static member is no field, nor a class that the record nests. It was taken
cpp_incomplete_members_check(L, R, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), member(member(T, N, _), Ms), atom(N), \+ sub_atom(N, 0, _, _, '$'),   % ... an instance of a class template that nothing defines (1.6.214)
    ( T = arr(_, E) -> true ; E = T ), compound(E), E = base(Q, [typedef(TI)]), \+ memberchk(static, Q), compound(TI), catch(cpp_in_holder(R, cpp_type(base([], [typedef(TI)]), base(_, [typedef(C)]))), _, fail), cpp_undef_inst(C), !, cpp_member_line(L, N, T, ML), cpp_undef_words(C, W), cpp_refuse(ML, W).
cpp_incomplete_members_check(L, R, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), member(member(T, N, _), Ms), atom(N), \+ sub_atom(N, 0, _, _, '$'),
    ( T = arr(_, E) -> true ; E = T ), compound(E), E = base(Q, [X]), ( X = typedef(C) ; X = struct(C, none) ; X = union(C, none) ; X = class(C, none) ), \+ memberchk(static, Q), \+ cpp_nests_class(Ms, C), catch(ir_cpp_incomplete_name(C), _, fail), \+ cpp_holder_complete(R, C), !,   % ... by its elaborated name too (1.6.214)
    ( X = typedef(_) -> ( catch(ir_type_aka(base([], [X]), A), _, fail) -> true ; A = C ) ; functor(X, Ky, _), atomic_list_concat([Ky, ' ', C], A) ), cpp_member_line(L, N, T, ML),
    cpp_refuse(ML, incomplete_field(A)).
cpp_incomplete_members_check(L, R, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), member(member(T, N, _), Ms), atom(N), \+ sub_atom(N, 0, _, _, '$'),   % ... a class named with its scope, `q::I i;' (1.6.95)
    ( T = arr(_, E) -> true ; E = T ), compound(E), E = base(Q, [typedef(scoped(Qs, C0))]), \+ memberchk(static, Q), is_list(Qs), \+ ( member(Qx, Qs), \+ atom(Qx) ), atom(C0), \+ cpp_nested_complete(Qs, C0), \+ ( atom(R), catch(cpp_in_class(R, cpp_nested_complete(Qs, C0)), _, fail) ), \+ ( append(Bf, [member(T, N, _)|_], Ms), cpp_nests_class(Bf, C0) ),   % (one that the record itself holds, `struct O { struct P { struct N { int a; }; P::N m; }; };', a valid program refused, 1.6.214; or a class that it nests, `struct S { struct O { struct L { int m; }; }; O::L x; };')
    append(Qs, [C0], Ps), atomic_list_concat(Ps, '::', C), \+ cpp_ns_def(C, L), ( \+ catch(cpp_class_l(C, _), _, fail), catch(ir_cpp_incomplete_name(C0), _, fail) ; cpp_ns_fwd(C) ), !, cpp_member_line(L, N, T, ML), cpp_refuse(ML, incomplete_field(C)).   % the tags are spelled bare
cpp_incomplete_members_check(L, _, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), member(member(T, N, _), Ms), atom(N), ( T = arr(_, E) -> true ; E = T ), E = base(Q, [typedef(B)]), atom(B), \+ memberchk(static, Q),   % ... by a typedef's name (1.6.214)
    catch(ccl_typedef_of(B, base(_, [S])), _, fail), ( S = typedef(C) ; S = struct(C, _) ; S = union(C, _) ), atom(C), C \== B, catch(ir_cpp_incomplete_name(C), _, fail), !, ir_type_aka(E, A), cpp_member_line(L, N, T, ML), cpp_refuse(ML, incomplete_field(A)).
cpp_incomplete_members_check(_, _, _).
%% ... A CLASS THAT A HOLDER OF THE RECORD NESTS, COMPLETE THERE, IS NONE (1.6.214; [class.mem.general]/6, [basic.lookup.unqual]/8): `struct Map {
%% struct Entry { int key; }; struct Node { Node *next; Entry e; }; };' was `field has incomplete type 'Entry'', a valid program refused since
%% 1.6.90; the name is looked up from the record out through its holders and their bases, and one that is declared alone there is incomplete still
cpp_holder_complete(none, N) :- !, nb_current('$cpp_class_ctx', C), C \== none, cpp_holder_complete(C, N).   % a record of a member function's body, in its class (1.6.219): `struct A { In i; };' in a member of the class of In was refused
cpp_holder_complete(scoped(Path, N0), N) :- atom(N0), catch(cpp_scope_class(Path, C), _, fail), !, ( atomic_list_concat([C, '.', N0], R), cpp_holder_complete(R, N) -> true ; cpp_holder_complete(C, N) ).   % one defined out of its class, at its place (1.6.284)
cpp_holder_complete(R, N) :- atom(R), catch(cpp_class_typedef(R, N, T, _), _, fail), ( T = base(_, [typedef(K)]), atom(K), '$cpp_nested'(K, _, _, _, _) -> ( catch(cpp_class_l(K, _), _, fail) -> true ; catch(ccl_tag(K, Ms), _, fail), is_list(Ms) ) ; true ), !.
%% ... A CLASS'S NESTED CLASS, COMPLETE, IS NONE (1.6.102): `A::B' and `q::A::B' name the class `A.B' of the class that its scope names,
%% so a member `A::B b;' over `struct A { struct B { int x; }; };' was `field has incomplete type 'A::B'' where clang++ builds it
cpp_nested_complete(Qs, C0) :- append(Q0, [Last], Qs), ( Q0 == [] -> T0 = base([], [typedef(Last)]) ; T0 = base([], [typedef(scoped(Q0, Last))]) ),
    catch(cpp_type(T0, base(_, [typedef(A)])), _, fail), atom(A), catch(cpp_class_l(A, _), _, fail), atomic_list_concat([A, '.', C0], N),
    ( catch(cpp_class_l(N, _), _, fail) -> true ; catch(ccl_tag(N, Ms), _, fail), is_list(Ms) ), !.
%% ... A CLASS THAT A NAMESPACE DECLARES AND DOES NOT DEFINE, BESIDE A COMPLETE CLASS OF ITS BARE NAME (1.6.100): the lowering keeps the
%% tags by their bare names, so `q::I' declared only beside a complete `::I' was complete to the test, and the member built; each
%% namespace's declaration of a class with no body, `q::I' by its qualified name, is noted before the walk ('$cpp_ns_fwds')
cpp_ns_fwd(C) :- nb_current('$cpp_ns_fwds', Ks), memberchk(C, Ks), !.
%% ... AND A NAMESPACE'S DEFINITION OF IT BEFORE THE RECORD'S LINE (1.6.101), '$cpp_ns_defs' of K-Line: a `q::I' that a later
%% namespace defines after the member is incomplete there, as clang++ says it; a qualified definition, `struct q::I { ... };', is
%% the namespace's own by then (cpp_qual_defs/2)
cpp_ns_def(C, L) :- nb_current('$cpp_ns_defs', Ds), member(C-Ld, Ds), ( integer(L), integer(Ld) -> ccl_line_before(Ld, L) ; true ), !.
cpp_ns_fwds_note(Us) :- findall(K, ( member(unit(Is), Us), cpp_ns_fwd_in(Is, '', fwd, K-_) ), Ks0), sort(Ks0, Ks), nb_setval('$cpp_ns_fwds', Ks),
    findall(KL, ( member(unit(Is), Us), cpp_ns_fwd_in(Is, '', def, KL) ), Ds), nb_setval('$cpp_ns_defs', Ds).
cpp_ns_fwd_in(Is, P, W, K) :- is_list(Is), member(I, Is), cpp_ns_fwd_item(I, P, W, K).
cpp_ns_fwd_item(namespace(_, N, Is), P, W, K) :- ( atom(N), N \== anon -> atomic_list_concat([P, N, '::'], P1) ; N = inline(N1), atom(N1) -> atomic_list_concat([P, N1, '::'], P1) ), cpp_ns_fwd_in(Is, P1, W, K).
cpp_ns_fwd_item(declare(L, base(_, [S])), P, W, K-L) :- P \== '', compound(S), cpp_ns_fwd_tag(S, T, B), atom(T), ( W == fwd -> B == none ; B \== none ), atomic_list_concat([P, T], K).
cpp_ns_fwd_tag(struct(T, B), T, B).
cpp_ns_fwd_tag(union(T, B), T, B).
cpp_ns_fwd_tag(class(T, B), T, B).
cpp_ns_fwd_tag(class(_, T, _, B), T, B).
%% ... AND A MEMBER OF ITS OWN RECORD'S TYPE (1.6.95; [class.mem]/7): a data member, or an array's element, of the type of the record
%% that holds it or of one that holds that, by value, `struct M { M self; };', `struct N { struct M { M m; } x; };', is clang++'s `field
%% has incomplete type 'M'' at the member's line; it was a stack overflow, the record's layout recursing with no end. A pointer, a
%% reference and a static member are no such member. A nested record that no member holds is asked when it is registered
%% (cpp_incomplete_members_check/3): its clause here, a second road, is gone (1.6.99; its broken copy AQ17 built and refused as
%% the tree does over every form)
cpp_self_members(Is) :- nb_getval('$cpp_in_lib', no), !, cpp_self_tds_open(Is, P0), ( member(I, Is), cpp_self_item(I), fail ; true ), nb_setval('$cpp_self_tds', P0).
cpp_self_members(_).
cpp_self_item(declare(L, base(_, [R]))) :- cpp_self_record(R, N, Ms), !, cpp_self_record_check(L, [N], Ms).
cpp_self_item(declaration(L, _, base(_, [R]), _)) :- cpp_self_record(R, N, Ms), !, cpp_self_record_check(L, [N], Ms).
cpp_self_item(namespace(_, _, Js)) :- is_list(Js), !, cpp_self_members(Js).
cpp_self_record(struct(N, Ms), N, Ms) :- atom(N), is_list(Ms), !.
cpp_self_record(union(N, Ms), N, Ms) :- atom(N), is_list(Ms), !.
cpp_self_record(class(_, N, _, Ms), N, Ms) :- atom(N), is_list(Ms).
cpp_self_record_check(L, Ns0, Ms) :- cpp_self_after(Ms, Ns0, Ns), cpp_self_tds_open(Ms, P0), ( ( member(M, Ms) ; member(default_init(SN, SX), Ms), memberchk(member(ST, SN, _), Ms), cpp_static_type(ST, _), ( memberchk(dmi_line(SN, SL), Ms), integer(SL) -> true ; SL = L ), M = '$static_init'(SL, SX) ), cpp_self_member(L, Ns, M), fail ; true ), nb_setval('$cpp_self_tds', P0).
%% ... AND ITS SIZE IN A CONSTANT OF ITS OWN DECLARATIONS ([class.mem.general]/7, [expr.sizeof]/1; 1.6.284): a static assertion, a static member's initializer, an enumerator, a bit-field's width; the last with
%% a member of the class's type after it did not end. A body, a default argument and a member's own initializer have the class complete
cpp_self_member(L, Ns, M) :- cpp_self_const(M, L, X, ML), ck_sub_term(Y, X), compound(Y), ( Y = sizeof_type(base(_, [K])), Op = sizeof ; Y = alignof_type(base(_, [K])), Op = alignof ), cpp_self_type_name(K, C), memberchk(C, Ns), !, cpp_self_type_words(K, C, A), append(_, [C|Out], Ns), !, reverse([C|Out], Rs), atomic_list_concat(Rs, '::', D),
    cpp_refuse(ML, with_notes(fault(['invalid application of \'', Op, '\' to an incomplete type \'', A, '\'']), [n(L, ['definition of \'', D, '\' is not complete until the closing \'}\''])])).
cpp_self_member(L, Ns, member(T, Mn, _)) :- atom(Mn), ( T = arr(_, E) -> true ; E = T ), compound(E), E = base(Q, [X]), \+ memberchk(static, Q), !,
    (   cpp_self_type_name(X, C), memberchk(C, Ns) -> cpp_self_type_words(X, C, A), cpp_member_line(L, Mn, T, ML), cpp_refuse(ML, incomplete_field(A))
    ;   cpp_self_alias_of(X, Ns, A) -> cpp_member_line(L, Mn, T, ML), cpp_refuse(ML, incomplete_field(A))   % through a typedef or an alias of the record (1.6.98)
    ;   cpp_self_record(X, N2, Ms2) -> cpp_self_record_check(L, [N2|Ns], Ms2)
    ;   true ).
cpp_self_member(L, Ns, nested(base(Q, [R]))) :- cpp_self_record(R, N2, Ms2), !, ( memberchk('$after', Q) -> Ns1 = [] ; Ns1 = Ns ), cpp_self_record_check(L, [N2|Ns1], Ms2).   % a class that a member's declaration defined, split from it (1.6.108's mend)
%% ... and a class that the record declares and that is defined after it is incomplete in it (1.6.214)
cpp_self_after(Ms, Ns0, Ns) :- findall(N, ( member(nested(base(Q, [R])), Ms), memberchk('$after', Q), cpp_self_record(R, N, _) ), Ns1), append(Ns1, Ns0, Ns).
cpp_self_const(static_assert(L1, E, _), L, E, ML) :- ( integer(L1), L1 > 0 -> ML = L1 ; ML = L ).
cpp_self_const(member(T, N, W), L, W, ML) :- W \== none, atom(N), cpp_member_line(L, N, T, ML).
cpp_self_const(nested(base(_, [E])), L, X, L) :- compound(E), ( E = enum(_, Es) ; E = enum_class(_, Es) ), is_list(Es), member(enumerator(_, X), Es).
cpp_self_const('$static_init'(ML, X), _, X, ML).
cpp_self_type_name(typedef(C), C) :- !.
cpp_self_type_name(X, C) :- compound(X), X =.. [K, C, none], memberchk(K, [struct, union]), atom(C).
cpp_self_type_words(typedef(C), C, A) :- !, atomic_list_concat(Ps, '::', C), last(Ps, A).   % the record's own name as the member writes it, a namespace's too
cpp_self_type_words(X, C, A) :- functor(X, K, _), atomic_list_concat([K, ' ', C], A).   % an elaborated name keeps its word, `'struct M''
%% ... AND THROUGH A TYPEDEF OR AN ALIAS OF THE RECORD (1.6.98), the file's, a namespace's or the class's own -- `typedef S T;' then
%% `T s;', `typedef S Me;' in S, `using U = S;' then `U u[2];' --, clang++'s `field has incomplete type 'T' (aka 'S')'; the layout
%% recursed with no end, `resource_error(stack)', and an alias's array built. The typedefs in scope stand in '$cpp_self_tds' as
%% Name-Type pairs, the innermost first
cpp_self_tds_open(Is, P0) :- findall(N-T, ( member(typedef(_, Vs), Is), is_list(Vs), member(var(N, T, _), Vs), atom(N) ), Ls),
    ( nb_current('$cpp_self_tds', P0) -> true ; P0 = [] ), append(Ls, P0, P1), nb_setval('$cpp_self_tds', P1).
cpp_self_alias_of(typedef(TN), Ns, A) :- atom(TN), cpp_self_alias_target(typedef(TN), Ns, 8, C), !, char_code(K, 1), atomic_list_concat([TN, ''' (aka ''', C, K], A).
cpp_self_alias_target(typedef(TN), Ns, D, C) :- D > 0, nb_current('$cpp_self_tds', Ps), memberchk(TN-T0, Ps), compound(T0), T0 = base(_, [Y]),
    ( cpp_self_type_name(Y, C), memberchk(C, Ns) -> true ; D1 is D - 1, cpp_self_alias_target(Y, Ns, D1, C) ).
%% A RECORD DEFINED IN AN OBJECT'S OR A TYPEDEF'S DECLARATION (1.6.92): `struct M { I i; } m;' and `typedef struct { I i; } T;' -- a plain
%% struct, a union, a class with members of its own, an unnamed one -- are asked for their members as a record's own declaration is:
%% an unknown type, an incomplete class, an abstract one. They were not asked, and built
%% A MEMBER'S INITIALIZER THAT DOES NOT FIT ITS AGGREGATE (1.6.214; [dcl.init.aggr]/7, [dcl.init.list]/3): more items than a member array's
%% elements in its default member initializer or a constructor's braces, two for a scalar, and an array given a value of no
%% list are clang++'s errors at the member's line; `struct R { int a[2] = {1, 2, 3}; };' was built and wrote past the array. A list whose braces are
%% elided is not counted, nor one with a designator. The error said, the member stands with no initializer (cpp_dflt_mend/2)
cpp_dflt_member(Ms, L, T, X) :- member(default_init(N, X), Ms), memberchk(member(T, N, _), Ms), memberchk(dmi_line(N, L), Ms), integer(L).
cpp_dflt_member(Ms, L, T, ctor_list(Is)) :- member(ctor(L, _, _, Ins, _), Ms), is_list(Ins), member(init(N, As), Ins), atom(N), is_list(As), memberchk(member(T, N, _), Ms), T = arr(_, _), findall(item([], A), ( member(A0, As), ( A0 = '$braced'(A) -> true ; A = A0 ) ), Is).   % its values name the constructor's parameters: its shape alone is asked
%% ... a member's type by the class that its own class defines, not by the file's of that name (1.6.214; [basic.scope.class]/1): `struct A { struct S { double v; } s{ 1.5 }; };' beside `struct S { int v; };' was
%% `type 'double' cannot be narrowed to 'int''. One with functions of its own, beside another of its name, is not asked
cpp_dflt_typed(Ms, T, T1) :- cpp_typedef_leaf(T, C), member(M, Ms), cpp_nested_name(M, C, D), D \== none, !, ( M = nested(base(_, [S])), cpp_inner_record(base([], [S]), _, _, _, _) -> cpp_dflt_leaf(T, S, T1) ; \+ catch(ccl_tag(C, _), _, fail), \+ catch(cpp_class_l(C, _), _, fail), T1 = T ).
cpp_dflt_typed(Ms, T, T1) :- cpp_typedef_leaf(T, C), append(Ms1, [typedef(_, Vs)|Ms2], Ms), is_list(Vs), member(var(C, U, _), Vs), !, cpp_dflt_type(T, U, T2), append(Ms1, Ms2, Ms3), cpp_dflt_typed(Ms3, T2, T1).   % ... and by its class's own typedef: `typedef Out V; V v = { 0.5 };' beside the file's `typedef In V;'
cpp_dflt_typed(_, T, T).
cpp_dflt_leaf(arr(N, E), S, arr(N, F)) :- !, cpp_dflt_leaf(E, S, F).
cpp_dflt_leaf(base(Q, _), S, base(Q, [S])).
cpp_dflt_type(arr(N, E), U, arr(N, F)) :- !, cpp_dflt_type(E, U, F).
cpp_dflt_type(base(Q, _), U, T) :- cpp_merge_quals(Q, U, T).
cpp_dflt_fault(T, ctor_list(Is), W) :- !, cpp_dflt_shape(T, init(Is), W).
cpp_dflt_fault(T, X, W) :- cpp_dflt_shape(T, X, W), !.
%% ... AND ONE THAT ITS MEMBER'S TYPE DOES NOT TAKE, whether a constructor uses it or not (1.6.214; [class.mem.general]/10): `int *p = 4;' beside
%% `D() : p(nullptr) { }' and `int z = nosuch;' beside `D() : z(1) { }' were built; a value of the program's words alone, none that names a member.
%% A static member's is held to its type as an object's (cpp_static_fits/7), and `Q r{8};' over an aggregate gives its first member the value ([dcl.init.aggr]/4), no conversion to Q
cpp_dflt_fault(T, X0, W) :- \+ cpp_static_type(T, _), ( X0 = init([item([], X)]) -> X \== nullptr ; X = X0 ), nonvar(X), cpp_rc_free_names(X, Ns, []),
    (   member(N, Ns), \+ cpp_rc_known(N) -> \+ ( ck_sub_term(Y, X), compound(Y), functor(Y, F, _), atom(F), F \== [], sub_atom(F, 0, _, _, lambda) ), W = undeclared_use(N)
    ;   Ns == [], cpp_dflt_plain(X), \+ cpp_has_auto(T), catch(( cpp_type(T, T1), \+ cpp_null_to_pointer(T1, X), ( X0 = init(_) -> cpp_braced_scalar_type(T1), ccl_resolve_type(T1, R1), \+ cpp_enum_place(R1, _) ; true ), cpp_unevaluated(cpp_expr(none, X, X1)),   % (a record's braces give its first member, `Z z{1};', and an enumeration's a value of its own type, `C q{5};')
        ( cpp_record_scalar(T1, X, X1, W) -> true ; cpp_int_ptr_words(member_init, T1, X1, W) ) ), _, fail) ), !.   % (`Q r{8};' is an aggregate's item, 1.6.219)
cpp_dflt_fault(T, X, W) :- X = init([_|_]), nb_getval('$cpp_in_lib', no), \+ cpp_has_auto(T), \+ ( ck_sub_term(B, T), compound(B), B = base(Q, _), is_list(Q), memberchk(static, Q) ), \+ ( catch(cpp_class_of_type(T, C), _, fail), cpp_has_ctors(C), \+ cpp_aggregate_class(C) ), cpp_rc_free_names(X, [], []), catch(cpp_narrows(T, X, 0, _, W, _, _), _, fail), W \== elided, !.   % ... nor one that narrows ([dcl.init.list]/7)
cpp_dflt_fault(T, X, W) :- ( T = ref(_, _) ; T = rref(_, _) ), \+ cpp_has_auto(T), nb_getval('$cpp_in_lib', no), cpp_rc_free_names(X, [], []), cpp_dflt_plain(X), nb_setval('$ir_fail_note', none), catch(( cpp_ref_init_check(T, X), fail ), error(not_lowered(W), _), true), nb_current('$ir_fail_note', none), !.   % ... nor a reference's that binds none (1.6.219): `int &q = 5;' lost the class, and each other fault of it
cpp_dflt_shape(T, X, W) :- catch(ccl_resolve_type(T, R), _, fail), cpp_dflt_fault_(R, X, W), !.
cpp_dflt_fault_(arr(NE, E), init(Is), W) :- !, is_list(Is), \+ ( member(item(D, _), Is), D \== [] ), Is \= [item([], str(_))], ( length(Is, N), cpp_dflt_whole(E, Is), catch(ccl_const_eval(NE, K), _, fail), integer(K), N > K -> W = said(['excess elements in array initializer']) ; member(item(_, V), Is), V = init(_), cpp_dflt_shape(E, V, W) ).
cpp_dflt_fault_(arr(_, E), X, said([W])) :- !, compound(X), functor(X, F, _), memberchk(F, [int, float, chr, id, bin, neg, uint, long, ulong, member, index, addr, deref]), ( catch(ccl_resolve_type(E, base(_, [char])), _, fail) -> W = 'array initializer must be an initializer list or string literal' ; W = 'array initializer must be an initializer list' ).
cpp_dflt_fault_(R, init([_, _|_]), said(['excess elements in scalar initializer'])) :- ( R = ptr(_, _) -> true ; ccl_is_arith(R) ).
cpp_dflt_plain(X) :- X == nullptr, !.
cpp_dflt_plain(X) :- compound(X), ( functor(X, F, 1), memberchk(F, [int, uint, long, ulong, float, chr, bool, str]) -> true ; X = bin(_, A, B) -> cpp_dflt_plain(A), cpp_dflt_plain(B) ; X = cond(A, B, C) -> cpp_dflt_plain(A), cpp_dflt_plain(B), cpp_dflt_plain(C) ; X =.. [F, A], memberchk(F, [neg, pos, not, bitnot]), cpp_dflt_plain(A) ).
cpp_dflt_mend(I, I1) :- ( I = declare(L, B), I1 = declare(L, B1) ; I = declaration(L, Sto, B, Vs), I1 = declaration(L, Sto, B1, Vs) ), B = base(Q, [class(K, N, Bs, Ms)]), is_list(Ms),
    findall(T-X, ( cpp_dflt_member(Ms, _, T, X), cpp_dflt_typed(Ms, T, T1), cpp_dflt_gone(T1, X) ), Fs), Fs \== [], !, B1 = base(Q, [class(K, N, Bs, Ms1)]), cpp_dflt_drop(Ms, Ms, Fs, Ms1),
    ( catch(cpp_class_item_name(N, C), _, fail), retract('$cpp_cls'(C, cls(P1, Data, P3, P4, Ds, P6))) -> ( retract('$cpp_clsl'(C, _)) -> true ; true ), findall(DN-DY, ( member(DN-DX, Ds), ( member(member(_, DN, _), Data), member(_-DX1, Fs), DX1 == DX -> DY = '$dflt_none' ; DY = DX ) ), Ds1), cpp_class_put(C, cls(P1, Data, P3, P4, Ds1, P6)) ; true ).
cpp_dflt_mend(I, I).
cpp_dflt_gone(T, X) :- ( cpp_dflt_fault(T, X, _) -> true ; catch('$cpp_dflt_bad'(X1), _, fail), X1 == X ), !.
%% (the class keeps the mark '$dflt_none' for it, which says that the member has an initializer, 1.6.219: `W() : a(1) {}' of `X x = X();', whose default constructor is deleted, and an object of the class were each a second error, `default constructed
%% field 'x' declared here'. No constructor and no list makes the member, cpp_member_inits/6, cpp_agg_no_item/7)
%% ... a scalar's braced value that narrows is its value with no braces from there on (1.6.214): the error is said once, at the member, and each constructor's conversion has its warning
cpp_dflt_unbrace(I, I1) :- ( I = declare(L, B), I1 = declare(L, B1) ; I = declaration(L, Sto, B, Vs), I1 = declaration(L, Sto, B1, Vs) ), B = base(Q, [class(K, N, Bs, Ms)]), is_list(Ms),
    findall(M-V, ( member(default_init(M, X), Ms), X = init([item([], V)]), V \= init(_), memberchk(member(T, M, _), Ms), catch(cpp_braced_scalar_type(T), _, fail), catch(( cpp_narrow_list(T, X), fail ), _, true) ), Fs), Fs \== [], !, B1 = base(Q, [class(K, N, Bs, Ms1)]),
    findall(D, ( member(D0, Ms), ( D0 = default_init(M1, _), member(M1-V1, Fs) -> D = default_init(M1, V1) ; D = D0 ) ), Ms1),
    ( catch(cpp_class_item_name(N, C), _, fail), retract('$cpp_cls'(C, cls(P1, Data, P3, P4, Ds, P6))) -> ( retract('$cpp_clsl'(C, _)) -> true ; true ), findall(D, ( member(D0, Ds), ( D0 = M2-_, member(M2-V2, Fs) -> D = M2-V2 ; D = D0 ) ), Ds1), cpp_class_put(C, cls(P1, Data, P3, P4, Ds1, P6)) ; true ).
cpp_dflt_unbrace(I, I).
cpp_dflt_drop([], _, _, []).
cpp_dflt_drop([default_init(N, X)|Ms], All, Fs, Ns) :- memberchk(member(T, N, _), All), member(T1-X1, Fs), T1 == T, X1 == X, !, cpp_dflt_drop(Ms, All, Fs, Ns).
cpp_dflt_drop([M|Ms], All, Fs, [M1|Ns]) :- ( M = ctor(L, E, Ps, Ins, S), is_list(Ins) -> findall(In, ( member(In, Ins), \+ ( In = init(N, As), is_list(As), memberchk(member(T, N, _), All), findall(item([], A), ( member(A0, As), ( A0 = '$braced'(A) -> true ; A = A0 ) ), Is), member(T1-X1, Fs), T1 == T, X1 == ctor_list(Is) ) ), Ins1), M1 = ctor(L, E, Ps, Ins1, S) ; M1 = M ), cpp_dflt_drop(Ms, All, Fs, Ns).
%% ... each item its element's whole: a list, or a scalar's value
cpp_dflt_whole(E, Is) :- \+ ( member(item(_, V), Is), V \= init(_), \+ ( catch(ccl_resolve_type(E, R), _, fail), ( R = ptr(_, _) -> true ; ccl_is_arith(R) ) ) ).
cpp_decl_record_members(base(_, [R]), Ms) :- compound(R), ( R = struct(_, Ms) ; R = union(_, Ms) ; R = class(_, _, _, Ms) ), is_list(Ms), !.
cpp_decl_record_checks(L, Ms) :- cpp_unknown_members_check(L, Ms), cpp_incomplete_members_check(L, none, Ms), cpp_abstract_members_check(L, none, Ms).
%% ... EACH MEMBER'S FAULT OF ITS TYPE, A CLASS THAT IS NOT COMPLETE OR AN ABSTRACT ONE (1.6.214; [class.mem]/7, [class.abstract]/3): the record is one all the same, as clang++ has it, whose
%% member is an int to the words after it -- `struct M { int a; I i; } m;' said `variable has incomplete type 'struct M'' too, the refused record none. cpp_record_faults(+L, +R, +Ms, -Fs):
%% each f(Line, Word, Note, Member)
cpp_record_faults(L, R, Ms, Fs) :- nb_getval('$cpp_in_lib', no), findall(F, cpp_record_fault(L, R, Ms, F), Fs).
cpp_record_fault(L, R, Ms, F) :- ( cpp_member_fault(L, R, Ms, _, _, _) -> findall(f(ML, W, Nt, M), ( member(M, Ms), nonvar(M), M = member(_, _, _), findall(X, ( member(X, Ms), ( X \= member(_, _, _) ; X == M ) ), Ms1), cpp_member_fault(L, R, Ms1, ML, W, Nt) ), Fs) ; Fs = [] ), member(F, Fs).
cpp_record_fault(L, R, Ms, F) :- append(Pre, [M|Post], Ms), nonvar(M), ( M = member(T, _, _) ; M = nested(T) ), cpp_inner_record(T, _, _, _, Ms1),
    ( cpp_record_fault(L, R, Ms1, F), \+ ( F = f(_, _, _, member(MT, _, _)), cpp_typedef_leaf(MT, C), cpp_nests_class(Pre, C), \+ cpp_nests_early(Pre, C) )
    ; member(M1, Ms1), M1 = member(MT, N, _), atom(N), cpp_typedef_leaf(MT, C), cpp_nests_early(Pre, C), member(X, Post), cpp_nested_name(X, C, D), D \== none, !, cpp_member_line(L, N, MT, ML), F = f(ML, incomplete_field(C), none, M1) ).   % ... a plain record's that it holds, `struct K { union { int a; I i; }; };'
%% (the holder's names are the inner record's too, the classes that it nests before it and those of its bases: `struct D : Base<char> { struct N { Item i; }; };')
%% ... one type as the program wrote it and as the class's registry has it, `A' and `Shp.A'
cpp_same_written(T1, T) :- ( T1 =@= T -> true ; cpp_typedef_leaf(T1, C), cpp_typedef_leaf(T, D), atom_concat('.', C, S), sub_atom(D, _, _, 0, S) ).
cpp_typedef_leaf(T, C) :- compound(T), ( T = arr(_, E) -> cpp_typedef_leaf(E, C) ; T = base(Q, [S]), ( S = typedef(C) ; S = struct(C, none) ; S = union(C, none) ), atom(C), \+ memberchk(static, Q) ), !.
%% ... one that they declare and do not define yet, `class In; struct U { In v; }; class In { ... };'
cpp_nests_early(Ms, C) :- once(( member(M, Ms), cpp_nested_name(M, C, none) )), \+ ( member(M1, Ms), cpp_nested_name(M1, C, D), D \== none ).
cpp_inner_record(base(Q, [S]), Q, F, N, Ms) :- compound(S), S =.. [F, N, Ms], memberchk(F, [struct, union]), is_list(Ms).
cpp_member_fault(L, R, Ms, ML, W, Nt) :- ( nb_current('$ir_fail_note', Nt0) -> true ; Nt0 = none ), nb_setval('$ir_fail_note', none),
    ( catch(( cpp_incomplete_members_check(L, R, Ms), cpp_abstract_members_check(L, R, Ms) ), error(not_lowered(W0), where(_, line(L0))), true) -> true ; true ), nb_getval('$ir_fail_note', Nt1), nb_setval('$ir_fail_note', Nt0), nonvar(W0), W = W0, ML = L0, Nt = Nt1.
cpp_record_mended(Fs, Ms0, Ms) :- findall(M, ( member(M0, Ms0), ( nonvar(M0), M0 = member(T, N, D), member(f(_, _, _, member(T1, N1, _)), Fs), N1 == N, cpp_same_written(T1, T) -> M = member(base([], [int]), N, D) ; nonvar(M0), ( M0 = member(T, N, D), M = member(T2, N, D) ; M0 = nested(T), M = nested(T2) ), cpp_inner_record(T, Q, F, N2, Ms1) -> cpp_record_mended(Fs, Ms1, Ms2), S =.. [F, N2, Ms2], T2 = base(Q, [S]) ; M = M0 ) ), Ms).
cpp_nests_class(Ms, C) :- member(M, Ms), ( M = nested(base(_, [X])) ; M = typedef(_, [var(_, T, _)|_]), cpp_typedef_base(T, X) ), compound(X), ( X = class(_, C0, _, _) ; X =.. [K, C0|_], memberchk(K, [struct, union, class]) ), C0 == C, !.
%% ... one that the class's typedef defines, `typedef struct M { int a; } M; M m;' (1.6.214: `field has incomplete type 'M'')
cpp_typedef_base(base(_, [X]), X) :- !, compound(X), X =.. [_|As], last(As, Ms), is_list(Ms).
cpp_typedef_base(T, X) :- compound(T), ( T = ptr(_, E) ; T = arr(_, E) ), !, cpp_typedef_base(E, X).
%% the line of a member that the reader noted, the first at the record's line or after it; else the record's
cpp_member_line(L, N, T, ML) :- nb_current('$ccl_mlines', Ls), integer(L), findall(X, ( member(m(N, T0, X), Ls), T0 =@= T, X >= L ), Xs), Xs \== [], !, min_list(Xs, ML).
cpp_member_line(L, _, _, L).
%% A CLASS'S BASES' AND MEMBERS' SPECIFIERS (1.6.77; [class.final]/1, [class.static.mfct]/2, [dcl.fct.spec]/2-/3,
%% [class.virtual]/5-/6, [class.abstract]/2, [dcl.stc]/10, [class.ctor.general]/6, [class.dtor]/14), in the program's code,
%% clang++'s words at the first fault by its line: a base marked `final', `base 'B' is marked 'final''; a static member
%% function's `const' and `virtual'; `explicit' on what is no constructor or conversion; a pure or an `override' member that
%% is not virtual, nor a base's virtual of its name; `virtual ... override' that overrides nothing; `final' on what is not
%% virtual; a declaration of a name that a base declared `final'; a `mutable' const member, at its initializer's line where
%% it has one, else the class's; a value returned from a constructor or a destructor. Each built
cpp_member_specs_check(L, C0, Bs, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), is_list(Bs), ( catch(cpp_class_item_name(C0, C), _, fail) -> true ; C = C0 ),
    findall(Lx-(W-Nt), ( cpp_member_spec_fault(L, C, Bs, Ms, Lx, W), \+ cpp_spec_said(Lx, W), ( W = overrides_final(M), cpp_final_at(Bs, M, Lf) -> Nt = gnotes([n(line(Lf), ['overridden virtual function is here'])]) ; Nt = none ) ; cpp_class_fault(L, C, Bs, Ms, Lx, W, Nt) ), Fs0), Fs0 \== [], !, keysort(Fs0, Fs), cpp_rc_softs(Fs).
cpp_member_specs_check(_, _, _, _).
cpp_final_at(Bs, M, L) :- '$cpp_final_fn'(A, M), member(base(_, B0), Bs), atom(B0), cpp_base_key(B0, B), cpp_derives(B, A), \+ cpp_lib_class(A), cpp_class(A, cls(_, _, Ms, _, _, _)), member(method(L, Sp, _, M, _, _, _), Ms), memberchk(final, Sp), integer(L), L > 0, !.
cpp_tmpl_params(TPs, Ps) :- findall(P, ( member(TP, TPs), compound(TP), arg(2, TP, P), atom(P) ), Ps).
cpp_tmpl_mentions(X, Ps) :- ck_sub_term(Y, X), atom(Y), memberchk(Y, Ps), !.
cpp_override_word(W0) :- ( W0 = with_notes(W, _) -> true ; W = W0 ), ( atom(W) -> memberchk(W, [override_nonvirtual, override_hides, final_nonvirtual]) ; functor(W, F, _), memberchk(F, [override_none, override_hides]) ), !.
%% ... an instance's, without those that its template said
cpp_spec_said(L, W) :- nb_current('$cpp_ci', Cs), Cs = [_|_], nb_current('$cpp_tspecs', Ls), memberchk(L, Ls), cpp_override_word(W).
%% A DIRECT BASE WRITTEN TWICE, AND ONE THAT NO CONVERSION REACHES (1.6.196; [class.mi]/3, [class.member.lookup]; clang's
%% AttachBaseSpecifiers): `struct B : A, A {}', by a typedef's name too and beside a virtual one, is `base class 'A' specified more than once as
%% a direct base class', which built; a direct base that is an indirect one as well, over two objects of it, is the warning `direct base 'A' is
%% inaccessible due to ambiguity:' with each path to it, a line a path. Each class's direct bases are kept, '$cpp_dbs'(Class, Bases)
cpp_bases_check(L, K, C0, Bs) :- nb_getval('$cpp_in_lib', no), is_list(Bs), Bs \== [], findall(b(V, B), ( member(base(S, B0), Bs), ( catch(cpp_base_key(B0, B1), _, fail) -> true ; B1 = B0 ), ( catch(cpp_base_name(B1, B2), _, fail) -> true ; B2 = B1 ), cpp_base_scoped(B2, B), ( S = virtual(_) -> V = yes ; V = no ) ), Ds), !,
    ( catch(cpp_class_item_name(C0, C), _, fail) -> true ; C = C0 ), ( catch('$cpp_dbs'(C, _), _, fail) -> true ; assertz('$cpp_dbs'(C, Ds)) ),
    ( append(_, [b(_, B2)|Rest], Ds), member(b(_, B3), Rest), B3 == B2 -> cpp_refuse(L, base_twice(B2)) ; true ),
    forall(( member(b(_, A), Ds), atom(A) ), ( cpp_base_paths(Ds, A, Ps, Subs), length(Ps, NP), NP > 1, length(Subs, NS), NS > 1 -> cpp_at_line(L, cpp_warn(base_inaccessible(K, C, A, Ps))) ; true )).
cpp_bases_check(_, _, _, _).
%% ... a base by its namespace's path, `struct D : n::R1, n::B' (1.6.214)
cpp_base_scoped(K, B) :- atom(K), \+ catch('$cpp_dbs'(K, _), _, fail), \+ catch(cpp_class_l(K, _), _, fail), atomic_list_concat([_, S|Ss], '.', K), last([S|Ss], B), catch(cpp_class_l(B, _), _, fail), !.
cpp_base_scoped(B, B).
%% each path to A as clang records them, a virtual base on the way walked once, and the objects of A that they reach
cpp_base_paths(Ds, A, Ps, Subs) :- cpp_base_walk(Ds, A, [], [], _, Ps0), findall(P, member(p(P, _), Ps0), Ps), findall(S, member(p(_, S), Ps0), Ss0), sort(Ss0, Subs).
cpp_base_walk([], _, _, Vs, Vs, []).
cpp_base_walk([b(V, B)|Ds], A, Pre, Vs0, Vs, Ps) :- append(Pre, [b(V, B)], P1),
    (   B == A -> cpp_base_subobject(P1, S), findall(X, member(b(_, X), P1), Xs), Ps = [p(Xs, S)|Ps1], Vs1 = Vs0
    ;   V == yes, memberchk(B, Vs0) -> Ps = Ps1, Vs1 = Vs0
    ;   ( V == yes -> Vs2 = [B|Vs0] ; Vs2 = Vs0 ), ( catch('$cpp_dbs'(B, Bs), _, fail) -> cpp_base_walk(Bs, A, P1, Vs2, Vs1, Ps0) ; Ps0 = [], Vs1 = Vs2 ), append(Ps0, Ps1, Ps) ),
    cpp_base_walk(Ds, A, Pre, Vs1, Vs, Ps1).
%% the object that a path reaches: from its last virtual base on
cpp_base_subobject(P, S) :- ( append(Pre, [b(yes, B)|Post], P), \+ memberchk(b(yes, _), Post) -> S = v(B, Post), Pre = Pre ; S = n(P) ).
cpp_member_spec_fault(L0, C, Bs, _, L, final_base(B)) :- member(base(_, B0), Bs), ( atom(B0) -> cpp_base_key(B0, B) ; cpp_base_known(B0, B) ), '$cpp_final'(B), ( atom(C), cpp_enclosing(C, _), nb_getval('$ccl_src_file', F), integer(L0), L0 < 67108864, catch(dr_note_place(class(C), F, L1), _, fail) -> L = L1 ; L = L0 ).   % (a nested class's own line)
cpp_member_spec_fault(L, _, Bs, _, L, W) :- member(base(_, B0), Bs), atom(B0), T = base([], [typedef(B0)]),   % a base that ends in a flexible array, and a union, of a class with members of its own and of an instance (1.6.214; the others are the read's, ccl_base_unfit/2)
    ( ccl_mf_vs(T) -> cpp_base_key(B0, B), W = base_flexible(B) ; catch(ccl_resolve_type(T, base(_, [R])), _, fail), ( R = union(_, _) ; R = class(union, _, _, _) ) -> W = base_union ).
cpp_member_spec_fault(_, _, Bs, Ms, Lm, W) :- member(method(Lm, Sp, _, M, _, _, Body), Ms), atom(M), integer(Lm), cpp_method_spec_fault(Bs, Sp, M, Body, W).
cpp_member_spec_fault(_, C, Bs, Ms, Lm, pure_nonvirtual(M)) :- member(dtor(Lm, Sp, pure), Ms), integer(Lm), is_list(Sp), \+ memberchk(virtual, Sp), \+ cpp_base_virtual(Bs, '$dtor'), cpp_class_bare_name(C, C1), atom_concat('~', C1, M).
cpp_member_spec_fault(_, C, Bs, Ms, Lm, W) :- member(dtor(Lm, Sp, _), Ms), integer(Lm), is_list(Sp), \+ cpp_base_virtual(Bs, '$dtor'),   % ... a destructor's (1.6.214)
    ( memberchk(override, Sp) -> ( memberchk(virtual, Sp) -> dr_class_plain(C, C1), atom_concat('~', C1, M), W = override_none(M) ; W = override_nonvirtual ) ; memberchk(final, Sp), \+ memberchk(virtual, Sp), W = final_nonvirtual ).
cpp_member_spec_fault(_, C, Bs, Ms, Lm, W) :- member(method(Lm, Sp, Ret, M, Ps, V, _), Ms), atom(M), integer(Lm), memberchk(override, Sp), cpp_base_virtual(Bs, M), cpp_with_bases(C, Bs, cpp_override_hides(C, Bs, M, Sp, V, Ps)),
    ( memberchk(virtual, Sp) -> W = override_none(M) ; ( catch(cpp_hides_notes(C, Bs, M, sig(C, Ps, Sp, Ret), Ns), _, fail) -> true ; Ns = [] ), ( Ns = [_, _|_] -> W0 = override_hides(s) ; W0 = override_hides ), cpp_noted(W0, Ns, W) ).
cpp_member_spec_fault(_, C, Bs, Ms, Lm, W) :- member(method(Lm, Sp, Ret, M, Ps, V, _), Ms), integer(Lm), M \= operator(conv(_)), cpp_covariant_fault(C, Bs, M, Sp, Ret, Ps, V, W).
cpp_member_spec_fault(_, _, _, Ms, Lm, abstract_param(C)) :- member(method(Lm, _, _, _, Ps, _, Body), Ms), integer(Lm), Body \== none, Body \== pure, is_list(Ps), member(param(T, _), Ps), cpp_abstract_var(T, abstract_var(C)).
cpp_member_spec_fault(L, _, _, Ms, Lx, mutable_const) :- member(mutable(N), Ms), \+ ( nb_current('$ccl_rc_members', Rm), memberchk(N, Rm) ),   % (the read's own error is said, 1.6.207)
    memberchk(member(T, N, _), Ms), compound(T), T = base(Q, _), memberchk(const, Q), ( memberchk(dmi_line(N, Lx), Ms) -> true ; Lx = L ).
cpp_member_spec_fault(_, C, _, Ms, Lr, xtor_returns(K, C)) :- ( member(ctor(_, _, _, _, Body), Ms), K = ctor ; member(dtor(_, _, Body), Ms), K = dtor ), cpp_own_return(Body, return(Lr, E)), integer(Lr), E \== none, E \= init(_).
cpp_member_spec_fault(_, C, _, Ms, Lr, xtor_list(K, C)) :- ( member(ctor(_, _, _, _, Body), Ms), K = 'constructor \'' ; member(dtor(_, _, Body), Ms), K = 'destructor \'~' ), cpp_own_return(Body, return(Lr, E)), integer(Lr), nonvar(E), E = init(_).
%% WHAT A DECLARATION OF THE PROGRAM'S MAY NOT SAY, IN CLANG++'S WORDS (1.6.214): each form was built with no word. The faults of an item are asked before
%% it is desugared, in the program's code alone; under the recovery each is said and the item stands (cpp_rc_softs/1), else the first is its refusal.
%% A using-declaration of a name with no scope ([namespace.udecl]/1), a directive and an alias of no namespace ([namespace.udir]/1, [namespace.alias]/3), an
%% enumeration over no integer ([dcl.enum]/2), a concept below C++20, `explicit' on no member ([dcl.fct.spec]/3), C's `auto' at file scope ([dcl.stc]),
%% an operator of too many operands or of no class's ([over.oper.general]/7, /8), a parameter with no default after one that has ([dcl.fct.default]/4)
%% and a static object after an extern one ([dcl.stc]/5)
cpp_item_check(I) :- nb_getval('$cpp_in_lib', no), cpp_def_scope_fault(I, L, W), !, cpp_refuse(L, W).
cpp_item_check(template(_, TPs, J)) :- TPs \== [], nb_getval('$cpp_in_lib', no), ( J = function(_, _, _, _, _, _, B) ; J = declare(_, base(_, [class(_, _, _, Ms)])), is_list(Ms), member(method(_, _, _, _, _, _, B), Ms) ), compound(B),
    ck_sub_term(D, B), compound(D), D = declaration(_, none, _, _), cpp_vexing_warn(D), fail.
cpp_item_check(I) :- nb_getval('$cpp_in_lib', no), ( cpp_auto_storage(I, La) -> ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', La), cpp_auto_storage_warn, nb_setval('$cpp_line', L0) ; true ), findall(L-(W-Nt), ( cpp_item_fault(I, L, W0, Nt), ( W0 = said(Ps) -> W = fault(Ps) ; W = W0 ) ), Fs0), Fs0 \== [], !, keysort(Fs0, Fs), cpp_rc_softs(Fs).
cpp_item_check(_).
%% ... the line of the name's use, by the requirement that holds it
cpp_self_concept(N, E, L0, L) :- compound(E), ( E = tmpl(N1, _), N1 == N -> L = L0 ; E = at(L1, E1), integer(L1), L1 > 0 -> cpp_self_concept(N, E1, L1, L) ; E =.. [_|As], member(A, As), cpp_self_concept(N, A, L0, L) ), !.
%% THE NAME OF A BASE THAT ANOTHER BASE HOLDS PRIVATELY ([class.access.base]/4, [class.pre]/2; 1.6.294): in `class C : B { int f(A a); };' over a B that derives from A privately, A is the name that A's own
%% class declares in it, which C may not use; `::A' is the file's. Each such use was taken with no word
cpp_hidden_base(C, Bs, D, Q, A) :- findall(B, ( member(base(_, B0), Bs), ( B0 = virtual(B) -> true ; B = B0 ), atom(B) ), Ds), Ds \== [], cpp_hidden_from(Ds, [], D, Q), atomic_list_concat(Ss, '.', Q), last(Ss, A),
    \+ ( member(X, Ds), atomic_list_concat(Xs, '.', X), last(Xs, A) ), \+ ( '$cpp_afriend'(D, Fr), ( Fr == any ; Fr = class(C) ) ), \+ catch(cpp_class_typedef(C, A, _, _), _, fail).
cpp_hidden_from([D0|Ds], Seen, D, Q) :- ( memberchk(D0, Seen) -> cpp_hidden_from(Ds, Seen, D, Q) ; \+ cpp_lib_class(D0), '$cpp_bacc'(D0, Q, private), atom(Q), D = D0 ; findall(Q1, ( '$cpp_bacc'(D0, Q1, Ac), Ac \== private, atom(Q1) ), Qs), append(Ds, Qs, Ds1), cpp_hidden_from(Ds1, [D0|Seen], D, Q) ).
cpp_bare_type_at(M, Q, C, L0, L) :- compound(M), ( M = base(_, [typedef(Q1)]), Q1 == Q -> L = L0
    ;   M = declaration(L1, _, B, Vs), is_list(Vs) -> ( cpp_bare_type_at(B, Q, C, L1, L) ; member(var(_, _, I), Vs), cpp_bare_type_at(I, Q, C, L1, L) )
    ;   M = member(T, N, _), atom(N) -> ( nb_current('$ccl_src_file', F), catch(dr_member_line(F, C, N, L1), _, fail) -> true ; L1 = L0 ), cpp_bare_type_at(T, Q, C, L1, L)
    ;   ( M = struct(C1, Ms) ; M = union(C1, Ms) ; M = class(_, C1, _, Ms) ), atom(C1), is_list(Ms) -> member(X, Ms), cpp_bare_type_at(X, Q, C1, L0, L)
    ;   ( arg(1, M, L1), integer(L1), L1 > 0, functor(M, F, _), ( memberchk(F, [method, ctor, dtor, template]) -> true ; cpp_line_functor(F) ) -> L2 = L1 ; L2 = L0 ), M =.. [_|As], member(X, As), cpp_bare_type_at(X, Q, C, L2, L) ).
%% ... and those of a block's declaration (cpp_stmt/3)
cpp_block_check(S) :- compound(S), functor(S, F, _), memberchk(F, [using, declare, declaration]), nb_getval('$cpp_in_lib', no), !, ( cpp_auto_storage(S, _) -> cpp_auto_storage_warn ; true ), cpp_vexing_warn(S), findall(L-(W-Nt), ( cpp_block_fault(S, L, W0, Nt), ( W0 = said(Ps) -> W = fault(Ps) ; W = W0 ) ), Fs0), ( Fs0 == [] -> true ; keysort(Fs0, [L1-(W1-N1)|_]), nb_setval('$ir_fail_note', N1), cpp_refuse(L1, W1) ).
cpp_block_check(_).
cpp_block_fault(S, L, W, Nt) :- ( S = using(_, _) ; S = declare(_, base(_, [E])), compound(E), ( E = enum_class(_, _) ; E = enum(_, _) ) ; S = declaration(_, K, _, _), memberchk(K, [explicit, mutable, virtual, friend]) ), cpp_item_fault(S, L, W, Nt).
cpp_block_fault(declaration(L, _, _, Vs), L, W, none) :- is_list(Vs), member(var(N, fn(_, Ps, _), _), Vs), is_list(Ps), cpp_params_fault(N, Ps, L, W, none), \+ ( W = said([WM|_]), sub_atom(WM, 0, _, _, 'missing default') ), !.   % a block's prototype's, but the read's word (ccl_scd_dflts/3, 1.6.214)
cpp_block_fault(declare(L, base(_, [class(_, C, Bs, _)])), L1, W, Nt) :- is_list(Bs), Bs \== [], cpp_class_fault_(L, C, Bs, [], L1, W, Nt).   % ... and a class's bases
cpp_block_fault(S, L, incomplete_field(W), none) :- S = declare(_, base(_, [K])), compound(K), memberchk(K, [struct(_, _), union(_, _)]), cpp_item_fault(S, L, incomplete_field(W), none).
cpp_block_fault(S, ML, W, none) :- ( S = declare(_, B) ; S = declaration(_, _, B, _) ), \+ ( B = base(_, [class(_, _, _, _)]), cpp_rc_local_item ), cpp_decl_record_members(B, Ms), cpp_dflt_member(Ms, ML, T0, X), cpp_dflt_typed(Ms, T0, T), cpp_dflt_fault(T, X, W), \+ ( W = undeclared_use(Nu), cpp_tdef_members(Ms, Nus), memberchk(Nu, Nus) ).   % (a class of a block is not registered yet: its own nested class, 1.6.214)
cpp_block_fault(declare(L, base(_, [class(K, C, Bs, Ms)])), Lx, W, Nt) :- is_list(Bs), is_list(Ms), atom(C), member(member(base(Q, _), N, _), Ms), atom(N), is_list(Q), memberchk(static, Q), ( memberchk(dmi_line(N, Lx), Ms) -> true ; Lx = L ), Nt = none, ( nb_current('$cpp_static_said', Ss), memberchk(N, Ss) -> W = undeclared_use('$rc') ; W = said(['static data member \'', N, '\' not allowed in local ', K, ' \'', C, '\'']) ).   % (once, at the definition, where an instance's body has it too, 1.6.214)
%% A BLOCK'S `T x();' DECLARES A FUNCTION (1.6.214; [dcl.ambig.res]/1; clang's -Wvexing-parse): the warning, with the note of what makes it a variable -- the
%% parentheses gone where the class is empty or its default constructor is the user's, else an initializer in their place. None of a void function, an
%% extern one or one with noexcept; a template's is said once, at its definition
cpp_vexing_warn(declaration(L, none, _, Vs)) :- is_list(Vs), \+ cpp_vexing_inst, !, forall(( member(var(N, fn(R, [], false), none), Vs), atom(N), \+ ( nb_current('$cpp_warns', Ws), is_list(Ws), member(w(say(_, ' [-Wvexing-parse]', [n(L, _), of(N)]), _, _), Ws) ), \+ cpp_vexing_void(L, N) ), cpp_vexing_say(L, N, R)).
cpp_vexing_warn(_).
cpp_vexing_inst :- cpp_fsig_now(fsig(_, C, F, _, _, _, _, TA)), ( TA \== none -> true ; atom(F), sub_atom(F, 0, _, _, 'tdef.') -> true ; atom(C), C \== none, '$cpp_inst'(C, _) ), !.
%% ... `T x(void);' declares nothing else, nor does a declarator in parentheses, `T(x());', nor one with a word after its parentheses, `T x() noexcept;': the tree has no word of these, the file's tokens have
cpp_vexing_void(L, N) :- ( ccl_line_plain(L, F, L1) -> true ; nb_current('$ccl_src_file', F), L1 = L ), catch(dr_en_toks(F, Ts), _, fail), append(_, [P, tok(id, N, L2), tok(p, '(', _), T, T2|_], Ts), integer(L2), L2 >= L1, !, ( T = tok(kw, void, _) ; P = tok(p, '(', _) ; T = tok(p, ')', _), \+ ( T2 = tok(p, Pn, _), memberchk(Pn, [';', ',']) ) ), !.
cpp_vexing_say(L, N, R) :- ( catch(ccl_resolve_type(R, R1), _, fail), ( R1 = base(_, [void]) ; R1 = ref(_, _) ; R1 = rref(_, _) ) -> true
    ; ( catch(cpp_vexing_default(R), _, fail) -> H = 'remove parentheses to declare a variable' ; H = 'replace parentheses with an initializer to declare a variable' ),
      ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', L), cpp_warn(say('empty parentheses interpreted as a function declaration', ' [-Wvexing-parse]', [n(L, H), of(N)])), nb_setval('$cpp_line', L0) ).
cpp_vexing_default(R0) :- cpp_type(R0, R), ( cpp_class_of_type(R, C) -> ( cpp_lib_class(C) -> true ; cpp_class(C, cls(B, Data, Ms, _, _, _)), ( B == none, Data == [], \+ cpp_has_table(C) -> true ; member(ctor(_, _, Ps, _, _), Ms), cpp_arity_fits(Ps, 0) ) )
    ; ccl_resolve_type(R, base(_, [struct(T, _)])), ccl_tag(T, []) ), !.
cpp_auto_storage_warn :- cpp_warn(tokw('\'auto\' storage class specifier is not permitted in C++11, and will not be supported in future releases', ' [-Wauto-storage-class]')).
cpp_auto_storage(declaration(L, _, base(_, [auto, S|_]), Vs), L) :- atom(S), Vs \== [].   % C's storage class, and no placeholder ([diff.cpp14.dcl.dcl])
cpp_item_fault(template(_, TPs, declaration(L, _, _, Vs)), L, said(['static data member \'', N, '\' already has an initializer']), gnotes([n(line(ML), ['previous initialization is here'])])) :-   % the same of a class template's (1.6.238)
    is_list(Vs), member(var(scoped(P, N), _, E), Vs), E \== none, atom(N), catch(cpp_mdef_class(P, C, Pat), _, fail), atom(C), is_list(Pat), ( TPs == [] -> true ; cpp_tmpl_params(TPs, Ps), \+ ( member(A, Pat), \+ cpp_tmpl_mentions(A, Ps) ) ),
    catch(cpp_class_template(C, [_|_], declare(_, base(_, [class(_, C, _, Ms)]))), _, fail), is_list(Ms), memberchk(default_init(N, _), Ms), memberchk(dmi_line(N, ML), Ms), integer(ML), ML > 0, \+ ( TPs == [], nb_current('$ccl_inline_ms', Vs1), memberchk(N-ML, Vs1) ), !.
cpp_item_fault(template(_, TPs, I), L, W, Nt) :- TPs \== [], cpp_rc_class_of(I, C, Ms), cpp_static_member_init(Ms, T, N, L), findall(P, ( member(TP, TPs), compound(TP), arg(_, TP, P), atom(P) ), Ps), cpp_tdef_members(Ms, Ns), append(Ps, [C|Ns], Dep), \+ cpp_tdef_dep(T, Dep), catch(cpp_type(T, T1), _, fail), cpp_static_init_word(T1, T, L, W, Nt), catch(cpp_static_written(N, L), _, fail).   % a class template's static data member, at its definition (1.6.214)
cpp_item_fault(template(_, TPs, I), L, W, none) :- TPs \== [], I = declare(_, base(_, [class(_, C, Bs, Ms)])), is_list(Bs), is_list(Ms), cpp_tmpl_params(TPs, Ps), \+ cpp_tmpl_mentions(Bs, Ps),   % A CLASS TEMPLATE WHOSE BASES DEPEND ON NO PARAMETER SAYS ITS MEMBERS' `override' AND `final' FAULTS ITSELF (1.6.214; [temp.res.general]/6): no instance does, and it needs none
    findall(M9, ( member(M9, Ms), ( M9 = method(_, Qs9, _, _, Pz, _, _) ; M9 = dtor(_, Qs9, _), Pz = [] ), is_list(Qs9), once(( member(Q9, [override, final]), memberchk(Q9, Qs9) )), \+ cpp_tmpl_mentions(Pz, Ps) ), Ms9), Ms9 \== [],   % (the members that say so alone, 1.6.294: `static int f(const std::vector<T> &)' of a class template had its parameter's type made over the free T, and a static assertion of the library failed there)
    cpp_member_spec_fault(L, C, Bs, Ms9, L, W), cpp_override_word(W), ( nb_current('$cpp_tspecs', Ls) -> true ; Ls = [] ), nb_setval('$cpp_tspecs', [L|Ls]).
%% ... an explicit specialization of a class, whose data members and their initializers are a class's, not an instance's: said at its lines, whether anything uses it or not (1.6.285; [temp.expl.spec]/5)
cpp_item_fault(template(_, [], declare(L, base(Q, [class(K, T, Bs, Ms)]))), ML, W, Nt) :- T = tmpl(N, _), atom(N), is_list(Ms), memberchk(default_init(_, _), Ms), \+ catch('$cpp_lib'(N), _, fail), ( catch(cpp_type(base([], [typedef(T)]), CT), _, fail) -> true ; catch(cpp_type(base([], [typedef(T)]), CT), _, fail) ), cpp_class_of_type(CT, C),   % (its making says the first of them, and the second ask has the name)
    findall(M, ( member(M, Ms), ( M = member(_, _, _) ; M = default_init(_, _) ; M = dmi_line(_, _) ) ), Ms1), cpp_item_fault(declare(L, base(Q, [class(K, C, Bs, Ms1)])), ML, W, Nt).
%% ... A VALUE PARAMETER IS OF A STRUCTURAL TYPE ([temp.param]/6-/7; 1.6.294; clang's CheckNonTypeTemplateParameterType): a class with a member or a base that is not public, a mutable member, a member of
%% rvalue reference type or of a type that is not structural, one that is not literal, one that is not complete, void and an rvalue reference; each was taken with no word
cpp_item_fault(I, L, W, Nt) :- ( I = template(L, TPs, _) ; I = declare(_, base(_, [class(_, _, _, Ms)])), is_list(Ms), member(template(L, TPs, _), Ms) ), is_list(TPs), member(tparam(K, _, _), TPs), compound(K), cpp_nttp_fault(K, TPs, W, Nt).
%% ... A CONSTRAINED FRIEND THAT A CLASS TEMPLATE DECLARES ONLY ([temp.friend]/9, [dcl.decl.general]/4; 1.6.294): each instance would declare another function; both were taken with no word
cpp_item_fault(template(_, TPs, declare(_, base(_, [class(_, _, _, Ms)]))), L, said([W]), none) :- TPs \== [], is_list(Ms), member(M, Ms),
    (   M = friend(_, [method(L, Qs, _, _, _, _, none)]), is_list(Qs), memberchk(requires(_), Qs) -> W = 'non-template friend declaration with a requires clause must be a definition'
    ;   M = template(_, TPs1, friend(_, [method(L, Qs, _, _, _, _, none)])), is_list(Qs), append(Qs, TPs1, Rs), once(( member(requires(R), Rs), member(tparam(_, P, _), TPs), atom(P), cpp_mentions(R, P) )), W = 'friend declaration with a constraint that depends on an enclosing template parameter must be a definition' ).
cpp_item_fault(using(L, namespace(Q)), L, said(['expected namespace name']), none) :- catch('$cpp_lk_nons'(L, Q), _, fail), !.   % one that its place does not see yet (1.6.299, cpp_lk_no_space/2)
cpp_item_fault(using(L, U), L, said(Ps), none) :- cpp_using_fault(U, Ps).
cpp_item_fault(using(L, U), L, said(['using declaration cannot refer to class member']), Nt) :- cpp_using_member(U, L, Nt).
cpp_item_fault(declaration(L, _, _, Vs), L, said(['static data member \'', N, '\' already has an initializer']), gnotes([n(line(ML), ['previous initialization is here'])])) :- is_list(Vs), member(var(scoped(P, N), _, E), Vs), E \== none, atom(N),
    catch(cpp_scope_class(P, C), _, fail), atom(C), catch('$cpp_dmi_line'(C, N, ML), _, fail), integer(ML), ML > 0, \+ catch('$cpp_sdef_out'(C, N), _, fail), !.   % (an explicit specialization's, whose initializer is this definition's (1.6.288)) `static const int k = 3; };' and `const int A::k = 4;' (1.6.214; [class.static.data]/3)
cpp_item_fault(declaration(L, _, _, [var(scoped(P, M), fn(_, Ps, _), D)]), L, said(['deleted definition must be first declaration']), gnotes([n(line(L0), ['previous declaration is here'])])) :- nonvar(D), ( D == delete ; D = delete(_) ), atom(M), is_list(P),   % (1.6.291)
    catch(cpp_scope_class(P, C), _, fail), atom(C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(method(L0, _, _, M, Qs, _, _), Ms), integer(L0), catch(cpp_fspec_params_match(Ps, Qs), _, fail), !.
%% ... AN EXPLICIT INSTANTIATION OF A TEMPLATE'S BARE NAME AND OF A CLASS THAT IS NO TEMPLATE'S ([temp.explicit]/3; 1.6.291)
cpp_item_fault(I, L, said(Ws), gnotes([n(line(L0), [Nt])])) :- ( I = extern_template(_, D) ; I = explicit_instantiation(_, D) ), D = declare(L, base(_, [S])), compound(S), ( S = class(K, N, _, none) ; S = struct(N, none), K = struct ; S = union(N, none), K = union ), atom(N), \+ catch('$cpp_lib'(N), _, fail),
    (   catch(cpp_class_template(N, [_|_], declare(L0, _)), _, fail) -> Ws = ['template \'', N, '\' cannot be referenced with the \'', K, '\' specifier'], Nt = 'declared here'
    ;   ( catch('$cpp_cls_line'(N, L0), _, fail) -> true ; nb_current('$ccl_src_file', F), dr_note_place(class(N), F, L0) ), Ws = ['explicit instantiation of non-templated type \'', N, '\''], Nt = 'non-templated declaration is here' ), integer(L0), !.
cpp_item_fault(I, L, said(['\'main\' cannot be a template']), none) :- \+ nb_current('$cpp_ns_at', [_|_]), I = template(_, [_|_], I1), ( I1 = function(L, _, _, main, _, _, _) ; I1 = declaration(L, _, _, Vs), member(var(main, _, _), Vs) ).   % the program's entry, no namespace's (1.6.214; ir_main_check/5 has the others)
cpp_item_fault(declare(L, base(_, [E])), L, said(['non-integral type \'', S, '\' is an invalid underlying type']), none) :- compound(E), ( E = enum_class(_, Es) ; E = enum(_, Es) ), is_list(Es), memberchk(enum_base(B), Es), catch(ccl_resolve_type(B, R), _, fail), ( ccl_is_float(R) ; R = ptr(_, _) ), !, ir_type_aka(B, S).
cpp_item_fault(declare(L, base(_, [E])), ML, incomplete_field(S), none) :- compound(E), ( E = struct(_, Ms) ; E = union(_, Ms) ; E = class(_, _, _, Ms) ), is_list(Ms), member(member(T, N, _), Ms), atom(N), ( T = arr(_, T1) -> true ; T1 = T ), T1 = base(Q, [K]), \+ memberchk(static, Q), ( K = struct(C, none), P = 'struct ' ; K = union(C, none), P = 'union ' ), atom(C), \+ cpp_nests_class(Ms, C), catch(ir_cpp_incomplete_name(C), _, fail), !,
    atom_concat(P, C, S), cpp_member_line(L, N, T, ML).   % a member of an elaborated type's name, `struct I i;'
cpp_item_fault(declaration(L, _, B, _), ML, W, none) :- B = base(_, [K]), compound(K), memberchk(K, [struct(_, _), union(_, _), class(_, _, _, _)]), cpp_item_fault(declare(L, B), ML, W, none), W = incomplete_field(_).
cpp_item_fault(I, ML, W, none) :- ( I = declare(_, B) ; I = declaration(_, _, B, _) ), cpp_decl_record_members(B, Ms), cpp_dflt_member(Ms, ML, T0, X), cpp_dflt_typed(Ms, T0, T), cpp_dflt_fault(T, X, W).
%% ... a member's default initializer that is at fault whatever the member is, said once and by no constructor (1.6.214; [class.mem.general]/10): no function is around it, but it has a `this'
cpp_item_fault(I, ML, W, none) :- ( I = declare(_, B) ; I = declaration(_, _, B, _) ), B = base(_, [class(_, Cn, _, Ms)]), is_list(Ms), catch(cpp_class_item_name(Cn, C), _, fail), \+ cpp_dflt_instance(C), member(default_init(N, X), Ms), memberchk(dmi_line(N, ML), Ms), integer(ML), compound(X), X \= init(_), memberchk(member(T, N, _), Ms), \+ cpp_static_type(T, _), \+ cpp_dflt_fault(T, X, _),
    \+ ( functor(X, K, 1), memberchk(K, [int, uint, long, ulong, float, chr, str]) ; ck_sub_term(Y, X), compound(Y), functor(Y, F, _), ( sub_atom(F, 0, _, _, lambda) ; F == stmt_expr ) ),
    \+ ( cpp_rc_free_names(X, Ns, []), member(X1, Ns), \+ cpp_rc_known(X1) ), cpp_init_own(C, ML, N-X, W), cpp_dflt_bad_note(X).
%% ... and one that does not make its member, a class's with constructors, as a declaration of the member's type with that initializer in the class's words (1.6.284; [class.mem.general]/10): `struct O { Ex v{};
%% O(int t) : v(t) { } };' over an Ex with no default constructor was taken with no word, since each constructor gives v its value
cpp_item_fault(I, ML, W, Nt) :- ( I = declare(_, B) ; I = declaration(_, _, B, _) ), B = base(_, [class(_, Cn, _, Ms)]), is_list(Ms), catch(cpp_class_item_name(Cn, C), _, fail), \+ cpp_dflt_instance(C), member(default_init(N, X), Ms), compound(X), memberchk(dmi_line(N, ML), Ms), integer(ML), memberchk(member(T, N, _), Ms),
    \+ cpp_static_type(T, _), catch(cpp_rec_tag(T, TC), _, fail), \+ cpp_lib_class(TC), catch(cpp_has_ctors(TC), _, fail), \+ catch(cpp_aggregate_class(TC), _, fail), \+ ( ck_sub_term(Y, X), compound(Y), functor(Y, F, _), ( sub_atom(F, 0, _, _, lambda) ; F == stmt_expr ) ),
    \+ ( cpp_rc_free_names(X, Ns, []), member(X1, Ns), \+ cpp_rc_known(X1) ), \+ ( X \= init(_), cpp_init_own(C, ML, N-X, _) ), nb_setval('$ir_fail_note', none),
    catch(( \+ \+ cpp_unevaluated(( nb_setval('$cpp_uneval', no), cpp_in_class(C, cpp_with_fsig(none, cpp_with_this(C, cpp_stmts(C, [declaration(ML, none, T, [var(N, T, X)])], _)))) )), fail ), error(not_lowered(W), _), true), nb_current('$ir_fail_note', Nt), cpp_dflt_bad_note(X).
cpp_item_fault(I, ML, W, Nt) :- ( I = declare(_, B) ; I = declaration(_, _, B, _) ), cpp_decl_record_members(B, Ms), member(default_init(N, X), Ms), X = init(_), memberchk(member(T, N, _), Ms), ( T = arr(_, _) -> true ; catch(cpp_braced_scalar_type(T), _, fail) ), \+ ( ck_sub_term(Bq, T), compound(Bq), Bq = base(Q, _), is_list(Q), memberchk(static, Q) ), memberchk(dmi_line(N, ML), Ms), \+ cpp_dflt_fault(T, X, _),   % ... nor narrows, a static one judged where it is declared (1.6.214, cpp_static_narrow/4)
    nb_setval('$ir_fail_note', none), catch(( cpp_at_line(ML, cpp_narrow_list(T, X)), fail ), error(not_lowered(W), _), true), W \= template_without_body(_), nb_current('$ir_fail_note', Nt).   % (`Bx<int> a[2] = {{1}, {2}};' of the class's own template was refused by that word, 1.6.219)
cpp_item_fault(concept(L, _, _), L, said(['unknown type name \'concept\'']), none) :- \+ ccl_std_at_least(20).
%% ... A CONCEPT THAT ITS OWN DEFINITION NAMES (1.6.285; [temp.concept]/4: its name is declared before the constraint): `template <class T> concept C = C<T *>;' was evaluated without end
cpp_item_fault(template(_, _, concept(L, N, E)), L1, said(['a concept definition cannot refer to itself']), gnotes([n(line(L), ['declared here'])])) :- ccl_std_at_least(20), cpp_self_concept(N, E, L, L1).
cpp_item_fault(declaration(L, K, _, _), L, said([W]), none) :- memberchk(K-W, [mutable-'\'mutable\' can only be applied to member variables', virtual-'\'virtual\' can only appear on non-static member functions']).   % (1.6.214)
cpp_item_fault(I, L, said(Ws), none) :- ( I = function(L, _, _, N, Ps, _, _) ; I = declaration(L, _, _, Vs), member(var(N, fn(_, Ps, _), _), Vs) ; I = template(_, TPs, J), TPs \== [], ( J = function(L, _, _, N, Ps, _, _) ; J = declaration(L, _, _, [var(N, fn(_, Ps, _), _)]) ) ), atom(N), is_list(Ps), cpp_default_missing(Ps, Ws), \+ cpp_default_given(N, Ps).   % (a member's and an operator's form are the read's, ccl_cr_member_form/2)
cpp_item_fault(declaration(L, _, base(_, Sp), [var(_, T, _)|_]), L, said(['illegal storage class on file-scoped variable']), none) :- \+ T = fn(_, _, _), Sp = [auto, S|_], atom(S).
cpp_item_fault(I, L, said(['static declaration of \'', N, '\' follows non-static declaration']), gnotes([n(line(L0), ['previous declaration is here'])])) :- \+ I = declaration(_, _, _, [var(_, _, '$bind_at'(_, _, _, _))]), cpp_item_declares(I, L, static, N, K, _), atom(N), cpp_decl_seen(d(N, K, S0, L0, _)), S0 \== static, !.
cpp_item_fault(I, L, said(['redefinition of default argument']), gnotes([n(line(L0), ['previous definition is here'])])) :- cpp_item_declares(I, L, _, N, K, Ds), member(X, Ds), cpp_decl_seen(d(N, K, _, L0, Ds0)), memberchk(X, Ds0), !.
%% ... AN EXPLICIT SPECIALIZATION AFTER ITS INSTANCE IS MADE, A SECOND ONE AND A SECOND EXPLICIT INSTANTIATION (1.6.214; [temp.expl.spec]/7, [basic.def.odr], [temp.explicit]/5): each built
%% with no word, `int k = f(1); template <> int f<int>(int a) { return 2; }' with the specialization's body. The instance is found by what its explicit instantiation or its first use made
cpp_item_fault(I, L, said(Ps), gnotes([n(line(L0), [Nt])])) :- cpp_spec_key(I, L, K, D), cpp_spec_order(K, D, L, Ps, L0, Nt), !.
%% ... AN EXPLICIT SPECIALIZATION THAT IS NONE OF ITS TEMPLATE'S ([temp.expl.spec]/1, /4): `template<> int tf<int>(float);' over `T tf(T)', whose parameters or result are
%% not the template's with the arguments, and one of a name that is no template
cpp_item_fault(template(L, [], I), L, said(['no function template matches function template specialization \'', N, '\'']), Nt) :- ( I = declaration(_, _, _, [var(N0, fn(R, Ps, V), _)]) ; I = function(_, _, R, N0, Ps, V, _) ), ( N0 = tmpl(N, As) -> true ; N = N0, As = [] ), atom(N), is_list(Ps), \+ catch('$cpp_lib'(N), _, fail),
    findall(t(TPs, L1, R1, Ps1, V1), ( catch('$cpp_tmpl'(N, TPs, I0), _, fail), cpp_fn_item(I0, function(L1, _, R1, _, Ps1, V1, _)) ), Ts),
    ( Ts == [] -> \+ catch(cpp_template(N, _, _), _, fail), Nt = none ; Ts = [t(TP, L2, R2, Ps2, V2)], integer(L2), \+ ( member(X, TP), \+ X = tparam(type, _, _) ), length(As, NA), length(TP, NT), NA =< NT, cpp_bind_explicit(TP, As, B0),
        \+ catch(cpp_spec_matches([R2|Ps2], [R|Ps], TP, B0), _, true), ( NA =:= NT, cpp_subst(fn(R2, Ps2, V2), B0, T2), catch(( ir_type_aka(T2, A2), ir_type_aka(fn(R, Ps, V), A1) ), _, fail) -> W = ['could not match \'', A2, '\' against \'', A1, '\''] ; W = ['failed template argument deduction'] ), Nt = gnotes([n(line(L2), ['candidate template ignored: '|W])]) ), !.
%% ... AN EXPLICIT OR A PARTIAL SPECIALIZATION OF A CLASS TEMPLATE THAT NOTHING DECLARES ([temp.expl.spec]/2, [temp.spec.partial.general]/1; 1.6.214) built: `template <> struct F1<int> {};'
cpp_item_fault(template(_, _, declare(L, base(_, [S]))), L, said(['explicit specialization of ', W, ' ', K, ' \'', Nm, '\'']), none) :- compound(S), ( S = class(K, T, _, _) ; S = class(T, _), K = class ; S = struct(T, _), K = struct ; S = union(T, _), K = union ), nonvar(T), T = tmpl(N, _), atom(N), \+ catch('$cpp_lib'(N), _, fail), \+ catch(cpp_class_template(N, _, _), _, fail),
    ( ( cpp_known_type_name(N) ; catch(ccl_declared(N, _), _, fail) ) -> W = 'non-template' ; W = 'undeclared template' ), atomic_list_concat(Ps, '.', N), last(Ps, Nm), !.
cpp_item_fault(template(_, _, declaration(L, _, _, [var(tmpl(N, _), T, _)])), L, said(['no variable template matches specialization']), none) :- T \= fn(_, _, _), atom(N), \+ catch('$cpp_lib'(N), _, fail), \+ catch(cpp_class_template(N, _, _), _, fail), !.
%% ... A RETURN AGAINST ITS TEMPLATE'S RESULT (1.6.214; [stmt.return]/2), at the definition, whether an instance is made or not: no value for a result that
%% depends on no parameter and is not void, a constant for a void one; an instance's says it again
cpp_item_fault(template(_, TPs, I), L, W, none) :- TPs \== [], ( I = function(_, _, R, N, _, _, B) ; I = declare(_, base(_, [class(_, _, _, Ms)])), is_list(Ms), member(method(_, _, R, N, _, _, B), Ms) ), atom(N), compound(B), nonvar(R),
    \+ ( ck_sub_term(X, R), nonvar(X), ( X == auto ; X = typedef(P), \+ ( atom(P), \+ memberchk(tparam(_, P, _), TPs), catch(ccl_resolve_type(base([], [typedef(P)]), _), _, fail) ) ) ),
    ( catch(ccl_resolve_type(R, base(_, [void])), _, fail) -> K = void ; K = value ), cpp_return_of(B, L, E), ( K == value -> E == none, W = ret_novalue(N) ; E \== none, compound(E), functor(E, F, _), ( F == init -> W = fault(['void function \'', N, '\' must not return a value']) ; memberchk(F, [int, long, float, chr, str, bool]), W = ret_value(N) ) ).
%% A DEFAULT ARGUMENT IS HELD TO ITS PARAMETER WHERE THE FUNCTION DECLARES IT (1.6.214; [dcl.fct.default]/5): `void f(int *k = 3);', `S(int *k = 3)', `template <class T> void f(T t, int k = "a");' and
%% `void f(int k = nosuch);' built with no word where no call took the default; each is a call's words with clang++'s note at the parameter. What a parameter of the template names is its instance's
cpp_item_fault(I, L, W, none) :- ( I = function(L, _, _, _, Ps, _, _), Ex = [] ; I = declaration(L, _, _, Vs), member(var(_, fn(_, Ps, _), _), Vs), Ex = [] ; I = template(_, TPs, J), TPs = [_|_], ( J = function(L, _, _, _, Ps, _, _) ; J = declaration(L, _, _, [var(_, fn(_, Ps, _), _)]) ; J = declare(_, base(_, [class(_, Cn, _, Ms)])), is_list(Ms), member(M, Ms), ( M = method(L, _, _, _, Ps, _, _) ; M = ctor(L, _, Ps, _, _) ), cpp_tdef_members(Ms, Mns0), Mns = [Cn|Mns0] ), ( var(Mns) -> Mns = [] ; true ), findall(P, ( member(TP, TPs), compound(TP), arg(2, TP, P), atom(P) ), Ex0), append(Ex0, Mns, Ex) ),
    is_list(Ps), \+ cpp_default_self(I, Ps), cpp_default_in(I, C), ( cpp_default_named(C, Ps, W) ; Ex == [], cpp_default_undeclared(C, Ps, W) ; cpp_default_misfit(C, Ex, Ps, L, W) ).
%% ... `extern template' of a name that is no function template (1.6.214)
cpp_item_fault(extern_template(_, declaration(L, _, _, [var(N0, fn(_, _, _), _)])), L, explicit_names_none(N), none) :- ( N0 = tmpl(N, _) -> true ; N = N0 ), atom(N), \+ catch('$cpp_tmpl'(N, _, _), _, fail), \+ catch('$cpp_lib'(N), _, fail), cpp_names_nothing(N).
%% ... what a specialization or an explicit instantiation names: fn(Template, Arguments, Parameters), cls(Template, Arguments) or mem(Template, Arguments, Member, Parameters), and whether it is
%% a definition, a declaration or an explicit instantiation; kept once the item is walked, '$cpp_spec_seen'(Key, How, Line)
cpp_spec_key(template(_, [], I), L, K, D) :- cpp_spec_key_(I, L, K, D).
cpp_spec_key(explicit_instantiation(_, I), L, K, xdef) :- cpp_spec_key_(I, L, K, _).
cpp_spec_key(I, L, mem(C, As, M, Ps), D) :- ( I = function(_, _, _, scoped(_, _), _, _, _) ; I = declaration(_, _, _, [var(scoped(_, _), _, _)]) ), cpp_spec_key_(I, L, mem(C, As, M, Ps), D).
cpp_spec_key_(declaration(L, _, _, [var(scoped([T], M), VT, I)]), L, mem(C, As, M, static), D) :- nonvar(T), T = tmpl(C, As), nonvar(VT), \+ VT = fn(_, _, _), !, atom(M), is_list(As), ( I == none -> D = decl ; D = def ).
cpp_spec_key_(I, L, mem(C, As, M, Ps), D) :- ( I = function(L, _, _, scoped([T], M), Ps, _, B) -> ( B == none -> D = decl ; D = def ) ; I = declaration(L, _, _, [var(scoped([T], M), fn(_, Ps, _), _)]), D = decl ), nonvar(T), T = tmpl(C, As), !, atom(M), is_list(As), is_list(Ps).
cpp_spec_key_(I, L, fn(F, As, Ps), D) :- ( I = function(L, _, _, _, Ps, _, B) -> ( B == none -> D = decl ; D = def ) ; I = declaration(L, _, _, [var(_, fn(_, Ps, _), _)]), D = decl ), !, is_list(Ps), cpp_fspec_item(I, F, As).
cpp_spec_key_(declaration(L, _, _, [var(T, VT, I)]), L, var(N, As), D) :- nonvar(T), T = tmpl(N, As), !, \+ VT = fn(_, _, _), atom(N), is_list(As), ( I == none -> D = decl ; D = def ).
cpp_spec_key_(declare(L, base(_, [S])), L, cls(N, As), D) :- compound(S), ( S = class(_, T, _, Ms) ; S = struct(T, Ms) ; S = union(T, Ms) ), nonvar(T), T = tmpl(N, As), atom(N), is_list(As), ( is_list(Ms) -> D = def ; D = decl ).
cpp_spec_key_note(I) :- ( cpp_spec_key(I, L, K, D) -> ( D == xdef, cpp_spec_was(K, [def, decl], _, L0), arg(1, K, F), \+ catch('$cpp_lib'(F), _, fail) -> cpp_spec_shown(K, S), atomic_list_concat(['explicit instantiation of \'', S, '\' that occurs after an explicit specialization has no effect'], W),
        cpp_at_line(L, cpp_warn(say(W, ' [-Winstantiation-after-specialization]', [n(L0, 'previous template specialization is here')]))) ; true ), assertz('$cpp_spec_seen'(K, D, L)) ; true ), ( catch('$cpp_spec'(_, [], _, _), _, fail), \+ I = template(_, _, _) -> forall(cpp_spec_use(I, N, As, L1), assertz('$cpp_spec_seen'(cls(N, As), use, L1))) ; true ),
    ( I = declaration(L2, _, _, Vs), catch('$cpp_spec'(_, [], _, declaration(_, _, _, _)), _, fail) -> forall(( ck_sub_term(X, Vs), nonvar(X), X = tmpl(N2, As2), atom(N2), cpp_variable_template(N2) ), assertz('$cpp_spec_seen'(var(N2, As2), use, L2))) ; true ).
%% ... an object of a class template's instance, a base and a member ask it complete where they stand; a pointer, a parameter and a result ask nothing
cpp_spec_use(I, N, As, L) :- ck_sub_term(X, I), compound(X), ( X = declaration(L, S, _, Vs), \+ ( ck_sub_term(E, S), E == extern ), is_list(Vs), member(var(_, T, _), Vs) ; X = class(_, _, Bs, _), arg(1, I, L), is_list(Bs), member(B, Bs), compound(B), arg(2, B, T)
    ; ( X = class(_, _, _, Ms) ; X = struct(_, Ms) ), is_list(Ms), member(member(T, Nm, _), Ms), arg(1, I, L0), integer(L0), cpp_member_line(L0, Nm, T, L) ), integer(L), cpp_spec_use_type(T, N, As).
cpp_spec_use_type(T, _, _) :- var(T), !, fail.
cpp_spec_use_type(arr(_, T), N, As) :- !, cpp_spec_use_type(T, N, As).
cpp_spec_use_type(tmpl(N, As), N, As) :- !, atom(N).
cpp_spec_use_type(base(Q, [typedef(T)]), N, As) :- nonvar(T), T = tmpl(N, As), atom(N), \+ memberchk(static, Q).
cpp_spec_key_same(fn(F, As, Ps), fn(F, Bs, Qs)) :- ( As == Bs -> true ; ( As == none ; Bs == none ) -> Ps \== [], catch('$cpp_tmpl'(F, [_], _), _, fail) ; cpp_fspec_all_same(As, Bs) ), catch(cpp_fspec_params_match(Ps, Qs), _, fail).
cpp_spec_key_same(K1, K2) :- functor(K1, F, 2), memberchk(F, [cls, var]), functor(K2, F, 2), arg(1, K1, N), arg(1, K2, N), arg(2, K1, As), arg(2, K2, Bs), cpp_spec_vals(As, As1), cpp_spec_vals(Bs, Bs1), cpp_fspec_all_same(As1, Bs1).
cpp_spec_key_same(mem(C, As, M, Ps), mem(C, Bs, M, Qs)) :- cpp_fspec_all_same(As, Bs), ( Ps == static -> Qs == static ; Qs \== static, catch(cpp_fspec_params_match(Ps, Qs), _, fail) ).
cpp_spec_vals([], []).
cpp_spec_vals([A|As], [B|Bs]) :- ( \+ cpp_is_type(A), catch(ccl_const_eval(A, V), _, fail), integer(V) -> B = int(V) ; B = A ), cpp_spec_vals(As, Bs).
cpp_spec_was(K, Ds, D, L) :- catch('$cpp_spec_seen'(K1, D, L), _, fail), memberchk(D, Ds), cpp_spec_key_same(K, K1), !.
%% ... the faults: a second definition, an instance before the first declaration of the specialization, a second explicit instantiation
cpp_spec_order(K, D, _, Ps, L0, Nt) :- arg(1, K, F), \+ catch('$cpp_lib'(F), _, fail), ( functor(K, fn, _) -> findall(x, catch('$cpp_tmpl'(F, _, _), _, fail), [x]) ; true ),
    (   D == def, cpp_spec_was(K, [def], _, L0) -> cpp_spec_shown(K, S), Ps = ['redefinition of \'', S, '\''], Nt = 'previous definition is here'
    ;   D == xdef -> cpp_spec_was(K, [xdef], _, L0), cpp_spec_shown(K, S), Ps = ['duplicate explicit instantiation of \'', S, '\''], Nt = 'previous explicit instantiation is here'
    ;   \+ cpp_spec_was(K, [def, decl], _, _), ( cpp_spec_was(K, [xdef], _, L0) -> W = explicit ; cpp_spec_made(K, L0), W = implicit ), ( K = var(S0, _) -> true ; cpp_spec_shown(K, S0) ), ( K = cls(_, _), nb_current('$cpp_ns_at', Sg), Sg = [_|_] -> atomic_list_concat(Sg, '::', Sc), atomic_list_concat([Sc, S0], '::', S) ; S = S0 ), Ps = ['explicit specialization of \'', S, '\' after instantiation'], atom_concat(W, ' instantiation first required here', Nt) ), !.   % (a variable's is named alone there)
%% ... the line that asked the instance first: an operand that is not evaluated asks no body, and an instance's body is made at the unit's end
cpp_spec_made(fn(F, As, Ps), L) :- catch('$cpp_fninst'(Nm, F, TPs, B, _, Ps0, _), _, fail), catch('$cpp_inst_at'(Nm, L, none), _, fail), \+ '$cpp_inst_own'(Nm), \+ '$cpp_inst_uneval'(Nm), catch(( cpp_subst(Ps0, B, Ps1), cpp_fspec_args_match(As, TPs, B), cpp_fspec_params_match(Ps1, Ps) ), _, fail), !.
cpp_spec_made(cls(N, As), L) :- cpp_spec_was(cls(N, As), [use], _, L).
cpp_spec_made(var(N, As), L) :- cpp_spec_was(var(N, As), [use], _, L).
cpp_spec_made(mem(N, As, M, Ps), L) :- cpp_spec_class(N, As, C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(X, Ms), X = method(_, _, _, M, Qs, _, _), catch(cpp_fspec_params_match(Qs, Ps), _, fail), cpp_member_mangled(C, X, Nm), catch('$cpp_inst_at'(Nm, L, none), _, fail), \+ '$cpp_inst_own'(Nm), \+ '$cpp_inst_uneval'(Nm), !.
cpp_spec_class(N, As, C) :- catch('$cpp_iname'(N, Bs, C), _, fail), cpp_fspec_all_same(As, Bs), !.
%% ... its name as clang shows it, with no scope -- a class's has it where it follows an instance --, and a member's alone
cpp_spec_shown(mem(_, _, M, _), M) :- !.
cpp_spec_shown(fn(F, none, Ps), S) :- catch('$cpp_fninst'(Nm, F, TPs, B, _, Ps0, _), _, fail), catch(( cpp_subst(Ps0, B, Ps1), cpp_fspec_params_match(Ps1, Ps) ), _, fail), !, ir_inst_args(TPs, B, T), cpp_rc_bare(F, F1), atomic_list_concat([F1, '<', T, '>'], S).
cpp_spec_shown(K, S) :- arg(1, K, F), arg(2, K, As), is_list(As), findall(T, ( member(A, As), cpp_rc_targ_text(A, T) ), Ts), atomic_list_concat(Ts, ', ', TT), cpp_rc_bare(F, F1), atomic_list_concat([F1, '<', TT, '>'], S).
cpp_spec_matches([], [], _, _).
cpp_spec_matches([P|Ps], [Q|Qs], TP, B0) :- cpp_spec_type(P, T0), cpp_spec_type(Q, U), cpp_subst(T0, B0, T), cpp_spec_match(T, U, TP, B0, B1), cpp_spec_matches(Ps, Qs, TP, B1).
%% a body's returns, a lambda's and a local class's aside
cpp_return_of(S, L, E) :- compound(S), ( S = return(L, E0) -> integer(L), ( nonvar(E0) -> E = E0 ; fail ) ; S = return(L) -> integer(L), E = none ; functor(S, F, _), \+ memberchk(F, [lambda, class, struct, stmt_expr]), arg(_, S, X), ( is_list(X) -> member(Y, X) ; Y = X ), cpp_return_of(Y, L, E) ).
cpp_spec_type(P, T) :- ( ( P = param(T0, _) ; P = param(T0, _, _) ) -> cpp_spec_top(T0, T) ; T = P ).
cpp_spec_top(base(Q, S), base(Q1, S)) :- is_list(Q), !, subtract(Q, [const, volatile], Q1).
cpp_spec_top(arr(_, T), ptr([], T)) :- !.
cpp_spec_top(T, T).
cpp_spec_match(base(Q, [typedef(P)]), U, TP, B, B1) :- memberchk(tparam(_, P, _), TP), !, ( U = base(QU, S), is_list(QU), is_list(Q) -> subtract(QU, Q, Q1), U1 = base(Q1, S) ; U1 = U ), \+ memberchk(P-_, B), B1 = [P-U1|B].
cpp_spec_match(T, U, TP, B, B1) :- T =.. [K, _, T1], U =.. [K, _, U1], memberchk(K, [ptr, ref, rref]), !, cpp_spec_match(T1, U1, TP, B, B1).
cpp_spec_match(T, U, TP, B, B1) :- T =.. [K, _, T1], memberchk(K, [ptr, ref, rref]), catch(ccl_resolve_type(U, R), _, fail), \+ R = base(_, [typedef(_)|_]), !, R =.. [K, _, U1], cpp_spec_match(T1, U1, TP, B, B1).   % `int over(T *)' is not the template of `template <> int over(int)' (1.6.214)
cpp_spec_match(T, U, TP, B, B) :- ( ck_sub_term(X, T), nonvar(X), X = typedef(P), memberchk(tparam(_, P, _), TP) -> throw(unknown) ; catch(( cpp_type(T, T1), ccl_resolve_type(T1, T2) ), _, T2 = T), catch(( cpp_type(U, U1), ccl_resolve_type(U1, U2) ), _, U2 = U), ( cpp_unnamed_tag(T2), cpp_unnamed_tag(U2) -> cpp_same_type(T, U) ; ccl_type_canon(T2, K), ccl_type_canon(U2, K) ) ).
%% ... the declarations before the item, each by its name, its parameters' types, its storage and the parameters that it gives a default: noted once an item is walked
cpp_item_seen(I) :- ( nb_getval('$cpp_in_lib', no) -> cpp_spec_key_note(I), ( ( I = template(_, _, J), catch(cpp_fn_item(J, function(L9, _, _, operator(_), _, _, _)), _, fail) ; I = function(L9, _, _, operator(_), Ps9, _, _), is_list(Ps9), cpp_auto_params(Ps9, 0, _, [_|_]) ; I = declaration(L9, _, _, Vs9), is_list(Vs9), member(var(operator(_), fn(_, Ps9, _), _), Vs9), is_list(Ps9), cpp_auto_params(Ps9, 0, _, [_|_]) ) -> cpp_decls_put([d(tmpl(L9), L9, none, L9, [])]) ; true ), findall(d(N, K, S, L, Ds), cpp_item_declares(I, L, S, N, K, Ds), Xs), reverse(Xs, Rs), cpp_decls_put(Rs) ; true ).   % (a name's own list, 1.6.229: one list of the unit was written whole at each item)
cpp_decl_seen(D) :- arg(1, D, N), cpp_decls_key(N, K), ccl_nm_get('$cpp_decls_seen', K, Ds), member(D, Ds).
cpp_decls_put([]).
cpp_decls_put([D|Ds]) :- arg(1, D, N), cpp_decls_key(N, K), ( ccl_nm_get('$cpp_decls_seen', K, Ys) -> true ; Ys = [] ), ccl_nm_put('$cpp_decls_seen', K, [D|Ys]), cpp_decls_put(Ds).
cpp_decls_key(N, K) :- ( atom(N) -> K = N ; K = '$other' ).
cpp_item_declares(declaration(L, S, _, Vs), L, S, N, K, Ds) :- member(var(N, T, _), Vs), ( T = fn(_, Ps, _) -> cpp_decl_key(Ps, K, Ds) ; atom(N), K = object, Ds = [] ).
cpp_item_declares(function(L, S, _, N0, Ps, _, _), L, S, N, K, Ds) :- ( N0 = scoped([C], M) -> N = C-M ; N = N0 ), cpp_decl_key(Ps, K, Ds).
cpp_item_declares(declare(_, base(_, [class(_, C, _, Ms)])), L, none, C-M, K, Ds) :- atom(C), is_list(Ms), member(method(L, _, _, M, Ps, _, _), Ms), cpp_decl_key(Ps, K, Ds).
cpp_decl_key(Ps, K, Ds) :- is_list(Ps), catch(( ( nb_getval('$cpp_in_lib', no) -> cpp_named_params(Ps, Ps0) ; Ps0 = Ps ), cpp_plain_params(Ps0, Ps1), cpp_params_key(Ps1, K) ), _, fail), findall(I, ( nth1(I, Ps, P), P = param(_, _, D), D \== none ), Ds).
%% A DEFINITION OUT OF A CLASS OR A NAMESPACE THAT NOTHING DECLARES (1.6.214; [class.mfct]/1, [basic.lookup.qual]): `int nosuch::f() { return 1; }', `int nosuch::x = 1;', `nosuch::nosuch() { }' and
%% `int nosuch<int>::g() { return 1; }' were built with no word, or ended the item in a `type_error'. The path's first part that names nothing is said, and the item is no more
cpp_def_scope_fault(I, L, W) :- cpp_spec_args(I, L, Ex, As, Ts), findall(L-X, ( member(A, As), cpp_targ_unknown(A, Ex, N), X = undeclared_use(N) ; member(T, Ts), cpp_type_unknown_(T, Ex, X) ), Ws), Ws \== [], !, ( Ws = [_-W] -> true ; W = faults(Ws) ).
cpp_def_scope_fault(I, L, W) :- cpp_def_path(I, L, P), ( P = [T|_], compound(T), T = tmpl(N, _) -> atom(N), cpp_names_nothing(N), \+ cpp_known_scope(N), W = fault(['no template named \'', N, '\'']) ; cpp_qual_fault(P, W) ), !.
%% ... a specialization's or an explicit instantiation's arguments (1.6.214; [temp.spec.partial.general], [temp.expl.spec]): `template <class I> struct E<T, I> {};' built
cpp_spec_args(template(_, TPs, J), L, Ex, As, Ts) :- is_list(TPs), findall(P, ( member(TP, TPs), compound(TP), arg(_, TP, P), atom(P) ), Ex), cpp_spec_args_(J, L, As, Ts0), ( TPs == [] -> Ts = Ts0 ; Ts = [] ).   % (a specialization's own types too: `template <> int f<int>(gone)')
cpp_spec_args(explicit_instantiation(_, J), L, [], As, Ts) :- cpp_spec_args_(J, L, As, Ts).
cpp_spec_args_(declare(L, base(_, [S])), L, As, []) :- compound(S), ( S = class(_, N, _, _) ; S =.. [K, N|_], memberchk(K, [struct, union, class]) ), nonvar(N), N = tmpl(_, As), !, is_list(As).
cpp_spec_args_(declaration(L, _, _, [var(N, T, _)]), L, As, Ts) :- nonvar(N), ( N = tmpl(_, As) -> is_list(As) ; atom(N), As = [] ), ( T = fn(R, Ps, _) -> findall(PT, ( member(P, Ps), arg(1, P, PT) ), PTs), Ts = [R|PTs] ; Ts = [T] ).
cpp_spec_args_(function(L, _, R, N, Ps, _, _), L, As, [R|PTs]) :- nonvar(N), ( N = tmpl(_, As) -> is_list(As) ; atom(N), As = [] ), findall(PT, ( member(P, Ps), arg(1, P, PT) ), PTs).
cpp_def_path(function(L, _, _, scoped(P, _), _, _, _), L, P).
cpp_def_path(declaration(L, _, _, Vs), L, P) :- member(var(scoped(P, _), _, _), Vs).
cpp_def_path(ctor_def(L, C, _, _, _, _), L, P) :- cpp_def_class(C, P).
cpp_def_path(dtor_def(L, C, _, _), L, P) :- cpp_def_class(C, P).
cpp_def_path(template(_, _, I), L, P) :- compound(I), cpp_def_path(I, L, P).
cpp_def_class(C, P) :- ( C = scoped(Q, N) -> append(Q, [N], P) ; P = [C] ).
%% A USING-DECLARATION OF NO CLASS THAT NAMES A CLASS'S MEMBER ([namespace.udecl]/8; 1.6.291): `using A::v;' at file scope and in a block was taken with no word. C++20 takes an enumerator's; the note is the declaration
%% that does what was meant
cpp_using_member(name(scoped(P, N)), L, Nt) :- is_list(P), P \== [], \+ ( P = [Q0|_], Q0 == global ), \+ ( last(P, Q), atom(Q), cpp_known_namespace(Q) ), \+ cpp_ud_ns_enum(P), cpp_ud_class(P, K), \+ catch('$cpp_lib'(K), _, fail), cpp_ud_kind(K, N, Kd), \+ ( Kd == enumerator, ccl_std_at_least(20) ),
    ( memberchk(Kd-W, [type-'an alias declaration', static-'a reference', enumerator-'a constexpr variable']) -> atomic_list_concat(['use ', W, ' instead'], T), Nt = gnotes([n(line(L), [T])]) ; Nt = none ), !.
%% ... an enumerator of a namespace's or of the file's enumeration is no class's member (1.6.300): `using n::c::q;' below C++20 had the words of one beside clang++'s warning
cpp_ud_ns_enum(P) :- append(P1, [Q], P), atom(Q), cpp_enum_there(Q), ( P1 == [] -> true ; last(P1, Q1), atom(Q1), cpp_known_namespace(Q1) ), !.
cpp_enum_there(N) :- ( catch(ccl_tag(N, Es), _, fail), is_list(Es), ck_sub_term(X, Es), nonvar(X), ( X = enumerator(_, _) ; X = enum_base(_) ) ; catch('$ccl_opaque'(N, _), _, fail) ; catch(ccl_typedef_of(N, T), _, fail), nonvar(T) ; catch(ccl_tab_member('$ccl_tags', T1, Es1), _, fail), atom(T1), atomic_list_concat(Ps, '.', T1), last(Ps, N), is_list(Es1), memberchk(enumerator(_, _), Es1) ), !.
cpp_ud_kind(K, N, Kd) :- ( catch(cpp_class(K, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms) -> true ; catch(ccl_tag(K, Ms), _, fail), is_list(Ms) ),
    (   \+ atom(N) -> Kd = other
    ;   member(M, Ms), ( M = typedef(_, Vs), is_list(Vs), memberchk(var(N, _, _), Vs) ; M = nested(base(_, [S])), compound(S), ( S =.. [_, N|_] ; S = class(_, N, _, _) ) ; M = '$nested_named'(N, _) ) -> Kd = type
    ;   atomic_list_concat([K, N], '.', KN), ( catch(ccl_tag(KN, _), _, fail) ; catch(cpp_class_l(KN, _), _, fail) ) -> Kd = type
    ;   ck_sub_term(enumerator(N0, _), Ms), N0 == N -> Kd = enumerator
    ;   member(member(T, N, _), Ms) -> ( cpp_static_type(T, _) -> Kd = static ; Kd = other )
    ;   Kd = other ), !.
%% ... the classes that a list of direct bases reaches, and its virtual ones, each at most K steps up
cpp_fo_class(Ds, K, D) :- K > 0, member(b(_, B), Ds), ( D = B ; catch('$cpp_dbs'(B, Bs), _, fail), K1 is K - 1, cpp_fo_class(Bs, K1, D) ).
cpp_fo_virtual(Ds, K, V) :- K > 0, member(b(Y, B), Ds), ( Y == yes, V = B ; catch('$cpp_dbs'(B, Bs), _, fail), K1 is K - 1, cpp_fo_virtual(Bs, K1, V) ).
cpp_fo_post(Ds, K, V) :- K > 0, member(b(_, B), Ds), ( catch('$cpp_dbs'(B, Bs), _, fail), K1 is K - 1, cpp_fo_post(Bs, K1, V) ; V = B ).
cpp_fo_unique([], _, []).
cpp_fo_unique([V|Vs], S, Us) :- ( memberchk(V, S) -> Us = Us1 ; Us = [V|Us1] ), cpp_fo_unique(Vs, [V|S], Us1).
%% ... A VIRTUAL FUNCTION OF ONE SUBOBJECT THAT TWO CLASSES OVERRIDE, NEITHER OVER THE OTHER ([class.virtual]/2; 1.6.294): each way from the class to V gives its classes by their subobjects, the path after the
%% last virtual base on it, and an overrider is final where no way reaches it through another. Two V's of one class are two subobjects: `struct E : virtual C, D {};' over `C : virtual V' and `D : V', each with its
%% own f, was refused
cpp_fo_fault(Ds, Ms, Vs, V, M, LV, Fo) :- member(V, Vs), \+ cpp_lib_class(V), cpp_class(V, cls(_, _, VMs, _, _, _)), findall(W, cpp_fo_way(Ds, 12, [], V, W), Ws), findall(KV, ( member(W1, Ws), last(W1, k(KV, _)) ), Ks0), sort(Ks0, Ks1), member(KV0, Ks1), findall(W2, ( member(W2, Ws), last(W2, k(KV0, _)) ), Wk), Wk = [_, _|_],
    member(method(LV, VSp, _, M, VPs, _, _), VMs), atom(M), integer(LV), \+ ( member(method(_, CSp, _, M, CPs, _, _), Ms), cpp_fo_same(CPs, VPs), cpp_fo_cv(CSp, VSp) ), ( is_list(VSp), memberchk(virtual, VSp) -> true ; once(( cpp_virtual_slot(V, M, _, SPs, []), cpp_fo_same(SPs, VPs) )) ),
    findall(K-f(D, LD), ( member(W3, Wk), append(W4, [_], W3), member(k(K, D), W4), cpp_fo_own(D, M, VPs, VSp, LD) ), Os0), cpp_fo_unique(Os0, [], Os), Os = [_, _|_],
    findall(F, ( member(K1-F, Os), \+ ( member(W5, Wk), append(W6, [k(K1, _)|_], W5), member(k(K2, _), W6), memberchk(K2-_, Os) ) ), Fo), Fo = [_, _|_].
cpp_fo_own(D, M, VPs, VSp, LD) :- catch(cpp_class(D, cls(_, _, DMs, _, _, _)), _, fail), member(method(LD, DSp, _, M, DPs, _, _), DMs), integer(LD), cpp_fo_same(DPs, VPs), cpp_fo_cv(DSp, VSp), !.
cpp_fo_cv(As, Bs) :- \+ ( member(Q, [const, volatile]), ( is_list(As), memberchk(Q, As) -> X = y ; X = n ), ( is_list(Bs), memberchk(Q, Bs) -> Y = y ; Y = n ), X \== Y ).
cpp_fo_way(Ds, N, K0, V, [k(K, B)|W]) :- N > 0, member(b(Y, B), Ds), ( Y == yes -> K = [v, B] ; append(K0, [B], K) ), ( B == V -> W = [] ; catch('$cpp_dbs'(B, Bs), _, fail), N1 is N - 1, cpp_fo_way(Bs, N1, K, V, W) ).
cpp_fo_same(Ps, Qs) :- is_list(Ps), is_list(Qs), length(Ps, N), length(Qs, N), catch(( cpp_params_key(Ps, K1), cpp_params_key(Qs, K2) ), _, fail), K1 == K2.
cpp_using_fault(name(N), ['using declaration requires a qualified name']) :- atom(N).
%% ... a `using enum' of a name that nothing declares, or of no enumeration ([enum.udecl]/1; 1.6.291)
cpp_using_fault(enum(Q), Ws) :- ( atom(Q) -> N = Q ; Q = scoped(P, N), atom(N), is_list(P), \+ ( member(X, P), \+ atom(X) ) ), \+ cpp_enum_there(N), !,
    ( ( catch(ccl_tag(N, _), _, fail) ; catch(cpp_class_l(N, _), _, fail) ) -> Ws = ['\'', N, '\' is not an enumerated type'] ; \+ cpp_rc_known(N) ; catch(ccl_declared(N, _), _, fail) ), ( var(Ws) -> Ws = ['unknown type name ', N] ; true ).
cpp_using_fault(name(scoped([Q|_], N)), ['use of undeclared identifier \'', Q, '\'']) :- atom(Q), atom(N), Q \== global, \+ cpp_known_scope(Q).
cpp_using_fault(U, ['expected namespace name']) :- ( U = namespace(Q) ; U = namespace_alias(_, Q) ), ( atom(Q) -> N = Q ; Q = scoped(_, N), atom(N) ), \+ cpp_known_namespace(N).
cpp_params_fault(operator(Op), Ps, L, said(Ws), none) :- cpp_free_operator_fault(Op, Ps, Ws), !, L = L.
cpp_params_fault(_, Ps, _, said(Ws), none) :- cpp_default_missing(Ps, Ws).
cpp_known_scope(Q) :- ( cpp_rc_known(Q) ; cpp_known_namespace(Q) ; atom(Q), atomic_list_concat(Ps, '.', Q), Ps = [_, _|_], catch('$cpp_ns_path'(Ps), _, fail) ), !.   % (a namespace by its key, where another namespace has an entity of its name, 1.6.300)
%% a namespace of the program's, one of the C++ library's, or any where a header of another library is read, whose namespaces no table has
cpp_known_namespace(Q) :- ( catch('$cpp_ns_names'(Ns), _, fail), memberchk(Q, Ns) ; catch('$cpp_ns_alias'(As), _, fail), memberchk(Q, As) ; sub_atom(Q, _, _, _, '$') ; sub_atom(Q, 0, _, _, '_') ; cpp_library_namespace(Q) ; cpp_foreign_header ), !.
cpp_library_namespace(Q) :- memberchk(Q, [std, abi, chrono, literals, string_literals, string_view_literals, chrono_literals, complex_literals, ranges, views, placeholders, this_thread, pmr, filesystem, execution, numbers, regex_constants, rel_ops, experimental, simd, meta, contracts, this_coro]).
cpp_foreign_header :- nb_current('$dr_inc_chains', Cs), member(P-_, Cs), atom(P), \+ catch(ccl_own_header(P), _, fail), \+ ( nb_current('$ccl_src_file', P) ), \+ ( member(D, ['/c++/', '/clang/', '/library/include/', '/syslib/']), sub_atom(P, _, _, _, D) ), \+ ( sub_atom(P, B, _, A, '/usr/include/'), B1 is B + 13, sub_atom(P, B1, A, 0, R), ( \+ sub_atom(R, _, _, _, '/') ; member(S, ['sys/', 'bits/', 'asm', 'linux/', 'net', 'arpa/', 'x86_64-linux-gnu/', 'aarch64-linux-gnu/', 'gnu/', 'rpc/']), sub_atom(R, 0, _, _, S) ) ), !.
%% ... a parameter after one that has a default: a pack aside
cpp_default_missing(Ps, Ws) :- append(_, [param(_, _, _)|R], Ps), !, member(P, R), P = param(T, N), \+ ( ck_sub_term(X, T), ( X == pack ; compound(X), functor(X, pack, _) ) ), ( atom(N), \+ memberchk(N, [anon, none]) -> Ws = ['missing default argument on parameter \'', N, '\''] ; Ws = ['missing default argument on parameter'] ).
%% ... none missing with those that an earlier declaration gave ([dcl.fct.default]/4)
cpp_default_given(N, Ps) :- cpp_decl_key(Ps, K, Ds), cpp_decl_seen(d(N, K, _, _, Ds0)), Ds0 \== [], length(Ps, C), nth1(I0, Ps, param(_, _, _)), !, \+ ( between(I0, C, I), \+ memberchk(I, Ds), \+ memberchk(I, Ds0) ).
%% ... an operator function's operands: C(this included) of them, which the operator takes not
cpp_free_operator_fault(Op, Ps, Ws) :- atom(Op), length(Ps, C), ( cpp_operator_count(Op, C, Ws) -> true ; C > 0, cpp_operator_arity(Op, _), \+ ( member(P, Ps), \+ cpp_no_class_param(P) ), Ws = ['overloaded \'operator', Op, '\' must have at least one parameter of class or enumeration type'] ).
cpp_no_class_param(P) :- cpp_param_type_of(P, T0), catch(( cpp_type(T0, T1), ccl_unref(T1, T2), ccl_resolve_type(T2, R) ), _, fail), ( ccl_is_arith(R), \+ ( R = base(_, Sp), member(X, Sp), compound(X) ) ; R = ptr(_, _) ; R = arr(_, _) ), !.
cpp_dep_params(Ps, TPs) :- member(P, Ps), cpp_param_type_of(P, T), ck_sub_term(X, T), nonvar(X), ( X = tmpl(_, _) ; X == auto ; atom(X), member(TP, TPs), compound(TP), arg(2, TP, X0), X0 == X ), !.
cpp_operator_arity(Op, K) :- memberchk(Op-K, ['+'-both, '-'-both, '*'-both, '&'-both, '/'-two, '%'-two, '^'-two, '|'-two, '<<'-two, '>>'-two, '=='-two, '!='-two, '<'-two, '>'-two, '<='-two, '>='-two, '<=>'-two, '&&'-two, '||'-two, '+='-two, '-='-two, '*='-two, '/='-two, '%='-two, '^='-two, '|='-two, '&='-two, '<<='-two, '>>='-two, ','-two, '~'-one, '!'-one]).
cpp_operator_count(Op, C, ['overloaded \'operator', Op, '\' must be a ', W, ' operator (has ', C, ' parameter', S, ')']) :- cpp_operator_arity(Op, K), \+ ( K == both, memberchk(C, [1, 2]) ), \+ ( K == two, C =:= 2 ), \+ ( K == one, C =:= 1 ), memberchk(K-W, [both-'unary or binary', two-binary, one-unary]), ( C =:= 1 -> S = '' ; S = s ).
%% A CLASS'S USING-DECLARATION THAT NAMES NOTHING, OR WHAT IT MAY NOT ([namespace.udecl]/3, /5, /17, /19; 1.6.276): a class that is no base of this one, a member that the base has not, one that this class
%% cannot reach and one named a second time; each was taken with no word
cpp_ud_fault(_, _, Ms0, P, N, said(['redeclaration of using declaration']), gnotes([n(line(L0), ['previous using declaration'])])) :- member(using(L0, name(scoped(P0, N0))), Ms0), N0 == N, P0 == P, \+ cpp_ud_ctor(P, N), !.
cpp_ud_fault(C, _, _, P, _, said(['using declaration refers to its own class']), none) :- cpp_ud_class(P, K), K == C, \+ cpp_class_is_inst(C), !.   % ([namespace.udecl]/3; 1.6.284)
cpp_ud_fault(C, Bs, _, P, N, W, none) :- ( cpp_ud_class(P, K) -> K \== C, \+ cpp_lib_class(K), cpp_ud_fault_(C, Bs, K, P, N, W) ; P = [T], atom(T), \+ cpp_rc_known(T), \+ catch(ccl_tag(T, _), _, fail), \+ catch(ir_cpp_incomplete_name(T), _, fail), \+ catch('$cpp_inst'(C, inst(_, _)), _, fail), W = said(['use of undeclared identifier \'', T, '\'']) ).
cpp_ud_fault_(C, Bs, K, _, N, said(['using declaration refers into \'', KS, '\', which is not a base class of \'', CS, '\''])) :- \+ cpp_ud_base(C, Bs, K), !, \+ catch(ccl_enum_value(N, _), _, fail), \+ catch(cpp_template(K, _, _), _, fail), dr_class_spelled(K, KS), dr_class_spelled(C, CS).
cpp_ud_fault_(_, _, _, P, N, _) :- cpp_ud_ctor(P, N), !, fail.
cpp_ud_fault_(C, _, K, P, N, said(['no member named \'', N, '\' in \'', KS, '\''])) :- \+ cpp_ud_has(K, N), \+ catch(cpp_class_typedef(K, N, _, _), _, fail), \+ catch(ccl_enum_value(N, _), _, fail), append(P, [N], PN), \+ ( catch(cpp_scope_class(PN, K2), _, fail), atom(K2), K2 \== K, ( catch(cpp_class_l(K2, _), _, fail) ; catch(ccl_tag(K2, _), _, fail) ) ), \+ ( catch(cpp_unevaluated(cpp_quiet_type(C, scoped(P, N), _, T3)), _, fail), T3 \== unknown ), !, dr_class_spelled(K, KS).
cpp_ud_fault_(C, _, K, _, N, W) :- catch(cpp_class_l(K, _), _, fail), catch(( cpp_check_access(C, K, N), fail ), error(not_lowered(W), _), true).
%% ... the class, or the plain struct or union, that the path names, whose members are known
cpp_ud_class(P, K) :- ( catch(cpp_scope_class(P, K), _, fail), atom(K), catch(cpp_class_l(K, _), _, fail) -> true ; last(P, K), atom(K), catch(ccl_tag(K, Ms), _, fail), is_list(Ms) ), !.
cpp_ud_has(K, N) :- ( catch(cpp_class_l(K, _), _, fail) -> catch(cpp_has_member(K, N), _, fail) ; catch(ccl_tag(K, Ms), _, fail), ck_sub_term(M, Ms), compound(M), arg(2, M, N1), N1 == N ), !.
cpp_ud_ctor(_, '$base_ctor') :- !.   % (a template's `using T::T', named so for each instance, cpp_using_ctor_named/4)
cpp_ud_ctor(P, N) :- last(P, Q), ( Q == N -> true ; nonvar(Q), Q = tmpl(Q1, _), Q1 == N -> true ; atom(Q), atom(N), cpp_own_name(Q, N) ).   % (a class of a second namespace by its key, 1.6.295: `namespace b { struct B : A { using A::A; }; }' beside `a::A' was `no member named 'A' in 'b::A'')
cpp_ud_base(C, Bs, K) :- ( catch(cpp_derives(C, K), _, fail) -> true ; is_list(Bs), member(base(_, B0), Bs), ( nonvar(B0), B0 = virtual(B1) -> true ; B1 = B0 ), ( atom(B1) -> K1 = B1 ; catch(cpp_class_of_type(base([], [typedef(B1)]), K1), _, fail) ), ( K1 == K -> true ; catch(cpp_derives(K1, K), _, fail) ) ), !.
%% ... AND A CLASS'S (1.6.214): a member or a base that a constructor initializes twice ([class.base.init]/9), an override of another result ([class.virtual]/8), a
%% base written twice ([class.mi]/3), an operator's operands, a method's defaults, a using-declaration of no class's member, a copy constructor that takes
%% its argument by value ([class.copy.ctor]/5) and a friend by a bare name that names no type ([class.friend]/3)
cpp_class_fault(L, C, Bs, Ms, Lx, W, Nt) :- cpp_class_fault_(L, C, Bs, Ms, Lx, W0, Nt), ( W0 = said(Ps) -> W = fault(Ps) ; W = W0 ).
cpp_class_fault_(_, C, _, Ms, Lc, W, Nt) :- member(ctor(Lc, _, _, Inits, _), Ms), cpp_twice_init(C, Inits, Lc, W, Nt).
cpp_class_fault_(L, C, Bs, Ms, Lx, said(['\'', A, '\' is a private member of \'', AS, '\'']), gnotes([n(BP, ['constrained by ', H, 'private inheritance here']), n(AP, ['member is declared here'])])) :- is_list(Bs), Bs \== [], \+ cpp_class_is_inst(C), cpp_hidden_base(C, Bs, D, Q, A),
    ( nb_current('$ccl_src_file', F), catch(dr_base_spec(F, D, Q, BL, H0), _, fail) -> H = H0, BP = line(BL) ; H = '', BP = base(D, Q) ), ( nb_current('$ccl_src_file', F1), catch(dr_class_at(F1, Q, _, _, AL, _), _, fail) -> AP = line(AL) ; AP = class(Q) ), cpp_class_named(Q, AS), member(M, Ms), cpp_bare_type_at(M, Q, C, L, Lx).
cpp_class_fault_(_, C, _, Ms, Lm, W, Nt) :- cpp_static_member_init(Ms, T, N, Lm), \+ cpp_static_dep_said(C, N, T), catch(cpp_in_class(C, cpp_type(T, T1)), _, fail), cpp_in_class(C, cpp_static_init_word(T1, T, Lm, W, Nt)), catch(cpp_static_written(N, Lm), _, fail), ( nb_current('$cpp_rec', item) -> retractall('$cpp_sinit'(C, N, _)), retractall('$cpp_sfold'(C, N, _)) ; true ).   % (1.6.214, below)
cpp_class_fault_(_, C, _, Ms, ML, W, none) :- \+ cpp_class_is_inst(C), member(member(T0, N, _), Ms), atom(N), cpp_static_quals(T0, Q), memberchk(static, Q), memberchk(default_init(N, E), Ms), E \== none, compound(E), \+ cpp_fp_literal(E), memberchk(dmi_line(N, ML), Ms), integer(ML),
    once(( cpp_static_spec_toks(N, ML, St), memberchk(tok(_, constexpr, _), St) )), catch(( cpp_static_deduced(T0, E, T1), ( nb_current('$cpp_fns_walked', no) -> \+ catch('$cpp_cx_held'(C, ML, N, _, _), _, fail), assertz('$cpp_cx_held'(C, ML, N, T1, E)), fail ; cpp_in_class(C, cpp_static_cx(C, ML, T1, E, Ns)) ) ), _, fail), cpp_static_cx_bad(C, N, ML), W = with_notes(constexpr_not_constant(N), Ns).   % A `static constexpr' MEMBER WHOSE INITIALIZER IS NO CONSTANT EXPRESSION ([dcl.constexpr]/10, [class.static.data]/4; 1.6.300): `static constexpr int k = h();' over an `int h()' was taken with no word in every version
cpp_class_fault_(_, C, _, _, ML, with_notes(constexpr_not_constant(N), Ns), none) :- \+ nb_current('$cpp_fns_walked', no), findall(h(D0, L0, N0, T0, E0), ( '$cpp_cx_held'(D0, L0, N0, T0, E0), cpp_within_class(D0, C) ), Hs),
    member(h(D, ML, N, T, E), Hs), catch(cpp_in_class(D, cpp_static_cx(D, ML, T, E, Ns)), _, fail), cpp_static_cx_bad(D, N, ML).   % ... a nested class's with its holder's, since the functions that stand before the holder are walked then
cpp_class_fault_(_, C, Bs, Ms, Lm, W, Nt) :- member(method(Lm, Sp, R, M, Ps, V, _), Ms), atom(M), \+ memberchk(static, Sp), cpp_override_result(C, Bs, M, Sp, Ps, V, R, W, Nt).
%% ... A DESTRUCTOR OVER A BASE'S final ONE ([class.virtual]/4, /14; 1.6.291), the class's own or the implicit one
cpp_class_fault_(L, C, Bs, Ms, Lx, said(['declaration of \'~', S, '\' overrides a \'final\' function']), gnotes(Ns)) :- '$cpp_final_fn'(A, '$dtor'), \+ cpp_lib_class(A), member(base(_, B0), Bs), atom(B0), cpp_base_key(B0, B), cpp_derives(B, A), cpp_class_bare_name(C, S),
    cpp_class(A, cls(_, _, AMs, _, _, _)), member(dtor(LA, _, _), AMs), integer(LA), ( member(dtor(Lx, _, _), Ms) -> N0 = [] ; Lx = L, atomic_list_concat(['while declaring the implicit destructor for \'', S, '\''], T), N0 = [n(line(L), [T])] ), append(N0, [n(line(LA), ['overridden virtual function is here'])], Ns), !.
%% ... A VIRTUAL BASE'S FUNCTION WITH TWO FINAL OVERRIDERS ([class.virtual]/2; 1.6.291): `struct C : A, B {};' over two overriders of a shared V's f built, the call one of the two
cpp_class_fault_(L, C, Bs, Ms, L, said(['virtual function \'', VS, '::', M, '\' has more than one final overrider in \'', S, '\'']), gnotes([n(line(LV), ['overridden virtual function is here'])|Ns])) :- findall(b(Y, B), ( member(base(Sp, B0), Bs), atom(B0), cpp_base_key(B0, B), ( Sp = virtual(_) -> Y = yes ; Y = no ) ), Ds), Ds = [_|_],
    once(cpp_fo_virtual(Ds, 12, _)), ( cpp_fo_class(Ds, 12, D0), catch('$cpp_fo_bad'(D0), _, fail) -> assertz('$cpp_fo_bad'(C)), fail ; true ), findall(V, cpp_fo_post(Ds, 12, V), Vs0), cpp_fo_unique(Vs0, [], Vs), findall(x(V, M, LV0, Fo), cpp_fo_fault(Ds, Ms, Vs, V, M, LV0, Fo), Xs), Xs \== [],
    assertz('$cpp_fo_bad'(C)), ( catch(dr_class_spelled(C, S0), _, fail), cpp_class_is_inst(C) -> S = S0 ; cpp_class_bare_name(C, S) ), member(x(V1, M, LV, Fs), Xs), dr_class_spelled(V1, VS), findall(n(line(LD), ['final overrider of \'', VS, '::', M, '\' in \'', DS, '\'']), ( member(f(D, LD), Fs), dr_class_spelled(D, DS) ), Ns).
cpp_class_fault_(L, _, Bs, _, L, said(['base class \'', S, '\' specified more than once as a direct base class']), none) :- append(_, [base(_, B)|R], Bs), atom(B), memberchk(base(_, B), R), !, ( catch(dr_class_spelled(B, S), _, fail) -> true ; S = B ).
cpp_class_fault_(_, C, _, Ms, Lm, W, none) :- member(method(Lm, _, _, _, Ps, _, _), Ms), is_list(Ps), ( cpp_default_named(C, Ps, W) ; cpp_default_undeclared(C, Ps, W) ; \+ cpp_class_is_inst(C), cpp_default_misfit(C, [], Ps, Lm, W) ).
cpp_class_fault_(_, C, _, Ms, Lm, W, none) :- member(ctor(Lm, _, Ps, _, _), Ms), is_list(Ps), ( cpp_default_named(C, Ps, W) ; cpp_default_undeclared(C, Ps, W) ; \+ cpp_class_is_inst(C), cpp_default_misfit(C, [], Ps, Lm, W) ).
cpp_class_fault_(L, C, _, Ms, ML, W, none) :- \+ catch('$cpp_inst'(C, inst(_, _)), _, fail), member(member(T0, N, _), Ms), atom(N), catch(cpp_static_type(T0, T1), _, fail), member(default_init(N, E), Ms), ( memberchk(dmi_line(N, ML0), Ms), integer(ML0) -> ML = ML0 ; ML = L ),   % a static data member's initializer in its class (1.6.214, cpp_static_fits/7)
    \+ ( cpp_rc_free_names(E, Ns, []), member(X, Ns), \+ cpp_rc_known(X), \+ catch(cpp_has_member(C, X), _, fail) ), atomic_list_concat([C, '.', N], Name),
    catch(( cpp_in_class(C, ( cpp_type(T1, T), cpp_unevaluated(cpp_expr(C, E, E1)) )), ( T \= base(_, _), cpp_has_auto(T) -> true ; cpp_static_fits(ML, C, Name, T1, T, E, E1) ), fail ), error(not_lowered(W), _), true),   % (an `auto' under a pointer is deduced where the member is declared, 1.6.300)
    ( nb_current('$cpp_rec', item) -> retractall('$cpp_sinit'(C, N, _)), retractall('$cpp_sfold'(C, N, _)) ; true ).   % (said here, the member stands with none)
cpp_class_fault_(_, C, _, Ms, Lm, said(['copy constructor must pass its first argument by reference']), none) :- member(ctor(Lm, _, [P|Ps], _, _), Ms), \+ ( member(P1, Ps), \+ P1 = param(_, _, _) ), cpp_param_type_of(P, T), T = base(_, [typedef(C)]).
cpp_class_fault_(_, C, Bs, Ms, Lm, W, Nt) :- memberchk(using(_, name(scoped(_, _))), Ms), append(Ms0, [using(Lm, name(scoped(P, N)))|_], Ms), atom(N), is_list(P), cpp_ud_fault(C, Bs, Ms0, P, N, W, Nt).
%% ... an operator function's or a conversion function's that the base has not (1.6.284)
cpp_class_fault_(_, C, Bs, Ms, Lm, W, none) :- member(using(Lm, name(scoped(P, operator(Op)))), Ms), is_list(P), cpp_ud_class(P, K),
    (   K == C -> \+ cpp_class_is_inst(C), W = said(['using declaration refers to its own class'])
    ;   \+ cpp_lib_class(K), cpp_ud_base(C, Bs, K), Op \== '=', \+ catch(cpp_has_member(K, operator(Op)), _, fail), \+ ( Op = conv(T0), \+ catch(cpp_in_class(C, cpp_type(T0, _)), _, fail) ), \+ ( Op = conv(_), cpp_class(K, cls(_, _, KMs, _, _, _)), ck_sub_term(X, KMs), nonvar(X), X = operator(conv(_)) ),
        ( Op = conv(T1) -> ir_type_aka(T1, OS), atom_concat(' ', OS, O1) ; memberchk(Op, [new, 'new[]', delete, 'delete[]']) -> atom_concat(' ', Op, O1) ; O1 = Op ), dr_class_spelled(K, KS), W = said(['no member named \'operator', O1, '\' in \'', KS, '\'']) ).
%% ... TWO MEMBERS OF A UNION THAT ARE INITIALIZED ([class.union.general]/7, [class.base.init]/8; 1.6.284), by their own initializers or by a constructor's
cpp_class_fault_(L, C, _, Ms, Lx, said(['initializing multiple members of union']), gnotes([n(line(L0), ['previous initialization is here'])])) :- cpp_union_scope(C, Ms, Ns),
    (   findall(ML, ( member(default_init(N, _), Ns), ( memberchk(dmi_line(N, ML), Ns), integer(ML) -> true ; ML = L ) ), [L0|Rest]), member(Lx, Rest)
    ;   member(ctor(Lc, _, _, Inits, _), Ms), integer(Lc), is_list(Inits), findall(N, ( member(init(N, _), Inits), atom(N), memberchk(member(_, N, _), Ns) ), [I0|Is]), cpp_paren_init_line(I0, Lc, L0), member(I1, Is), cpp_paren_init_line(I1, Lc, Lx) ).
%% ... AN OVERRIDE THAT IS STATIC, THAT IS DELETED WHERE THE OVERRIDDEN FUNCTION IS NOT OR THE OTHER WAY, OR WHOSE EXCEPTION SPECIFICATION IS LAXER ([class.static.mfct]/2, [class.virtual]/18, [except.spec]/5;
%% 1.6.284): each was taken with no word
cpp_class_fault_(_, C, _, Ms, Lm, said(Ws), gnotes([n(line(L0), ['overridden virtual function is here'])])) :- cpp_direct_bases(C, DBs), DBs \== [], member(M, Ms), cpp_over_parts(M, Lm, Sp, N, Ps, V, Bd), integer(Lm), Lm > 0, cpp_over_found(C, DBs, N, Sp, Ps, V, B, L0), \+ cpp_lib_class(B), integer(L0), L0 > 0,
    cpp_class(B, cls(_, _, BMs, _, _, _)), once(( member(M0, BMs), cpp_over_parts(M0, L0, Sp0, N, _, _, Bd0) )), ( N == '$dtor' -> cpp_class_bare_name(C, C1), atom_concat('~', C1, NS) ; dr_method_name(N, NS) ),
    (   memberchk(static, Sp) -> Ws = ['\'static\' member function \'', NS, '\' overrides a virtual function in a base class']
    ;   Bd == delete, Bd0 \== delete -> Ws = ['deleted function \'', NS, '\' cannot override a non-deleted function']
    ;   Bd \== delete, Bd0 == delete -> Ws = ['non-deleted function \'', NS, '\' cannot override a deleted function']
    ;   Bd \== delete, cpp_over_nx(B, N, Sp0, yes), cpp_over_nx(C, N, Sp, no) -> Ws = ['exception specification of overriding function is more lax than base version'] ).
cpp_class_fault_(_, _, _, Ms, Lm, said(Ws), none) :- member(using(Lm, name(scoped([T], N))), Ms), atom(T), atom(N), \+ catch(cpp_class_l(T, _), _, fail), catch(ccl_typedef_of(T, _), _, fail), catch(ccl_resolve_type(base([], [typedef(T)]), R), _, fail), ( ccl_is_arith(R) ; R = ptr(_, _) ), !, ck_c_type_text(R, S), Ws = ['\'', T, '\' (aka \'', S, '\') is not a class, namespace, or enumeration'].
cpp_class_fault_(_, _, _, Ms, Lm, said([W]), none) :- member(friend(Lm, [friend_class(N)]), Ms), nb_current('$ccl_bare_friends', Fs), memberchk(Lm-N, Fs), \+ cpp_rc_known(N), \+ catch('$cpp_ns_names'([N]), _, fail), member(W, ['a type specifier is required for all declarations', 'friends can only be classes or functions']).
cpp_class_fault_(L, C, _, Ms, ML, W, none) :- member(member(T0, N, _), Ms), atom(N), cpp_static_quals(T0, Q), memberchk(static, Q), memberchk(inline, Q), ( memberchk(const, Q) ; memberchk(constexpr, Q) ), \+ memberchk(default_init(N, _), Ms),   % a const static member that its class default-initializes ([dcl.init.general]/7; 1.6.219)
    catch(cpp_static_type(T0, T1), _, fail), catch(cpp_in_class(C, cpp_type(T1, T2)), _, fail), cpp_const_object_type(T2, T), cpp_const_class_default(T, W), cpp_member_line(L, N, T0, ML).
cpp_class_fault_(L0, C, _, Ms, L, W, Nt) :- cpp_dmi_needed(L0, C, Ms, L, W, Nt).   % a nested class's default member initializer needed too early (1.6.214)
%% ... the members of a union, the class's or an anonymous one's in it
cpp_union_scope(C, Ms, Ms) :- catch('$cpp_union'(C), _, fail).
cpp_union_scope(_, Ms, Ns) :- member(nested(base(_, [U])), Ms), ( U = union(anon, Ns) ; U = class(union, anon, _, Ns) ), is_list(Ns).
cpp_over_parts(method(L, Sp, _, N, Ps, V, B0), L, Sp, N, Ps, V, B) :- N \= operator(conv(_)), ( memberchk(deleted, Sp) -> B = delete ; B = B0 ).
cpp_over_parts(dtor(L, Sp, B), L, Sp, '$dtor', [], false, B).
cpp_over_found(C, Bs, N, Sp, Ps, V, B, L) :- ( N == '$dtor' -> cpp_over_dtor(Bs, B, L) ; memberchk(static, Sp) -> member(Q, [[], [const], [volatile], [const, volatile]]), catch(cpp_overridden_at(C, Bs, N, Q, Ps, V, B, L), _, fail) ; catch(cpp_overridden_at(C, Bs, N, Sp, Ps, V, B, L), _, fail) ), !.
cpp_over_dtor(Bs, B, L) :- member(B0, Bs), atom(B0), cpp_class(B0, cls(_, _, Ms, _, _, _)), ( member(dtor(L0, Sp, _), Ms) -> ( memberchk(virtual, Sp) -> true ; cpp_direct_bases(B0, Bs1), member(B2, Bs1), cpp_base_virtual([base(public, B2)], '$dtor') ), B = B0, L = L0 ; cpp_direct_bases(B0, Bs2), cpp_over_dtor(Bs2, B, L) ), !.
cpp_over_nx(C, N, Sp, R) :- ( memberchk(noexcept, Sp) -> R = yes ; memberchk(noexcept(E), Sp) -> catch(cpp_in_class(C, cpp_const_value(E, V)), _, fail), ( ( V == 0 ; V == bool(false) ; V == bool(0) ; V == false ) -> R = no ; R = yes ) ; N == '$dtor' -> R = yes ; R = no ).
cpp_twice_init(C, Inits, L, said(Ws), gnotes([n(line(L), ['previous initialization is here'])])) :- append(_, [init(N, _)|R], Inits), atom(N), memberchk(init(N, _), R), !, ( catch(cpp_data_member(C, N, _), _, fail) -> Ws = ['multiple initializations given for non-static member \'', N, '\''] ; Ws = ['multiple initializations given for base \'', N, '\''] ).
%% ... in the words of the class whose member the definition is, out of it (1.6.214; [basic.lookup.unqual]/7): `int A::g(int k = s()) { ... }' over `static int s();' of A was `use of undeclared identifier 's''
cpp_default_in(function(_, _, _, scoped(P, _), _, _, _), C) :- catch(cpp_scope_class(P, C), _, fail), atom(C), !.
cpp_default_in(_, none).
%% ... an instance of a class template (cpp_of_instance/1 names its template), whose text's names the read has asked: its members are not all known where it is made
cpp_dflt_instance(C) :- ( nb_getval('$cpp_making', [_|_]) -> true ; C \== none, catch('$cpp_inst'(C, inst(_, _)), _, fail), \+ cpp_class_spec_own(C) ), !.   % (an explicit specialization is a class of its own, 1.6.285)
%% ... a function's name that nothing declares in its own default argument: the read's word (ccl_uses_check/1)
cpp_default_self(I, Ps) :- ( I = template(_, _, J) -> true ; J = I ), ( J = function(_, _, _, N, _, _, _) ; J = declaration(_, _, _, [var(N, fn(_, _, _), _)|_]) ), atom(N), member(param(_, _, D), Ps), ck_sub_term(X, D), X == id(N), \+ cpp_decl_seen(d(N, _, _, _, _)), !.
cpp_default_misfit(C, Ex, Ps, L, W) :- member(P, Ps), P = param(T, N, D), nonvar(D), D \== none, D \= init(_), \+ cpp_tdef_dep(D, Ex), \+ ( cpp_rc_free_names(D, Ns, []), member(X, Ns), \+ cpp_rc_known(X) ),
    ( cpp_default_own(C, L, Ps/N, D, W) -> cpp_dflt_bad_note(D) ; \+ cpp_has_auto(T), \+ cpp_tdef_dep(T, Ex), catch(( C == none -> cpp_default_word(none, T, N, D, L, W) ; cpp_in_class(C, cpp_default_word(C, T, N, D, L, W)) ), _, fail) ).
%% ... and a fault of its own, whatever the parameter is: `int f(int a = A::m);', `= k(1)', `= A().n'
cpp_default_own(C, _, _, D, _) :- ( D == nullptr ; functor(D, K, 1), memberchk(K, [int, uint, long, ulong, float, chr, str]) ; ck_sub_term(X, D), compound(X), functor(X, F, _), sub_atom(F, 0, _, _, lambda) ; cpp_dflt_instance(C) ), !, fail.   % ... an instance's is its template's
cpp_default_own(_, _, _, D, static_this) :- ck_sub_term(T, D), T == this, !.
cpp_default_own(C, L, Ps/N0, D, W) :- ( C == none -> G = cpp_expr(none, D, E) ; \+ cpp_default_named(C, [param(none, none, D)], _), cpp_arg_text_fsig(C, S), G = cpp_in_class(C, cpp_with_fsig(S, cpp_with_this(C, cpp_expr(C, D, E)))) ),
    nb_setval('$cpp_dflt_now', now(C, D, Ps)), ( catch(( cpp_unevaluated(( nb_setval('$cpp_uneval', no), G )) -> cpp_dflt_walk_note(L, N0/Ps, E), W0 = none ; W0 = none ), error(not_lowered(W0), _), true) -> true ; W0 = none ), nb_setval('$cpp_dflt_now', none), \+ memberchk(W0, [none, dflt_self]),
    ( W0 = static_member_use(N) -> W = fault(['invalid use of non-static data member \'', N, '\'']) ; W0 = dflt_later(N, Cn, Ln) -> W = with_notes(fault(['use of default argument to function \'', N, '\' that is declared later in class \'', Cn, '\'']), [n(Ln, ['default argument declared here'])]) ; W = W0 ).
cpp_dflt_walk_note(L, K, E) :- ( nonvar(E), catch(cpp_overload_marker(E), _, fail) -> true ; catch('$cpp_dflt_walk'(L, K0, E0), _, fail), K0 == K, E0 == E -> true ;   % (a set's name is its target's, 1.6.300: `int (*i)(int) = &n::k;' of a class beside another namespace's k was `use of undeclared identifier 'k'')
    assertz('$cpp_dflt_walk'(L, K, E)) ).   % once a parameter or a member K
cpp_init_own(C, L, N-X, W) :- ( catch(( cpp_unevaluated(( nb_setval('$cpp_uneval', no), cpp_in_class(C, cpp_with_fsig(none, cpp_with_this(C, cpp_expr(C, X, E)))) )) -> cpp_dflt_walk_note(L, C/N, E), W = none ; W = none ), error(not_lowered(W), _), true) -> true ; W = none ), W \== none.
%% ... as a static member function's body, which has no object and no `this' ([dcl.fct.default]/9, [expr.prim.this]/3)
cpp_arg_text_fsig(C, fsig(member, C, none, base([], [void]), [], false, [static], none)).
%% ... a reference's to no class, each member's of the class at its line (1.6.214): `S(int &r = 5) {}' and `int f(double &r = gi);' in one class, the first alone was said, its note at the class's line
cpp_default_word(_, T0, N, D, L, W) :- cpp_type(T0, T), ( T = ref(_, X) ; T = rref(_, X) ), \+ cpp_rec_tag(X, _), !, catch(cpp_at_line(L, cpp_ref_init_check(T, D)), error(not_lowered(W0), _), true), nonvar(W0), cpp_default_noted(L, N, W0, W).
cpp_default_word(C, T0, N, D, L, W) :- cpp_unevaluated(cpp_expr(C, D, A)), cpp_type(T0, T), \+ cpp_null_to_pointer(T, D),   % (`int *p = NULL' is the null pointer, whose own form the walk folds, 1.6.214)
    ( cpp_record_scalar(T, D, A, W0) -> true ; cpp_arg_misfit_word(param(T, N), A, W0) -> true ; cpp_arg_plain_words([param(T, N)], [A], W0) ), cpp_default_noted(L, N, W0, W), cpp_dflt_bad_note(D).
cpp_default_noted(L, N, W0, with_notes(W1, Ns3)) :- cpp_at_line(L, cpp_param_noted(N, W0, with_notes(W1, Ns1))), append(Ns2, [n(_, S)], Ns1), append(Ns2, [n(L, S)], Ns3).
cpp_default_undeclared(C, Ps, undeclared_use(N)) :- \+ cpp_dflt_instance(C), member(param(_, _, D), Ps), nonvar(D), cpp_rc_free_names(D, Ns, []), member(N, Ns), \+ cpp_rc_known(N), \+ ( C \== none, catch(( cpp_has_member(C, N) -> true ; cpp_class_typedef(C, N, _) ), _, fail) ),  \+ ( member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ) ), cpp_dflt_bad_note(D).
%% ... one that names a parameter of its function or a data member of its class ([dcl.fct.default]/9), but in an operand that is not evaluated (1.6.214)
cpp_default_named(C, Ps, fault([Wd, N, ''''])) :- member(param(_, _, D), Ps), compound(D), cpp_dflt_evals(D, N), ( ( member(param(_, N1), Ps) ; member(param(_, N1, _), Ps) ), N1 == N -> Wd = 'default argument references parameter \'' ; atom(C), C \== none, \+ cpp_static_member_named(C, N), catch(cpp_data_member(C, N, _), _, fail) -> Wd = 'invalid use of non-static data member \'' ), cpp_dflt_bad_note(D).
cpp_static_member_named(C, N) :- ( catch(cpp_static_member(C, N, _), _, fail) -> true ; catch('$cpp_sinit'(C, N, _), _, fail) ).
cpp_dflt_evals(id(N), N) :- !, atom(N).
cpp_dflt_evals(X, N) :- compound(X), functor(X, F, _), \+ sub_atom(F, 0, _, _, lambda), \+ memberchk(F, [sizeof, sizeof_type, alignof, alignof_expr, alignof_type, decltype, typeid, noexcept, noexcept_expr, requires, base, scoped, tmpl, member, arrow, str]), X =.. [_|As], member(A, As), cpp_dflt_evals(A, N).
cpp_dflt_evals(X, N) :- compound(X), ( X = member(A, _) ; X = arrow(A, _) ), cpp_dflt_evals(A, N).
%% ... A DEFAULT ARGUMENT AT FAULT IS SAID WHERE IT STANDS AND BY NO CALL THAT TAKES IT (1.6.214, cpp_fill_defaults/3)
cpp_dflt_bad_note(D) :- ( catch('$cpp_dflt_bad'(D), _, fail) -> true ; assertz('$cpp_dflt_bad'(D)) ).
%% A NESTED CLASS'S DEFAULT MEMBER INITIALIZER THAT THE CLASS AROUND IT NEEDS BEFORE IT IS COMPLETE (1.6.214; [class.mem.general]/7, clang's
%% BuildCXXDefaultInitExpr): `struct Engine { struct Options { int size = 4; }; Engine(Options o = Options()); };' was taken, which clang++ and g++
%% refuse. A default argument, a noexcept specification, a static member's initializer, an enumerator, a member's type and a static assertion of the class or
%% of one nested in it are read before the initializers of its nested classes, so an object made there with one of them is an error: `default member
%% initializer for 'size' needed within definition of enclosing class 'Engine' outside of member functions'. `T()', `new T' and a member or a base of T ask
%% the exception specification of T's default constructor, once a class, each of its members said at the class with a note of each constructor; the braces
%% of an aggregate, `T{}', `{}' and `T{1}', say the first member that they leave out where they stand, at each use. A constructor that the program wrote,
%% a body, a member's own default initializer and a class template's instance need none
cpp_dmi_needed(L0, C, Ms, L, said(['default member initializer for \'', F, '\' needed within definition of enclosing class \'', B, '\' outside of member functions']), gnotes(Ns)) :-
    atom(C), \+ cpp_enclosing(C, _), \+ catch('$cpp_inst'(C, _), _, fail), once(( member(nested(base(_, [X])), Ms), cpp_dmi_record(X, _, _, Ms1), cpp_dmi_some(Ms1) )),
    findall(U, ( member(Ph, [now, later]), cpp_dmi_use([s(C, Ms)], L0, Ph, U) ), Us), Us \== [], cpp_dmi_errs(Us, L0, [], Es), Es \== [], cpp_outer_name(C, B), member(e(L, F, Ns, _), Es).
cpp_dmi_some(Ms) :- member(M, Ms), ( M = default_init(_, _) ; M = nested(base(_, [X])), cpp_dmi_record(X, _, _, Ms1), cpp_dmi_some(Ms1) ), !.
%% ... the objects made in the class's declarations: u(Scopes, Type, How, Line), the ones read at once before the ones that wait for its end
cpp_dmi_use(Sc, L0, Ph, U) :- Sc = [s(P, Ms)|_], member(M, Ms), cpp_dmi_use_in(M, P, Ms, Sc, L0, Ph, U).
cpp_dmi_use_in(nested(base(_, [E])), _, _, Sc, L0, now, U) :- ( E = enum(_, Es) ; E = enum_class(_, Es) ), !, is_list(Es), member(enumerator(N, X), Es), compound(X), cpp_dmi_tok_line([tok(id, N, L), tok(p, '=', _)], L0, L), cpp_dmi_of(X, none, Sc, L, U).
cpp_dmi_use_in(nested(base(_, [X])), P, _, Sc, L0, Ph, U) :- !, cpp_dmi_record(X, N, _, Ms1), atomic_list_concat([P, N], '.', P1), cpp_dmi_use([s(P1, Ms1)|Sc], L0, Ph, U).
cpp_dmi_use_in(default_init(N, X), _, Ms, Sc, _, now, U) :- !, member(member(T, N0, _), Ms), N0 == N, cpp_static_quals(T, Q), memberchk(static, Q), memberchk(dmi_line(N, L), Ms), integer(L), cpp_dmi_of(X, T, Sc, L, U).
cpp_dmi_use_in(static_assert(L, X, _), _, _, Sc, _, now, U) :- !, integer(L), cpp_dmi_of(X, none, Sc, L, U).
cpp_dmi_use_in(member(T, N, _), _, Ms, Sc, L0, now, U) :- atom(N), T \= fn(_, _, _),
    ( ck_sub_term(Y, T), compound(Y), ( Y = arr(X, _) ; Y = decltype(_), X = Y ), compound(X), cpp_dmi_made(X, T1, How) ; cpp_static_quals(T, Q), memberchk(static, Q), memberchk(inline, Q), \+ memberchk(default_init(N, _), Ms), cpp_dmi_elem(T, T1), How = ctor ), cpp_member_line(L0, N, T, L), U = u(Sc, T1, How, L).
cpp_dmi_use_in(M, _, _, Sc, _, later, U) :- cpp_dmi_fn(M, L, Ps, Sp), integer(L), ( is_list(Ps), member(param(T, _, X), Ps), nonvar(X), X \== none ; is_list(Sp), member(noexcept(X), Sp), T = none ), cpp_dmi_of(X, T, Sc, L, U).
cpp_dmi_fn(method(L, Sp, _, _, Ps, _, _), L, Ps, Sp).
cpp_dmi_fn(ctor(L, Sp, Ps, _, _), L, Ps, Sp).
cpp_dmi_fn(dtor(L, Sp, _), L, [], Sp).
cpp_dmi_fn(template(_, _, M), L, Ps, Sp) :- cpp_dmi_fn(M, L, Ps, Sp).
cpp_dmi_fn(friend(_, [M]), L, Ps, Sp) :- cpp_dmi_fn(M, L, Ps, Sp).
cpp_dmi_record(X, N, Bs, Ms) :- compound(X), ( X = class(_, N, Bs, Ms) -> true ; X = struct(N, Ms) -> Bs = [] ; X = union(N, Ms), Bs = union ), atom(N), N \== anon, is_list(Ms).
cpp_dmi_of(X, T, Sc, L, u(Sc, B, agg(Is), L)) :- compound(X), X = init(Is), !, T \== none, ( ( T = ref(_, B) ; T = rref(_, B) ) -> true ; B = T ).
cpp_dmi_of(X, _, Sc, L, u(Sc, T, How, L)) :- cpp_dmi_made(X, T, How).
cpp_dmi_made(X, T, How) :- compound(X), X \= lambda(_, _, _, _), ( X = braced_temp(call(T0, Is)) -> ( member(Y, Is), cpp_dmi_made(Y, T, How) ; T = T0, How = agg(Is) ) ; ( X = call(T, []) ; X = new_default(T) ; X = new(T, []) ; X = new_array(T, _) ) -> How = ctor ; X = new_brace(T, Is) -> How = agg(Is)
    ; X =.. [F|Ys], member(Y, Ys), cpp_dmi_made(Y, T, How0), ( How0 == ctor, memberchk(F, [noexcept_expr, sizeof, alignof_expr, decltype, decltype_expr]) -> How = asked ; How = How0 ) ).
%% ... the nested class that a type names from the scopes, k(Its name, Its bases, Its members, Its scopes)
cpp_dmi_class(Sc, base(_, [T]), K) :- !, cpp_dmi_class(Sc, T, K).
cpp_dmi_class(Sc, typedef(N), K) :- !, cpp_dmi_class(Sc, N, K).
cpp_dmi_class(Sc, id(N), K) :- !, cpp_dmi_class(Sc, N, K).
cpp_dmi_class(Sc, scoped([P|Ps], N), K) :- !, atom(P), cpp_dmi_class(Sc, P, k(_, _, Ms, Sc1)), Sc1 = [S|_], S = s(_, Ms), ( Ps == [] -> T = N ; T = scoped(Ps, N) ), cpp_dmi_class([S], T, K).
cpp_dmi_class([s(P, Ms)|Sc], N, K) :- atom(N), ( member(M, Ms), ( M = nested(base(_, [X])) ; M = typedef(_, [var(_, base(_, [X]), _)]) ), cpp_dmi_record(X, N, Bs, Ms1) -> atomic_list_concat([P, N], '.', P1), K = k(P1, Bs, Ms1, [s(P1, Ms1), s(P, Ms)|Sc]) ; member(typedef(_, [var(N, base(_, [X]), _)]), Ms) -> ( cpp_dmi_record(X, N1, _, _) -> true ; X = typedef(N1) ), N1 \== N, cpp_dmi_class([s(P, Ms)|Sc], N1, K) ; cpp_dmi_class(Sc, N, K) ).
%% ... and the errors e(Line, Member, Notes, How), Sd the classes whose constructor is asked already
cpp_dmi_errs([], _, _, []).
cpp_dmi_errs([u(Sc, T, How, L)|Us], L0, Sd, Es) :- ( cpp_dmi_class(Sc, T, K) -> cpp_dmi_walk(How, K, L0/L, [], Sd, Sd1, E0, []), ( append(E1, [E|_], E0), E = e(_, _, _, agg) -> append(E1, [E], E2) ; E2 = E0 ) ; Sd1 = Sd, E2 = [] ), append(E2, Es1, Es), cpp_dmi_errs(Us, L0, Sd1, Es1).
cpp_dmi_walk(agg(Is), K, L, Ch, Sd, Sd1, Es, Es1) :- !, K = k(P, Bs, Ms, Sc),
    (   catch(cpp_agg_at_level(P), _, fail) -> ( Is == [] -> cpp_dmi_bases(Bs, agg, Sc, L, Ch, Sd, Sd2, Es, Es2), cpp_dmi_members(Ms, Ms, agg, Sc, L, Ch, Sd2, Sd1, Es2, Es1) ; Bs == [], cpp_dmi_left(Is, Ms, Ms1, Ws) -> cpp_dmi_lists(Ws, Sc, L, Ch, Sd, Sd2, Es, Es2), cpp_dmi_members(Ms1, Ms, agg, Sc, L, Ch, Sd2, Sd1, Es2, Es1) ; Sd1 = Sd, Es1 = Es )
    ;   Is == [] -> cpp_dmi_walk(ctor, K, L, Ch, Sd, Sd1, Es, Es1) ; Sd1 = Sd, Es1 = Es ).
cpp_dmi_walk(How, k(P, Bs, Ms, Sc), L0/L, Ch, Sd, Sd1, Es, Es1) :- \+ memberchk(P, Sd), dr_class_spelled(P, S1), cpp_outer_name(P, N),
    ( member(ctor(_, _, _, _, _), Ms) -> member(ctor(_, Sp, [], _, default), Ms), ( ( memberchk(noexcept, Sp) ; member(noexcept(_), Sp) ) -> Ch == [], How == ctor, W = ['in defaulted default constructor for \'', S1, '\' first required here'] ; true ) ; true ), !,
    ( var(W) -> W = ['in evaluation of exception specification for \'', S1, '::', N, '\' needed here'] ; true ), Ch1 = [n(line(L), W)|Ch], ( cpp_dmi_line(Ms, N, L0, LC) -> true ; LC = L ),
    cpp_dmi_bases(Bs, asked, Sc, L0/LC, Ch1, [P|Sd], Sd2, Es, Es2), cpp_dmi_members(Ms, Ms, asked, Sc, L0/LC, Ch1, Sd2, Sd1, Es2, Es1).
cpp_dmi_walk(_, _, _, _, Sd, Sd, Es, Es).
%% ... the members that an aggregate's braces give no item, positional ones that are literals or lists, or designated ones, and the lists that they give to others
cpp_dmi_left(Is, Ms, Ms1, Ws) :- Is = [item([_|_], _)|_], !, findall(F, member(item([field(F)|_], _), Is), Fs), findall(M, ( member(M, Ms), \+ ( M = member(_, F1, _), memberchk(F1, Fs) ), \+ ( M = default_init(F1, _), memberchk(F1, Fs) ) ), Ms1),
    findall(T-Is1, ( member(item([field(F2)], init(Is1)), Is), member(member(T, F2, _), Ms) ), Ws).
cpp_dmi_left(Is, Ms, Ms1, Ws) :- findall(X, ( member(I, Is), ( I = item([], X) -> true ; X = I ) ), Xs), \+ ( member(X1, Xs), \+ ( compound(X1), functor(X1, F, _), memberchk(F, [int, float, char, str, bool, init]) ) ), cpp_dmi_drop(Xs, Ms, Ms1, Ws).
cpp_dmi_drop([], Ms, Ms, []) :- !.
cpp_dmi_drop(Xs, [M|Ms], Ms1, Ws) :- ( cpp_dmi_data(M, T, _) -> Xs = [X|Xs1], ( X = init(Is) -> Ws = [T-Is|Ws1] ; Ws = Ws1 ) ; Xs1 = Xs, Ws = Ws1 ), cpp_dmi_drop(Xs1, Ms, Ms1, Ws1).
cpp_dmi_lists([], _, _, _, Sd, Sd, Es, Es).
cpp_dmi_lists([T-Is|Ws], Sc, L, Ch, Sd, Sd1, Es, Es1) :- ( T = base(_, _), cpp_dmi_class(Sc, T, K) -> cpp_dmi_walk(agg(Is), K, L, Ch, Sd, Sd2, Es, Es2) ; Sd2 = Sd, Es2 = Es ), cpp_dmi_lists(Ws, Sc, L, Ch, Sd2, Sd1, Es2, Es1).
cpp_dmi_data(member(T, F, _), T, F) :- atom(F), T \= fn(_, _, _), \+ ( cpp_static_quals(T, Q), memberchk(static, Q) ).
cpp_dmi_bases([B|Bs], How, Sc, L, Ch, Sd, Sd1, Es, Es1) :- !, ( B = base(_, N), Sc = [_|Sc1], cpp_dmi_class(Sc1, N, K) -> cpp_dmi_inner(How, K, L, Ch, Sd, Sd2, Es, Es2) ; Sd2 = Sd, Es2 = Es ), cpp_dmi_bases(Bs, How, Sc, L, Ch, Sd2, Sd1, Es2, Es1).
cpp_dmi_bases(_, _, _, _, _, Sd, Sd, Es, Es).
cpp_dmi_members([], _, _, _, _, _, Sd, Sd, Es, Es).
cpp_dmi_members([M|Ms], Ms0, How, Sc, L, Ch, Sd, Sd1, Es, Es1) :- L = _/L1,
    (   cpp_dmi_data(M, T, F) -> ( member(default_init(F, _), Ms0) -> ( memberchk(dmi_line(F, LF), Ms0) -> true ; LF = L1 ), append(Ch, [n(line(LF), ['default member initializer declared here'])], Ns), Ch1 = [], Sd2 = Sd, Es = [e(L1, F, Ns, How)|Es2]
        ; cpp_dmi_elem(T, T1), cpp_dmi_class(Sc, T1, K) -> Ch1 = Ch, cpp_dmi_inner(How, K, L, Ch, Sd, Sd2, Es, Es2) ; Ch1 = Ch, Sd2 = Sd, Es2 = Es )
    ;   Ch1 = Ch, Sd2 = Sd, Es2 = Es ), cpp_dmi_members(Ms, Ms0, How, Sc, L, Ch1, Sd2, Sd1, Es2, Es1).
cpp_dmi_inner(agg, K, L, Ch, Sd, Sd1, Es, Es1) :- !, cpp_dmi_walk(agg([]), K, L, Ch, Sd, Sd1, Es, Es1).
cpp_dmi_inner(How, K, L, Ch, Sd, Sd1, Es, Es1) :- cpp_dmi_walk(How, K, L, Ch, Sd, Sd1, Es, Es1).
cpp_dmi_elem(arr(_, T), T1) :- !, cpp_dmi_elem(T, T1).
cpp_dmi_elem(T, T) :- T = base(_, [typedef(_)]).
%% ... the line of the nested class's name: before its first member's, else the first that begins its body after the class around it
cpp_dmi_line(Ms, N, _, L) :- findall(X, member(dmi_line(_, X), Ms), Xs), Xs \== [], !, min_list(Xs, X0), nb_getval('$ccl_src_file', F), catch(cpp_tag_line(F, N, X0, L), _, fail).
cpp_dmi_line(_, N, L0, L) :- findall(X, ( member(P, ['{', ':']), cpp_dmi_tok_line([tok(kw, _, _), tok(id, N, X), tok(p, P, _)], L0, X) ), Xs), Xs \== [], min_list(Xs, L).
cpp_dmi_tok_line(Ps, L0, L) :- nb_getval('$ccl_src_file', F), catch(dr_en_toks(F, Ts), _, fail), append(Ps, _, Qs), append(_, Qs, Ts), integer(L), L >= L0, !.
%% ... an override whose result is neither the overridden function's nor a pointer or a reference to a class
cpp_override_result(C, Bs, M, Sp, Ps, V, R, said(['virtual function \'', M, '\' has a different return type (\'', TA, '\') than the function it overrides (which has return type \'', TB, '\')']), gnotes([n(line(LB), ['overridden virtual function is here'])])) :-
    catch(cpp_with_bases(C, Bs, ( cpp_in_class(C, cpp_slot_key_of(M, Sp, Ps, V, K0)), cpp_in_class(C, cpp_type(R, T0)), ccl_resolve_type(T0, T) )), _, fail), member(base(_, B0), Bs), cpp_base_known(B0, B), cpp_overridden(B, M, K0, LB, B1, R1),
    catch(( cpp_in_class(B1, cpp_type(R1, T10)), ccl_resolve_type(T10, T1) ), _, fail), \+ ( cpp_class_pointee(T), cpp_class_pointee(T1) ),
    ccl_type_canon(T, K), ccl_type_canon(T1, K1), K \== K1, \+ ( member(X, [T, T1]), ck_sub_term(A, X), A == auto ), ir_type_aka(T0, TA), ir_type_aka(T10, TB), TA \== TB, !.   % (GCC's `unavailable' on one of them is no part of its type)
cpp_class_pointee(T) :- ( T = ptr(_, X) ; T = ref(_, X) ; T = rref(_, X) ), ( cpp_record_type(X) -> true ; cpp_result_tag(X, Y), catch(ir_cpp_incomplete_name(Y), _, fail) ), !.   % (one declared alone too)
%% ... the function that it overrides, by its slot: of the nearest class that declares one
cpp_overridden(B, M, K, L, C, R) :- cpp_class(B, cls(_, _, Ms, _, _, Slots)), cpp_slot_arity(K, A),
    (   memberchk(slot(M, K, _, _, _), Slots), member(method(L0, Qs, R0, M, Ps, V, _), Ms), integer(L0), length(Ps, A), \+ memberchk(forwarded, Qs), cpp_slot_fits(B, M, A, Qs, Ps, V, K) -> L = L0, C = B, R = R0
    ;   catch(cpp_direct_bases(B, Bs), _, fail), member(B1, Bs), atom(B1), cpp_overridden(B1, M, K, L, C, R) ), !.
%% a return of the body's own, not of a lambda or of a local class's member there (1.6.196): `S() { auto g = [] { return 1; }; }' was refused
cpp_own_return(R0, R) :- nonvar(R0), R0 = return(_, _), !, R = R0.
cpp_own_return(T, R) :- compound(T), functor(T, F, _), \+ memberchk(F, [lambda, class]), arg(_, T, A), cpp_own_return(A, R).
cpp_method_spec_fault(_, Sp, _, _, static_const) :- memberchk(static, Sp), memberchk(const, Sp).
cpp_method_spec_fault(_, Sp, _, B, constexpr_virtual) :- B \== none, memberchk(constexpr, Sp), memberchk(virtual, Sp), \+ ccl_std_at_least(20).   % ([dcl.constexpr]/3 below C++20; 1.6.214): it built
cpp_method_spec_fault(_, Sp, _, _, virtual_place) :- memberchk(virtual, Sp), memberchk(static, Sp).
cpp_method_spec_fault(_, Sp, _, _, explicit_place) :- memberchk(explicit, Sp).
cpp_method_spec_fault(Bs, Sp, M, pure, pure_nonvirtual(M)) :- \+ memberchk(virtual, Sp), \+ cpp_base_virtual(Bs, M).
cpp_method_spec_fault(Bs, Sp, M, _, W) :- memberchk(override, Sp), \+ cpp_base_virtual(Bs, M), ( memberchk(virtual, Sp) -> W = override_none(M) ; W = override_nonvirtual ).
cpp_method_spec_fault(Bs, Sp, M, _, final_nonvirtual) :- memberchk(final, Sp), \+ memberchk(virtual, Sp), \+ memberchk(override, Sp), \+ cpp_base_virtual(Bs, M).
cpp_method_spec_fault(Bs, _, M, _, overrides_final(M)) :- member(base(_, B0), Bs), atom(B0), cpp_base_key(B0, B), '$cpp_final_fn'(A, M), cpp_derives(B, A), !.
%% A STATIC DATA MEMBER'S INITIALIZER IN ITS CLASS (1.6.214; [class.static.data]/4, clang's Sema::AddInitializerToDecl): one that is not const `must be initialized out of line',
%% a const floating one needs constexpr, with a note, and so does a const one of another literal type, and one of no literal type is initialized out of line; an inline and a
%% constexpr one are right. A class template's at its definition where its type depends on nothing, else in each instance
%% ... asked of the evaluator, which refuses only where it met a fault (cpp_eval_said/2)
cpp_static_cx(C, L, _, E, [n(L, ['initializer of \'', K, '\' is not a constant expression']), n(LK, ['declared here'])]) :- catch('$cpp_cx_bad'(D, K, LK), _, fail), ck_sub_term(X, E), compound(X), ( X = id(K) ; X = scoped(_, K) ), ( D == C ; cpp_derives(C, D) ; cpp_within_class(C, D) ), !.   % one that names a member refused before it
cpp_static_cx(C, L, T0, init(Is), Ns) :- cpp_type(T0, arr(_, T)), cpp_class_of_type(T, TC), cpp_has_ctors(TC), \+ cpp_aggregate_class(TC), !, member(item(_, E), Is), E \= init([]), cpp_static_cx(C, L, T, E, Ns), !.   % an array's items, each by its constructor
cpp_static_cx(C, L, T0, E0, Ns) :- cpp_type(T0, T), T \= ref(_, _), T \= rref(_, _), nb_setval('$cpp_line', L), cpp_eval_watch,
    (   cpp_class_of_type(T, TC), cpp_has_ctors(TC), \+ cpp_aggregate_class(TC) -> nb_setval('$cpp_ctor_av', none), E = E0, \+ catch(cpp_isolated(cpp_fold_quietly(T, TC, E0, _)), error(not_lowered(_), _), fail)   % by the constructor that its braces choose
    ;   cpp_unbrace(E0, E), cpp_unevaluated(cpp_expr(C, E, E1)), ( catch(ccl_const_ub(E1, U), _, fail), catch(dr_ub_words(U, Ws), _, fail) -> Ns = [n(L, Ws)] ; \+ ( catch(cpp_with_ce(cpp_eval_init(T, E1, [], _, _)), _, fail), \+ nb_current('$cpp_eval_soft', why(_, _, _)) ) ) ),
    ( nonvar(Ns) -> true ; nb_current('$cpp_eval_soft', why(_, _, _)) -> cpp_eval_soft_first ; true ), ( nonvar(Ns) -> true ; cpp_eval_said(L, Ns) -> true ; nonvar(E1), ccl_cv_undivided(E1, E2), E2 \== E1 -> Ns = [n(L, ['division by zero'])] ; catch(ccl_nc_why(L, E, F, Ns0), _, fail), cpp_nc_notes(Ns0, F, Ns) ).
%% ... and a refused one is written nowhere, where the lowering would say its `division by zero is undefined' too
cpp_static_cx_bad(C, N, L) :- ( nb_current('$cpp_rec', item) -> ( catch('$cpp_cx_bad'(C, N, _), _, fail) -> true ; assertz('$cpp_cx_bad'(C, N, L)) ), retractall('$cpp_sinit'(C, N, _)), retractall('$cpp_sfold'(C, N, _)) ; true ).
cpp_within_class(D, C) :- cpp_enclosing(D, E), E \== D, ( E == C -> true ; cpp_within_class(E, C) ).
cpp_static_member_init(Ms, T, N, Lm) :- member(member(T0, N, _), Ms), atom(N), cpp_static_quals(T0, Q), memberchk(static, Q), \+ memberchk(constexpr, Q), \+ memberchk(inline, Q), memberchk(default_init(N, E), Ms), memberchk(dmi_line(N, Lm), Ms), integer(Lm), cpp_static_deduced(T0, E, T).
%% ... `static const auto u = 7u;' by the type that its initializer gives, one that the read does not tell unasked (1.6.214)
cpp_static_deduced(T, _, T) :- \+ ck_sub_term(auto, T), !.
cpp_static_deduced(base(Q, [auto]), E, T) :- catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, catch(ccl_resolve_type(T0, R), _, fail),
    ( R = base(_, S) -> T = base(Q, S) ; R = ptr(_, base(QP, S)), subtract(Q, [static], Q1), T = ptr(Q1, base([static|QP], S)) ).
cpp_const_object_type(arr(N, T0), arr(N, T)) :- !, cpp_const_object_type(T0, T).
cpp_const_object_type(base(_, S), base([const], S)).
cpp_static_quals(base(Q, _), Q) :- !, is_list(Q).
cpp_static_quals(T, Q) :- ( T = ptr(_, X) ; T = arr(_, X) ; T = ref(_, X) ; T = rref(_, X) ), !, cpp_static_quals(X, Q).
cpp_static_init_word(T, _, _, fault(['non-const static data member must be initialized out of line']), none) :- \+ cpp_static_const(T), !.
cpp_static_init_word(T, T0, L, W, Nt) :- ccl_resolve_type(T, R), \+ ccl_is_integer(R), \+ cpp_enum_type(R, _), \+ R = base(_, [bool]), cpp_written_text(T0, T, A),
    (   ccl_is_float(R) -> W = with_notes(fault(['in-class initializer for static data member of type \'', A, '\' requires \'constexpr\' specifier [-Wstatic-float-init]']), [n(L, ['add \'constexpr\''])]), Nt = none
    ;   catch(cpp_literal_class(R, C), _, fail), catch(cpp_nonliteral(C, 6, _), _, fail) -> W = fault(['static data member of type \'', A, '\' must be initialized out of line']), Nt = none
    ;   W = fault(['in-class initializer for static data member of type \'', A, '\' requires \'constexpr\' specifier']), Nt = none ).
%% ... a declared type as its class writes it: a class's typedef with what it is, a namespace's class by the name alone
cpp_written_text(T00, T10, A) :- cpp_static_unquals(T00, T0), cpp_static_unquals(T10, T1), ( nb_getval('$cpp_class_ctx', C) -> true ; C = none ),
    (   catch(cpp_src_walk(T0, C, T2, [_|_]), _, fail) -> ir_type_aka(T2, A)
    ;   ir_type_aka(T1, A0), ( ck_sub_term(typedef(N), T0), atom(N), atom_concat('::', N, N1), sub_atom(A0, B, _, Af, N1), \+ sub_atom(A0, _, _, _, '(aka'), sub_atom(A0, 0, B, _, H0), sub_atom(A0, _, Af, 0, R), \+ sub_atom(H0, _, _, _, '<') -> ( sub_atom(H0, B1, 1, _, ' ') -> sub_atom(H0, 0, B1, _, H1), atom_concat(H1, ' ', H) ; H = '' ), atomic_list_concat([H, N, R], A) ; A = A0 ) ).
cpp_static_unquals(base(Q, S), base(Q1, S)) :- !, exclude(==(static), Q, Q1).
cpp_static_unquals(T, T1) :- T =.. [F, A, X], memberchk(F, [ptr, arr, ref, rref]), !, cpp_static_unquals(X, X1), T1 =.. [F, A, X1].
cpp_static_unquals(T, T).
cpp_static_const(T) :- ccl_resolve_type(T, R), ( R = arr(_, E) -> cpp_static_const(E) ; ( R = base(Q, _) ; R = ptr(Q, _) ), is_list(Q), memberchk(const, Q) ), !.
%% ... what an instance has from its template's own text, said there but a floating one's, which each instance says again
cpp_static_dep_said(C, N, T) :- catch('$cpp_inst'(C, inst(B, _)), _, fail), catch('$cpp_tmpl'(B, _, I), _, fail), cpp_rc_class_of(I, _, Ms), member(member(T0, N, _), Ms), T0 =@= T, \+ ( cpp_static_quals(T, Q), memberchk(const, Q), catch(ccl_resolve_type(T, R), _, fail), ccl_is_float(R) ), !.
%% ... whose text says no `inline', which the tree of a member with an initializer does not keep
cpp_static_written(N, Lm) :- cpp_static_spec_toks(N, Lm, St), \+ memberchk(tok(kw, inline, _), St), \+ memberchk(tok(_, constexpr, _), St), !.
%% ... the words of the member's declaration before its name, as the file has them
cpp_static_spec_toks(N, Lm, St) :- ( ccl_line_plain(Lm, F, L) -> true ; L = Lm, ( nb_current('$ccl_src_file', F) -> true ; nb_current('$ccl_file', F) ) ), dr_en_toks(F, Ts), append(Pre, [tok(id, N, L)|Is], Ts), cpp_static_given(Is), reverse(Pre, Rs), \+ Rs = [tok(p, '::', _)|_], ccl_nc_back(Rs, 0, _, St), memberchk(tok(kw, static, _), St), ccl_rc_in_record(Pre).
%% ... an initializer after the name and its brackets: `static T k[];' whose definition `T R<T>::k[] = {1, 2};' stands on the same line has none in its class
cpp_static_given([tok(p, P, _)|Is]) :- ( memberchk(P, ['=', '{']) -> true ; P == '[', dr_io_close(Is, 0, ']', Rs), cpp_static_given(Rs) ).
%% A CLASS'S WORDS WHERE IT IS COMPLETE (1.6.214; clang's CheckCompletedCXXClass), said with no flag: one that is no aggregate and declares no constructor
%% says each reference member and const scalar member that nothing will initialize, `struct 'A' does not declare any constructor to initialize its
%% non-modifiable members', and one whose bases' virtual functions some overrides mark `override' and some do not says each that does not,
%% `'g' overrides a member function but is not marked 'override'' with the overridden one's place; a destructor's is off as in clang, and `final' says enough
cpp_class_words(L, K, C, Ms) :- nb_getval('$cpp_in_lib', no), is_list(Ms), ( nb_current('$cpp_warns', Ws0) -> true ; Ws0 = [] ), ( nb_current('$cpp_making', Mk) -> true ; Mk = [] ), nb_setval('$cpp_warns', []), nb_setval('$cpp_making', []),
    ( cpp_conv_unused_words(C, Ms) ; cpp_refconst_words(L, K, C, Ms) ; cpp_final_dtor_words(L, C, Ms) ; cpp_override_words(C, Ms) ; nb_getval('$cpp_warns', Ws1), nb_setval('$cpp_warns', Ws0), nb_setval('$cpp_making', Mk), Ws1 \== [], cpp_class_words_put(C, Ws1, Ws0) ), fail.
cpp_class_words(_, _, _, _).
%% ... before the words of its members' bodies, where the lowering meets the class (ir_class_words/1), a block's class's among its function's; an instance's
%% first word with what asked it
cpp_class_words_put(C, Ws, Ws0) :- sub_atom(C, _, _, _, '.local_'), !, append(Ws, Ws0, Ws1), nb_setval('$cpp_warns', Ws1).
cpp_class_words_put(C, Ws1, Ws0) :- catch('$cpp_ci_of'(C, Cs), _, fail), findall(LX, member(c(_, _, LX), Cs), LXs), last(LXs, L0), integer(L0), L0 > 0, !, append(A, [w(say(W, G, Ns), P, L)], Ws1), append(A, [w(say(W, G, [ci(Cs)|Ns]), P, L)], Ws2), findall(w(say_at(L2, S, G2, N2), P2, L0), member(w(say(S, G2, N2), P2, L2), Ws2), Ws3), append(Ws3, Ws0, Ws4), nb_setval('$cpp_warns', Ws4).   % (among the words of the statement that asked it)
cpp_class_words_put(C, Ws, _) :- retractall('$cpp_cw'(C, _)), assertz('$cpp_cw'(C, Ws)).
cpp_refconst_words(L, K, C, Ms) :- \+ member(ctor(_, _, _, _, _), Ms), \+ member(template(_, _, ctor(_, _, _, _, _)), Ms), \+ cpp_aggregate_class(C), cpp_class(C, cls(_, Data, _, _, _, _)),
    findall(n(ML, Wn), ( member(member(T, N, _), Data), atom(N), N \== anon, \+ member(default_init(N, _), Ms), catch(cpp_in_class(C, cpp_type(T, T1)), _, fail), cpp_unmodifiable(T1, Kd), ( dr_en_member_line(L, N, ML) -> true ; ML = L ), atomic_list_concat([Kd, ' member ''', N, ''' will never be initialized'], Wn) ), Ns), Ns \== [],
    cpp_class_own_text(C, S), atomic_list_concat([K, ' ''', S, ''' does not declare any constructor to initialize its non-modifiable members'], W), cpp_at_line(L, cpp_warn(say(W, ' [-Wuninitialized]', Ns))).
%% ... a conversion function that no conversion uses ([class.conv.fct]/4; 1.6.284; clang's ActOnConversionDeclarator), to the class itself, to a base of it or to void, a reference to one too: none
%% of an instance and none that overrides a base's virtual function
cpp_conv_unused_words(C, Ms) :- \+ catch('$cpp_inst'(C, _), _, fail), member(method(L, Qs, _, operator(conv(T0)), Ps, V, _), Ms), integer(L), L > 0, \+ cpp_has_auto(T0), catch(cpp_in_class(C, cpp_type(T0, T1)), _, fail), ccl_unref(T1, T2),
    ( cpp_rec_tag(T2, D) -> ( D == C -> A = itself ; cpp_derives(C, D), dr_class_spelled(D, DS), atomic_list_concat(['its base class ''', DS, ''''], A) ) ; catch(ccl_resolve_type(T2, base(_, [void])), _, fail), A = '''void''' ),
    \+ ( cpp_direct_bases(C, Bs), catch(cpp_overridden_at(C, Bs, operator(conv(T0)), Qs, Ps, V, _, _), _, fail) ),
    dr_class_spelled(C, S), atomic_list_concat(['conversion function converting ''', S, ''' to ', A, ' will never be used'], W), cpp_at_line(L, cpp_warn(tokw(W, ' [-Wclass-conversion]'))), fail.
cpp_final_dtor_words(L, C, Ms) :- member(dtor(DL, Qs, _), Ms), is_list(Qs), memberchk(final, Qs), \+ '$cpp_final'(C), integer(DL), ( memberchk(virtual, Qs) -> true ; cpp_direct_bases(C, Bs), member(B, Bs), cpp_base_virtual([base(public, B)], '$dtor') -> true ), dr_class_spelled(C, S), atomic_list_concat(['mark ''', S, ''' as ''final'' to silence this warning'], N),
    cpp_at_line(DL, cpp_warn(say('class with destructor marked ''final'' cannot be inherited from', ' [-Wfinal-dtor-non-final-class]', [n(L, N)]))), fail.
cpp_unmodifiable(T, reference) :- ( T = ref(_, _) ; T = rref(_, _) ), !.
cpp_unmodifiable(T, const) :- catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(Q, _) -> true ; R = base(Q, _), ( ccl_is_arith(R) -> true ; cpp_enum_type(R, _) ) ), memberchk(const, Q), !.
cpp_override_words(C, Ms) :- cpp_direct_bases(C, Bs), once(( member(M, Ms), ( M = method(_, Qs, _, N2, _, _, _) ; M = dtor(_, Qs, _), N2 = '$dtor' ), is_list(Qs), memberchk(override, Qs),
    ( memberchk(virtual, Qs) -> true ; findall(base(public, B2), member(B2, Bs), Bs3), ( atom(N2) -> cpp_base_virtual(Bs3, N2) ; true ) ) )),   % (one that no virtual function's is refused, and none)
    member(method(L, Qs1, _, N, Ps, V, _), Ms), integer(L), L > 0, \+ memberchk(override, Qs1), \+ memberchk(final, Qs1), \+ memberchk(static, Qs1), \+ memberchk(forwarded, Qs1), catch(cpp_overridden_at(C, Bs, N, Qs1, Ps, V, B1, L0), _, fail),
    ( cpp_lib_class(B1) -> Nt = lib(B1, N, L0, 'overridden virtual function is here') ; Nt = n(L0, 'overridden virtual function is here') ),
    dr_method_name(N, S), atomic_list_concat(['''', S, ''' overrides a member function but is not marked ''override'''], W), cpp_at_line(L, cpp_warn(say(W, ' [-Winconsistent-missing-override]', [Nt]))), fail.
cpp_class_own_text(C, S) :- dr_class_spelled(C, S0), atom_codes(S0, Cs), cpp_last_scope(Cs, 0, Cs, Ds), atom_codes(S, Ds).
cpp_last_scope([], _, Ds, Ds).
cpp_last_scope([X|Cs], D, Ds0, Ds) :- ( X =:= 0'< -> D1 is D + 1 ; X =:= 0'> -> D1 is D - 1 ; D1 = D ), ( X =:= 0':, D =:= 0 -> Ds1 = Cs ; Ds1 = Ds0 ), cpp_last_scope(Cs, D1, Ds1, Ds).
%% ... an `override' whose bases' virtuals of the name all take other parameters: clang++'s `non-virtual member function
%% marked 'override' hides virtual member function'; parameters that do not resolve are not compared; other qualifiers too (1.6.214)
cpp_override_hides(C, Bs, M, Sp, V, Ps) :- ( cpp_bases_ctx(Bs, Cx) -> D = Cx ; D = C ), catch(cpp_in_class(D, cpp_plain_params(Ps, Ps1)), _, fail), cpp_slot_quals(Sp, V, Cq),
    findall(K-SPs, ( member(base(_, B0), Bs), atom(B0), cpp_base_key(B0, B), cpp_virtual_slot(B, M, K, SPs, []) ), L),
    L \== [], forall(member(K-SPs, L), \+ ( cpp_slot_has_quals(M, K, Cq), cpp_params_agree(Ps1, SPs) )).
%% ... the class's bases in scope, whose types the parameters may name before the class has its record (1.6.264; cpp_base_scope/2): `int_type overflow(int_type) override' over a
%% std::basic_streambuf<char>, and one over a class of the program's between them
%% ... the class around it too, but none that encloses such a base (1.6.285): `template <class F> struct I : B { int call(A a) override; };' of a class Fn that declares B, made in Fn's constructor, had
%% Fn over its own member class B, and the search for a name in the two went round without end
cpp_bases_ctx(Bs, Cx) :- nb_current('$cpp_class_ctx', Cx), atom(Cx), Cx \== none, \+ ( member(base(_, B0), Bs), ( B0 = virtual(B1) -> true ; B1 = B0 ), catch(cpp_base_name(B1, B), _, fail), atom(B), cpp_encl_chain(B, Es), memberchk(Cx, Es) ).
cpp_with_bases(C, Bs, G) :- ( cpp_bases_ctx(Bs, Cx) -> Cs = [Cx, C] ; Cs = [C] ),
    findall(D-B, ( member(D, Cs), member(base(_, B0), Bs), ( B0 = virtual(B1) -> true ; B1 = B0 ), catch(cpp_base_name(B1, B), _, fail), atom(B) ), Ps), ( nb_current('$cpp_reg_base', R0) -> true ; R0 = [] ), append(Ps, R0, R), nb_setval('$cpp_reg_base', R),
    ( catch(G, E, ( nb_setval('$cpp_reg_base', R0), throw(E) )) -> nb_setval('$cpp_reg_base', R0) ; nb_setval('$cpp_reg_base', R0), fail ).
%% ... with clang's note of each virtual function that it hides, and of what makes the two differ (1.6.214; Sema::NoteHiddenVirtualMethods)
cpp_hides_notes(C, Bs, M, Sig, Ns) :- ensure_loaded(library(ccl_wextra)), findall(H, ( member(base(_, B0), Bs), atom(B0), cpp_base_key(B0, B), wx_hidden_in(B, M, Sig, 8, Hs), member(H, Hs) ), Hs0), wx_uniq(Hs0, Hs1), C \== none,
    findall(n(in(B, L), [T]), ( member(h(B, L, Ps, Qs, Ret), Hs1), integer(L), dr_class_spelled(B, BS), wx_sig_diff(sig(B, Ps, Qs, Ret), Sig, DT), atomic_list_concat(['hidden overloaded virtual function \'', BS, '::', M, '\' declared here', DT], T) ), Ns).
cpp_overridden_at(C, Bs, M, Qs, Ps, V, B1, L) :- cpp_in_class(C, cpp_slot_key_of(M, Qs, Ps, V, K)), member(B, Bs), atom(B), cpp_overridden(B, M, K, L, B1, _), !.
cpp_slot_has_quals(M, K, Cq) :- cpp_slot_arity(K, A), '$cpp_slot_sig'(M, A, I, Cq, _), cpp_slot_key_at(A, I, K), !.
cpp_base_key(B0, B) :- atom(B0), nb_current('$cpp_class_ctx', Cx), atom(Cx), Cx \== none, cpp_encl_chain(Cx, Es), member(E, Es), atomic_list_concat([E, '.', B0], B), catch(cpp_class_l(B, _), _, fail), !.   % one nested beside the class (1.6.214)
cpp_base_key(B0, B) :- ( catch(cpp_class_item_name(B0, B1), _, fail) -> B = B1 ; B = B0 ).
%% ... AND AN OVERRIDE'S RESULT IS THE OVERRIDDEN FUNCTION'S, OR A POINTER OR A REFERENCE TO A CLASS DERIVED FROM ITS (1.6.214; [class.virtual]/8; clang's CheckOverridingFunctionReturnType):
%% `double g()' over `virtual int g()', `D *f() override' of a D that is no B's, incomplete, ambiguous, of a private base or of more qualifiers over `virtual B *f()', a class template's instance over its
%% own parameter among them (`struct Num : Node<Num>'), built with no word in every version
cpp_covariant_fault(C, Bs, M, Sp, Ret, Ps, V, W) :- \+ memberchk(static, Sp), \+ ccl_mentions_auto(Ret), catch(cpp_with_bases(C, Bs, cpp_in_class(C, ( cpp_slot_key_of(M, Sp, Ps, V, K0), cpp_type(Ret, R1) ))), _, fail),
    member(base(_, B0), Bs), ( B0 = virtual(B1) -> true ; B1 = B0 ), cpp_base_known(B1, B), cpp_overridden(B, M, K0, L0, F, R00), \+ ccl_mentions_auto(R00), catch(cpp_in_class(F, cpp_type(R00, R0)), _, fail),
    ( atom(M) -> \+ \+ ( catch(( ccl_resolve_type(R1, T1), ccl_resolve_type(R0, T0) ), _, fail), cpp_class_pointee(T1), cpp_class_pointee(T0) ) ; true ),   % (any other result of a named function is cpp_override_result/9's)
    cpp_result_fault(C, R1, R0, K, Ns0), !, dr_method_name(M, N), ( K = covariant_access(_, _, _) -> Ns = [] ; cpp_lib_class(F) -> Ns = [] ; K = covariant_incomplete(_) -> Ns = [] ; Ns = [n(L0, ['overridden virtual function is here'])] ), append(Ns0, Ns, Ns1), W = with_notes(override_result(N, K), Ns1).
cpp_result_fault(C, R1, R0, K, Ns) :- catch(( ccl_resolve_type(R1, T1), ccl_resolve_type(R0, T0) ), _, fail), cpp_result_types(C, R1, T1, R0, T0, K, Ns).
cpp_result_types(C, R1, T1, R0, T0, K, Ns) :- T1 =.. [F, _, X1], T0 =.. [F, _, X0], memberchk(F, [ptr, ref, rref]), cpp_result_tag(X1, Y), cpp_result_tag(X0, X), !, Ns0 = [], ir_type_aka(R1, S1), ir_type_aka(R0, S0),
    (   Y == X -> cpp_result_quals(X1, X0), K = covariant_quals(S1, S0), Ns = Ns0
    ;   Y \== C, \+ catch('$cpp_cls'(Y, _), _, fail), catch(ir_cpp_incomplete_name(Y), _, fail) -> dr_class_spelled(Y, YS), K = covariant_incomplete(YS), Ns = [n(tag(Y), ['forward declaration of ''', YS, ''''])]
    ;   \+ cpp_derives(Y, X) -> K = covariant_apart(S1, S0), Ns = Ns0
    ;   findall(P, ir_base_paths(Y, X, P), Ps), findall(O, ( member(P, Ps), ir_path_object(P, O) ), Os0), sort(Os0, Os), Os = [_, _|_] -> dr_class_spelled(Y, YS), dr_class_spelled(X, XS), findall(PT, ( member(P, Ps), ir_path_text(P, PT) ), PTs), K = covariant_ambiguous(YS, XS, PTs), Ns = Ns0
    ;   once(ir_base_paths(Y, X, P1)), member(h(D, B), P1), D \== C, cpp_base_access(D, B, A), memberchk(A, [private, protected]) -> dr_class_spelled(D, DS), dr_class_spelled(B, BS), K = covariant_access(BS, A, DS), Ns = [n(base(D, B), ['declared ', A, ' here'])]
    ;   cpp_result_quals(X1, X0), K = covariant_quals(S1, S0), Ns = Ns0 ).
cpp_result_types(_, R1, T1, R0, T0, result_differs(S1, S0), []) :- \+ ( cpp_same_type(T1, T0), cpp_cv_quals(T1, Q1), cpp_cv_quals(T0, Q0), Q1 == Q0 ), ir_type_aka(R1, S1), ir_type_aka(R0, S0), S1 \== S0.
cpp_result_tag(T, C) :- ccl_resolve_type(T, base(_, [S])), ( S = typedef(C) ; S = struct(C, _) ; S = class(C, _) ; S = class(_, C, _, _) ), atom(C), !.
cpp_result_quals(X1, X0) :- cpp_cv_quals(X1, Q1), cpp_cv_quals(X0, Q0), member(Q, Q1), \+ memberchk(Q, Q0), !.
%% ... a base's virtual of the name is in its table or in a table of a base of it, a secondary and a virtual base's among them
%% (1.6.77, mended after its chain: `int c() override' in `struct D : virtual V' over `struct V : P, Q', Q's `c', was refused
%% `only virtual member functions can be marked 'override'', and so were std::streambuf's overriders); a base that names no
%% class known here -- a dependent base -- is taken; a template-id is its instance's (1.6.88: `struct D : B<int>' over a B with
%% no virtual `g' took `int g() override', where clang++ refuses it)
cpp_base_virtual(Bs, M) :- member(base(_, B0), Bs), ( cpp_base_known(B0, B) -> cpp_virtual_slot(B, M, _, _, []) ; true ), !.
cpp_base_known(B0, B) :- atom(B0), !, cpp_base_key(B0, B), catch(cpp_class_l(B, _), _, fail).
cpp_base_known(B0, B) :- compound(B0), catch(cpp_base_name(B0, B), _, fail), atom(B), catch(cpp_class_l(B, _), _, fail).
cpp_virtual_slot(B, M, K, SPs, Seen) :- \+ memberchk(B, Seen), catch(cpp_class_l(B, cls(_, _, _, _, Slots)), _, fail),
    ( is_list(Slots), member(slot(M, K, _, SPs, _), Slots) ; catch(cpp_direct_bases(B, As), _, fail), member(A, As), atom(A), cpp_virtual_slot(A, M, K, SPs, [B|Seen]) ).
%% `register' (1.6.77; [diff.cpp14.dcl.dcl]/1, C++17 removed it): clang++'s `ISO C++17 does not allow 'register' storage class
%% specifier [-Wregister]' at the declaration's line in the program's code; C++17 is the lowest level cicilang++ takes
cpp_register_check(L, register, Vs) :- nb_getval('$cpp_in_lib', no), member(V, Vs), \+ ( V = var(N, T, _), ( ccl_asm_of(T, N, _) ; T = fn(_, _, _) ) ), !, cpp_refuse(L, register_cpp17).   % one that GNU's asm binds to a register is an object still, and a function's `register' has the words of its storage (1.6.196)
cpp_register_check(_, _, _).
%% A FREE FUNCTION'S MEMBER SPECIFIERS (1.6.77; [dcl.fct]/6, [dcl.fct.spec]/2): `int f() const' is `non-member function
%% cannot have 'const' qualifier', `virtual void f()' `'virtual' can only appear on non-static member functions'
cpp_free_specs_check(L, Sto) :- nb_getval('$cpp_in_lib', no), ( cpp_free_quals(Sto, Ws), Ws \== [] -> atomic_list_concat(Ws, ' ', Q), W = nonmember_quals(Q) ; Sto == virtual -> W = virtual_place ), !, cpp_refuse(L, W).
cpp_free_specs_check(_, _).
%% A FREE FUNCTION'S QUALIFIERS, ITS REF-QUALIFIER TOO (1.6.146): `int g() && { ... }' is `non-member function cannot have '&&'
%% qualifier', `int h() const & noexcept { ... }' `... 'const &' qualifier'; the reader keeps them as `const(Sto)' and
%% `refq(K, Sto)' (ccl_sto_quals/3); a noexcept's `nxif(E, Sto)' is gone before this check (the clause of 0.199 above)
cpp_free_quals(refq(K, S), Ws) :- !, cpp_free_quals(S, Ws0), ( K == rvalue -> R = '&&' ; R = '&' ), append(Ws0, [R], Ws).
cpp_free_quals(vol(S), Ws) :- !, cpp_free_quals(S, Ws0), append(Ws0, [volatile], Ws).   % and its volatile, after the const (1.6.152)
cpp_free_quals(const(S), [const|Ws]) :- !, cpp_free_quals(S, Ws).
cpp_free_quals(_, []).
%% ... AND A DEFINITION'S PARAMETER (1.6.78; [class.abstract]/3), `parameter type 'A' is an abstract class' at its line, a free
%% function's and a member's; a declaration's parameter is taken, as clang++ takes it
cpp_abstract_params_check(L, Ps, Body) :- Body \== none, nb_getval('$cpp_in_lib', no), is_list(Ps), member(param(T, _), Ps), cpp_abstract_var(T, abstract_var(C)), !, cpp_refuse(L, abstract_param(C)).
cpp_abstract_params_check(_, _, _).
cpp_abstract_var(T, W) :- \+ T = fn(_, _, _), catch(cpp_type(T, T1), E1, cpp_assert_through(E1)), ( T1 = arr(_, ET) -> K = array, T2 = ET ; K = var, T2 = T1 ),   % a static assertion of the instance comes out (cpp_assert_through/1: libassert2.cpp, 1.6.76 mended after its chain)
    catch(ccl_resolve_type(T2, base(_, _)), E2, cpp_assert_through(E2)), catch(cpp_class_of_type(T2, C), E3, cpp_assert_through(E3)), atom(C), cpp_abstract_class(C), ( K == array -> W = abstract_array(C) ; W = abstract_var(C) ).
cpp_auto_var_fault(_, base(Q, [auto]), init(_), dauto_of_list) :- memberchk(decltype_auto, Q), !.   % (1.6.214)
cpp_auto_var_fault(N, T, I, W) :- cpp_auto_spelled(T, S), !,
    (   I == none -> W = auto_no_init(N, S)
    ;   cpp_init_names(I, N) -> W = auto_own_init(N, S)
    ;   I = ctor([_, _|_]) -> W = auto_many_init(N, S)   % `auto x(1, 2);' ([dcl.type.auto.deduct]/2.2; 1.6.196)
    ;   I = ctor([init(_)]) -> W = auto_paren_list(N, S)
    ;   I = init(Items), T = base(_, [auto]), cpp_il_conflict(Items, A, B) -> W = il_conflict(A, B)
    ;   I = init(Items), T = ref(_, base(Q, [auto])), \+ memberchk(const, Q), member(item(_, E), Items), catch(ccl_type_of(E, ET0), _, fail), ET0 \== unknown -> cpp_il_elem(ET0, ET), ir_type_aka(ET, ES), atomic_list_concat(['std::initializer_list<', ES, '>'], LS), W = ref_list_temp(LS)
    ;   I = init(Items), ( T = ptr(_, _) -> true ; \+ T = ref(_, _), \+ ( member(item(_, X), Items), X \= init(_) ) ) -> W = auto_of_list(N, S)
    ;   cpp_auto_set(I) -> W = set_auto(N, S) ).
%% ... over an overload set's name, a function template's or a class's functions of one name ([dcl.type.auto.deduct]/3, [temp.deduct.call]/6; 1.6.214): `auto q = g;' over
%% `int g(int); int g(long);' was the first of them, with no word, and the others `not lowered yet: auto(q)'
cpp_auto_set(I) :- ( compound(I), I = addr(X) -> K = addr ; X = I, K = value ), compound(X),
    (   ( X = id(_) ; X = scoped(_, _) ), ( cpp_fn_set_src(X) -> true ; cpp_fn_template_ref(X, _) ) -> true
    ;   X = scoped(Path, M), atom(M), catch(cpp_scope_class(Path, C), _, fail), atom(C), findall(Qs, ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(method(_, Qs, _, M, _, _, _), Ms) ; catch('$cpp_mt'(C, M, _, method(_, Qs, _, _, _, _, _)), _, fail), member(Qs, [Qs, Qs]) ), [Q1, Q2|_]), ( K == addr -> true ; memberchk(static, Q1), memberchk(static, Q2) ) ), !.
cpp_auto_spelled(base(Q, [auto]), S) :- !, ( memberchk(const, Q) -> S = 'const auto' ; S = auto ).
cpp_auto_spelled(ptr(_, base(_, [auto])), 'auto *') :- !.
cpp_auto_spelled(ref(_, base(Q, [auto])), S) :- !, ( memberchk(const, Q) -> S = 'const auto &' ; S = 'auto &' ).
cpp_auto_spelled(rref(_, base(_, [auto])), 'auto &&').
cpp_init_names(id(N), N) :- !.   % (a statement expression that declares the name itself names its own, 1.6.219: `auto s = ({ int s = 1; s; });' was refused)
cpp_init_names(I, N) :- compound(I), \+ I = lambda(_, _, _, _), \+ ( I = stmt_expr(B), ck_sub_term(V, B), compound(V), V = var(N0, _, _), N0 == N ), I =.. [_|As], member(A, As), ( is_list(A) -> member(X, A), cpp_init_names(X, N) ; cpp_init_names(A, N) ), !.
cpp_il_conflict(Items, SA, SB) :- findall(T-K, ( member(item(_, E), Items), catch(ccl_type_of(E, T0), _, fail), T0 \== unknown, cpp_il_elem(T0, T), catch(ccl_type_canon(T, K), _, fail) ), [TA-KA|Ts]),
    member(TB-KB, Ts), KB \== KA, catch(ir_type_aka(TA, SA), _, fail), catch(ir_type_aka(TB, SB), _, fail), !.
%% ... a range-for's list's faults ([stmt.ranged]/1: `auto &&__range = {...};'), in clang++'s order
cpp_range_list_fault(Items, W) :- ( cpp_il_conflict(Items, A, B) -> W = il_conflict(A, B) ; \+ ( member(item(_, X), Items), X \= init(_) ) -> W = void_range ; cpp_tmpl_nowhere(initializer_list), W = template_without_body(initializer_list) ), !.
cpp_il_elem(T0, T) :- ccl_unref(T0, T1), ( catch(once(ccl_resolve_type(T1, R)), _, fail), R = arr(_, X) -> T = ptr([], X) ; T1 = base(Q, S) -> subtract(Q, [const, volatile], Q1), T = base(Q1, S) ; T = T1 ).
cpp_unknown_members_check(L, Ms) :- ( nb_getval('$cpp_in_lib', no), is_list(Ms), cpp_members_own_names(Ms, Ex), member(M, Ms), cpp_member_type(M, T), cpp_type_unknown_(T, Ex, W) -> cpp_unknown_member_line(L, M, ML), cpp_refuse(ML, W) ; true ).   % at the member's line (1.6.92)
%% the line of a member whose type no declaration names (1.6.92): a data member's as the reader noted it, a member function's and a
%% constructor's own
cpp_unknown_member_line(L, member(T, N, _), ML) :- !, cpp_member_line(L, N, T, ML).
cpp_unknown_member_line(_, method(ML, _, _, _, _, _, _), ML) :- integer(ML), !.
cpp_unknown_member_line(_, ctor(ML, _, _, _, _), ML) :- integer(ML), !.
cpp_unknown_member_line(L, _, L).
cpp_member_type(member(T, _, _), T).
cpp_member_type(method(_, _, R, _, Ps, V, _), fn(R, Ps, V)).
cpp_member_type(ctor(_, _, Ps, _, _), fn(base([], [void]), Ps, false)).
cpp_members_own_names(Ms, Ns) :- findall(N, ( member(M, Ms), cpp_member_own_name(M, N) ), Ns).
cpp_member_own_name(M, N) :- ( M = nested(base(_, [S])) ; M = member(base(_, [S]), _, _) ), ( S = class(_, N, _, _) ; S = class(_, N) ; S = struct(N, _) ; S = union(N, _) ; S = enum(N, _) ; S = enum_class(N, _) ), atom(N).   % (a scoped enumeration, a class declared alone and one that a member's declaration defines, 1.6.214)
cpp_member_own_name(typedef(_, Vs), N) :- member(var(N, _, _), Vs), atom(N).
cpp_member_own_name(template(_, _, M), N) :- ( M = [I|_] -> true ; I = M ), cpp_member_own_name(I, N).
%% ... and its values, v(Name), a template's argument among their uses (1.6.290): `static constexpr long num = N; typedef S<num> type;' in a class template was `use of undeclared identifier 'num'', in every version
cpp_members_value_names(Ms, Vs) :- findall(v(N), ( member(M, Ms), cpp_member_value_name(M, N) ), Vs).
cpp_member_value_name(M, N) :- ( M = nested(base(_, [enum(_, Es)])) ; M = member(base(_, [enum(_, Es)]), _, _) ), is_list(Es), member(enumerator(N, _), Es), atom(N).
cpp_member_value_name(member(_, N, _), N) :- atom(N).
cpp_member_value_name(method(_, _, _, N, _, _, _), N) :- atom(N).
cpp_member_value_name(template(_, _, M), N) :- ( M = [I|_] -> true ; I = M ), cpp_member_value_name(I, N).
cpp_type_unknown(T, W) :- cpp_type_unknown_(T, [], W).
cpp_type_unknown_(T, _, _) :- var(T), !, fail.
cpp_type_unknown_(base(_, S), Ex, W) :- !, is_list(S), member(X, S), cpp_spec_unknown(X, Ex, W), !.
cpp_type_unknown_(ptr(_, T), Ex, W) :- !, cpp_type_unknown_(T, Ex, W).
cpp_type_unknown_(ref(_, T), Ex, W) :- !, cpp_type_unknown_(T, Ex, W).
cpp_type_unknown_(rref(_, T), Ex, W) :- !, cpp_type_unknown_(T, Ex, W).
cpp_type_unknown_(arr(_, T), Ex, W) :- !, cpp_type_unknown_(T, Ex, W).
cpp_type_unknown_(fn(R, Ps, _), Ex, W) :- !, ( cpp_type_unknown_(R, Ex, W) -> true ; is_list(Ps), member(P, Ps), compound(P), arg(1, P, PT), cpp_type_unknown_(PT, Ex, W) ), !.
cpp_spec_unknown(typedef(N), Ex, unknown_type(N)) :- atom(N), \+ memberchk(N, Ex), cpp_names_no_type(N), !.
%% ... A TEMPLATE-ID WHOSE TEMPLATE NOTHING DECLARES (1.6.214; [temp.names]): `nosuch<int> a;' was built with no word, at file scope, in a class, a block and a signature; its word is `no template named 'nosuch''. And a path
%% whose first part is no scope, or whose namespace has not the name: `std::vector<int> v;' in a file that includes no header, and in one whose headers declare it not
cpp_spec_unknown(typedef(X), Ex, W) :- compound(X), nb_getval('$cpp_in_lib', no), cpp_tid_unknown(X, Ex, W), !.
cpp_spec_unknown(typedef(tmpl(_, As)), Ex, undeclared_use(N)) :- is_list(As), member(A, As), cpp_targ_unknown(A, Ex, N), !.
cpp_spec_unknown(typedef(scoped([P|R], X)), Ex, undeclared_use(P)) :- atom(P), P \== global, \+ memberchk(P, Ex), cpp_names_nothing(P), \+ cpp_resolves_as(scoped([P|R], X)), !.   % `::std::x' begins with the global scope's mark
cpp_spec_unknown(typedef(scoped([Ns], N)), _, no_type_in_ns(N, Ns)) :- atom(Ns), Ns \== global, Ns \== std, atom(N), catch('$cpp_ns_names'(NsL), _, fail), memberchk(Ns, NsL),
    \+ catch('$cpp_own_ns'(N, _), _, fail), \+ catch('$cpp_ns_libname'(N, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail), \+ catch(ccl_typedef_of(N, _), _, fail), \+ cpp_resolves_as(scoped([Ns], N)), !.
cpp_tid_unknown(X, Ex, W) :- ( X = tmpl(N, _) ; X = scoped([tmpl(N, _)|_], _) ), !, \+ memberchk(N, Ex), cpp_tmpl_nowhere(N), W = fault(['no template named \'', N, '\'']).
cpp_tid_unknown(scoped(P, Y), Ex, W) :- P = [P1|_], \+ memberchk(P1, Ex), ( cpp_qual_fault(P, W0) -> W = W0
    ;   \+ ( member(Z, P), \+ atom(Z) ), ( P == [std] -> true ; cpp_ns_only(P), P \== [global] ), cpp_ns_words(P, ns(NS)), ( Y = tmpl(N, _) -> cpp_tmpl_nowhere(N), W = fault(['no template named \'', N, '\' in namespace \'', NS, '\''])
        ;   atom(Y), P == [std], cpp_names_nothing(Y), \+ cpp_lib_declares(Y), \+ cpp_resolves_as(scoped(P, Y)), W = no_type_in_ns(Y, NS) ) ).
%% ... A STATEMENT AND A FUNCTION'S FIRST PARAMETER THAT BEGIN WITH SUCH A PATH ARE READ AS EXPRESSIONS (1.6.214; clang's isCXXDeclarationStatement): `std::vector<int> v;' where `std' names nothing is `use of undeclared
%% identifier 'std'', a type where the operand of `<' stands, `expected '(' for function-style cast or type construction', and the use of `v', which nothing declares then. The words of the declaration of Vs
cpp_tid_decl(none, [var(N, T0, _)|Vs], Ws) :- atom(N), cpp_tid_form(T0, T), cpp_tid_expr(T, stmt, Ws0, St), ( St == go -> findall(undeclared_use(M), ( member(var(M, _, _), [var(N, T0, _)|Vs]), atom(M), cpp_names_nothing(M), \+ cpp_rc_known(M) ), Ws1) ; Ws1 = [] ), append(Ws0, Ws1, Ws).
cpp_tid_form(T0, T) :- nonvar(T0), ( ( T0 = ptr(_, T1) ; T0 = ref(_, T1) ; T0 = rref(_, T1) ; T0 = arr(_, T1) ) -> cpp_tid_form(T1, T) ; T0 = base([], [typedef(scoped(P, tmpl(N, As)))]), is_list(As), atom(N), \+ ( member(X, P), \+ atom(X) ), T = T0 ).
cpp_tid_expr(base([], [typedef(scoped(P, tmpl(N, As)))]), Md, [W|Ws], St) :- ( cpp_qual_fault(P, W0) -> W = W0 ; cpp_tid_unknown(scoped(P, tmpl(N, As)), [], _), cpp_ns_words(P, NS), W = no_member_in(N, NS) ), cpp_tid_args(As, Md, Ws, St).
cpp_tid_args([], _, [], stop).
cpp_tid_args([A|As], Md, Ws, St) :- cpp_tid_arg(A, Ws0, St0), ( St0 == stop -> Ws = Ws0, St = stop ; As == [] -> Ws = Ws0, St = go ; As = [A1|_], Md == stmt, cpp_tid_keyword(A1) -> Ws = Ws0, St = stop ; cpp_tid_args(As, Md, Ws1, St), append(Ws0, Ws1, Ws) ).
cpp_tid_keyword(A) :- ( A = ptr(_, B) ; A = ref(_, B) ; A = rref(_, B) ), !, cpp_tid_keyword(B).
cpp_tid_keyword(base(Q, [S|_])) :- ( Q \== [] -> true ; atom(S) -> true ; S = typedef(N), atom(N), \+ cpp_names_nothing(N) ), !.
%% ... an argument where an operand stands: a type's word, and whether the read goes on after it
cpp_tid_arg(base([_|_], _), [fault(['expected expression'])], stop) :- !.
cpp_tid_arg(base([], [S, _|_]), [fault(['expected \'(\' for function-style cast or type construction'])], stop) :- atom(S), !.
cpp_tid_arg(base([], [S]), [fault(['expected \'(\' for function-style cast or type construction'])], go) :- atom(S), !.
cpp_tid_arg(T, Ws, St) :- ( T = ptr(_, T1) ; T = ref(_, T1) ; T = rref(_, T1) ), !, ( ( T1 = ptr(_, _) ; T1 = ref(_, _) ) -> cpp_tid_arg(T1, Ws, St) ; cpp_tid_arg(T1, Ws0, St), ( St == go -> append(Ws0, [fault(['expected expression'])], Ws) ; Ws = Ws0 ) ).
cpp_tid_arg(base([], [typedef(N)]), [undeclared_use(N)], go) :- atom(N), cpp_names_nothing(N), !.
cpp_tid_arg(base([], [typedef(N)]), [with_notes(fault(['\'', N, '\' does not refer to a value']), [n(class(N), ['declared here'])])], go) :- atom(N), ( catch(cpp_class_l(N, _), _, fail) -> true ; catch(ccl_tag(N, _), _, fail) ), !.
cpp_tid_arg(base([], [typedef(scoped(P, X))]), [W], go) :- atom(X), ( cpp_qual_fault(P, W) -> true ; cpp_tid_unknown(scoped(P, X), [], _), cpp_ns_words(P, NS), W = no_member_in(X, NS) ), !.
cpp_tid_arg(T, Ws, St) :- T = base([], [typedef(scoped(_, tmpl(_, _)))]), cpp_tid_expr(T, stmt, Ws, St), !.
cpp_tid_arg(_, [], go).
%% ... a template's name that neither the program, one of its classes nor a header declares
cpp_tmpl_nowhere(N) :- atom(N), \+ ( nb_current('$cpp_poison', Pn), is_list(Pn), memberchk(N, Pn) ), cpp_names_nothing(N), \+ cpp_known_scope(N), \+ cpp_lib_declares(N), \+ catch('$cpp_tmplh'(N, _, _, _), _, fail), \+ catch('$cpp_nested_tmpl'(_, N, _), _, fail),
    \+ ( catch('$cpp_cls'(_, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(M, Ms), nonvar(M), cpp_member_own_name(M, N1), N1 == N ).
cpp_targ_unknown(id(N), Ex, N) :- atom(N), \+ memberchk(N, Ex), \+ memberchk(v(N), Ex), cpp_names_nothing(N), \+ catch('$cpp_sinit'(_, N, _), _, fail), !.   % a class's own constant is a name of it, `static constexpr int k = 3; T<k> t;', a base's and an enclosing class's (1.6.214: `use of undeclared identifier 'k'')
cpp_targ_unknown(T, Ex, N) :- compound(T), cpp_type_unknown_(T, Ex, unknown_type(N)), !.
%% a name that names no type, and no object, enumerator or namespace either
cpp_names_nothing(N) :- cpp_names_no_type(N), \+ catch(ccl_declared(N, _), _, fail), \+ catch(ccl_enum_value(N, _), _, fail), \+ ( catch('$cpp_ns_names'(NsL), _, fail), memberchk(N, NsL) ), N \== std.
cpp_names_no_type(N) :- nb_current('$cpp_rc_notype', Ns), Ns = [_|_], memberchk(N, Ns), !.   % an alias of a name that nothing declares (1.6.214, cpp_rc_unk_vs/5)
cpp_names_no_type(N) :- atom(N), ir_plain_cpp_name(N), \+ sub_atom(N, 0, _, _, '_'), \+ catch(ccl_typedef_of(N, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail),
    \+ catch(ccl_tag(N, _), _, fail), \+ ir_cpp_class_spelled(N), \+ catch('$cpp_ctype'(_, N, _), _, fail), \+ catch(cpp_template(N, _, _), _, fail),
    \+ catch('$cpp_own_ns'(N, _), _, fail), \+ catch('$cpp_ns_libname'(N, _), _, fail), \+ ( catch('$cpp_ns_own'(N), _, fail), cpp_declared_class(N) ), \+ cpp_resolves_as(N).   % (a class that the second of two namespaces declares before it defines it, 1.6.295: `namespace b { struct C; struct A { int f(const C &); }; struct C { int c = 0; }; }' beside `a::C' was `unknown type name 'C'')
%% a name that the desugaring's own resolution makes a type of, here: an alias of a library's namespace, `fs::path' over
%% `namespace fs = std::filesystem;', is resolved after the walk of its items
cpp_resolves_as(N) :- catch(cpp_type(base([], [typedef(N)]), R), _, fail), R \= base(_, [typedef(N)]), \+ ( R = base(_, [typedef(T)]), \+ cpp_known_type_name(T) ), !.
%% ... a name of a known type: the desugaring's flat name of `n::U', `U', is none
cpp_known_type_name(T) :- atom(T), ( catch(cpp_class_l(T, _), _, fail) -> true ; catch(ccl_typedef_of(T, _), _, fail) -> true ; catch(ccl_tag(T, _), _, fail) -> true ; ir_cpp_class_spelled(T) ), !.
%% a class, a struct or a union that a const object of it with no initializer may be (E, resolved): a registered class by its
%% constructors, its bases and its members; a plain struct by its members alone; a union where one variant member exactly
%% has a default member initializer, or none is there
cpp_const_constructible(E) :- cpp_class_of_type(E, C), cpp_class(C, cls(_, Data, Ms, _, Defaults, _)), !,
    (   ( member(ctor(_, _, Ps, _, Body), Ms) ; member(template(_, _, CT), Ms), nonvar(CT), CT = ctor(_, _, Ps, _, Body) ), ( cpp_ctor_no_args(Ps) -> true ; Ps = [P1], nonvar(P1), arg(1, P1, PT), once(( ck_sub_term(X, PT), compound(X), functor(X, pack, _) )) ), \+ ccl_deleted_body(Body, _) -> true   % (a constructor template's too, 1.6.294: `const std::variant<int> v;')
    ;   '$cpp_union'(C) -> cpp_const_union_ok(Data, Defaults)
    ;   forall(cpp_base_scope(C, Bs), cpp_const_constructible(base([], [typedef(Bs)]))),
        forall(( member(member(T, N, _), Data), N \== '$vptr', N \== anon ), ( memberchk(N-_, Defaults) -> true ; cpp_const_member_ok(T) )) ).
cpp_const_constructible(base(_, S)) :- member(union(_, Ms), S), is_list(Ms), !, findall(N-I, member(default_init(N, I), Ms), Ds), cpp_const_union_ok(Ms, Ds).
cpp_const_constructible(base(_, S)) :- member(struct(_, Ms), S), is_list(Ms), !,
    forall(member(member(T, N, _), Ms), ( memberchk(default_init(N, _), Ms) -> true ; cpp_const_member_ok(T) )).
cpp_const_constructible(_).   % a type not known here is not asked
cpp_const_union_ok(Ms, Ds) :- ( \+ member(member(_, _, _), Ms) -> true ; length(Ds, 1) ).
cpp_ctor_no_args([]).
cpp_ctor_no_args([param(_, _, _)|Ps]) :- cpp_ctor_no_args(Ps).
cpp_const_member_ok(T) :- catch(once(ccl_resolve_type(T, R)), _, fail), ( R = arr(_, E0) -> catch(once(ccl_resolve_type(E0, E)), _, fail) ; E = R ),
    E = base(_, S), ( memberchk(struct(_, _), S) -> true ; memberchk(union(_, _), S) -> true ; cpp_class_of_type(E, _) ), cpp_const_constructible(E).
%% ... a namespace's, its nested namespaces' and its `extern "C"' blocks' among them
cpp_const_walk([]).
cpp_const_walk([I|Is]) :- ( I = namespace(_, _, Js), is_list(Js) -> cpp_const_walk(Js) ; I = extern_c(_, Js), is_list(Js) -> cpp_const_walk(Js)
    ; I = declaration(L, Sto, B, Vs), Sto \== typedef, Sto \== linkonce -> cpp_const_defaults(B, Sto, L, Vs) ; true ), cpp_const_walk(Is).
cpp_redef_throw(W, L) :- throw(error(not_lowered(W), where(file, line(L)))).   % a line of the program's own header is named by its file (1.6.42)
%% a function's parameter types as they make its type: adjusted, then each level's typedefs resolved and its qualifiers
%% sorted; a variadic one apart
cpp_redef_sig(Ps, V, sig(Ks, en(Es, Va))) :- ccl_enif_of(Ps, Cs), !, findall(E, member(c(E, _, _), Cs), Es), ccl_enif_off(Ps, Ps1), cpp_redef_sig(Ps1, V, sig(Ks, Va)).   % clang's enable_if (1.6.196)
cpp_redef_sig(Ps, V, sig(Ks, Va)) :- findall(K, ( member(P, Ps), arg(1, P, T), cpp_redef_ptype(T, K) ), Ks), length(Ps, N), length(Ks, N), ( ck_c_variadic(V) -> Va = yes ; Va = no ).
cpp_redef_ptype(T, K) :- ccl_resolve_type(T, R), ( cpp_unnamed_tag(R) -> R1 = T ; R = arr(_, X) -> R1 = ptr([], X) ; R = fn(_, _, _) -> R1 = ptr([], R) ; R = base(Q, Sp) -> subtract(Q, [const, volatile], Q1), R1 = base(Q1, Sp) ; R = ptr(_, X) -> R1 = ptr([], X) ; R1 = R ), cpp_redef_deep(R1, K).
cpp_redef_deep(T, K) :- ccl_resolve_type(T, R), ( cpp_unnamed_tag(R), cpp_unnamed_name(T, N), atom(N) -> K = unnamed(N) ; cpp_redef_deep_(R, K) ).   % (each by the typedef that names it, two of the same members too, 1.6.214)
cpp_redef_deep_(base(Q, [S]), base(Q1, [S])) :- ( S = struct(anon, _) ; S = union(anon, _) ; S = enum(anon, _) ), !, msort(Q, Q1).   % two types of no name are two (1.6.196): `typedef struct { int a; } T; typedef struct { long b; } U; void f(T) {} void f(U) {}' was `redefinition of 'f''
cpp_redef_deep_(base(Q, Sp), K) :- !, ccl_type_canon(base(Q, Sp), K).
cpp_redef_deep_(ptr(Q, X), ptr(Q1, K)) :- !, msort(Q, Q1), cpp_redef_deep(X, K).
cpp_redef_deep_(ref(_, X), ref(K)) :- !, cpp_redef_deep(X, K).
cpp_redef_deep_(rref(_, X), rref(K)) :- !, cpp_redef_deep(X, K).
cpp_redef_deep_(arr(N, X), arr(N, K)) :- !, cpp_redef_deep(X, K).
cpp_redef_deep_(fn(R, Ps, V), fn(RK, Ks, Va, Qs)) :- !, cpp_redef_deep(R, RK), cpp_redef_sig(Ps, V, sig(Ks, Va)), ( catch(cpp_fn_q(V, _, Qs0), _, fail), is_list(Qs0) -> findall(Q, ( member(Q, [const, volatile, noexcept, refq(lvalue), refq(rvalue)]), memberchk(Q, Qs0) ), Qs) ; Qs = [] ).   % (a function type's noexcept and qualifiers are its type's, [dcl.fct]/8, [except.spec]/1; 1.6.295: `int g(int (*)(int)) {...} int g(int (*)(int) noexcept) {...}' was `redefinition of 'g'')
cpp_redef_deep_(T, T).
%% the unit's initialization lists, empty before anything registers (0.192): the registration emits the program's own
%% headers' classes and variables, whose statics' initializations and destructors join the first unit's lists
cpp_ginit_reset :- nb_setval('$cpp_ginit', []), nb_setval('$cpp_ginit_pre', []), nb_setval('$cpp_ginit_fns', []), nb_setval('$cpp_ginit_prio', []).
cpp_units([], []).
cpp_units([unit(Is0)|Us0], [unit(Is)|Us]) :- nb_setval('$cpp_relops', none), nb_setval('$cpp_cplxlit', none), nb_setval('$cpp_usings', []), nb_setval('$cpp_using_skip', []), nb_setval('$cpp_alias_late', no), nb_setval('$cpp_alias_to', []), cpp_items(Is0, Is1a), cpp_uses_held, cpp_ginit_items(Is1a, Is1), cpp_flush_instances(Is1, Is2c), cpp_never_friends(Is2c, Is2b), cpp_spec_placed(Is2b, Is2a), cpp_alias_late(Is2a, Is2), cpp_name_anon_items(Is2, Is3), cpp_table_links(Is3, Is), cpp_friend_faults(Is), cpp_units(Us0, Us).
%% THE PROGRAM'S TABLE BY ITS ITANIUM NAME, BY THE KEY FUNCTION'S RULE (1.6.149; Itanium 5.2.3, the owner's decision 1 of
%% 2026-12-14): a class of one table -- no secondary table, no virtual base -- whose key function, the first virtual function that
%% it declares and does not define in its body, nor pure nor inline, this unit defines, holds its table as `_ZTV1B', the unit's
%% own definition that the others find; one with no key function, and a template's instance, as a `linkonce_odr' `_ZTV1B' in each
%% unit that makes it; one whose key function another unit defines keeps its own copy, `B.vtable', internal. The table was
%% `B.vtable' always, internal, and a unit of clang++'s that constructs a class whose key function the program defines found no
%% `_ZTV1B' at the link
cpp_table_links(Is0, Is) :- ( catch('$cpp_table'(_, _), _, fail) -> findall(K, cpp_item_defines(Is0, K), Ds0), sort(Ds0, Ds), cpp_table_links_(Is0, Ds, Is1a), cpp_d0_strong(Is1a, Is1), cpp_ita_thunks(Is0, Ds, Ts), append(Is1, Ts, Is) ; Is = Is0 ).
cpp_table_links_([], _, []).
cpp_table_links_([namespace(L, N, Js0)|Is0], Ds, [namespace(L, N, Js)|Is]) :- is_list(Js0), !, cpp_table_links_(Js0, Ds, Js), cpp_table_links_(Is0, Ds, Is).
cpp_table_links_([declaration(L, static, B0, [var(Name, T0, I0)])|Is0], Ds, [declaration(L, Sto, B, [var(Name, T, I)])|Is]) :- atom(Name), catch('$cpp_table'(Name, C), _, fail), cpp_table_link(C, Name, Ds, Sto), !,
    ( Sto == extern -> I = none, cpp_d0_strong_note(C, Ds) ; I = I0 ), B = B0, T = T0, cpp_table_links_(Is0, Ds, Is).   % another unit's table is declared alone (1.6.172)
cpp_table_links_([declaration(L, static, B, [var(Name, T, I)])|Is0], Ds, [declaration(L, Sto, B, [var(Name, T, I)])|Is]) :- atom(Name), catch('$cpp_vtt_sto'(Name, Sto), _, fail), !, cpp_table_links_(Is0, Ds, Is).   % the VTT by its class's tables (1.6.151)
cpp_table_links_([I|Is0], Ds, [I|Is]) :- cpp_table_links_(Is0, Ds, Is).
%% ... AND ITS DELETING DESTRUCTOR IS THE UNIT'S THAT DEFINES THE DESTRUCTOR (1.6.172; Itanium 5.2.3 and clang++'s, which emits D0,
%% D1 and D2 where the destructor is defined): where the table is another unit's and this unit defines the class's destructor,
%% its D0 is the unit's own external definition, as D1 is -- the D0 was `linkonce_odr', which nothing of the unit names where the
%% table is declared alone, so LLVM dropped it, and clang++'s table of `VB' found no `VB::~VB()' at the link
cpp_d0_strong_note(C, Ds) :- ( \+ cpp_d0_weak(C), catch(cpp_own_dtor(C, D1), _, fail), memberchk(D1, Ds), catch(cpp_d0_name(C, D0), _, fail) -> ( catch('$cpp_d0_strong'(D0), _, fail) -> true ; assertz('$cpp_d0_strong'(D0)) ) ; true ).
%% ... AN INLINE DESTRUCTOR'S IS WEAK IN EACH UNIT (1.6.196): `struct K { virtual int f(); virtual ~K() {} };' in three units, the key function
%% in one, was `multiple definition of `K::~K()'' at the link, its deleting destructor strong in each unit that defined none
cpp_d0_weak(C) :- atom_concat(C, '.dtor.0', D1), catch('$cpp_inline_def'(D1), _, fail), !.
cpp_d0_strong([], []).
cpp_d0_strong([function(L, linkonce, R, D0, Ps, V, B)|Is0], [function(L, none, R, D0, Ps, V, B)|Is]) :- atom(D0), catch('$cpp_d0_strong'(D0), _, fail), !, cpp_d0_strong(Is0, Is).
cpp_d0_strong([I|Is0], [I|Is]) :- cpp_d0_strong(Is0, Is).
cpp_item_defines(Is, K) :- member(I, Is), ( I = function(_, _, _, K, _, _, B), atom(K), B \== none ; I = namespace(_, _, Js), is_list(Js), cpp_item_defines(Js, K) ; I = extern_c(_, Js), is_list(Js), cpp_item_defines(Js, K) ).
cpp_table_link(C, Name, Ds, Sto) :- \+ cpp_lib_class(C),
    \+ catch('$cpp_lname'(C, _, _), _, fail), catch(cpp_class_scope(C, Path, _), _, fail), \+ memberchk('$anon', Path),
    catch(cpp_rtti_name(C, RN), _, fail), atom(RN), atom_concat('_ZTV', RN, Sym), \+ '$cpp_ita_sym'(_, Sym),
    ( catch('$cpp_poly_extra'(C, _, _), _, fail) -> cpp_vt_group_secs(C, Secs) ; Secs = [] ),
    (   ( catch('$cpp_inst'(C, _), _, fail) ; catch('$cpp_iname'(_, _, C), _, fail) ) -> Sto = linkonce
    ;   cpp_key_function(C, Name, KF) -> ( memberchk(KF, Ds) -> Sto = none ; Secs == [], \+ cpp_vtt_emits(C), Sto = extern )   % ONE WHOSE KEY FUNCTION ANOTHER UNIT DEFINES IS THAT UNIT'S (1.6.172; Itanium 5.2.3): a class of one table and no VTT names `_ZTV1B' and defines none, as clang++'s unit does; it kept a copy of its own, `B.vtable', and with it each function of the table
    ;   Sto = linkonce ), !,
    assertz('$cpp_ita_sym'(Name, Sym)), ( memberchk(Sto, [none, extern]) -> assertz('$cpp_ti_sto'(RN, Sto)) ; true ),   % ... and its type information (1.6.196, ir_rtti_link/2)
    ( cpp_vtt_emits(C) -> cpp_vtt_name(C, VTT), atom_concat('_ZTT', RN, TSym), assertz('$cpp_ita_sym'(VTT, TSym)), assertz('$cpp_vtt_sto'(VTT, Sto)) ; true ),   % its VTT, `_ZTT' (1.6.151), beside it
    ( Secs == [] -> true ; forall(nth0(K, [Name|Secs], M), assertz('$cpp_vt_gmember'(M, Name, K))) ).
%% A CLASS OF SECONDARY TABLES AND NO VIRTUAL BASE (1.6.150; Itanium 2.5.2, the virtual table group): its tables are ONE object,
%% `_ZTV4Both', the primary first and each secondary after it in its sub-object's order, which a pre-order of the bases gives
%% and the sub-objects' offsets give alike; the lowering writes them as one global and each secondary's name an alias into it
%% (ir_flush_vt_groups/0). A secondary whose offset the layout cannot say keeps the class's tables its own
cpp_vt_group_secs(C, Secs) :- findall(S, catch('$cpp_poly_extra'(C, _, S), _, fail), Ss), length(Ss, N),
    findall(Off-TName, ( member(S, Ss), atomic_list_concat([C, '.vtable', S], TName), cpp_poly_hops(C, S, Hops), cpp_poly_designator(Hops, Des),
                         catch(ccl_const_eval(offsetof(base([], [typedef(C)]), Des), Off), _, fail), integer(Off) ), Ps0),
    length(Ps0, N), keysort(Ps0, Ps), findall(T, member(_-T, Ps), Secs).
%% the key function: the first member of the class's body that is a function of its table and is declared there alone, with no `inline'
cpp_key_function(C, Name, KF) :- catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), catch('$cpp_vtab'(Name, _, Items), _, fail), cpp_key_member(Ms, C, Items, KF).
cpp_key_member([X|Xs], C, Items, KF) :- ( cpp_key_cand(C, X, KF0), cpp_term_has_atom(Items, KF0) -> KF = KF0 ; cpp_key_member(Xs, C, Items, KF) ).
cpp_key_cand(C, method(_, Qs, _, M, Ps, _, none), KF) :- is_list(Qs), \+ memberchk(inline, Qs), \+ memberchk(static, Qs), catch(cpp_mangle_q(C, M, Qs, Ps, KF), _, fail), atom(KF).
cpp_key_cand(C, dtor(_, Qs, none), KF) :- ( is_list(Qs) -> \+ memberchk(inline, Qs) ; true ), atomic_list_concat([C, '.dtor.0'], KF).
cpp_term_has_atom(T, A) :- T == A, !.
cpp_term_has_atom(T, A) :- compound(T), T =.. [_|As], member(X, As), cpp_term_has_atom(X, A), !.
%% THE PROGRAM'S THUNKS BY THEIR ITANIUM NAMES (1.6.151; Itanium 5.1.4 <call-offset>, 2.5.4): an override that the unit defines out
%% of its class, which a secondary table of its class holds through an adjustment of `this', has a thunk of its own beside the
%% tables', `_ZThn16_NK2TX1gEv' -- `this' moved by a fixed offset back to the class -- or, where the table's sub-object lies in a
%% virtual base, `_ZTv0_n24_NK2TW1hEv' -- moved to the virtual base, then by the vcall offset that the base's table holds at its
%% place (cpp_vbo/4) -- strong, as the override is, its deleting destructor's too; another unit's tables, a derived class's and its
%% construction tables, name them. The tables' own thunks stay the unit's, internal: until 1.6.151 they
%% were the only ones, and clang++'s tables found no `_ZThn16_N2XDD1Ev' at the link
cpp_ita_thunks(Is, Ds, Fs) :- findall(T-F, ( catch('$cpp_table'(_, C), _, fail), cpp_ita_thunk(Is, Ds, C, T, F) ), TFs0), sort(1, @<, TFs0, TFs), findall(F, member(_-F, TFs), Fs).
cpp_ita_thunk(Is, Ds, C, TN, function(L, Sto, Ret, TN, [param(TT, this)|Ps1], Var, Body)) :-
    \+ cpp_lib_class(C), \+ catch('$cpp_lname'(C, _, _), _, fail), catch(cpp_class_scope(C, Path, _), _, fail), \+ memberchk('$anon', Path), \+ ( member(Seg, Path), cpp_anon_seg(Seg) ),
    '$cpp_poly_extra'(C, N, S), cpp_poly_hops(C, S, Hops), cpp_class_l(N, cls(_, _, _, _, NSlots)), member(slot(M, K, Ret, Ps, Var), NSlots),
    cpp_ita_thunk_impl(C, N, M, K, Impl, Own), \+ cpp_final_impl(C, M, K, _, _),
    memberchk(Own, Ds), cpp_item_def_sto(Is, Own, none), \+ catch('$cpp_inline_def'(Own), _, fail), memberchk(Impl, Ds), Sto = none,   % strong, as clang++'s in the override's unit, the deleting destructor's too: no call of the unit names it
    cpp_vtt_sub_off(C, Hops, OS), OS > 0, cpp_ita_thunk_code(C, Hops, OS, M, K, Code0),
    ( cpp_ita_covariant(Impl, Ret, Y, X) -> cpp_ita_ret_code(Y, X, RC), Code = c(Code0, RC) ; Code = Code0 ),
    cpp_slot_name(M, K, SN), atomic_list_concat([C, '.itathunk', S, '.', SN], TN), \+ '$cpp_ita_thunk'(TN, _, _), assertz('$cpp_ita_thunk'(TN, Impl, Code)),
    cpp_vt_owner(N, Owner), ( memberchk(M, ['$dtor', '$dtor_del']) -> cpp_this_type(Owner, [], [dying], TT) ; cpp_this_type(Owner, [], TT) ),
    cpp_thunk_params(Ps, 1, Ps1, Ids), CT = ptr([], base([], [typedef(C)])), Ch = ptr([], base([], [char])),
    P0 = bin('+', cast(Ch, id(this)), int(NV0)), ( Code0 = h(NV0) -> P = P0 ; Code0 = v(NV0, VO), P = bin('+', P0, deref(cast(ptr([], base([], [long])), bin('+', deref(cast(ptr([], Ch), P0)), int(VO))))) ),
    Call = call(id(Impl), [cast(CT, P)|Ids]), ( ccl_resolve_type(Ret, base(_, [void])) -> Body = block([expr(L, Call)]) ; Body = block([return(L, Call)]) ),
    L = 0, ( '$cpp_libfn'(TN) -> true ; assertz('$cpp_libfn'(TN)) ).
%% ... the class's own override that a sub-object's slot holds, and the function whose definition says how it is defined: a
%% destructor's, the deleting destructor's too
cpp_ita_thunk_impl(C, N, '$dtor', _, Impl, Impl) :- !, cpp_own_dtor(C, Impl), \+ cpp_dtor(N, Impl).
cpp_ita_thunk_impl(C, N, '$dtor_del', _, Impl, Own) :- !, cpp_own_dtor(C, Own), cpp_d0_name(C, Impl), \+ cpp_d0_name(N, Impl).
cpp_ita_thunk_impl(C, N, M, K, Impl, Impl) :- cpp_slot_own(C, M, K), cpp_slot_impl(C, M, K, Impl), \+ cpp_slot_impl(N, M, K, Impl).
%% ... AN OVERRIDE WHOSE RESULT IS A POINTER OR A REFERENCE TO A DERIVED CLASS OF THE SLOT'S has a covariant thunk (1.6.152;
%% Itanium 5.1.4 `Tc'), `_ZTchn16_h16_NK1D5cloneEv': `this' moved as above, the result converted from the override's class Y to
%% the slot's X by the return, `h<off>_' X's fixed offset in Y, `v0_<vbo>_' through Y's vbase offset of a virtual X (cpp_vbo/4)
cpp_ita_covariant(Impl, Ret, Y, X) :- ccl_declared(Impl, T), ccl_resolve_type(T, fn(R1, _, _)), cpp_ita_ret_tag(R1, Y), cpp_ita_ret_tag(Ret, X), Y \== X.
cpp_ita_ret_tag(R, Tag) :- ccl_resolve_type(R, R0), ( R0 = ptr(_, B) ; R0 = ref(_, B) ; R0 = rref(_, B) ), !, ccl_resolve_type(B, base(_, [S])), ( S = struct(Tag, _) ; S = typedef(Tag) ), !.
cpp_ita_ret_code(Y, X, v(0, VO)) :- cpp_vbases_of(Y, Vs), memberchk(X, Vs), !, cpp_vbo(Y, plain, [], Es), nth0(I, Es, E), E == X, !, VO is -(24 + 8 * I).
cpp_ita_ret_code(Y, X, h(Off)) :- cpp_nv_hops(Y, X, H), cpp_vtt_sub_off(Y, H, Off).
%% ... `h(NV)' a fixed adjustment; `v(NV, VO)' to the virtual base that holds the sub-object, then by its vcall offset: the holder
%% lays each virtual base at a member of its own, so no place of one is inside another's
cpp_ita_thunk_code(C, Hops, OS, M, K, v(NV, VO)) :- cpp_ita_thunk_vbase(C, Hops, V, VL), !, cpp_vtt_sub_off(C, VL, OV), NV is OV - OS,
    ( M == '$dtor_del' -> M1 = '$dtor' ; M1 = M ), cpp_vbo(V, virtual, [], Vs), nth0(I, Vs, E), ( E = vc(_, M1, K) ; E = vcn(_, _, M1, K, _) ; M1 == '$dtor', ( E = vc(_, '$dtor', _) ; E = vcn(_, _, '$dtor', _, _) ) ), !, VO is -(24 + 8 * I).
cpp_ita_thunk_code(_, _, OS, _, _, h(NV)) :- NV is -OS.
cpp_ita_thunk_vbase(C, Hops, V, VL) :- cpp_vbases_of(C, Vs), findall(K-(V1-L1), ( member(V1, Vs), once(cpp_vbase_loc(C, V1, L1)), L1 \== [], append(L1, _, Hops), length(L1, K) ), Ks), Ks \== [], keysort(Ks, Ks1), last(Ks1, _-(V-VL)).   % (the innermost one, a chain's among them: `_ZTv0_n32_N1M1fEv' of `M : virtual B', `B : virtual A' was `_ZTvn16_n40_', 1.6.259)
%% ... a function's storage where the unit defines it
cpp_item_def_sto(Is, K, Sto) :- member(I, Is), ( I = function(_, Sto, _, K, _, _, B), B \== none ; I = namespace(_, _, Js), is_list(Js), cpp_item_def_sto(Js, K, Sto) ; I = extern_c(_, Js), is_list(Js), cpp_item_def_sto(Js, K, Sto) ), !.
%% ... and its symbol, once the override's is spelled (cpp_member_itas/0)
cpp_ita_call_offset(h(NV), CO) :- cpp_ita_offset_num(NV, A), atomic_list_concat([h, A, '_'], CO).
cpp_ita_call_offset(v(NV, VO), CO) :- cpp_ita_offset_num(NV, A), cpp_ita_offset_num(VO, B), atomic_list_concat([v, A, '_', B, '_'], CO).
cpp_ita_call_offset(c(T, R), CO) :- cpp_ita_call_offset(T, A), cpp_ita_call_offset(R, B), atomic_list_concat([c, A, B], CO).
cpp_ita_offset_num(X, A) :- ( X < 0 -> Y is -X, atom_concat(n, Y, A) ; atom_number(A, X) ).
%% AN EXPLICIT SPECIALIZATION'S FUNCTIONS STAND WHERE THE PROGRAM WRITES THEM (1.6.214): made as an instance's, they followed the unit's items, and their errors its other ones; the item
%% leaves '$spec_here'(Names) there, and each function takes its place once every instance is made
cpp_spec_here(G, Out) :- findall(N, '$cpp_inst_own'(N), Ns0), call(G), findall(N, ( '$cpp_inst_own'(N), \+ memberchk(N, Ns0) ), Ns), findall('$refused'(L, K), '$cpp_out'('', '$refused'(L, K)), Rs), forall(member(R, Rs), retract('$cpp_out'('', R))), ( Ns == [] -> Out = Rs ; append(Rs, ['$spec_here'(Ns)], Out) ).   % (a static data member's refused initializer among them)
cpp_spec_placed(Is0, Is) :- cpp_spec_marks(Is0, Ns, []), ( Ns == [] -> Is = Is0 ; partition(cpp_spec_moves(Ns), Is0, Ms, Is1), cpp_spec_put_in(Is1, Ms, Is) ).
cpp_spec_marks([], Ns, Ns).
cpp_spec_marks([I|Is], Ns0, Ns) :- ( I = '$spec_here'(Ms) -> append(Ms, Ns1, Ns0) ; ( I = namespace(_, _, Js) ; I = extern_c(_, Js) ), is_list(Js) -> cpp_spec_marks(Js, Ns0, Ns1) ; Ns1 = Ns0 ), cpp_spec_marks(Is, Ns1, Ns).
cpp_spec_moves(Ns, function(_, _, _, N, _, _, _)) :- atom(N), memberchk(N, Ns).
cpp_spec_put_in([], _, []).
cpp_spec_put_in([I|Is], Ms, Out) :- (   I = '$spec_here'(Ns) -> findall(M, ( member(N, Ns), member(M, Ms), M = function(_, _, _, N, _, _, _) ), Fs), append(Fs, Out1, Out)
    ;   I = namespace(A, B, Js), is_list(Js) -> cpp_spec_put_in(Js, Ms, Js1), Out = [namespace(A, B, Js1)|Out1]
    ;   I = extern_c(A, Js), is_list(Js) -> cpp_spec_put_in(Js, Ms, Js1), Out = [extern_c(A, Js1)|Out1]
    ;   Out = [I|Out1] ), cpp_spec_put_in(Is, Ms, Out1).
cpp_flush_instances(Is0, Is) :-
    findall(I, '$cpp_out'(_, I), New0), cpp_drop_evonly(Is0, New0, New),
    ( New0 == [] -> Is = Is0 ; cpp_outs_keep(New0), cpp_reset('$cpp_out'/2), append(Is0, New, Is1), cpp_flush_instances(Is1, Is) ).
%% THE FUNCTIONS THAT THE UNIT'S WALK MADE STAY WITH THE EVALUATOR UNTIL ITS TEMPLATES' OWN TEXTS ARE CHECKED (1.6.287; cpp_tdefs/1): the check walks a template's text after the unit, and an instance that the
%% unit made is not made again, so that a constant expression that calls it had no body to run -- `template <class T> int r(T) { std::optional<int> o(5); return *o; }' was `no matching constructor for
%% initialization of 'std::optional<int>'', a valid program refused, since libc++'s constructor asks a constexpr member's answer
cpp_outs_keep(Is) :- ( nb_current('$cpp_tdef_any', yes) -> forall(( member(I, Is), I = function(_, _, _, F, _, _, block(_)), atom(F) ), assertz('$cpp_kept'(F, I))) ; true ).
%% AN INSTANCE THE EVALUATOR ALONE MADE IS NO ITEM WHERE NOTHING NAMES IT (0.258, cpp_eval_only/1): the functions marked '$cpp_evonly'
%% are kept where an item of the unit or a kept one names them (`id(Name)' anywhere in it), the rest dropped and their instance notes
%% with them, so that a later use makes them again. Nothing is walked where nothing is marked
cpp_drop_evonly(_, New, New) :- \+ catch('$cpp_evonly'(_), _, fail), !.
cpp_drop_evonly(Is0, New, Kept) :- cpp_reset('$cpp_ref'/1),
    findall(K-I, ( member(I, New), I = function(_, _, _, K, _, _, _), '$cpp_evonly'(K), '$cpp_inst'(K, _) ), Ev),   % an instance a later use makes again
    forall(( member(I, Is0) ; member(I, New), \+ ( I = function(_, _, _, K, _, _, _), memberchk(K-_, Ev) ) ), cpp_note_refs(I)),
    cpp_evonly_live(Ev, Live),
    findall(I, ( member(I, New), \+ ( I = function(_, _, _, K, _, _, _), memberchk(K-_, Ev), \+ memberchk(K, Live) ) ), Kept),
    forall(( member(K-_, Ev), \+ memberchk(K, Live) ), retractall('$cpp_inst'(K, _))), cpp_reset('$cpp_evonly'/1), cpp_reset('$cpp_ref'/1).
cpp_evonly_live(Ev, Live) :- ( select(K-I, Ev, Ev1), '$cpp_ref'(K) -> cpp_note_refs(I), cpp_evonly_live(Ev1, Live1), Live = [K|Live1] ; Live = [] ).
cpp_note_refs(T) :- ( T = id(N) -> ( atom(N), \+ '$cpp_ref'(N) -> assertz('$cpp_ref'(N)) ; true ) ; compound(T) -> T =.. [_|As], cpp_note_refs_list(As) ; true ).
cpp_note_refs_list([]).
cpp_note_refs_list([A|As]) :- cpp_note_refs(A), cpp_note_refs_list(As).
%% the registries that hold class and template BODIES are facts, one row per name: a global list would be copied
%% whole at every lookup (nb_getval copies), and libc++'s bodies are megabytes (the finding in RULES.md)
cpp_reset(F/A) :- ( catch(abolish(F/A), _, true) -> true ; true ), dynamic(F/A).
cpp_class_put(C, Cls) :- ( '$cpp_emptyc'(C, _) -> retractall('$cpp_emptyc'(_, _)) ; true ), assertz('$cpp_cls'(C, Cls)), retractall('$cpp_clsn'(C, _, _, _)), ( Cls = cls(B, Data, Ms, Ss, Df, Sl) -> assertz('$cpp_clsl'(C, cls(B, Data, Ss, Df, Sl))), cpp_class_names(C, Ms), cpp_note_static_fns(C, Ms), cpp_note_decls(Ms, C), cpp_note_alloc_fns(C, Ms) ; true ).
%% THE LIGHT RECORD (0.119): a class's record is `cls(Base, Data, Members, Statics, Defaults, Slots)' and the members are 97% of it -- every
%% method with its body -- so a lookup that wanted only the base copied the class: cpp_base_scope alone asked 44,764 times in a std::vector
%% build, 2.6 seconds of its 9.6 for the copies. `cpp_class_l/2' answers the record WITHOUT the members, `cls(Base, Data, Statics, Defaults,
%% Slots)', from a fact of its own that cpp_class_put writes beside the full one (a hundredth of the size); a class that is not registered yet
%% is asked of cpp_class/2, which loads it, and the light fact is there after. Every caller whose members field was `_' asks this.
%% THE STATIC FUNCTIONS OF A CLASS BY NAME (0.126): `'$cpp_sfn'(Class, Name)', one fact per static method name, written beside the light
%% record, so that a bare name met in a member's body asks one fact of its class (and its bases') before it asks the members, which the
%% full record holds -- the identifier road runs for every name that nothing else claims, and a copy of a class per name was the cost
%% 0.120 took out. cpp_static_fn_value/3 reads it.
cpp_note_static_fns(C, Ms) :- findall(N, ( member(method(_, Qs, _, N, _, _, _), Ms), memberchk(static, Qs), atom(N) ), Ns0), sort(Ns0, Ns), cpp_note_static_fns_(Ns, C).
cpp_note_static_fns_([], _).
cpp_note_static_fns_([N|Ns], C) :- assertz('$cpp_sfn'(C, N)), cpp_note_static_fns_(Ns, C).
%% A CLASS'S OWN ALLOCATION AND DEALLOCATION FUNCTIONS BY KIND (0.202): `'$cpp_alloc_m'(Class, Op)', one fact per kind it declares, written
%% beside the light record, so that a new-expression and a delete-expression ask a fact of the class and its bases (cpp_alloc_owner/3)
cpp_note_alloc_fns(C, Ms) :- forall(( cpp_alloc_op(Op), once(( member(M, Ms), cpp_member_named(M, operator(Op)) )), \+ '$cpp_alloc_m'(C, Op) ), assertz('$cpp_alloc_m'(C, Op))).
%% THE MEMBERS A CLASS ONLY DECLARES (0.153): `'$cpp_decl'(Class, ctor | method(Name), Qualifiers, Parameters)', one fact per
%% constructor and method whose body is `none', in the order the class declares them, written beside the light record.
%% cpp_shipped_member/5 asks them of every member the mangler names -- does the shipped library define it? -- and it copied the
%% class's whole record to walk its members, nearly always to answer no: 16 % of four library builds' CPU time (0.152's time
%% view, its finding timed over the whole builds). A fact is found by its class and copies only the declaration it answers.
cpp_note_decls([], _).
cpp_note_decls([M|Ms], C) :- ( cpp_decl_row(M, What, Qs, Ps) -> assertz('$cpp_decl'(C, What, Qs, Ps)) ; true ), cpp_note_decls(Ms, C).
cpp_decl_row(ctor(_, Qs, Ps, _, B), ctor, Qs, Ps) :- \+ B \= none.
cpp_decl_row(method(_, Qs, _, N, Ps, _, B), method(N), Qs, Ps) :- \+ B \= none.
%% ... WHAT THE MOST ASKS WANT OF A CLASS'S MEMBERS WITHOUT ITS RECORD (1.6.218): their names, whether it is a closure's class and whether it declares a destructor. The record has each member's body, and a copy of it is 35 us:
%% three predicates made 90,000 of the 270,000 copies of a small std::format program, 3 s of 46
cpp_class_names(C, Ms) :- findall(N, ( member(M, Ms), nonvar(M), cpp_member_named(M, N) ), Ns0), sort(Ns0, Ns), ( ground(Ns) -> ( member(M1, Ms), cpp_closure_op(M1) -> Clo = yes ; Clo = no ), ( memberchk(dtor(_, _, _), Ms) -> D = yes ; D = no ), assertz('$cpp_clsn'(C, Ns, Clo, D)) ; true ).
cpp_no_dtor_member(C) :- ( '$cpp_clsn'(C, _, _, D) -> D == no ; cpp_class(C, cls(_, _, Ms, _, _, _)), \+ memberchk(dtor(_, _, _), Ms) ).
cpp_class_l(C, L) :- '$cpp_clsl'(C, L), !.
cpp_class_l(C, L) :- cpp_class(C, _), '$cpp_clsl'(C, L), !.
%% SEVEN REGISTRIES THAT WERE LISTS IN A GLOBAL ARE FACTS (0.119): nb_getval/2 copies what it answers, so every lookup copied the whole registry --
%% the class typedefs 38,777 times in a std::vector build (1.5 of its 9.6 seconds), and the heap those copies left behind is what
%% a nested engine does not collect. A fact is found by its first argument (a class, a name) and copies only what it answers. They are
%% written NEWEST FIRST (asserta), as the lists were, and a lookup takes the first match (the cut), as memberchk/2 did.
%%   '$cpp_ctype'(Class, Name, Type)    a class's typedef                  '$cpp_encl'(Nested, Enclosing)   the class a nested class or closure is in
%%   '$cpp_ebase'(Class, Name, Type)    the fixed type of the enumeration of a class's enumerator (1.6.219)
%%   '$cpp_sinit'(Class, Name, Init)    a static data member's initializer  '$cpp_lazy_c'(Class)             a lazy library class
%%   '$cpp_dtor_def'(Class)             a destructor defined out of its class   '$cpp_cname'(Name)           a name that keeps its C linkage
%%   '$cpp_dflt'(Name, Defaults)        the default arguments of a function
cpp_ctype_put(C, N, T) :- asserta('$cpp_ctype'(C, N, T)).
cpp_enclosing(C, E) :- '$cpp_encl'(C, E), !.
cpp_sinit(C, N, E) :- '$cpp_sinit'(C, N, E), !.
cpp_dtor_def(C) :- '$cpp_dtor_def'(C), !.
cpp_template_put(N, TPs0, Item0) :- cpp_name_anon(TPs0, TPs), cpp_alias_note(N, TPs, Item0), cpp_item_opened(Item0, Item), assertz('$cpp_tmpl'(N, TPs, Item)), cpp_tmpl_kind(Item, K), cpp_tmpl_tags(K, Item, Tags),
    assertz('$cpp_tmplh'(N, TPs, K, Tags)), cpp_note_own_tmpl(N, Item).
%% the program's own function template, by its line and its body, which the merge of its defaults leaves as they are (0.221, cpp_libq_cands/3)
cpp_note_own_tmpl(N, Item) :- ( nb_current('$cpp_in_lib', no), cpp_fn_item(Item, function(L, _, _, _, _, _, Body)) -> assertz('$cpp_own_tmplfn'(N, L, Body)) ; true ).
%% THE LIGHT TEMPLATE RECORD (0.241): `'$cpp_tmplh'(Name, Params, Kind, Tags)', one beside each `'$cpp_tmpl'/3' clause and in its order --
%% Kind `class_def' (cpp_template_class_def/1), `defined' (cpp_template_defined/1, a class's definition aside) or `other', Tags `tags(Ts)'
%% where a class's definition holds `abi_tag(Ts)' among its members, else `none'. A question of a name's templates that wants no item asks
%% the light record: a call of a fact COPIES what it answers, and a class template's item is its whole body (libc++ 18's `basic_string',
%% 81 KB, registered three times in a build of `stdstringstream.cpp' from three summaries), so the class template's lookup, which asked for
%% the items of the name's every clause to choose one and to merge the defaults of the others' parameters, and the mangler, which asked
%% for an item to read its parameters or its tags, copied the bodies at each ask
cpp_tmpl_kind(Item, K) :- ( cpp_template_class_def(Item) -> K = class_def ; cpp_template_defined(Item) -> K = defined ; K = other ).
cpp_tmpl_tags(class_def, declare(_, base(_, [S])), tags(Ts)) :- ( S = class(_, _, _, Ms) ; S = struct(_, Ms) ; S = union(_, Ms) ), is_list(Ms), memberchk(abi_tag(Ts), Ms), !.
cpp_tmpl_tags(_, _, none).
cpp_spec_put(N, TPs0, Pat0, Item) :- cpp_name_anon(TPs0, TPs), ( nb_getval('$cpp_in_lib', yes) -> cpp_std_led(Pat0, Pat), ( '$cpp_spec'(N, TPs, Pat, declare(_, base(_, [class(_, _, _, Ms)]))), is_list(Ms) -> Go = no ; Go = yes ) ; Pat = Pat0, Go = yes ), ( Go == no -> true ; assertz('$cpp_spec'(N, TPs, Pat, Item)) ).
%% THE HEADERS' SPECIALIZATIONS HOLD std:: NOWHERE (1.6.265): libc++ 23's `__specialized_algorithm<_Algorithm::__copy, ...>' of <__iterator/ostreambuf_iterator.h> was held as `std::_Algorithm::__copy''s by <iostream>'s
%% read and as `_Algorithm::__copy''s by <iterator>'s, two specializations that both match, and `std::copy(p, q, std::ostreambuf_iterator<char>(o))' over the two headers was refused
cpp_std_led(T, T) :- \+ compound(T), !.
cpp_std_led(scoped([std|P], N0), T) :- !, cpp_std_led(N0, N), ( P == [] -> T = N ; cpp_std_led(P, P1), T = scoped(P1, N) ).
cpp_std_led([X|Xs], [Y|Ys]) :- !, cpp_std_led(X, Y), cpp_std_led(Xs, Ys).
cpp_std_led(T0, T) :- T0 =.. [F|As], cpp_std_led(As, Bs), T =.. [F|Bs].
cpp_mt_put(C, K, TPs0, M0) :- cpp_name_anon(TPs0, TPs), cpp_item_opened(M0, M), assertz('$cpp_mt'(C, K, TPs, M)).
%% A PARAMETER'S TYPE THROUGH AN ALIAS TEMPLATE IS THE ALIAS'S OWN TYPE (1.6.214; [temp.alias]/2, [temp.deduct.type]/8): over `template <class T> using pp = T *;' and
%% `template <class T, int N> using aa = T[N];', `f(&s)' of `int f(pp<T>)' and `g(d)' of `int g(aa<T, N> &)' had `no matching function': an alias
%% that is no template's name was a non-deduced context. The program's function templates and member templates hold it opened
cpp_alias_note(N, TPs, typedef(_, [var(_, T, _)])) :- nb_current('$cpp_in_lib', no), compound(T), ( functor(T, F, _), memberchk(F, [ptr, ref, rref, arr, fn]) -> true ; T = base([_|_], [typedef(P)]), memberchk(tparam(type, P, _), TPs) ), !, assertz('$cpp_alias_open'(N, TPs, T)).
cpp_alias_note(N, TPs, typedef(_, [var(_, T0, _)])) :- nb_current('$cpp_in_lib', no), catch('$cpp_alias_open'(_, _, _), _, fail), cpp_alias_opened(T0, T), T \== T0, !, assertz('$cpp_alias_open'(N, TPs, T)).   % an alias of one
cpp_alias_note(_, _, _).
cpp_item_opened(I, I) :- \+ catch('$cpp_alias_open'(_, _, _), _, fail), !.
cpp_item_opened(function(L, S, R, N, Ps0, V, B), function(L, S, R, N, Ps, V, B)) :- !, cpp_alias_opened(Ps0, Ps).
cpp_item_opened(method(L, Q, R, N, Ps0, V, B), method(L, Q, R, N, Ps, V, B)) :- !, cpp_alias_opened(Ps0, Ps).
cpp_item_opened(ctor(L, Q, Ps0, Is, B), ctor(L, Q, Ps, Is, B)) :- !, cpp_alias_opened(Ps0, Ps).
cpp_item_opened(I, I).
cpp_alias_opened(X, X) :- \+ compound(X), !.
cpp_alias_opened(base(Q, [typedef(X)]), T) :- cpp_template_id(X, N, As), atom(N), catch('$cpp_alias_open'(N, TPs, D), _, fail), cpp_alias_binds(TPs, As, B), cpp_subst(D, B, D1), !, cpp_alias_quals(Q, D1, D2), cpp_alias_opened(D2, T).
cpp_alias_opened(X, Y) :- X =.. [F|As0], cpp_alias_openeds(As0, As), Y =.. [F|As].
cpp_alias_openeds([], []).
cpp_alias_openeds([A0|As0], [A|As]) :- cpp_alias_opened(A0, A), cpp_alias_openeds(As0, As).
cpp_alias_quals([], T, T) :- !.
cpp_alias_quals(Q, ptr(Q0, X), ptr(Q1, X)) :- !, append(Q, Q0, Q1).
cpp_alias_quals(Q, memptr(C, Q0, X), memptr(C, Q1, X)) :- !, append(Q, Q0, Q1).   % (1.6.285)
cpp_alias_quals(Q, base(Q0, S), base(Q1, S)) :- !, append(Q, Q0, Q1).
cpp_alias_quals(_, T, T).
%% AN UNNAMED TEMPLATE PARAMETER IS NAMED BY ITS POSITION at the three registration doors (`$anon1', `$anon2' ...),
%% so it binds and keys as any other: libc++ forward-declares `template <size_t, class> struct tuple_element;'
%% with NEITHER named, and two bindings of one name `anon' answered the first to both, keying
%% tuple_element<0, tuple<int &&>> as `tuple_element.tuple.int_rr.tuple.int_rr' -- an instance whose specialization
%% then read `_Tp...' as the tuple itself and asked __type_pack_element for the tuple's element `tuple<int &&>'
cpp_name_anon(TPs0, TPs) :- ( nb_getval('$cpp_in_lib', no), memberchk(requires(_), TPs0) -> cpp_class_params(TPs0, TPs1) ; TPs1 = TPs0 ), cpp_name_anon_(TPs1, 1, TPs).
%% A LIBRARY'S CLASS TEMPLATE BEFORE A TEMPLATE'S PARAMETER IS THE PARAMETER'S TYPE, NO CONCEPT (1.6.285; [temp.param]/4): `template <std::array<int, 2> A>', which the read, that knows a header's templates by name
%% alone, gives as a constrained type parameter
cpp_class_params(Ps0, Ps) :- append(As, [requires(R)|Bs], Ps0), !, cpp_and_parts(R, Cs), findall(M-T, ( member(X, Cs), cpp_class_param_of(X, Ps0, M, T) ), MTs),
    (   MTs == [] -> Ps = Ps0
    ;   findall(X, ( member(X, Cs), \+ cpp_class_param_of(X, Ps0, _, _) ), Ds), cpp_class_params_typed(As, MTs, As1), ( Ds == [] -> append(As1, Bs, Ps) ; cpp_and_join(Ds, R1), append(As1, [requires(R1)|Bs], Ps) ) ).
cpp_class_param_of(X, Ps, M, base([], [typedef(tmpl(C, As))])) :- nonvar(X), X = tmpl(C, [base([], [typedef(M)])|As]), atom(M), atom(C), memberchk(tparam(type, M, _), Ps), \+ catch('$cpp_concept'(C, _), _, fail), cpp_class_param_tmpl(C), !.
cpp_class_params_typed([], _, []).
cpp_class_params_typed([P0|Ps0], MTs, [P|Ps]) :- ( P0 = tparam(type, M, D), memberchk(M-T, MTs) -> P = tparam(T, M, D) ; P = P0 ), cpp_class_params_typed(Ps0, MTs, Ps).
cpp_and_parts(R, Cs) :- ( nonvar(R), R = bin('&&', A, B) -> cpp_and_parts(A, C1), cpp_and_parts(B, C2), append(C1, C2, Cs) ; Cs = [R] ).
cpp_and_join([R], R) :- !.
cpp_and_join([A|Rs], bin('&&', A, R)) :- cpp_and_join(Rs, R).
cpp_class_param_tmpl(C) :- ( '$cpp_tmplh'(C, _, class_def, _) -> true ; catch(cpp_hdr_item(C, template(_, _, declare(_, base(_, [S])))), _, fail), compound(S), functor(S, F, _), memberchk(F, [class, struct, union]) ), !.
cpp_name_anon_([], _, []).
cpp_name_anon_([tparam(K, anon, D)|Ps], I, [tparam(K, P, D)|Qs]) :- !, atom_concat('$anon', I, P), I1 is I + 1, cpp_name_anon_(Ps, I1, Qs).
cpp_name_anon_([P|Ps], I, [P|Qs]) :- I1 is I + 1, cpp_name_anon_(Ps, I1, Qs).
cpp_instance_done(Name) :- '$cpp_inst'(Name, _), !.
cpp_instance_note(Name, What) :- assertz('$cpp_inst'(Name, What)).

%% ---- the classes of the units: '$cpp_classes' = [C-cls(Base, Data, Members, Statics, Defaults) ...] --------
%% AN ENUMERATION'S `nodiscard' (1.6.196; [dcl.attr.nodiscard]/2): the reader's gattr(tagnd(Name, Attribute)) of a declaration's base,
%% which no pass of the desugaring keeps, is the class attribute of the enumeration's name (ir_type_nodiscard/2); a class's is its
%% marker (ccl_layout_marker/1). The program's items and its own headers', no body of a function walked
cpp_nd_enums(Units) :- forall(( ir_ut_own_item(Units, none, _, I), cpp_nd_sub(I, N, A) ), ( '$cpp_attr'(N, tag, A) -> true ; assertz('$cpp_attr'(N, tag, A)) )).
cpp_nd_sub(I, N, A) :- compound(I), ( I = gattr(tagnd(N, A)) -> true ; functor(I, F, _), \+ memberchk(F, [function, method, ctor, dtor, block]), arg(_, I, X), cpp_nd_sub(X, N, A) ).
%% ... the first of the tables of a unit, a clause of its own: one clause passes a page of the store (1.6.225)
cpp_register_tables(Units) :-
    cpp_reset('$cpp_assert_failed'/2),
    cpp_reset('$cpp_fo_bad'/1), cpp_reset('$cpp_sog'/2), cpp_reset('$cpp_nce'/1), cpp_reset('$cpp_abi_rec'/2), cpp_reset('$cpp_tup_name'/4), cpp_reset('$cpp_consteval_of'/2), cpp_reset('$cpp_fn_at'/5), cpp_reset('$cpp_hdr_decl'/2), cpp_reset('$cpp_deepc'/2), cpp_reset('$cpp_slk_used'/1), cpp_reset('$cpp_dbs'/2), cpp_reset('$cpp_slk_id'/3), cpp_reset('$ir_slk'/3), cpp_reset('$cpp_ncew'/3), cpp_reset('$cpp_bicall'/2), cpp_reset('$cpp_biname'/1), cpp_reset('$cpp_cxaddr'/1), nb_setval('$cpp_cx_seen', no), nb_setval('$cpp_cx_asked', no), cpp_reset('$cpp_ncl'/1), cpp_reset('$cpp_nclw'/4), cpp_reset('$cpp_ncel'/2), nb_setval('$cpp_eval_said_none', no), abolish('$cpp_hdr_plain'/3), cpp_reset('$cpp_encl_consts'/2), cpp_reset('$cpp_evonly'/1), cpp_reset('$cpp_ref'/1),   % the program's functions that are not constexpr, which a constant evaluation does not call (0.258, cpp_note_nce/4); a closure's enclosing constants (0.258)
    cpp_reset('$cpp_const_td'/1), cpp_reset('$cpp_fn_del'/3), cpp_reset('$cpp_mem_del'/5), cpp_reset('$cpp_op_del'/3),   % the deleted functions, members and operators (0.257); a deleted template is a candidate (0.258, cpp_deleted_fn_item/2)
    cpp_reset('$cpp_fwd_def'/1), cpp_reset('$cpp_early'/3), cpp_reset('$cpp_use_wait'/2), cpp_reset('$cpp_late_faults'/3),   % (before the first instance, which the friends' and the bases' notes make: an unknown table's error was caught, and `char_traits<char>' was lost, 1.6.269)
    cpp_reset('$cpp_mused'/2), cpp_reset('$cpp_slots_late'/5), cpp_reset('$cpp_vtab'/3), cpp_reset('$cpp_slot_sig'/5), cpp_reset('$cpp_shipped_def'/4), cpp_reset('$cpp_shipped_name'/4),   % the tables' slots and the shipped members' definitions, for the constant evaluator (0.257)
    cpp_reset('$cpp_d0_strong'/1), cpp_reset('$cpp_cls'/2), cpp_reset('$cpp_clsl'/2), cpp_reset('$cpp_clsn'/4), cpp_reset('$cpp_kept'/2), cpp_reset('$cpp_sfn'/2), cpp_reset('$cpp_alloc_m'/2), cpp_reset('$cpp_sfn_pre'/2), cpp_reset('$cpp_decl'/4), cpp_reset('$cpp_sfub'/3), cpp_reset('$cpp_askf'/2), cpp_reset('$cpp_cx_held'/5), cpp_reset('$cpp_held_st'/4), cpp_reset('$cpp_late_enum'/3), cpp_reset('$cpp_held_use'/2), cpp_reset('$cpp_cx_bad'/3), cpp_reset('$cpp_stype'/3), cpp_reset('$cpp_sfold'/3), cpp_reset('$cpp_nenum'/1), cpp_reset('$cpp_enumv'/3), cpp_reset('$cpp_tmpl'/3), cpp_reset('$cpp_tmplh'/4), cpp_reset('$cpp_fspec'/3), cpp_reset('$cpp_mfspec'/5), cpp_reset('$cpp_nested_later'/6), cpp_reset('$cpp_ctor_acc'/3), cpp_reset('$cpp_mdefn'/7), cpp_reset('$cpp_mdecl'/5), cpp_reset('$cpp_strong_def'/1), cpp_reset('$cpp_spec'/4), cpp_reset('$cpp_mt'/4), cpp_reset('$cpp_inst'/2), cpp_reset('$cpp_out'/2), cpp_reset('$cpp_ownfn'/2), cpp_reset('$cpp_ita'/3), cpp_reset('$cpp_ita_sym'/2), cpp_reset('$cpp_ita_odr'/1), cpp_reset('$cpp_inline_def'/1), cpp_reset('$cpp_ita_alias'/2), cpp_reset('$cpp_explicit_def'/1), cpp_reset('$cpp_table'/2), cpp_reset('$cpp_ita_late'/6), cpp_reset('$cpp_vt_gmember'/3), cpp_reset('$cpp_vtt_sto'/2), cpp_reset('$cpp_ita_thunk'/3), cpp_reset('$cpp_thunk_alias'/1), cpp_reset('$cpp_thunk_plain'/1), cpp_reset('$cpp_consteval'/1), cpp_reset('$cpp_cecheck'/3), cpp_reset('$cpp_scell'/2), cpp_reset('$cpp_mdef'/5), cpp_reset('$cpp_extern'/3), cpp_reset('$cpp_friends'/2), cpp_reset('$cpp_extra'/2), cpp_reset('$cpp_base_slot'/3), cpp_reset('$cpp_primary_moved'/2), cpp_reset('$cpp_vbase'/1), cpp_reset('$cpp_poly_extra'/3), cpp_reset('$cpp_poly_path'/3), cpp_reset('$cpp_hdrfn'/1), cpp_reset('$cpp_nv_base'/2), cpp_reset('$cpp_vb_holder'/2), cpp_reset('$cpp_bad_layout'/2), cpp_reset('$cpp_lvb'/3), cpp_reset('$cpp_vprim'/2), cpp_reset('$cpp_vprim_ind'/2), cpp_reset('$cpp_vb_claim'/3), cpp_reset('$cpp_vb_self'/2),
    nb_setval('$cpp_fold_cmps', []), cpp_reset('$cpp_lam_tmp'/4), cpp_reset('$cpp_asparts'/2), cpp_reset('$cpp_dflt'/2), cpp_reset('$cpp_data_using'/3), cpp_reset('$cpp_gbind'/2), cpp_reset('$cpp_dflt_bad'/1), cpp_reset('$cpp_dflt_walk'/3), cpp_reset('$cpp_gvguard'/2), cpp_reset('$cpp_alias_open'/3), cpp_reset('$cpp_dmi_line'/3), cpp_reset('$cpp_sdef_line'/3), cpp_reset('$cpp_sdef_out'/2), cpp_reset('$cpp_static_inst'/2), cpp_reset('$cpp_vt_inst'/4), cpp_reset('$ck_fault_text'/2), cpp_reset('$cpp_dmi_ctor'/3), cpp_reset('$cpp_extern_full'/3), cpp_reset('$cpp_friends_pending'/1), cpp_reset('$cpp_auto_later'/2), cpp_reset('$cpp_localcls'/2), cpp_reset('$cpp_localst'/2), cpp_reset('$cpp_blktd'/2), cpp_reset('$cpp_autov'/3), cpp_reset('$cpp_src_var'/4), cpp_reset('$cpp_closure_made'/2), cpp_reset('$cpp_lam_auto'/1), cpp_reset('$cpp_lib_closure'/1), cpp_reset('$cpp_lambda_cls'/5), cpp_reset('$cpp_srcloc'/2), cpp_reset('$cpp_pf_closure'/3), cpp_reset('$cpp_closure_at'/3), cpp_reset('$cpp_closure_seq'/2), cpp_reset('$cpp_pf_local'/3), cpp_reset('$cpp_lname'/3), cpp_reset('$cpp_lcount'/2), cpp_reset('$cpp_lperm'/3), cpp_reset('$cpp_lgid'/2), cpp_reset('$cpp_nolink'/1), cpp_reset('$cpp_srcloc_fn'/1), cpp_note_srcloc_fns(Units), nb_setval('$cpp_fsig', none), nb_setval('$cpp_dflt_site', none), nb_setval('$cpp_lambda_memo', []), cpp_reset('$cpp_dtor_def'/1), nb_setval('$cpp_lambdas', 0), nb_setval('$cpp_gen_invs', []), nb_setval('$cpp_caller', none), nb_setval('$cpp_obj_cat', none), nb_setval('$cpp_closure_this', []), nb_setval('$cpp_temps', none), nb_setval('$cpp_making', []), nb_setval('$cpp_obj_const', none),
    nb_setval('$cpp_nontrivial', []), nb_setval('$cpp_req_ctx', none), nb_setval('$cpp_nv', none), nb_setval('$cpp_lconsts', []),
    cpp_reset('$cpp_inline_decl'/2), cpp_reset('$cpp_acc'/3), cpp_reset('$cpp_cls_use'/2), cpp_reset('$cpp_acc_at'/5), cpp_reset('$cpp_meth_acc'/7), nb_setval('$cpp_dtor_closed', no), cpp_reset('$cpp_ctor_acc'/5), cpp_reset('$cpp_sacc'/5), cpp_reset('$cpp_afriend'/2), cpp_reset('$cpp_bacc'/3), cpp_reset('$cpp_static_abi'/1), nb_setval('$cpp_body_ctx', none), nb_setval('$cpp_cur_fn', none), nb_setval('$cpp_acc_scope', none), nb_setval('$cpp_obj_expr', none),   % the access of a program class's members and its friends (0.117)
    cpp_reset('$cpp_concept'/2), cpp_reset('$cpp_ccm'/3), cpp_reset('$cpp_vtm'/3), cpp_reset('$cpp_friend_in'/3),   % the concepts by name, and the memos of a concept's satisfaction and a variable template's value (0.112)
    cpp_reset('$cpp_ctype'/3), cpp_reset('$cpp_bool_ret'/1), cpp_reset('$cpp_rc_casrt'/3), cpp_reset('$cpp_rc_nref'/2), cpp_reset('$cpp_rc_lfault'/4), cpp_reset('$cpp_rc_nfn'/2), cpp_reset('$cpp_nest_bad'/1), nb_setval('$cpp_nest_try', no), cpp_reset('$cpp_sinit'/3), cpp_reset('$cpp_ebase'/3), cpp_reset('$cpp_sinline'/2), cpp_reset('$cpp_encl'/2), cpp_reset('$cpp_cap_ref'/2), cpp_reset('$cpp_inst_at'/3), cpp_reset('$cpp_ci_of'/2), cpp_reset('$cpp_case_src'/3), cpp_reset('$cpp_cw'/2), cpp_reset('$cpp_inst_own'/1), cpp_reset('$cpp_inst_uneval'/1), cpp_reset('$cpp_spec_seen'/3), nb_setval('$cpp_spec_own', no), cpp_reset('$cpp_lam_deduced'/1), cpp_reset('$cpp_clo_bare'/1), cpp_reset('$cpp_site_at'/5), cpp_reset('$cpp_lam_first'/3), cpp_reset('$cpp_ndst'/3), cpp_reset('$cpp_canon_at'/2), cpp_reset('$cpp_cxfn_bad'/1), cpp_reset('$cpp_cxfn_err'/1), cpp_reset('$cpp_cxfn_stat'/3), cpp_reset('$cpp_cxfn_ord'/2), cpp_reset('$cpp_typed'/2), cpp_reset('$cpp_unev'/1), nb_setval('$cpp_uneval_mk', none), cpp_reset('$cpp_inst_err'/2), cpp_reset('$cpp_lib_err'/5), cpp_reset('$cpp_lib_at'/5), nb_setval('$cpp_lib_opnds', none), cpp_reset('$cpp_del_line'/4), cpp_reset('$cpp_sdecl_line'/4), cpp_reset('$cpp_del_note'/4), cpp_reset('$cpp_inst_bad'/5), cpp_reset('$cpp_lambda_in'/3),
    cpp_reset('$cpp_own_tmplfn'/3), cpp_reset('$cpp_cross_map'/3), cpp_reset('$cpp_cross_mobj'/4), cpp_reset('$cpp_cross_none'/2), cpp_reset('$cpp_cross_made'/2), nb_setval('$cpp_ast_gen', 0), nb_setval('$cpp_cross_table', none).   % the cross-read names' memos, by the ASTs loaded (0.219, cpp_cross_table/1)
cpp_register_units(Units) :-
    ( nb_current('$cpp_run_gen', RG0), integer(RG0) -> RG is RG0 + 1 ; RG = 1 ), nb_setval('$cpp_run_gen', RG),   % the run's number, which a memo kept in a global by a name holds (cpp_fn_candidates/2, 1.6.165): a command's files are a run each in one process
    cpp_register_tables(Units),
    cpp_reset('$cpp_lazy_c'/1), cpp_reset('$cpp_lazy_p'/1), nb_setval('$cpp_eh_used', no), nb_setval('$cpp_hdr_loaded', []), nb_setval('$cpp_budget', 0), nb_setval('$cpp_depth', 0), nb_setval('$cpp_class_ctx', none), ( catch(abolish('$cpp_hdr'/2), _, true) -> true ; true ), dynamic('$cpp_hdr'/2), dynamic('$cpp_hdr_ast'/2), dynamic('$cpp_hdr_plain'/3), dynamic('$cpp_hdr_nd'/3),
    cpp_reset('$cpp_spec_decl'/2), cpp_reset('$cpp_of_spec'/2), cpp_reset('$cpp_friend_fault'/2), cpp_reset('$cpp_cmpdef'/6), cpp_reset('$cpp_cmpgone'/4), cpp_reset('$cpp_friends_never'/1), cpp_reset('$cpp_ctor_va'/2), cpp_reset('$cpp_lib'/1), cpp_reset('$cpp_libfn'/1), cpp_reset('$cpp_math_decl'/1), cpp_reset('$cpp_nested_tmpl'/3), cpp_reset('$cpp_implicit_copy'/3), cpp_reset('$cpp_cmp_parts'/3), cpp_reset('$cpp_default_temp'/3), cpp_reset('$cpp_anon_bit'/3), nb_setval('$cpp_anon_bits', no), cpp_reset('$cpp_promoted'/1), cpp_reset('$cpp_deferred'/4), cpp_reset('$cpp_base_named'/1), cpp_reset('$cpp_implicit_assign'/3), nb_setval('$cpp_in_lib', no),
    cpp_reset('$cpp_nxdef'/4), cpp_reset('$cpp_nxsrc'/3), cpp_reset('$cpp_nxval'/2), cpp_reset('$cpp_nxmval'/3), nb_setval('$cpp_nx_def', none), nb_setval('$cpp_nx_evaluating', []),   % the conditional noexcepts (0.199)
    ccl_set_clear('$cpp_nxfns'), cpp_reset('$cpp_implicit_ctor'/1), cpp_reset('$cpp_impl_wait'/5), cpp_reset('$cpp_emptyc'/2), cpp_reset('$cpp_dctor_bad'/4), cpp_reset('$cpp_deleg'/3), cpp_reset('$cpp_nx_slot'/3), cpp_reset('$cpp_dtor_nx'/2), cpp_reset('$cpp_nx_lazy'/4),   % the functions emitted noexcept, whose calls are plain (0.232, ir_nothrow_callee/1)
    cpp_reset('$cpp_sdecl'/4), cpp_reset('$cpp_dctor'/2), cpp_reset('$cpp_cpok'/3), cpp_reset('$cpp_aspok'/3),   % the special members a class declares, and whether its parts copy, move and assign (0.200)
    cpp_reset('$cpp_ti_sto'/2), cpp_reset('$cpp_op_ns'/3), cpp_reset('$cpp_cinst'/6), cpp_reset('$cpp_cinst_at'/3), cpp_reset('$cpp_op_path'/3),   % an operator function's namespace (1.6.196)
    cpp_reset('$cpp_udecl_ctor'/1),   % the classes that declare a constructor, a deleted or a defaulted one among them (1.6.55)
    nb_setval('$cpp_dep_uses', []), cpp_reset('$cpp_fn'/5), cpp_reset('$cpp_cfn'/2), cpp_reset('$cpp_fninst'/7), cpp_reset('$cpp_wret'/2), cpp_reset('$cpp_minst'/9), cpp_reset('$cpp_inst_fault_at'/1), cpp_reset('$cpp_inst_fault_nt'/2), cpp_reset('$cpp_inst_said'/1), cpp_reset('$cpp_rc_pend'/3), cpp_reset('$cpp_nested'/5), cpp_reset('$cpp_nested_out'/1), cpp_reset('$cpp_union'/1), cpp_reset('$cpp_nonpod'/1), cpp_reset('$cpp_final'/1), cpp_reset('$cpp_final_fn'/2), cpp_reset('$cpp_auto_member'/2), cpp_reset('$cpp_abi_tag'/2), cpp_reset('$cpp_anon_grp'/3), cpp_reset('$cpp_cls_vis'/2), cpp_reset('$cpp_default_ctor'/1), cpp_reset('$cpp_default_ctor_at'/3), cpp_reset('$cpp_class_kw'/2), cpp_reset('$cpp_friends_wait'/2), nb_setval('$cpp_reg_open', []), cpp_reset('$cpp_iname'/3), cpp_reset('$cpp_inst_fault'/2), nb_setval('$cpp_nesting', []), cpp_reset('$cpp_hdr_ns'/2), dynamic('$cpp_hdr_ast_ns'/2), cpp_reset('$cpp_cname'/1), cpp_reset('$cpp_clink'/3), cpp_reset('$cpp_ckeyed'/3), cpp_reset('$cpp_attr'/3), cpp_reset('$cpp_fattr'/2), cpp_reset('$cpp_init_use'/2), cpp_reset('$cpp_dep_base'/1), nb_setval('$cpp_gvar', []), nb_setval('$cpp_fn_refusal', none),
    ( nb_current('$cpp_trace', _) -> true ; nb_setval('$cpp_trace', no) ),
    cpp_reset('$cpp_extern_var'/1), cpp_reset('$cpp_rt_ref'/2), cpp_reset('$cpp_enum_own'/2), cpp_reset('$cpp_tls_dyn'/1), nb_setval('$cpp_tinit', []), forall(member(unit(Is), Units), cpp_note_extern_vars(Is)),   % the variables declared `extern', whose definitions keep external linkage (cpp_inline_storage/3, 0.192)
    cpp_reset('$cpp_ita_lref'/1), cpp_reset('$cpp_internal_name'/2), forall(member(unit(Is), Units), cpp_note_internal_names(Is, [])),   % the names of internal linkage, after the extern ones (cpp_ita_extname/2, 1.6.165), before a symbol names one (1.6.196)
    cpp_reset('$cpp_friend_set'/1), cpp_reset('$cpp_friend_inst'/2), cpp_reset('$cpp_friend_only'/1), cpp_note_friend_sets(Units), forall(member(unit(Is), Units), cpp_note_fns(Is)), cpp_join_rows, forall(member(unit(Is), Units), cpp_note_c_linkage(Is, [])), cpp_c_headers(Units), cpp_note_friend_only, forall(member(unit(Is), Units), cpp_note_itas(Is, [])), cpp_ita_syms, forall(member(unit(Is), Units), cpp_note_bases(Is)),                                 % the free functions FIRST: a name is overloaded or not before any call to it is read
    ( ( \+ nb_current('$ccl_exceptions', no) ; cpp_term_mentions_functor(Units, throw) ) -> nb_setval('$cpp_throws', yes) ; nb_setval('$cpp_throws', no) ),   % the program throws, or libc++ does (its exceptions configuration, 0.193): the program's noexcept functions are guarded (cpp_nx_wrap)
    cpp_reset('$cpp_fwd'/1), forall(member(unit(Is), Units), cpp_note_fwd_classes(Is)), cpp_bef_begin(Units),   % the classes the program declares, a header it reads in place among it (cpp_declared_class/1, 0.201)
    nb_setval('$cpp_self_tds', []), forall(member(unit(Is), Units), cpp_self_members(Is)),   % a member of its own record's type, before a layout that would recurse with no end (1.6.95)
    cpp_reset('$cpp_hdr_pre'/2), forall(member(unit(Is), Units), cpp_register_specs(Is)), cpp_vbv_note(Units), forall(member(unit(Is), Units), cpp_register_(Is)),
    cpp_alloc_declare_implicit,                                                          % the replaceable allocation functions, where the program declared none (0.202)
    forall(member(unit(Is), Units), cpp_include_fns(Is)),                                % the program's own headers' functions, once every name is registered
    forall(retract('$cpp_hdr_pre'(_, Ps)), cpp_ginit_pre_put(Ps)).                       % a header class's static members that no walk of its header put back (cpp_hdr_pre_apart/2)
%% AN EXPLICIT SPECIALIZATION OF A CLASS TEMPLATE IS REGISTERED BEFORE THE CLASSES (1.6.214; [temp.expl.spec]/7: it need stand only before the first use that makes the instance): `struct H { B<int> *p; };
%% template <> struct B<int> { int k; };' registered H first, whose member made `B<int>' of the template's own body, and `b.k' was `no member named 'k' in 'B<int>''
cpp_register_specs(Is) :- forall(member(I, Is), ( ( I = namespace(_, _, Js) ; I = extern_c(_, Js) ), is_list(Js) -> cpp_register_specs(Js) ; I = template(_, [], Item), nb_getval('$cpp_in_lib', no), Item = declare(_, base(_, [_])), cpp_spec_name(Item, N, Pat), atom(N) -> cpp_spec_put(N, [], Pat, Item) ; true )).
%% A `static' FUNCTION THAT A LIBRARY HEADER DEFINES, DEFINED AGAIN BY THE PROGRAM'S FILE OF ONE LIST OF PARAMETER TYPES, IS REFUSED
%% (1.6.156; [basic.def.odr]/1), clang++'s `redefinition of '__bswap_32'' at the program's line: the program's body was taken with no
%% word. The headers' items are registered by now -- the AST beside a summary ('$cpp_hdr_ast'/2), or the index of a header read in
%% the process ('$cpp_hdr'/2), the process's whole, asked first --, and a `static' one is a C header's at file scope (glibc's `static
%% __inline'); a library header's inline function that is not `static', defined again, is a record of RULES.md's Not done
cpp_redef_lib_units(Us) :- forall(member(unit(Is), Us), ( cpp_redef_lib_srcs(Is, Ss, []), ( Ss == [] -> true ; cpp_redef_lib_walk(Is, Ss) ) )).
cpp_redef_lib_walk([], _).
cpp_redef_lib_walk([I|Is], Ss) :- ( I = extern_c(_, Js), is_list(Js) -> cpp_redef_lib_walk(Js, Ss) ; cpp_redef_lib_item(I, Ss) ), cpp_redef_lib_walk(Is, Ss).
cpp_redef_lib_item(function(L, Sto, _, N, Ps, V, block(_)), Ss) :- atom(N), N \== main, Sto \== linkonce, integer(L),
    ( catch('$cpp_hdr'(N, _), _, fail) ; catch('$cpp_hdr_ast'(N, _), _, fail) ), catch(cpp_redef_sig(Ps, V, Sig), _, fail),
    ( catch('$cpp_hdr'(N, I0), _, fail) ; catch('$cpp_hdr_ast'(N, I0), _, fail) ), cpp_redef_lib_static(N, Sig, I0),   % such a function in the process at all, then in this unit's headers
    member(S, Ss), cpp_redef_lib_in(S, N, Sig), !, cpp_redef_throw(redefinition(N), L).
cpp_redef_lib_item(_, _).
cpp_redef_lib_static(N, Sig, function(_, static, _, N, Ps2, V2, B2)) :- B2 \== none, catch(cpp_redef_sig(Ps2, V2, Sig2), _, fail), Sig2 == Sig.
%% ... AND ONE DECLARED AGAIN WITH NO BODY IS THE HEADER'S ([dcl.link]/6: a function declared again with no linkage specification keeps
%% the linkage of its first declaration; [basic.def.odr]; 1.6.157): `static __inline __uint16_t __bswap_16(__uint16_t x);' after
%% `<byteswap.h>' made its call a call of nothing, `undefined reference to '__bswap_16'' at the link, where clang++ calls the header's.
%% The program's declaration is taken out of its items before they are registered, and the call finds the header's function
cpp_redef_lib_drops(Us0, Us) :- maplist(cpp_redef_lib_drop_unit, Us0, Us).
cpp_redef_lib_drop_unit(unit(Is0), unit(Is)) :- \+ ( member(I, Is0), cpp_redef_lib_proto(I, N, _, _), \+ cpp_redef_lib_defined(Is0, N) ), !, Is = Is0.
cpp_redef_lib_drop_unit(unit(Is0), unit(Is)) :- !, cpp_redef_lib_srcs(Is0, Ss, []), ( Ss == [] -> Is = Is0 ; cpp_redef_lib_drop_items(Is0, Is0, Ss, Is) ).
cpp_redef_lib_drop_unit(U, U).
cpp_redef_lib_drop_items([], _, _, []).
cpp_redef_lib_drop_items([I|Is], All, Ss, Out) :-
    (   I = extern_c(X, Js), is_list(Js) -> cpp_redef_lib_drop_items(Js, All, Ss, Js1), Out = [extern_c(X, Js1)|Out1]
    ;   cpp_redef_lib_proto(I, N, Ps, V), \+ cpp_redef_lib_defined(All, N), catch(cpp_redef_sig(Ps, V, Sig), _, fail), member(S, Ss), cpp_redef_lib_in(S, N, Sig) -> Out = Out1
    ;   Out = [I|Out1] ),
    cpp_redef_lib_drop_items(Is, All, Ss, Out1).
%% a `static' declaration of a function with no body, at file scope or in an `extern "C"' block; and a definition of the name in the unit
cpp_redef_lib_proto(function(_, static, _, N, Ps, V, none), N, Ps, V) :- atom(N).
cpp_redef_lib_proto(declaration(_, static, _, [var(N, fn(_, Ps, V), none)]), N, Ps, V) :- atom(N).
cpp_redef_lib_proto(extern_c(_, Js), N, Ps, V) :- is_list(Js), member(J, Js), cpp_redef_lib_proto(J, N, Ps, V).
cpp_redef_lib_defined(Is, N) :- member(I, Is), ( I = function(_, _, _, N0, _, _, B), B \== none, N0 == N -> true ; I = extern_c(_, Js), is_list(Js), cpp_redef_lib_defined(Js, N) ), !.
%% the unit's library headers, the AST file beside each one's summary, ast(F) -- a header whose summary the read did not write is not
%% asked --; a header of the program's own is walked for the headers that it includes
cpp_redef_lib_srcs([], Ss, Ss).
cpp_redef_lib_srcs([I|Is], Ss0, Ss) :-
    (   I = include(_, _, file(P, preprocessed, unit(_))) -> ( catch(cpp_read_now_summarized(P, F), _, fail) -> Ss0 = [ast(F)|Ss1] ; Ss1 = Ss0 )
    ;   I = include(_, _, file(_, summary, summary(F))) -> Ss0 = [ast(F)|Ss1]
    ;   I = include(_, _, file(_, _, unit(Js))), is_list(Js) -> cpp_redef_lib_srcs(Js, Ss0, Ss1)
    ;   Ss1 = Ss0 ),
    cpp_redef_lib_srcs(Is, Ss1, Ss).
cpp_redef_lib_in(ast(F), N, Sig) :- ccl_ast_file(F, A), exists_file(A), setup_call_cleanup(open(A, read, St), cpp_redef_lib_read(St, N, Sig), close(St)).
cpp_redef_lib_read(St, N, Sig) :- read_term(St, T, []), T \== end_of_file,   % the item's path, the clause after it ('$cpp_hdr_ast_ns'/2), the global scope's or C's
    ( T = '$cpp_hdr_ast'(N, I0), ccl_float_thaw(I0, I), cpp_redef_lib_static(N, Sig, I), read_term(St, T2, []), T2 = '$cpp_hdr_ast_ns'(N, P), ( P == c ; P == [] ) -> true ; cpp_redef_lib_read(St, N, Sig) ).
cpp_note_extern_vars([]).
cpp_note_extern_vars([I|Is]) :-
    (   I = declaration(_, extern, _, Vs) -> forall(( member(var(N, T, _), Vs), atom(N), T \= fn(_, _, _) ), assertz('$cpp_extern_var'(N)))
    ;   ( I = namespace(_, _, Js) ; I = extern_c(_, Js) ; I = include(_, _, file(_, _, unit(Js))) ), is_list(Js) -> cpp_note_extern_vars(Js)
    ;   true ),
    cpp_note_extern_vars(Is).
%% THE NAMES OF INTERNAL LINKAGE (1.6.165; [basic.link]/3): a `static' object or function at file scope or in a namespace, and a
%% const object that no declaration makes extern or inline (cpp_inline_storage/3's rule), each with its namespaces. A template's
%% instance over the address of one is its unit's own, clang++'s `L_ZL' and `L_ZN1nL1sE' in its symbol and `internal' its linkage
%% (cpp_ita_extname/2, cpp_ita_scoped_name/3, ir_odr_link/2): two units' `static int s' each with `T<&s>' were one weak instance
%% of one symbol, and the second unit read the first's object.
cpp_note_internal_names([], _).
cpp_note_internal_names([I|Is], P) :-
    (   I = declaration(_, Sto, _, Vs), is_list(Vs) -> forall(( member(var(N, T, _), Vs), atom(N), cpp_internal_decl(Sto, N, T), \+ '$cpp_internal_name'(P, N) ), assertz('$cpp_internal_name'(P, N)))
    ;   I = function(_, Sto, _, N, _, _, _), atom(N), cpp_sto_word(Sto, static) -> ( '$cpp_internal_name'(P, N) -> true ; assertz('$cpp_internal_name'(P, N)) )
    ;   I = namespace(_, NS, Js), atom(NS), is_list(Js) -> append(P, [NS], P1), cpp_note_internal_names(Js, P1)
    ;   ( I = extern_c(_, Js) ; I = include(_, _, file(_, _, unit(Js))) ), is_list(Js) -> cpp_note_internal_names(Js, P)
    ;   true ),
    cpp_note_internal_names(Is, P).
cpp_internal_decl(Sto, _, _) :- cpp_sto_word(Sto, static), !.
cpp_internal_decl(none, N, T) :- T \= fn(_, _, _), \+ '$cpp_extern_var'(N), cpp_internal_const(T).
cpp_note_fwd_classes([]).
cpp_note_fwd_classes([I|Is]) :-
    (   cpp_fwd_class_item(I, N) -> ( '$cpp_fwd'(N) -> true ; assertz('$cpp_fwd'(N)) )
    ;   I = declare(_, base(_, [class(_, N, _, Ms)])), atom(N), is_list(Ms) -> ( '$cpp_fwd'(N), \+ '$cpp_fwd_def'(N) -> assertz('$cpp_fwd_def'(N)) ; true )
    ;   I = template(_, [], declare(_, base(_, [S]))), compound(S), S =.. [_|Xs], member(X, Xs), nonvar(X), X = tmpl(_, As) -> forall(( ck_sub_term(E, As), nonvar(E), ( E = struct(N1, none) ; E = union(N1, none) ; E = class(_, N1, _, none) ), atom(N1), \+ '$cpp_fwd'(N1) ), assertz('$cpp_fwd'(N1)))   % a class that a specialization's argument declares, `template <> struct Unit<struct Km> { ... };' (1.6.294)
    ;   ( I = namespace(_, _, Js) ; I = extern_c(_, Js) ; I = include(_, _, file(_, _, unit(Js))) ), is_list(Js) -> cpp_note_fwd_classes(Js)
    ;   true ),
    cpp_note_fwd_classes(Is).
cpp_include_fns([]).
cpp_include_fns([include(_, local(_), file(P, _, unit(Js)))|Is]) :- atom(P), \+ cpp_system_path(P), !, cpp_include_fns(Js), cpp_header_fns(Js), cpp_include_fns(Is).   % a "..." header of the PROGRAM's; a system header read raw keeps its declarations (`abs' over __builtin_labs)
cpp_include_fns([include(_, _, _)|Is]) :- !, cpp_include_fns(Is).
cpp_include_fns([namespace(_, _, Js)|Is]) :- !, cpp_include_fns(Js), cpp_include_fns(Is).
cpp_include_fns([_|Is]) :- cpp_include_fns(Is).
cpp_system_path(P) :- ( sub_atom(P, 0, _, _, '/usr/') ; sub_atom(P, 0, _, _, '/opt/') ; sub_atom(P, 0, _, _, '/Library/') ; sub_atom(P, 0, _, _, '/Applications/') ), !.

%% ---- FREE FUNCTION OVERLOADS ----------------------------------------------------------------------
%% C++ tells `int f(int)' from `double f(double)' by the arguments and gives each its own symbol; C has one
%% name one function, which is what this compiler emitted -- so of libc++'s ten `__convert_to_integral'
%% overloads only the first got a body and every call went to it, whatever it passed. Each DEFINITION of an
%% overloaded name is mangled by its parameters' type keys, `F.int', `F.unsigned_long', as a method already
%% was; a name with ONE definition keeps it, so every C function, every `main' and everything a linker must
%% find by name is untouched, and so is a DECLARATION of an overload (we may name only what we define).
%% The key is taken from the parameters AS WRITTEN, at the registration, the emission and the call alike.
cpp_note_fns([]).
cpp_note_fns([namespace(_, _, Js)|Is]) :- !, cpp_note_fns(Js), cpp_note_fns(Is).
cpp_note_fns([extern_c(_, Js)|Is]) :- !, cpp_c_names(Js), cpp_note_fns(Js), cpp_note_fns(Is).      % extern "C": C linkage, never a mangled name
cpp_note_fns([function(L, Sto, Ret, N, Ps, V, Body)|Is]) :- atom(N), !, cpp_src_note(none, fn(N), Ret), cpp_dep_base(N, Ret), cpp_fn_origin(Ret, V, Body, O), cpp_fn_put(N, Ps, Body, O), cpp_fn_at(N, Ps, V, L), cpp_nx_note_src(N, Ps, Sto), cpp_note_fns(Is).
cpp_note_fns([declaration(L, StoD, _, Vs)|Is]) :- !, ( cpp_sto_word(StoD, inline) -> forall(( member(var(NI, fn(_, PsI, _), _), Vs), atom(NI), is_list(PsI), catch(cpp_params_key(PsI, KI), _, fail) ), assertz('$cpp_inline_decl'(NI, KI))) ; true ),   % declared inline, a definition after it is (1.6.196)
    forall(member(var(N, fn(Ret, Ps, V), I), Vs), ( atom(N) -> cpp_src_note(none, fn(N), Ret), cpp_fn_put(N, Ps, none, decl(Ret, V)), cpp_fn_at(N, Ps, V, L), cpp_note_fn_del(N, Ps, I), cpp_note_fn_attrs(N, Ps, Ret) ; N = operator(Op) -> cpp_note_op_del(Op, Ps, I), cpp_fn_at(N, Ps, V, L) ; true )), cpp_note_fns(Is).
cpp_note_fns([function(L, _, _, operator(Op), Ps, V, _)|Is]) :- !, cpp_fn_at(operator(Op), Ps, V, L), ( is_list(Ps), cpp_free_operator(Op, Ps, N) -> cpp_fn_at(N, Ps, V, L) ; true ), cpp_note_fns(Is).   % a free operator's line, for the notes of an operation that none takes (1.6.214)
cpp_note_fns([_|Is]) :- cpp_note_fns(Is).
%% ... each declaration's line, for the notes of a call that no candidate takes (1.6.196, cpp_fn_notes/3)
cpp_fn_at(N, Ps, V, L) :- ( integer(L), L > 0, catch(cpp_params_key(Ps, K), _, fail) -> assertz('$cpp_fn_at'(N, K, Ps, V, L)) ; true ).
%% THE PROGRAM'S OWN C++ FUNCTIONS TAKE CLANG++'S ITANIUM NAMES (1.6.140; the owner's decision of 2026-12-14): a function
%% of external linkage that a unit defines or declares, at file scope or in a named namespace, is emitted and called by
%% the symbol that clang++ gives it, so the program's units link with clang++'s objects; `main', an `extern "C"' block's
%% functions, a static one, an anonymous namespace's and a parameter list that the mangler cannot spell keep the names
%% they had. The desugaring keeps its own names; the lowering asks the table at a symbol (ir_gname/3): the name of the
%% function where it has one definition of its name, `F.Key' where the name is overloaded (cpp_fn_name/4)
cpp_note_itas([], _).
cpp_note_itas([namespace(_, N0, Js)|Is], P) :- !, ( N0 = inline(N) -> true ; N = N0 ), ( atom(N), N \== anon -> append(P, [N], P1), cpp_note_itas(Js, P1) ; true ), cpp_note_itas(Is, P).   % AN UNNAMED NAMESPACE'S TOO (1.6.196), `_ZN12_GLOBAL__N_11fEi', each `internal' (ir_sym_unit_own/1): they kept their names from 1.6.146 on
cpp_note_itas([include(_, _, file(_, raw, unit(Js)))|Is], P) :- !, cpp_note_itas(Js, P), cpp_note_itas(Is, P).   % the program's own header, read whole
cpp_note_itas([function(_, Sto, R, N, Ps, V, _)|Is], P) :- atom(N), !, ( catch(ccl_asm_of(R, N, _), _, fail) -> true ; cpp_note_ita(Sto, R, N, Ps, V, P) ), cpp_note_itas(Is, P).   % AN ASM LABEL NAMES THE SYMBOL (1.6.146): `int gm_seven() asm("gm_impl");' was called as `_Z8gm_sevenv'
cpp_note_itas([function(L, _, _, operator(Op), Ps, _, _)|Is], P) :- atom(Op), cpp_auto_params(Ps, 0, Ps1, [_|_]), catch(cpp_free_operator(Op, Ps, N), _, fail), !, cpp_ns_named_path(P, NP0), cpp_named_segs(NP0, NP), assertz('$cpp_op_ns'(tmpl(N), L-Ps1, NP)), cpp_note_itas(Is, P).   % an abbreviated one is a template (1.6.296): `int operator+(S a, auto b)' was no candidate
cpp_note_itas([function(_, Sto, _, operator(Op), Ps, V, _)|Is], P) :- !, cpp_note_op_ita(Sto, Op, Ps, V, P), cpp_note_itas(Is, P).
cpp_note_itas([template(_, _, I)|Is], P) :- cpp_fn_item(I, function(L, _, _, operator(Op), Ps, _, _)), ( atom(Op) ; Op = literal(_) ), catch(cpp_free_operator(Op, Ps, N), _, fail), !, ( cpp_auto_params(Ps, 0, Ps1, [_|_]) -> true ; Ps1 = Ps ), cpp_ns_named_path(P, NP0), cpp_named_segs(NP0, NP), assertz('$cpp_op_ns'(tmpl(N), L-Ps1, NP)), cpp_note_itas(Is, P).   % an operator template's namespace, for the notes (1.6.280)
cpp_note_itas([declaration(L, _, _, Vs)|Is], P) :- member(var(operator(Op), fn(_, Ps, _), _), Vs), atom(Op), is_list(Ps), cpp_auto_params(Ps, 0, Ps1, [_|_]), catch(cpp_free_operator(Op, Ps, N), _, fail), !, cpp_ns_named_path(P, NP0), cpp_named_segs(NP0, NP), assertz('$cpp_op_ns'(tmpl(N), L-Ps1, NP)), cpp_note_itas(Is, P).
cpp_note_itas([declaration(_, Sto, _, Vs)|Is], P) :- !, forall(member(var(N, fn(R, Ps, V), _), Vs), ( atom(N), \+ catch(ccl_asm_of(R, N, _), _, fail) -> cpp_note_ita(Sto, R, N, Ps, V, P) ; N = operator(Op) -> cpp_note_op_ita(Sto, Op, Ps, V, P) ; true )), cpp_note_itas(Is, P).
cpp_note_itas([_|Is], P) :- cpp_note_itas(Is, P).
cpp_note_ita(Sto, R, N, Ps, V, P) :- cpp_ita_short(N, P, F0), ( ccl_gattr_of(R, abi_tag(Ts)) -> F = tagged(F0, Ts) ; F = F0 ), cpp_note_ita_(Sto, N, F, Ps, V, P).   % GCC's `abi_tag' of a function (1.6.196): `_Z3u18B5cxx11v'
cpp_note_ita_(Sto, N, F, Ps, V, P) :- Sto \== static, Sto \= nxif(_, static), N \== main, \+ cpp_c_keeps(N, Ps, V), \+ catch(cpp_ctext_name(N), _, fail), is_list(Ps),   % a type macro's C text is C (1.6.141)
    cpp_params_key(Ps, K0), ( V == true -> atom_concat(K0, '.z', K) ; K = K0 ), \+ '$cpp_ita'(N, K, _), \+ catch('$cpp_ita_late'(N, K, _, _, _, _), _, fail), !,
    (   catch(cpp_program_ita(P, F, Ps, V, Sym), _, fail) -> assertz('$cpp_ita'(N, K, Sym))
    ;   ( cpp_term_mentions_functor(Ps, tmpl) ; cpp_term_mentions_functor(Ps, typedef) ; ccl_enif_of(Ps, _) ) -> assertz('$cpp_ita_late'(N, K, F, Ps, V, P))   % A PARAMETER OVER A TEMPLATE'S INSTANCE (1.6.149): `int u1(const TD<int> &)' is
    ;   true ).                                                                             % `_Z2u1RK2TDIiE', spelled once the walk made the instance (cpp_member_itas/0); AND OVER A TYPEDEF OF ONE (1.6.156): `int h1(std::string &)' is `_Z2h1RNSt3__112basic_string...', where the instance was not made at the note
cpp_note_ita_(_, _, _, _, _, _).
%% ... THE FUNCTION'S OWN NAME IN ITS SYMBOL, NOT THE DESUGARING'S (1.6.171): where two namespaces declare one name, `a::f' and
%% `b::f', the namespace pass names the second by its path, `b.f', and that name was the symbol's last part -- `_ZN1b3b.fEi' where
%% clang++ has `_ZN1b1fEi', a symbol that no unit of clang++'s finds and that none of its callers asks for. The path's parts, the
%% namespaces that hold the function (an inline one may be left out of the desugaring's name), are taken off
cpp_ita_short(N, P, F) :- P \== [], atom(N), atomic_list_concat(Parts, '.', N), Parts = [_, _|_], append(Pre, [F0], Parts), F0 \== '', forall(member(X, Pre), memberchk(X, P)), !, F = F0.
cpp_ita_short(N, _, N).
%% ... A FREE OPERATOR TOO (1.6.147; <operator-name>): `P operator+(const P &, const P &)', the desugaring's `op.plus.2', is
%% `_ZplRK1PS1_', in a namespace `_ZN3geoplENS_1PES0_'; a literal operator `_Zli3_kmy'. An allocation function is its
%% symbol already (0.202), and a conversion function is a member
cpp_note_op_ita(Sto, Op, Ps, V, P) :- is_list(Ps), \+ cpp_alloc_op(Op), \+ Op = conv(_), catch(cpp_free_operator(Op, Ps, N), _, fail), atom(N), !, catch(cpp_note_op_ns(N, Ps, P), _, true), cpp_note_ita_(Sto, N, free_op(Op), Ps, V, P).
cpp_note_op_ita(_, _, _, _, _).
%% ... and its namespace's path, a function that ordinary lookup finds there (cpp_op_hidden/4, 1.6.196)
cpp_note_op_ns(N, Ps, P) :- cpp_params_key(Ps, K), ( member(S, P), cpp_anon_seg(S) -> assertz('$cpp_op_path'(N, K, P)) ; true ), cpp_ns_named_path(P, NP0), cpp_named_segs(NP0, NP), ( catch('$cpp_op_ns'(N, K, NP), _, fail) -> true ; assertz('$cpp_op_ns'(N, K, NP)) ).
%% ... AND A HIDDEN FRIEND DEFINED IN ITS CLASS (1.6.148; [class.friend]/7), a function of the class's namespace, `_Z4peekRK1H', of each class as
%% it is registered (1.6.196), a class template's instance and a nested class, which no unit's item shows, among them: `friend int
%% area(const W &w)' in `W<double>' is `_Z4areaRK1WIdE'; it was `area', one symbol in every unit that made another instance
cpp_friend_itas :- forall(( '$cpp_friend_inst'(C, Fs), catch(cpp_class_scope(C, P, _), _, fail), \+ ( member(S, P), ( S == '$anon' ; cpp_anon_seg(S) ) ), member(function(_, _, R, N0, Ps, V, _), Fs), is_list(Ps), \+ ( atom(N0), catch(ccl_asm_of(R, N0, _), _, fail) ),
      ( atom(N0) -> N = N0, cpp_ita_short(N, P, F) ; N0 = operator(Op), catch(cpp_free_operator(Op, Ps, N), _, fail), F = free_op(Op) ),
      cpp_params_key(Ps, K0), ( V == true -> atom_concat(K0, '.z', K) ; K = K0 ), \+ '$cpp_ita'(N, K, _), \+ catch('$cpp_ita_late'(N, K, _, _, _, _), _, fail) ), assertz('$cpp_ita_late'(N, K, F, Ps, V, P))).
%% ... the names: `F.Key' always, and F alone where one key of it is noted
%% ... an ellipsis's is `F.Key.z' only beside its plain twin (cpp_fn_name_va/5; 1.6.196): `f(const char *, ...)' beside `f(int, ...)' is
%% `f.const_char_p', the name that it kept where clang++ has `_Z1fPKcz'
cpp_ita_sym_note(N, K, S) :- atomic_list_concat([N, '.', K], NK), assertz('$cpp_ita_sym'(NK, S)), ( atom_concat(K0, '.z', K), \+ '$cpp_ita'(N, K0, _) -> atomic_list_concat([N, '.', K0], NK0), assertz('$cpp_ita_sym'(NK0, S)) ; true ).
%% ... AND A METHOD OF A CLASS OF THE PROGRAM, static or not, by its class's chain and its const (1.6.140; the road of an
%% alias's target, cpp_own_itanium_fn/2): its internal name takes the symbol. A template's member and a local class's
%% keep their names. A MEMBER OPERATOR AND A CONVERSION FUNCTION TOO (1.6.147): `P &operator+=(const P &)' is
%% `_ZN1PpLERKS_', `operator int() const' `_ZNK1PcviEv'; a member allocation function keeps its name
%% ... an explicit object parameter among them, its mark `H' before the name (1.6.281; Itanium 5.1.4, <nested-name> ::= N H <prefix>): `_ZNH1V1fERS_'
cpp_ita_xparams(Qs, Ps, PsX) :- ( memberchk(explicit_this(N, T), Qs) -> PsX = [param(T, N)|Ps] ; PsX = Ps ).
cpp_member_itas :- cpp_sys_itas, cpp_friend_itas, forall(( catch('$cpp_ita_late'(N, K, F, Ps0, V, P), _, fail), \+ '$cpp_ita'(N, K, _), catch(cpp_resolved_params(Ps0, Ps), _, fail), catch(cpp_program_ita(P, F, Ps, V, Sym), _, fail) ),
                          ( assertz('$cpp_ita'(N, K, Sym)), cpp_ita_sym_note(N, K, Sym),   % the late ones first (cpp_note_ita_/6), as cpp_ita_syms/0 puts them
                            ( \+ ( '$cpp_ita'(N, K2, _), K2 \== K ), \+ ( '$cpp_ita_late'(N, K3, _, _, _, _), K3 \== K ), \+ cpp_c_any(N) -> assertz('$cpp_ita_sym'(N, Sym)) ; true ) )),
    forall(( cpp_ita_prog_class(C, Ms, Path, Chain), member(method(_, Qs, _, M0, Ps0, V0, _), Ms), cpp_ita_method_name(C, M0, M), cpp_ita_xparams(Qs, Ps0, PsX),
                            catch(cpp_in_class(C, cpp_resolved_params(PsX, Ps1)), _, fail),
                            catch(cpp_ita_function(Path, Chain, M, Qs, Ps1, V0, Tg), _, fail), catch(cpp_mangle_q(C, M0, Qs, Ps0, MN), _, fail),
                            \+ '$cpp_ita_sym'(MN, _) ),
                          cpp_ita_sym_put(MN, Tg)),
    forall(( catch('$cpp_implicit_assign'(C, Kind, MN), _, fail), \+ '$cpp_ita_sym'(MN, _), cpp_ita_assign_ps(Kind, C, Ps0), catch(cpp_in_class(C, cpp_resolved_params(Ps0, Ps1)), _, fail),   % THE IMPLICIT COPY AND MOVE ASSIGNMENT'S (1.6.196): `_ZN1IaSERKS_', `_ZN1IaSEOS_'
             (   cpp_ita_prog_class(C, _, Path, Chain) -> catch(cpp_ita_function(Path, Chain, operator('='), [], Ps1, false, Tg), _, fail) ; cpp_ita_local_class(C, _), catch(cpp_ita_local_member(C, operator('='), [], Ps1, false, Tg), _, fail) ) ),
           ( cpp_ita_sym_put(MN, Tg), ( cpp_ita_local_class(C, _) -> cpp_ita_local_odr(C, [MN]) ; true ) )),
    forall(( cpp_ita_prog_class(C, Ms, Path, Chain), cpp_ita_ctor_ps(C, Ms, Ps0, PsI), catch(cpp_mangle(C, C, Ps0, MN), _, fail), \+ '$cpp_ita_sym'(MN, _),
             catch(cpp_in_class(C, cpp_resolved_params(PsI, Ps1)), _, fail), cpp_ctor_va_of(C, Ps0, V),   % `z' for a constructor's ellipsis (1.6.155)
             catch(cpp_ita_function(Path, Chain, '$ctor', [], Ps1, V, T1), _, fail), catch(cpp_ita_function(Path, Chain, '$ctor2', [], Ps1, V, T2), _, fail) ),
           ( '$cpp_ita_sym'(_, T1) -> true ; cpp_ita_twins(C, MN, T1, T2) )),
    forall(( cpp_ita_prog_class(C, _, Path, Chain), atomic_list_concat([C, '.dtor.0'], MN), \+ '$cpp_ita_sym'(MN, _),
             catch(cpp_ita_function(Path, Chain, '$dtor', [], [], false, T1), _, fail), catch(cpp_ita_function(Path, Chain, '$dtor2', [], [], false, T2), _, fail),
             catch(cpp_ita_function(Path, Chain, '$dtor_del', [], [], false, T0), _, fail) ),
           ( '$cpp_ita_sym'(_, T1) -> true ; cpp_ita_twins(C, MN, T1, T2), atomic_list_concat([C, '.dtor_del.0'], DN), cpp_ita_sym_put(DN, T0) )),
    forall(( catch('$cpp_fninst'(Name, F, TPs, B, Ret, Ps, V), _, fail), \+ '$cpp_ita_sym'(Name, _), catch(cpp_ita_own_fn_instance(F, TPs, B, Ret, Ps, V, Tg), _, fail) ),
           cpp_ita_sym_put(Name, Tg)),
    forall(( catch('$cpp_minst'(Name, C, M, TPs, B, Ret, Ps, V, Qs), _, fail), \+ '$cpp_ita_sym'(Name, _), cpp_ita_local_class(C, _),
             catch(cpp_ita_local_instance(C, M, Qs, TPs, B, Ret, Ps, V, Tg), _, fail) ),
           ( cpp_ita_sym_put(Name, Tg), cpp_ita_local_odr(C, [Name]) )),   % ... a generic lambda's call operator's (1.6.196)
    forall(( catch('$cpp_minst'(Name, C, M, TPs, B, Ret, Ps, V, Qs), _, fail), \+ '$cpp_ita_sym'(Name, _), cpp_ita_prog_class(C, _, Path, Chain),
             catch(cpp_ita_member_instance(Path, Chain, M, Qs, TPs, B, Ret, Ps, V, Tg), _, fail) ),
           cpp_ita_sym_put(Name, Tg)),   % a member template's instance (1.6.171): `K::a1<int>(int)' is `_ZN1K2a1IiEEiT_'
    forall(( catch('$cpp_cinst'(Name, C, TPs, B, Ps, V), _, fail), \+ '$cpp_ita_sym'(Name, _), cpp_ita_prog_class(C, _, Path, Chain), catch(cpp_ita_member_instance(Path, Chain, '$ctor', [], TPs, B, none, Ps, V, T1), _, fail), catch(cpp_ita_member_instance(Path, Chain, '$ctor2', [], TPs, B, none, Ps, V, T2), _, fail) ),
           ( '$cpp_ita_sym'(_, T1) -> true ; cpp_ita_twins(C, Name, T1, T2) )),   % ... a constructor template's (1.6.295)
    forall(( cpp_ita_local_class(C, Ms), member(method(_, Qs, _, M0, Ps0, V0, _), Ms), cpp_ita_method_name(C, M0, M), catch(cpp_in_class(C, cpp_resolved_params(Ps0, Ps1)), _, fail),
             catch(cpp_ita_local_member(C, M, Qs, Ps1, V0, Tg), _, fail), catch(cpp_mangle_q(C, M0, Qs, Ps0, MN), _, fail), \+ '$cpp_ita_sym'(MN, _) ),
           ( cpp_ita_sym_put(MN, Tg), cpp_ita_local_odr(C, [MN]) )),
    forall(( cpp_ita_local_class(C, Ms), catch('$cpp_pf_closure'(C, _, _), _, fail), member(method(_, _, _, operator('()'), Ps0, V0, _), Ms), atomic_list_concat([C, '.fn'], IN),
             \+ '$cpp_ita_sym'(IN, _), catch(cpp_in_class(C, cpp_resolved_params(Ps0, Ps1)), _, fail), catch(cpp_ita_local_member(C, '__invoke', [], Ps1, V0, Tg), _, fail) ),
           ( cpp_ita_sym_put(IN, Tg), cpp_ita_local_odr(C, [IN]) )),   % ... a closure's static invoker, which its conversion to a pointer to a function gives, clang's `__invoke'
    forall(( cpp_ita_local_class(C, Ms), cpp_ita_ctor_ps(C, Ms, Ps0, PsI), catch(cpp_mangle(C, C, Ps0, MN), _, fail), \+ '$cpp_ita_sym'(MN, _),
             catch(cpp_in_class(C, cpp_resolved_params(PsI, Ps1)), _, fail), cpp_ctor_va_of(C, Ps0, V),
             catch(cpp_ita_local_member(C, '$ctor', [], Ps1, V, T1), _, fail), catch(cpp_ita_local_member(C, '$ctor2', [], Ps1, V, T2), _, fail) ),
           ( '$cpp_ita_sym'(_, T1) -> true ; cpp_ita_twins(C, MN, T1, T2), atom_concat(MN, '.nv', NV), cpp_ita_local_odr(C, [MN, NV]) )),
    forall(( cpp_ita_local_class(C, _), atomic_list_concat([C, '.dtor.0'], MN), \+ '$cpp_ita_sym'(MN, _),
             catch(cpp_ita_local_member(C, '$dtor', [], [], false, T1), _, fail), catch(cpp_ita_local_member(C, '$dtor2', [], [], false, T2), _, fail),
             catch(cpp_ita_local_member(C, '$dtor_del', [], [], false, T0), _, fail) ),
           ( '$cpp_ita_sym'(_, T1) -> true ; cpp_ita_twins(C, MN, T1, T2), atomic_list_concat([C, '.dtor_del.0'], DN), cpp_ita_sym_put(DN, T0), atom_concat(MN, '.nv', NV), cpp_ita_local_odr(C, [MN, NV, DN]) )),
    forall(( catch('$cpp_thunk_plain'(Th), _, fail), atom_concat(MN, '.fn', Th), '$cpp_ita_sym'(MN, Tg), \+ '$cpp_ita_sym'(Th, _) ),   % A STATIC MEMBER FUNCTION'S ADDRESS IS ITS SYMBOL (1.6.150):
           ( assertz('$cpp_ita_sym'(Th, Tg)), assertz('$cpp_thunk_alias'(Th)) )),                                                            % its thunk `S.twice.int.fn' is the lowered member's own, `_ZN1S5twiceEi'
    forall(( catch('$cpp_type_ns'(K, _), _, fail), atom(K), \+ '$cpp_ita_sym'(K, _), catch(cpp_ita_ns_object(K, Tg), _, fail) ), cpp_ita_sym_put(K, Tg)),
    forall(( cpp_ita_prog_class(C, _, Path, Chain), catch('$cpp_clsl'(C, cls(_, _, Ss, _, _)), _, fail), member(SN-_, Ss), atom(SN), catch(cpp_static_member(C, SN, Name), _, fail), atom(Name),
             \+ '$cpp_ita_sym'(Name, _), cpp_ita_prefix(Path, Chain, [], PT, _), cpp_ita_member_name(SN, MT), atomic_list_concat(['_ZN', PT, MT, 'E'], Tg) ),
           cpp_ita_sym_put(Name, Tg)),
    forall(( catch('$cpp_gvguard'(GN, GG), _, fail), cpp_ita_guard_of(GN, Tg) ), cpp_ita_sym_put(GG, Tg)),   % an inline variable's guard (1.6.196)
    forall(( catch('$cpp_ita_thunk'(TN, Impl, Code), _, fail), \+ '$cpp_ita_sym'(TN, _), ( '$cpp_ita_sym'(Impl, IS) -> true ; IS = Impl ), atom_concat('_Z', Enc, IS), cpp_ita_call_offset(Code, CO) ),   % AN OVERRIDE'S THUNK (1.6.151, cpp_ita_thunks/3)
           ( atomic_list_concat(['_ZT', CO, Enc], Tg), cpp_ita_sym_put(TN, Tg) )).
cpp_ita_guard_of(N, Tg) :- '$cpp_ita_sym'(N, S), atom_concat('_Z', Enc, S), !, atom_concat('_ZGV', Enc, Tg).
cpp_ita_guard_of(N, Tg) :- \+ '$cpp_ita_sym'(N, _), \+ sub_atom(N, _, _, _, '.'), \+ catch(cpp_hdr_ns(N, [_|_]), _, fail), ccl_byte_length(N, L), atomic_list_concat(['_ZGV', L, N], Tg).
%% ... AND A NAMESPACE'S OBJECT AND A STATIC DATA MEMBER (1.6.148; <nested-name> of a <data-member-prefix>-less name): `namespace n {
%% extern int v; }' is `_ZN1n1vE' and `struct S { static int k; };' `_ZN1S1kE', by the names that 1.6.58's alias reads
%% (cpp_own_itanium_var/2); they were `v' and `S.k', and a unit that clang++ built defined neither. An object of an anonymous
%% namespace and one of C linkage keep their names
cpp_ita_ns_object(K, Tg) :- catch(ccl_gdeclared(K, T), _, fail), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), \+ cpp_c_name(K),
    cpp_plain_ns_name(K, N, NP), NP \== [], \+ memberchk('$anon', NP), cpp_ita_prefix(NP, [], [], PT, _), cpp_ita_member_name(N, MT), atomic_list_concat(['_ZN', PT, MT, 'E'], Tg).
%% ONE SYMBOL, ONE NAME (1.6.148): two instances of one C++ type that the desugaring holds apart, `green<Color>' and
%% `green<ColorT>' over `typedef Color ColorT', or `B<Color>' and `B<ColorT>', took one symbol, `_Z5greenI5ColorEiv', and
%% LLVM said `invalid redefinition'; the second keeps the desugaring's name, as both did before
cpp_ita_sym_put(N, S) :- ( '$cpp_ita_sym'(_, S) -> true ; assertz('$cpp_ita_sym'(N, S)) ).
%% ... AND A LOCAL CLASS'S AND A CLOSURE'S MEMBERS (1.6.148): by the class's local name (cpp_ita_local_member/6)
cpp_ita_local_class(C, Ms) :- '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), atom(C), \+ cpp_lib_class(C), catch('$cpp_lname'(C, Encl, _), _, fail), Encl \== none.
%% A LOCAL CLASS'S AND A CLOSURE'S MEMBERS IN A FUNCTION THAT OTHER UNITS MAY HOLD ARE ONE DEFINITION IN EVERY UNIT (1.6.155;
%% Itanium 5.1.8, cpp_lstable/1): the closures of an inline function, of a member defined in its class and of a template's
%% instance, `_ZZ1fvENKUlvE_clEv', are `linkonce_odr', clang++'s; they were `internal', each unit's own ('$cpp_ita_odr'/1, ir_odr_link/2)
%% A FUNCTION DEFINED IN ITS CLASS, A FRIEND DEFINED THERE AND A CONSTEXPR FUNCTION ARE INLINE ([dcl.inline]/4, [class.mfct]/1,
%% [dcl.constexpr]/1; 1.6.156): noted by name, '$cpp_inline_def'/1 -- a constructor's base variant is an item of the list too --, the
%% lowering defines each `linkonce_odr' where it has its Itanium symbol (ir_cpp_inline_sto/4), as an `inline' function is; two units that each define one linked to two
%% definitions, `multiple definition of 'gg()'', and a clang++ unit's copy kept a static local apart
cpp_file_fn(function(L, _, _, N, Ps, _, _), L, N, Ps) :- atom(N), is_list(Ps).
cpp_file_fn(declaration(L, _, _, [var(N, fn(_, Ps, _), _)]), L, N, Ps) :- atom(N), is_list(Ps).
cpp_math_target(N, Ps, TL) :- nb_getval('$cpp_in_lib', no), \+ ( nb_current('$cpp_ns_at', At), At \== [] ), ( N == abs, catch(cpp_header_c_name(N), _, fail) -> true ; catch(cpp_header_c_name(sqrt), _, fail) ),
    findall(I, '$cpp_hdr_ast'(N, I), Is), findall(P, '$cpp_hdr_ast_ns'(N, P), NPs), catch(cpp_cross_zip(Is, NPs, IPs), _, fail), catch(cpp_params_key(Ps, K), _, fail),
    member(function(TL, _, _, N, Ps1, _, _)-Path, IPs), is_list(Path), last(Path, '__math'), catch(cpp_params_key(Ps1, K1), _, fail), K1 == K, !.
cpp_note_inline_defs(Items) :- forall(( member(I, Items), nonvar(I), I = function(_, S, _, N, _, _, _), atom(N), N \== main, ( S == none ; S == inline ), \+ '$cpp_inline_def'(N) ),
    assertz('$cpp_inline_def'(N))).
cpp_ita_local_odr(C, Ns) :- ( cpp_lodr(C) -> forall(( member(N, Ns), \+ '$cpp_ita_odr'(N) ), assertz('$cpp_ita_odr'(N))) ; true ).
%% A SYSTEM HEADER'S FUNCTION AND CLASS OF C++ LINKAGE AT THE GLOBAL NAMESPACE (1.6.196; [dcl.link]/2, the Itanium ABI 5.1): `int ext(int);'
%% of a C++ library's header in a system directory was called as `ext' and its class's member as `LkC.m.int', which that library,
%% clang++'s object, defines not: the link failed. A name that a header declares of C linkage too ('$cpp_hdr_ns'(N, c)) keeps C's
cpp_sys_itas :- forall(( cpp_sys_name(N), '$cpp_fn'(N, K, Ps0, _, O), is_list(Ps0), ( ( O = own(V) ; O = decl(_, V) ; O = lazy(function(_, _, _, _, _, V, _)) ), nonvar(V) -> true ; V = false ),   % `F.Key', and F alone where it has one key, as the program's (cpp_ita_syms/0)
        catch(cpp_resolved_params(Ps0, Ps), _, fail), catch(cpp_program_ita([], N, Ps, V, Sym), _, fail), ( \+ ( '$cpp_fn'(N, K2, _, _, _), K2 \== K ), NN = N ; atom(K), atomic_list_concat([N, '.', K], NN) ), \+ '$cpp_ita_sym'(NN, _) ), assertz('$cpp_ita_sym'(NN, Sym))).
cpp_sys_name(N) :- findall(X, ( '$cpp_hdr_ns'(X, []) ; '$cpp_hdr_ast_ns'(X, []) ), Xs0), sort(Xs0, Xs), member(N, Xs), atom(N), cpp_sys_only(N), \+ cpp_c_name(N), \+ catch('$cpp_ita'(N, _, _), _, fail).
cpp_sys_only(N) :- \+ ( ( '$cpp_hdr_ns'(N, P) ; '$cpp_hdr_ast_ns'(N, P) ), P \== [] ).
cpp_sys_class(C) :- atom(C), \+ catch('$cpp_inst'(C, _), _, fail), ( '$cpp_hdr_ns'(C, []) -> true ; '$cpp_hdr_ast_ns'(C, []) ), !, cpp_sys_only(C).
cpp_ita_prog_class(C, Ms, Path, Chain) :- '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_lname'(C, _, _), _, fail),   % a local class's and a closure's are cpp_ita_local_class/2's (1.6.196): a closure in a member of S is enclosed by S, and its call operator was `_ZNK1S910_fvfsaqclEv'
    cpp_ita_class_path(C, Path, Chain).
cpp_ita_prog_class(C, Ms, Path, Chain) :- '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), cpp_lib_class(C), cpp_sys_class(C), cpp_ita_class_path(C, Path, Chain).   % ... and a system header's plain class (1.6.196)
cpp_ita_class_path(C, Path, Chain) :- ( catch(cpp_class_scope(C, Path, Chain), _, fail) -> true ; cpp_sys_class(C), Path = [], cpp_ita_plain(C, C, Lv), Chain = [Lv] ), \+ memberchk('$anon', Path).
cpp_ita_method_name(C, M, M) :- atom(M), !, M \== C.
cpp_ita_method_name(C, operator(conv(T0)), operator(conv(T))) :- !, catch(cpp_in_class(C, cpp_resolved_params([param(T0, x)], [param(T, _)])), _, fail).
cpp_ita_method_name(_, operator(Op), operator(Op)) :- \+ Op = literal(_).
%% ... A CONSTRUCTOR AND A DESTRUCTOR (1.6.147; <ctor-dtor-name>): the desugaring's `P.P.int' is the complete object's
%% `_ZN1PC1Ei', and `P.dtor.0' `_ZN1PD1Ev'; the base object's, `C2' and `D2', is the `.nv' twin of a class that has one
%% (0.110, cpp_nv_twin/6), else an alias of the complete one, as clang's are (`'$cpp_ita_alias'', ir_ita_alias/6); the
%% deleting destructor, `P.dtor_del.0', is `_ZN1PD0Ev', a function of the unit with its table (cpp_d0_fn/4). The
%% implicit ones by their own parameters: the default, `(const P &)' and `(P &&)' (cpp_implicit_copy_ctor/3)
%% ... AND A FUNCTION TEMPLATE'S INSTANCE OF THE PROGRAM (1.6.148; Itanium 5.1.5.2), by what 1.6.132 keeps of it for GCC's alias
%% ('$cpp_fninst', cpp_ita_own_fn_instance/7): `twice.int' is `_Z5twiceIiET_S0_', the template-id in the name, the result and
%% each parameter as the template writes them; an instance that the mangler cannot spell keeps its name
cpp_ita_ctor_ps(_, Ms, Ps, Ps) :- member(ctor(_, _, Ps, _, _), Ms).
cpp_ita_ctor_ps(_, _, [], []).
cpp_ita_ctor_ps(C, _, [param(PT, '$src')], [param(ref([], base([const], [typedef(C)])), '$src')]) :- cpp_copy_src_ref(C, PT).   % as the implicit copy constructor is made (1.6.290): from 1.6.283 on it kept the compiler's own name, where clang++ has `_ZN1IC1ERKS_'
cpp_ita_ctor_ps(C, _, [param(rref([], base([], [typedef(C)])), '$src')], [param(rref([], base([], [typedef(C)])), '$src')]).
cpp_ita_assign_ps(copy, C, [param(ref([], base([const], [typedef(C)])), '$src')]).
cpp_ita_assign_ps(move, C, [param(rref([], base([], [typedef(C)])), '$src')]).
cpp_ita_twins(C, MN, T1, T2) :- assertz('$cpp_ita_sym'(MN, T1)), atom_concat(MN, '.nv', NV), ( cpp_has_nv_form(C) -> assertz('$cpp_ita_sym'(NV, T2)) ; assertz('$cpp_ita_alias'(MN, T2)) ).
cpp_ita_syms :- forall('$cpp_ita'(N, K, S), ( cpp_ita_sym_note(N, K, S),
    ( \+ ( '$cpp_ita'(N, K2, S2), K2 \== K, S2 \== S ), \+ '$cpp_ita_sym'(N, S), \+ cpp_c_any(N) -> assertz('$cpp_ita_sym'(N, S)) ; true ) )).   % ... two keys of one symbol are one function, `int n::g(int a)' over `int g(my_int);' (1.6.196)
cpp_fn_origin(Ret, V, none, decl(Ret, V)) :- !.                                          % what a DECLARATION alone can say: the result and the ellipsis a mangled name needs
cpp_fn_origin(_, V, _, own(V)).                                                          % the program's own definition keeps its ELLIPSIS (0.100): `int f(...)' beside a template had the origin `own' alone, so the arity test never fitted it and a call the template rightly refused had no plain overload to fall to
%% a LIBRARY header's items of one name, before any of them is registered: its definitions kept whole, to emit on use
cpp_note_hdr_fns([]).
cpp_note_hdr_fns([function(L, Sto, Ret, N, Ps, V, Body)|Is]) :- atom(N), Body \== none, !,
    cpp_fn_put(N, Ps, Body, lazy(function(L, Sto, Ret, N, Ps, V, Body))), cpp_nx_note_src(N, Ps, Sto), cpp_note_hdr_fns(Is).
%% A HEADER'S FREE OPERATOR (a literal operator, 0.117; any other, 0.117 too) is noted under its free operator name, as an inline function is: lazy, emitted where it is called
cpp_note_hdr_fns([function(L, Sto, Ret, operator(Op), Ps, V, Body)|Is]) :- Body \== none, Op \= conv(_), cpp_free_operator(Op, Ps, N0), !,
    cpp_note_hdr_fns([function(L, Sto, Ret, N0, Ps, V, Body)|Is]).
cpp_note_hdr_fns([I|Is]) :- cpp_note_fns([I]), cpp_note_hdr_decl(I), cpp_note_hdr_fns(Is).
%% ... and one that it only declares is the library's, not the program's (1.6.214, cpp_fn_of_program/1): `std::stoi("1")' over <string>'s prototypes of a string
%% and of a wstring was `call to 'stoi' is ambiguous'
cpp_note_hdr_decl(declaration(_, _, _, Vs)) :- !, forall(( member(var(N, fn(_, Ps, _), _), Vs), atom(N), catch(cpp_params_key(Ps, K), _, fail) ), assertz('$cpp_hdr_decl'(N, K))).
cpp_note_hdr_decl(_).
cpp_fn_put(_, Ps, _, _) :- nb_current('$cpp_in_lib', no), is_list(Ps), member(P, Ps), cpp_param_type_of(P, T), cpp_auto_in(T, 0, _, _), !.   % an abbreviated template is no function (1.6.214; [dcl.fct]/22): `int k(Num auto x); int k(...); k("s")' was refused
cpp_fn_put(N, Ps, Body, Origin) :- ( Body == none -> D = no ; D = yes ), cpp_params_key(Ps, K),
    ( '$cpp_fn'(N, K, Ps0, D, O0), cpp_fn_same_ellipsis(O0, Origin), \+ ( O0 = own(_), Origin = lazy(_) ) -> ( cpp_params_join(Ps, Ps0, Ps1), Ps1 \== Ps0 -> assertz('$cpp_fn'(N, K, Ps1, D, Origin)) ; true ) ; assertz('$cpp_fn'(N, K, Ps, D, Origin)) ).
%% TWO DECLARATIONS OF ONE FUNCTION THAT WRITE A PARAMETER'S TYPE BY TWO NAMES ARE ONE ([dcl.fct]/5, [dcl.typedef]/1; 1.6.300): `static int h(size_t n); static int h(unsigned long n) { ... }' beside an `int h(const char *)' CALLED THE OTHER OVERLOAD
%% WITH NO WORD in every version, and was ambiguous with no `static' since 1.6.295. The rows of a name whose parameters are alike once its typedefs are written out take the definition's spelling, and each one's defaults
cpp_join_rows :- findall(N, ( '$cpp_fn'(N, _, _, _, O), atom(N), ( O = own(_) ; O = decl(_, _) ) ), Ns0), msort(Ns0, Ns1), findall(N, append(_, [N, N|_], Ns1), Ns2), sort(Ns2, Ns), forall(member(N, Ns), cpp_join_rows_of(N)).
cpp_join_rows_of(N) :- findall(K-r(K0, Ps, D, O), ( '$cpp_fn'(N, K0, Ps, D, O), is_list(Ps), once(cpp_written_key(Ps, K0, K)) ), Rs), findall(K, member(K-_, Rs), Ks0), sort(Ks0, Ks),
    forall(member(K, Ks), ( findall(R, member(K-R, Rs), Gs), findall(K1, member(r(K1, _, _, _), Gs), K1s0), sort(K1s0, K1s), ( K1s = [_, _|_] -> cpp_join_group(N, Gs) ; true ) )).
cpp_join_group(N, Gs) :- ( member(r(K, Ps0, yes, _), Gs) -> true ; Gs = [r(K, Ps0, _, _)|_] ), cpp_join_defaults(Gs, Ps0, Ps), findall(D-O, member(r(_, _, D, O), Gs), DOs0), cpp_list_once(DOs0, DOs),
    forall(member(r(K1, Ps1, D1, O1), Gs), ( retract('$cpp_fn'(N, K1, Ps1, D1, O1)) -> true ; true )), forall(member(D2-O2, DOs), assertz('$cpp_fn'(N, K, Ps, D2, O2))), cpp_trace(join_rows(N, K)).
cpp_join_defaults([], Ps, Ps).
cpp_join_defaults([r(_, Qs, _, _)|Gs], Ps0, Ps) :- ( cpp_params_join(Ps0, Qs, Ps1) -> true ; Ps1 = Ps0 ), cpp_join_defaults(Gs, Ps1, Ps).
cpp_list_once([], []).
cpp_list_once([X|Xs], Ys) :- ( member(Y, Xs), Y =@= X -> Ys = Ys1 ; Ys = [X|Ys1] ), cpp_list_once(Xs, Ys1).
%% ... the key of the parameters with their typedefs written out, no template's instance made
cpp_written_key(Ps, _, K) :- \+ ccl_enif_of(Ps, _), ck_sub_term(X, Ps), compound(X), X = typedef(N), atom(N), !, cpp_written_out(Ps, Ps1), cpp_params_key(Ps1, K).
cpp_written_key(_, K, K).
cpp_written_out(T, T) :- \+ compound(T), !.
cpp_written_out(base(Q, [typedef(N)]), T) :- atom(N), catch(ccl_typedef_of(N, T0), _, fail), nonvar(T0), T0 \= base(_, [typedef(N)]), \+ ( T0 = base(_, [S0]), compound(S0), arg(1, S0, anon) ),   % (an unnamed record is its typedef's alone, [dcl.typedef]/5: <stdlib.h>'s div_t and ldiv_t are two)
    \+ ( ck_sub_term(X, T0), compound(X), functor(X, tmpl, _) ), !, cpp_written_out(T0, T1), findall(W, ( member(W, [const, volatile]), is_list(Q), memberchk(W, Q) ), CV), ( CV == [] -> T = T1 ; cpp_cv_top(CV, T1, T) ).
cpp_written_out(T, T1) :- T =.. [F|As], findall(B, ( member(A, As), once(cpp_written_out(A, B)) ), Bs), T1 =.. [F|Bs].
%% THE DEFAULT ARGUMENTS OF A FUNCTION'S DECLARATIONS ARE ONE SET ([dcl.fct.default]/4; 1.6.196): a parameter's default is the one that
%% any of them gives. `int d(int a, int b = 5); int d(int a, int b) { ... }' called `d(1)' with ONE argument, where a function of one
%% definition is called by its own name and the declaration's defaults were noted under none (cpp_note_join_defaults/3)
cpp_params_join([], [], []).
cpp_params_join([P|Ps], [Q|Qs], [R|Rs]) :- ( P = param(_, _, _) -> R = P ; Q = param(_, _, D), P = param(T, N) -> R = param(T, N, D) ; R = P ), cpp_params_join(Ps, Qs, Rs).
%% two noted functions of one name and key are one where both have the ellipsis or neither has it (1.6.38, below)
cpp_fn_same_ellipsis(O1, O2) :- ( cpp_fn_variadic(O1) -> cpp_fn_variadic(O2) ; \+ cpp_fn_variadic(O2) ).
%% GCC'S ALIAS WHOSE TARGET IS THE ITANIUM NAME OF WHAT THE PROGRAM DEFINES (1.6.58; GCC's manual, Common Function Attributes,
%% `alias'): `int g_alias(int) __attribute__((alias("_Z8g_targeti")));' names `int g_target(int)' as clang++ emits it, and this
%% compiler emits the program's names otherwise (the mangler's head), so the target is the name here -- of a function by its
%% namespace's path and its parameters as the Itanium ABI spells them (cpp_ita_function/7; a global name is `_Z' and its text
%% alone), the name it is emitted by (cpp_fn_name_va/5); of a static member function its value with no `this'
%% (cpp_static_thunk/4); of a namespace's object, `_ZN1N1vE', and of a static data member, `_ZN1S1kE', the global. It was
%% LLVM's `use of undefined value '@_Z8g_targeti''. A target that is none of the program's goes on as written, and the
%% lowering asks that it is defined
cpp_alias_targets([], []).
cpp_alias_targets([var(N, T0, I)|Vs0], [var(N, T, I)|Vs]) :-
    (   ccl_gattr_of(T0, alias(Tg)), atom(Tg), sub_atom(Tg, 0, 2, _, '_Z')
    ->  ( cpp_own_itanium_target(T0, Tg, Name) -> cpp_gattr_swap(T0, gattr(alias(Tg)), gattr(alias(Name)), T), ( nb_current('$cpp_alias_to', At0) -> true ; At0 = [] ), nb_setval('$cpp_alias_to', [Name|At0]) ; T = T0, nb_setval('$cpp_alias_late', yes) )
    ;   T = T0 ),
    cpp_alias_targets(Vs0, Vs).
%% AN ALIAS OF WHAT THE UNIT MAKES AFTER IT (1.6.132): `alias("_Z5twiceIiET_S0_")' above the first use of `twice<int>' named
%% nothing where it was walked, went on as written, and the lowering said `alias must point to a defined variable or function',
%% where clang++ builds it. The targets that no name answered are asked again when the unit's instances are made
%% (cpp_units/2), over the unit's own declarations
cpp_alias_late(Is0, Is) :- ( nb_current('$cpp_alias_late', yes) -> cpp_alias_late_(Is0, Is) ; Is = Is0 ).
cpp_alias_late_([], []).
cpp_alias_late_([declaration(L, Sto, B, Vs0)|Is0], [declaration(L, Sto, B, Vs)|Is]) :- !, cpp_alias_targets(Vs0, Vs), cpp_alias_late_(Is0, Is).
cpp_alias_late_([extern_c(L, Xs0)|Is0], [extern_c(L, Xs)|Is]) :- is_list(Xs0), !, cpp_alias_late_(Xs0, Xs), cpp_alias_late_(Is0, Is).   % ... in a linkage specification's items
cpp_alias_late_([I|Is0], [I|Is]) :- cpp_alias_late_(Is0, Is).
cpp_own_itanium_target(fn(_, _, _), Tg, Name) :- !, cpp_own_itanium_fn(Tg, Name).
cpp_own_itanium_target(_, Tg, Name) :- cpp_own_itanium_var(Tg, Name).
cpp_own_itanium_fn(Tg, Name) :- '$cpp_fn'(F, _, Ps, yes, own(V)), atom(F), cpp_own_itanium(F, Ps, V, Tg), !, cpp_fn_name_va(F, Ps, V, yes, Name).
%% ... OF A MEMBER FUNCTION, STATIC OR NOT, OF ANY CLASS OF THE UNIT AND OF A NESTED CLASS (1.6.131): `int c_get(const S *)
%% __attribute__((alias("_ZNK1S3getEv")));' names `int S::get() const' -- its `const' the `K' of the nested name, its class's
%% chain the prefix (cpp_class_scope/3) --, by the name that the member is emitted by, a static one's its value with no `this'.
%% One that is not static went on as written, and the lowering said `alias must point to a defined variable or function'; a
%% static one was found in the unit's first class alone
%% ... AND OF A FUNCTION TEMPLATE'S INSTANCE (1.6.132; one that the unit makes after the alias is asked late, cpp_alias_late/2): `alias("_Z5twiceIiET_S0_")' names
%% `twice<int>', the template-id in the name, the result first and each parameter as the template writes it (Itanium 5.1.5.2;
%% cpp_ita_own_fn_instance/7 over the notes of the instances, `'$cpp_fninst''); it went on as written, and the lowering refused it
cpp_own_itanium_fn(Tg, Name) :- catch('$cpp_fninst'(Name, F, TPs, B, Ret, Ps, V), _, fail), catch(cpp_ita_own_fn_instance(F, TPs, B, Ret, Ps, V, Tg), _, fail), !.
cpp_own_itanium_fn(Tg, Name) :- '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), atom(C), \+ cpp_lib_class(C), member(method(_, Qs, _, M, Ps0, V0, _), Ms), atom(M),   % each class of the unit: cpp_class/2 commits to the first one, and 1.6.58's clause of a static member asked that one alone
    catch(cpp_class_scope(C, Path, Chain), _, fail), catch(cpp_in_class(C, cpp_resolved_params(Ps0, Ps1)), _, fail), catch(cpp_ita_function(Path, Chain, M, Qs, Ps1, V0, Tg), _, fail), !,
    cpp_mangle_q(C, M, Qs, Ps0, MN), ( memberchk(static, Qs) -> cpp_static_thunk(C, M, MN, Name) ; Name = MN ).
cpp_own_itanium_var(Tg, Name) :- catch('$cpp_type_ns'(K, _), _, fail), catch(ccl_gdeclared(K, T), _, fail), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail),
    cpp_plain_ns_name(K, N, NP), NP \== [], cpp_ita_prefix(NP, [], [], PT, _), cpp_ita_member_name(N, MT), atomic_list_concat(['_ZN', PT, MT, 'E'], Tg), !, Name = K.
cpp_own_itanium_var(Tg, Name) :- '$cpp_clsl'(C, cls(_, _, Ss, _, _)), atom(C), \+ cpp_lib_class(C), member(SN-_, Ss), atom(SN),
    catch(cpp_class_scope(C, CNP, Chain), _, fail), cpp_ita_prefix(CNP, Chain, [], PT, _), cpp_ita_member_name(SN, MT), atomic_list_concat(['_ZN', PT, MT, 'E'], Tg), !,   % the class's chain (1.6.131): a nested class's static data member, `_ZN1S2In1kE'
    cpp_static_use(C, SN, Name).
cpp_own_itanium(F, Ps, V, Ita) :- cpp_plain_ns_name(F, N, NP),
    (   NP == [] -> cpp_ita_member_text(N, Ps, MT), cpp_ita_params(Ps, V, [], PT, _), atomic_list_concat(['_Z', MT, PT], Ita)
    ;   cpp_ita_function(NP, [], N, [], Ps, V, Ita) ).
%% the program's name F as the source spells it, N, and its namespace's path, a key's last part where two namespaces collide
cpp_plain_ns_name(F, N, NP) :- ( catch('$cpp_type_ns'(F, NP0), _, fail) -> atomic_list_concat(Parts, '.', F), ( append(_, [op, W, K], Parts), atom_number(K, _) -> atomic_list_concat([op, W, K], '.', N) ; last(Parts, N) ) ; NP0 = [], N = F ),
    ( catch('$cpp_own_ns_full'(N, FP), _, fail) -> NP = FP ; NP = NP0 ).
cpp_gattr_swap(fn(R0, Ps, V), A, B, fn(R, Ps, V)) :- !, cpp_gattr_swap(R0, A, B, R).
cpp_gattr_swap(base(Q0, S), A, B, base(Q, S)) :- !, cpp_swap_one(Q0, A, B, Q).
cpp_gattr_swap(ptr(Q0, X), A, B, ptr(Q, X)) :- !, cpp_swap_one(Q0, A, B, Q).
cpp_gattr_swap(arr(N, X0), A, B, arr(N, X)) :- !, cpp_gattr_swap(X0, A, B, X).
cpp_gattr_swap(T, _, _, T).
cpp_swap_one([], _, _, []).
cpp_swap_one([X|Xs], A, B, [Y|Ys]) :- ( X == A -> Y = B, Ys = Xs ; Y = X, cpp_swap_one(Xs, A, B, Ys) ).
%% A FUNCTION DECLARED DELETED (0.257): `'$cpp_fn_del'(N, Key, Why)', its reason or none, which a call that chooses it asks
%% (cpp_deleted_call/3). It is a candidate as any declaration is ([over.match]/2: a deleted function takes part in overload
%% resolution), and chosen it was called by a name nothing defines: `undeclared(g)'
%% the names that some deprecated function has, whose other functions the lowering's count passes (ir_deprecated_use/3)
cpp_dep_base(N, Ret) :- ( ( ccl_gattr_of(Ret, deprecated(_, _)) -> true ; Ret = base(Q, _), is_list(Q), memberchk(unavailable(_, _, _), Q) ), atom(N), \+ '$cpp_dep_base'(N) -> assertz('$cpp_dep_base'(N)) ; true ).
%% a prototype's `deprecated' and `nodiscard' are its overload's, whose definition may have none (1.6.196; [dcl.attr.grammar], an attribute of an earlier
%% declaration stays): by the name that the overload's function takes (ir_deprecated_use/3, ir_call_fattr/2)
cpp_note_fn_attrs(N, Ps, Ret) :- cpp_dep_base(N, Ret), ( member(G, [deprecated(_, _), fattr(nodiscard(_)), fattr(wur), fattr(wur(_))]), ccl_gattr_of(Ret, G) -> cpp_params_key(Ps, K), atomic_list_concat([N, '.', K], NK), ( '$cpp_fattr'(NK, G) -> true ; assertz('$cpp_fattr'(NK, G)) ) ; true ).
cpp_note_fn_del(N, Ps, I) :- ( ccl_deleted_body(I, Why) -> cpp_params_key(Ps, K), ( '$cpp_fn_del'(N, K, _) -> true ; assertz('$cpp_fn_del'(N, K, Why)) ) ; true ).
%% ... and a free OPERATOR declared deleted, by its operator and its number of operands, `'$cpp_op_del'(Op, K, Why)', which the
%% operator's road asks where nothing else answers it (cpp_deleted_operator/3): it is no candidate there, and the operator was
%% refused `not lowered yet: no_operator(==)'
cpp_note_op_del(Op, Ps, I) :- ( ccl_deleted_body(I, Why) -> length(Ps, K), ( '$cpp_op_del'(Op, K, _) -> true ; assertz('$cpp_op_del'(Op, K, Why)) ) ; true ).
cpp_c_names([]).
cpp_c_names([I|Is]) :- forall(cpp_item_fn(I, N, Ps, V), ( ( '$cpp_cname'(N) -> true ; asserta('$cpp_cname'(N)) ), assertz('$cpp_clink'(N, Ps, V)) )), cpp_c_names(Is).
cpp_item_fn(function(_, _, _, N, Ps, V, _), N, Ps, V) :- atom(N).
cpp_item_fn(declaration(_, _, _, Vs), N, Ps, V) :- member(var(N, fn(_, Ps, V), _), Vs), atom(N).
cpp_c_name(N) :- '$cpp_cname'(N), !.
%% C LINKAGE IS ONE FUNCTION'S, NOT ITS NAME'S (1.6.196; [dcl.link]/6 and /7: of the functions of one name one has C linkage, and an
%% overload of other parameters is a C++ function): `extern "C" int f(int); int f(double x) { ... }' were both `f', an `invalid
%% redefinition of function 'f'', and `int close(Foo &);' beside <unistd.h>'s gave `close(99)' the program's function with no
%% word. The functions of C linkage by their parameters, '$cpp_clink'(Name, Params, Ellipsis), of the units' blocks, and those of
%% the library's headers, whose indexes are read before the symbols are noted (cpp_c_headers/1): such a function keeps the bare
%% name, its symbol, and each other of the name is `F.Key' (cpp_fn_name/4, cpp_fn_overloaded/1) with its Itanium symbol
cpp_c_any(N) :- ( cpp_c_name(N) -> true ; catch(cpp_header_c_name(N), _, fail) ), !.
cpp_c_decl(N, Ps, V) :- '$cpp_clink'(N, Ps, V).
cpp_c_decl(N, Ps, V) :- \+ '$cpp_clink'(N, _, _), catch(cpp_header_c_name(N), _, fail), ( Q = '$cpp_hdr_ns'(N, P), H = '$cpp_hdr'(N, I) ; Q = '$cpp_hdr_ast_ns'(N, P), H = '$cpp_hdr_ast'(N, I) ),
    findall(P, catch(Q, _, fail), Pts), memberchk(c, Pts), findall(I, catch(H, _, fail), Is), cpp_cross_zip(Is, Pts, IPs), member(I1-c, IPs), cpp_item_fn(I1, N, Ps, V).
%% ... a function of these parameters is the one of C linkage, or nothing says which one is
cpp_c_keeps(N, Ps, V) :- cpp_c_any(N), findall(c(Ps1, V1), cpp_c_decl(N, Ps1, V1), Cs), ( Cs == [] -> true ; \+ is_list(Ps) -> true ; member(c(Ps1, V1), Cs), is_list(Ps1), \+ cpp_params_surely_differ(Ps1, Ps), ( catch(( cpp_redef_sig(Ps1, false, S1), cpp_redef_sig(Ps, false, S2) ), _, fail) -> S1 == S2 ; true ), ( V == any -> true ; ck_c_variadic(V) -> ck_c_variadic(V1) ; \+ ck_c_variadic(V1) ) ), !.
cpp_c_headers(Units) :- ( ( '$cpp_fn'(N, _, _, _, _) ; member(unit(Is), Units), cpp_friend_def(Is, one, N, _) ), N \== main, \+ cpp_c_name(N) -> cpp_lib_names_load(Units) ; true ).
%% THE HIDDEN FRIENDS OF ONE NAME IN SEVERAL CLASSES (1.6.196; [class.friend]/7, [basic.scope.namespace]): `friend void swap(A &, A &)'
%% in A and `friend void swap(B &, B &)' in B are two functions, and so are a class template's friend in each of its instances; each was
%% emitted by the bare name, LLVM's `invalid redefinition of function 'swap''. Each friend joins its name's set (cpp_note_friend_fns/1),
%% and a name that a class template defines a friend by is an overload set from the first (cpp_fn_overloaded/1): an instance is
%% made after the functions that another one's friend stands beside are named
cpp_note_friend_sets(Units) :- findall(N-K, ( member(unit(Is), Units), cpp_friend_def(Is, one, N, K) ), L), findall(N, member(N-many, L), Ms0), sort(Ms0, Ms), forall(member(N, Ms), assertz('$cpp_friend_set'(N))), findall(N, member(N-_, L), Ns0), sort(Ns0, Ns), nb_setval('$cpp_friend_names', Ns),
    ( member(N1, Ns), \+ cpp_c_name(N1) -> cpp_lib_names_load(Units), forall(( member(N, Ns), \+ memberchk(N, Ms), cpp_lib_declares(N) ), assertz('$cpp_friend_set'(N))) ; true ).   % ... and one of a library function's name (1.6.294): `auto x = size(s);' over a friend `int size(const S &)' beside <iterator> had the type of std::size, `decltype(__c.size())'
%% ... and those that no other function of the file has, a name that argument-dependent lookup alone finds (cpp_friend_unfound/2)
cpp_note_friend_only :- nb_getval('$cpp_friend_names', Ns), ( Ns == [] -> true ; findall(S, ( '$cpp_fn'(K, _, _, _, _), atom(K), ( S = K ; atomic_list_concat([_, _|_], '.', K), atomic_list_concat(Ps, '.', K), append(_, [S], Ps) ) ), Ss), forall(( member(N, Ns), \+ memberchk(N, Ss), \+ cpp_c_any(N) ), assertz('$cpp_friend_only'(N))) ).
cpp_friend_def(Is, K0, N, K) :- is_list(Is), member(I, Is), cpp_friend_def_(I, K0, N, K).
cpp_friend_def_(namespace(_, _, Js), K0, N, K) :- !, cpp_friend_def(Js, K0, N, K).
cpp_friend_def_(include(_, _, file(_, _, unit(Js))), K0, N, K) :- !, cpp_friend_def(Js, K0, N, K).
cpp_friend_def_(template(_, _, I), _, N, K) :- !, cpp_friend_def_(I, many, N, K).
cpp_friend_def_(declare(_, base(_, [class(_, _, _, Ms)])), K0, N, K) :- is_list(Ms), member(M, Ms),
    ( M = friend(_, Fs) -> is_list(Fs), member(method(_, _, _, N, _, _, Body), Fs), atom(N), Body \== none, K = K0 ; cpp_friend_def_(M, K0, N, K) ).
cpp_friend_def_(nested(B), _, N, K) :- cpp_nested_name(nested(B), _, Ms), cpp_friend_def_(declare(0, base([], [class(struct, none, [], Ms)])), many, N, K).   % ... a nested class's, which is registered as its class is walked (1.6.214): two of them of one name were a call of what nothing defined
%% C LINKAGE IN THE PROGRAM'S OWN HEADER AND IN A NAMESPACE (1.6.146; [dcl.link]/6, a later declaration of a name keeps
%% the linkage that its first one gave it): an `extern "C"' block's names there are C names too, as a unit's own block's
%% are (cpp_note_fns/1). byval.h declares `int here(T t);' in an `extern "C"' block and byval_main.cpp defines it with no
%% linkage words: 1.6.140 named the definition `_Z4here1T', and clang++'s call of `here' found nothing at the link
cpp_note_c_linkage([], _).
cpp_note_c_linkage([I|Is], P) :-
    (   I = extern_c(_, Js), is_list(Js) -> cpp_c_names(Js), ( P == [] -> true ; cpp_c_keyed(Js, P) ), cpp_note_c_linkage(Js, P)
    ;   I = namespace(_, N0, Js), is_list(Js) -> ( N0 = inline(N) -> true ; N = N0 ), append(P, [N], P1), cpp_note_c_linkage(Js, P1)
    ;   I = include(_, _, file(_, _, unit(Js))), is_list(Js) -> cpp_note_c_linkage(Js, P)
    ;   true ),
    cpp_note_c_linkage(Is, P).
%% ... one in a namespace whose overloads of the name go by the namespace's key, `n.h' (cpp_ns_quals/2), is a candidate of the key's set
%% by its own name (1.6.196): `namespace n { extern "C" int h(int); int h(double); }' beside `int h(const char *);' at file scope
cpp_c_keyed(Js, P) :- forall(( member(J, Js), cpp_item_fn(J, N, Ps, V), append(_, [S|Q], P), append([S|Q], [N], KP), atomic_list_concat(KP, '.', K), '$cpp_fn'(K, _, _, _, _) ),
    ( assertz('$cpp_ckeyed'(K, Ps, N)), ( J = function(_, _, R, _, _, _, _) -> true ; J = declaration(_, _, _, Vs), member(var(N, fn(R, Ps, V), _), Vs) -> true ), cpp_fn_put(K, Ps, none, decl(R, V)) )).
%% the name a free function is emitted and called under: its own, unless the name has two definitions of
%% different parameters and this item is one of them
cpp_fn_name(F, Ps, _, F) :- cpp_c_keeps(F, Ps, any), !.
cpp_fn_name(F, Ps, _, N) :- '$cpp_ckeyed'(F, Ps1, N), Ps1 == Ps, !.
cpp_fn_name(F, Ps, twin, Name) :- !, cpp_fn_twin_name(F, Ps, Name).   % (1.6.218, cpp_fn_defined/4)
cpp_fn_name(F, Ps, no, Name) :- cpp_mangled_name(F, Ps, Name), !, cpp_nx_note_shipped(F, Name).                        % declared here and DEFINED in the shipped library: its own C++ symbol
cpp_fn_name(F, Ps, no, Name) :- ( catch('$cpp_ita'(F, _, _), _, fail) ; catch('$cpp_ita_late'(F, _, _, _, _, _), _, fail) ), cpp_params_key(Ps, K0), \+ '$cpp_fn'(F, K0, _, yes, _),
    ( '$cpp_ita'(F, K0, S) -> true ; atom_concat(K0, '.z', K1), '$cpp_ita'(F, K1, S) -> true ; cpp_ita_late_now(F, K0, S) ), !, Name = S.   % THE PROGRAM DECLARES IT AND ANOTHER UNIT DEFINES IT (1.6.140): its Itanium symbol, declared at its use (cpp_use_mangled/3)
%% ... AFTER THE HEADER'S FUNCTIONS OF THE NAME HAVE JOINED ITS SET (cpp_hdr_join/1; 0.227), as a call's resolution has them
%% (cpp_fn_ready/1): libc++ 22 defines a plain `std::swap(exception_ptr &, exception_ptr &)', registered at the first call of
%% `std::swap' -- the program's `void swap(Box &, Box &)' was emitted as `swap' before its body made that call, and `main''s
%% call named `swap.Box_r.Box_r', declared nowhere
cpp_fn_name(F, Ps, yes, Name) :- cpp_hdr_join(F), cpp_fn_overloaded(F), !, cpp_params_key(Ps, K), atomic_list_concat([F, '.', K], Name).
cpp_fn_name(F, _, _, F).
%% ... A DECLARATION OVER A TEMPLATE'S INSTANCE (1.6.149), spelled at its call, which may make the instance: `int u1(const
%% TD<int> &);' is called as `_Z2u1RK2TDIicE', the template's default argument spelled too
cpp_ita_late_now(F, K0, S) :- ( K = K0 ; atom_concat(K0, '.z', K) ), catch('$cpp_ita_late'(F, K, FF, Ps0, V, P), _, fail), catch(cpp_resolved_params(Ps0, Ps1), _, fail),
    catch(cpp_program_ita(P, FF, Ps1, V, S), _, fail), !, assertz('$cpp_ita'(F, K, S)), atomic_list_concat([F, '.', K], NK), assertz('$cpp_ita_sym'(NK, S)).
%% A DEFINITION WITH AN ELLIPSIS BESIDE ONE OF THE SAME PARAMETERS WITHOUT IT IS AN OVERLOAD OF ITS OWN (1.6.38;
%% [dcl.fct]/4, [over.load]: the ellipsis is part of the function's type), named by the parameters' key and `z', the
%% Itanium ABI's code of an ellipsis: `int f(int)' and `int f(int, ...)' were noted under one key, the first kept, and
%% both were emitted as `f' -- LLVM's `invalid redefinition of function 'f'' --, and `f(1, 2)' was `no matching function
%% for call to 'f''. A call that passes more arguments than the named parameters takes the one with the ellipsis
%% (cpp_free_call_/5); one that passes as many takes the other, where clang++ says the call is ambiguous (Not done)
cpp_fn_name_va(F, Ps, V, D, Name) :- V == true, D == yes, cpp_fn_va_twin(F, Ps), !, cpp_fn_name(F, Ps, D, Name0), atom_concat(Name0, '.z', Name).
cpp_fn_name_va(F, Ps, _, D, Name) :- cpp_fn_name(F, Ps, D, Name).
cpp_fn_va_twin(F, Ps) :- cpp_params_key(Ps, K), '$cpp_fn'(F, K, _, yes, O1), cpp_fn_variadic(O1), '$cpp_fn'(F, K, _, yes, O2), \+ cpp_fn_variadic(O2), !.

%% AN EXPLICIT INSTANTIATION DEFINITION OF A FUNCTION TEMPLATE (1.6.148; [temp.explicit]/2, /9): `template int twice<int>(int);' and
%% `template double twice(double);' make the instance and keep it for the other units, clang++'s `weak_odr' (`'$cpp_explicit_def'',
%% ir_fn_link/3); they were dropped with no word, and a unit of clang++ that declared the instance `extern template' found nothing
%% at the link. The template-id names the arguments (cpp_explicit_instance/3); the declarator alone deduces them as a pointer's
%% target does (cpp_deduce_target/3)
cpp_explicit_fn_def(L, N, R0, Ps0, V) :- cpp_explicit_fn_def(L, N, R0, Ps0, V, Name), cpp_explicit_def_note(L, Name).
cpp_explicit_fn_def(L, tmpl(F0, TArgs0), R0, Ps0, V, Name) :- TArgs0 \== [], cpp_fn_template_id(tmpl(F0, TArgs0), F, TArgs), !, cpp_call_targs(TArgs, TArgs1), ( cpp_explicit_misfit(F, TArgs1, R0, Ps0, V, Nt) -> nb_setval('$ir_fail_note', gnotes([Nt])), cpp_refuse(L, explicit_names_none(F0)) ; true ), cpp_explicit_instance(F, TArgs1, Name).
cpp_explicit_fn_def(L, N, R0, Ps0, V, Name) :- ( N = tmpl(F0, []) -> true ; F0 = N ), atom(F0), cpp_fn_template_ref(id(F0), F), !,   % `template long thrice<>(long);' deduces too
    cpp_type_or_self(R0, R), cpp_resolved_params(Ps0, Ps),
    ( cpp_explicit_fits(F, fn(R, Ps, V)) -> cpp_deduce_target(F, fn(R, Ps, V), Name) ; ( cpp_explicit_misfit(F, none, R, Ps, V, Nt) -> nb_setval('$ir_fail_note', gnotes([Nt])) ; true ), cpp_refuse(L, explicit_names_none(F0)) ).
cpp_explicit_fn_def(L, _, _, _, _, _) :- cpp_refuse(L, explicit_instantiation).
%% ... AN EXPLICIT INSTANTIATION WHOSE RESULT AND PARAMETERS ARE NOT THE INSTANCE'S NAMES NONE ([temp.explicit]/3; 1.6.291): `template void f<int>(double);' over `void f(T)' made f<int>(int) with no word. Nt is the one template's
%% note, what does not match or a deduction that fails; asked of a name that one template has, every argument given or none
cpp_explicit_misfit(F, As, R0, Ps0, V, n(line(L1), Ws)) :- nb_getval('$cpp_in_lib', no), findall(TPs-I, catch('$cpp_tmpl'(F, TPs, I), _, fail), [TPs-I1]), cpp_fn_item(I1, function(L1, _, R1, _, Ps1, V1, _)), integer(L1), \+ ( member(TP, TPs), \+ ( TP = tparam(K, P, _), K \== pack, K \= vpack(_), atom(P) ) ),
    catch(( cpp_type_or_self(R0, R), cpp_resolved_params(Ps0, Ps) ), _, fail),
    (   is_list(As) -> length(As, N), length(TPs, N), findall(P-A, ( nth1(J, TPs, tparam(_, P, _)), nth1(J, As, A) ), B) ; cpp_explicit_deduced(Ps1, Ps, TPs, B) ), !, B \== none,
    catch(( cpp_subst(fn(R1, Ps1, V1), B, T1), T1 = fn(R2, Ps2, _), cpp_type_or_self(R2, R3), cpp_resolved_params(Ps2, Ps3) ), _, fail),
    findall(K1, ( member(Q, [param(R3, r)|Ps3]), cpp_param_type_of(Q, QT), catch(ccl_type_canon(QT, K1), _, fail) ), Ks1), findall(K2, ( member(Q, [param(R, r)|Ps]), cpp_param_type_of(Q, QT), catch(ccl_type_canon(QT, K2), _, fail) ), Ks2), Ks1 \== Ks2,
    ir_type_aka(fn(R3, Ps3, V1), A1), ir_type_aka(fn(R, Ps, V), A2), A1 \== A2, Ws = ['candidate template ignored: could not match \'', A1, '\' against \'', A2, '\''].
cpp_explicit_misfit(F, none, _, Ps0, _, n(line(L1), ['candidate template ignored: failed template argument deduction'])) :- nb_getval('$cpp_in_lib', no), findall(TPs-I, catch('$cpp_tmpl'(F, TPs, I), _, fail), [TPs-I1]), cpp_fn_item(I1, function(L1, _, _, _, Ps1, _, _)), integer(L1), cpp_explicit_deduced(Ps1, Ps0, TPs, none).
cpp_explicit_deduced(Ps1, Ps, TPs, B) :- ( catch(cpp_match_target_all(Ps1, Ps, TPs, [], B0), _, fail), \+ ( member(tparam(_, P, _), TPs), \+ memberchk(P-_, B0) ) -> B = B0 ; B = none ).
%% ... whose deduced instance has the declarator's result and parameters, each as the declarator writes it: `template int twice(char
%% *);' deduced T from the parameter and made `char *twice(char *)', whose body was refused
cpp_explicit_fits(F, fn(R, Ps, V)) :- catch(cpp_target_bindings(F, fn(R, Ps, V), _, _, _, h(function(_, _, Ret0, _, Ps0, _, _), B)), _, fail),
    ( memberchk(param(pack(_), _), Ps0) -> catch(cpp_subst(Ps0, B, Ps1), _, fail) ; Ps1 = Ps0 ),   % a pack's parameters, one each of its types (1.6.172)
    findall(X, ( member(P, [param(Ret0, r)|Ps1]), cpp_param_type_of(P, T0), catch(( cpp_subst(T0, B, T1), cpp_type_or_self(T1, T2), ccl_type_canon(T2, X) ), _, fail) ), Xs),
    findall(Y, ( member(P, [param(R, r)|Ps]), cpp_param_type_of(P, U0), catch(ccl_type_canon(U0, Y), _, fail) ), Ys), Xs == Ys, !.
cpp_spec_class_def(Tm) :- ( catch(cpp_type(base([], [typedef(Tm)]), T), error(not_lowered(_), _), fail), cpp_class_of_type(T, C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; Ms = [] ),
    forall(( member(M, Ms), cpp_explicit_member(M), cpp_member_mangled(C, M, MN) ), cpp_rc_loosely(cpp_use_member(C, MN))).
cpp_explicit_def_note(_, Name) :- ( '$cpp_explicit_def'(Name) -> true ; assertz('$cpp_explicit_def'(Name)) ).
%% ... AND OF A CLASS TEMPLATE (1.6.148; [temp.explicit]/10): `template struct Box<long>;' makes the instance and each member function
%% that the template defines, constructors and the destructor among them, each `weak_odr', and its static data members; a member
%% template and a member that the class only declares are not made
cpp_explicit_class_def(L, Tm) :- ( catch(cpp_type(base([], [typedef(Tm)]), T), error(not_lowered(_), _), fail), cpp_class_of_type(T, C), cpp_class(C, cls(_, _, Ms, _, _, _)) -> true ; cpp_refuse(L, explicit_instantiation) ),
    ( cpp_lib_class(C) -> true ; cpp_explicit_members(L, C, Ms) ).   % a library's template (1.6.270): libc++ marks each member as none that an explicit instantiation makes
cpp_explicit_members(L, C, Ms) :- forall(( member(M, Ms), cpp_explicit_member(M), cpp_member_mangled(C, M, MN) ), ( cpp_use_member(C, MN), cpp_explicit_def_note(L, MN) )),
    forall(( catch('$cpp_clsl'(C, cls(_, _, Ss, _, _)), _, fail), member(SN-_, Ss), atom(SN) ), ( cpp_use_static(C, SN), ( catch(cpp_static_member(C, SN, GN), _, fail) -> cpp_explicit_def_note(L, GN) ; true ) )).
%% ... AND OF ONE MEMBER (1.6.148; [temp.explicit]/3): `template int Box<int>::get() const;', `template Box<long>::Box(long);' and
%% `template int Box<char>::count;' make that member function, constructor or static data member of the instance, `weak_odr'; the
%% members of the name whose parameters the declaration's are
cpp_explicit_member_def(L, Tm, M, T) :- ( catch(cpp_type(base([], [typedef(Tm)]), CT), error(not_lowered(_), _), fail), cpp_class_of_type(CT, C), cpp_class(C, cls(_, _, Ms, _, _, _)) -> true ; cpp_refuse(L, explicit_instantiation) ),
    (   T = fn(R0, Ps0, V0)
    ->  catch(cpp_in_class(C, cpp_resolved_params(Ps0, Ps1)), _, Ps1 = Ps0), findall(K, ( member(P, Ps1), cpp_param_type_of(P, PT), catch(ccl_type_canon(PT, K), _, fail) ), Ks),
        findall(MN, ( member(X, Ms), cpp_explicit_member(X), cpp_explicit_named(X, M, XPs), catch(cpp_in_class(C, cpp_resolved_params(XPs, XPs1)), _, fail),
                      findall(K1, ( member(P1, XPs1), cpp_param_type_of(P1, PT1), catch(ccl_type_canon(PT1, K1), _, fail) ), Ks), cpp_member_mangled(C, X, MN) ), MNs),
        ( MNs == [] -> cpp_explicit_mt_deduced(L, C, M, R0, Ps0, V0) ; forall(member(MN, MNs), ( cpp_use_member(C, MN), cpp_explicit_def_note(L, MN) )) )   % no member of the name: a member template's, deduced (1.6.172)
    ;   catch('$cpp_clsl'(C, cls(_, _, Ss, _, _)), _, fail), memberchk(M-_, Ss) -> cpp_use_static(C, M), ( catch(cpp_static_member(C, M, GN), _, fail) -> cpp_explicit_def_note(L, GN) ; true )
    ;   atom(M), memberchk(member(_, M, _), Ms) -> ( catch('$cpp_inst'(C, inst(TN, _)), _, fail), catch(cpp_class_template(TN, [_|_], declare(LC, _)), _, fail), nb_current('$ccl_mlines', Mls), findall(Xl, ( member(m(M, _, Xl), Mls), Xl >= LC ), [X0|Xs]), min_list([X0|Xs], ML) -> nb_setval('$ir_fail_note', gnotes([n(line(ML), ['explicit instantiation refers here'])])) ; true ), cpp_refuse(L, explicit_names_none(M))
    ;   cpp_refuse(L, explicit_instantiation) ).
%% ... AND OF A VARIABLE TEMPLATE (1.6.214; [temp.explicit]/3, /5): the object that the template-id names, `weak_odr', where the declarator's type is the template's own
%% with the arguments; another's is clang++'s word
cpp_explicit_var_def(L, N, Args, T) :- ( catch(cpp_vt_declared(N, Args, D), _, fail), \+ cpp_has_auto(D), catch(( cpp_type_or_self(T, T1), ccl_type_canon(T1, K1), ccl_type_canon(D, K2) ), _, fail), K1 \== K2, catch(ir_type_aka(T1, A1), _, fail), catch(ir_type_aka(D, A2), _, fail), A1 \== A2
    -> ( cpp_template(N, _, I), I = declaration(L1, _, _, _), integer(L1) -> nb_setval('$ir_fail_note', gnotes([n(line(L1), ['variable template \'', N, '\' declared here'])])) ; true ), cpp_refuse(L, fault(['type \'', A1, '\' of explicit instantiation of \'', N, '\' does not match expected type \'', A2, '\'']))
    ;   true ), cpp_targ_values(Args, As), cpp_instantiate_variable(N, As, E), ( E = id(Nm), atom(Nm) -> cpp_explicit_def_note(L, Nm) ; true ).
%% ... an explicit specialization's: the member of the instance that the definition's line and its key name, made and external
cpp_spec_member_def(L, Tm, Member) :- cpp_member_shape(Member, K0, _, _), ( K0 = nested_member(NN, K) -> Tn = scoped([Tm], NN) ; K0 = K, Tn = Tm ),
    catch(cpp_type(base([], [typedef(Tn)]), T), error(not_lowered(_), _), fail), cpp_class_of_type(T, C), cpp_class(C, cls(_, _, Ms, _, _, _)), !,
    (   K = static_def(SN) -> cpp_use_static(C, SN), ( catch(cpp_static_member(C, SN, GN), _, fail) -> cpp_strong_note([], GN) ; true )
    ;   K = nested(_) -> true
    ;   forall(( member(M, Ms), cpp_member_shape(M, K, _, B), B \== none, arg(1, M, L), cpp_member_mangled(C, M, MN) ), ( cpp_use_member(C, MN), ( M = dtor(_, _, _) -> Qs = [] ; arg(2, M, Qs) ), cpp_strong_note(Qs, MN) )) ).
cpp_spec_member_def(L, _, _) :- cpp_refuse(L, explicit_specialization).
cpp_mfspec_def(L, C0, Pat, M, Args, Qs, Ret, Ps, V) :- ( Pat == none -> C = C0 ; cpp_type(base([], [typedef(tmpl(C0, Pat))]), T), cpp_class_of_type(T, C) ),
    ( Args == none -> cpp_explicit_mt_deduced(L, C, M, Ret, Ps, V, Name) ; cpp_call_targs(Args, TArgs), cpp_member_explicit_instance(C, M, TArgs, Name) ), cpp_strong_note(Qs, Name).
cpp_fspec_def(L, Sto, N, Ret, Ps, V) :- cpp_explicit_fn_def(L, N, Ret, Ps, V, Name), cpp_sto_quals(Sto, Qs), cpp_strong_note(Qs, Name).
cpp_strong_note(Qs, Name) :- ( member(Q, Qs), nonvar(Q), memberchk(Q, [inline, constexpr]) -> true ; '$cpp_strong_def'(Name) -> true ; assertz('$cpp_strong_def'(Name)) ).
cpp_explicit_named(method(_, _, _, M, Ps, _, _), M, Ps).
cpp_explicit_named(ctor(_, _, Ps, _, _), '$ctor', Ps).
%% ... AND OF A MEMBER TEMPLATE'S INSTANCE (1.6.171; [temp.explicit]/3): `template int K::mt<int>(const int, int[2]) const;' makes the
%% instance that the template-id names (cpp_member_explicit_instance/4) and keeps it for the other units, `weak_odr'; it was
%% refused, `not lowered yet: explicit_instantiation'. One whose arguments the declarator alone would deduce is refused still
cpp_explicit_mt_def(L, Path, M, TArgs0) :-
    (   catch(cpp_scope_class(Path, C), _, fail), catch('$cpp_mt'(C, M, _, _), _, fail)
    ->  cpp_call_targs(TArgs0, TArgs), cpp_member_explicit_instance(C, M, TArgs, Name), cpp_explicit_def_note(L, Name)
    ;   cpp_refuse(L, explicit_instantiation) ).
%% ... AND ONE WHOSE ARGUMENTS THE DECLARATOR ALONE GIVES (1.6.172; [temp.explicit]/8, [temp.deduct.decl]/1): `template int S::m(int);'
%% over `template <class T> T m(T)' deduces T from the declarator's parameters and its result, as a pointer's target deduces a
%% function template's (cpp_match_target_params/5), and makes the instance that the template-id would name; of a class
%% template's instance's member template too, `template int B<char>::mm(int);'. It was refused by name
cpp_explicit_mt_deduced(L, C, M, R0, Ps0, V0) :- cpp_explicit_mt_deduced(L, C, M, R0, Ps0, V0, Name), cpp_explicit_def_note(L, Name).
cpp_explicit_mt_deduced(L, C, M, R0, Ps0, _, Name) :-
    (   findall(TPs-Mem, catch('$cpp_mt'(C, M, TPs, Mem), _, fail), Cands), Cands \== [],
        catch(cpp_in_class(C, ( cpp_type_or_self(R0, R), cpp_resolved_params(Ps0, Ps) )), _, fail),
        member(TPs-Mem, Cands), Mem = method(_, _, Ret, _, MPs, _, _),
        catch(cpp_in_class(C, ( cpp_match_target_all(MPs, Ps, TPs, [], B0), cpp_match_target(Ret, R, TPs, B0, B1), cpp_bind_defaults(TPs, B1, B) )), error(not_lowered(_), _), fail),
        \+ ( member(tparam(_, TP, _), TPs), \+ memberchk(TP-_, B) )
    ->  cpp_where(member(C, M), cpp_member_instance_of(C, M, TPs, Mem, B, Name))
    ;   catch('$cpp_mt'(C, M, _, _), _, fail) -> cpp_refuse(L, explicit_names_none(M))   % clang++'s words, as a function template's that no instance fits (1.6.148)
    ;   catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), memberchk(method(_, _, _, M, _, _, _), Ms) -> ( catch('$cpp_inst'(C, inst(_, _)), _, fail) -> cpp_refuse(L, explicit_names_none(M)) ; cpp_refuse(L, explicit_not_instance(C, M)) )   % a member function that no template makes; an instance's of other parameters (1.6.291)
    ;   catch('$cpp_inst'(C, inst(_, _)), _, fail), atom(M) -> cpp_refuse(L, explicit_names_none(M))
    ;   cpp_refuse(L, explicit_instantiation) ).
cpp_explicit_member(method(_, _, _, _, _, _, B)) :- B = block(_).
cpp_explicit_member(ctor(_, _, _, _, B)) :- B = block(_).
cpp_explicit_member(dtor(_, _, B)) :- B = block(_).
%% A SPECIAL MEMBER DEFAULTED OUT OF ITS CLASS ([dcl.fct.def.default]/1, /5; 1.6.214): `T::T() = default;', `T::~T() = default;' -- a pointer to an implementation's class --, `T::T(const
%% T &) = default;' and `T &T::operator=(T &&) = default;' define the member that the class declares, one the program provides: an empty body for the default constructor and the
%% destructor, the memberwise initializers (cpp_ctor_body/7's marker) and the memberwise assignment ('$memberwise_assign'(Source, Kind), cpp_stmts/3) for a copy and a move; a class
%% template's too. Each was `not lowered yet: phase(desugaring)', a valid program refused
cpp_ool_defaults([], []).
cpp_ool_defaults([unit(Is)|Us], [unit(Js)|Vs]) :- !, cpp_ood_items(Is, Js), cpp_ool_defaults(Us, Vs).
cpp_ool_defaults([U|Us], [U|Vs]) :- cpp_ool_defaults(Us, Vs).
cpp_ood_items([], []).
cpp_ood_items([I|Is], [J|Js]) :- ( functor(I, F, _), \+ memberchk(F, [ctor_def, dtor_def, function, declaration]), cpp_ood_item(I, J0) ->   % (a class's own is cpp_ool_default/2's, which asks whether its parts let it be)
    J = J0 ; J = I ), cpp_ood_items(Is, Js).
cpp_ood_item(namespace(L, N, Is), namespace(L, N, Js)) :- is_list(Is), cpp_ood_items(Is, Js).
cpp_ood_item(extern_c(L, Is), extern_c(L, Js)) :- is_list(Is), cpp_ood_items(Is, Js).
cpp_ood_item(include(A, B, file(F, raw, unit(Is))), include(A, B, file(F, raw, unit(Js)))) :- is_list(Is), cpp_ood_items(Is, Js).
cpp_ood_item(template(L, TPs, I), template(L, TPs, J)) :- cpp_ood_item(I, J).
cpp_ood_item(ctor_def(L, C, Qs, [], [], default), ctor_def(L, C, Qs, [], [], block([]))).
cpp_ood_item(ctor_def(L, C, Qs, [P], [], default), ctor_def(L, C, Qs, [param(T, S)], memberwise(S, K), block([]))) :- ( P = param(T, S0) ; P = param(T, S0, _) ), cpp_ood_param(T, K), ( S0 == anon -> S = '$src' ; S = S0 ).
cpp_ood_item(dtor_def(L, C, Qs, default), dtor_def(L, C, Qs, block([]))).
cpp_ood_item(function(L, Sto, R, scoped(P, operator('=')), [Q], V, default), function(L, Sto, R, scoped(P, operator('=')), [param(T, S)], V, block(['$memberwise_assign'(S, K), return(L, deref(id(this)))]))) :-
    ( Q = param(T, S0) ; Q = param(T, S0, _) ), cpp_ood_param(T, K), ( S0 == anon -> S = '$src' ; S = S0 ).
cpp_ood_item(declaration(L, Sto, _, [var(scoped(P, operator('=')), fn(R, Ps, V), default)]), J) :- cpp_ood_item(function(L, Sto, R, scoped(P, operator('=')), Ps, V, default), J).   % (the read's form of it)
cpp_ood_param(ref(_, _), copy).
cpp_ood_param(rref(_, _), move).
%% A MEMBER'S DEFAULT ARGUMENT THAT ITS DEFINITION OUT OF THE CLASS GIVES (1.6.218; [dcl.fct.default]/6): `int A::g(int k = 4) { return k; }' and a constructor's are the member's, as if its class had them; `a.g()' was
%% `too few arguments to function call, single argument 'k' was not specified', a valid program refused. A class template's members have none so
cpp_ool_dargs(Us, Vs) :- findall(o(P, N, Ps), ( member(unit(Is), Us), cpp_tc_item(Is, I), cpp_oda_of(I, P, N, Ps), memberchk(param(_, _, _), Ps) ), Os), ( Os == [] -> Vs = Us ; nb_setval('$cpp_oda_done', []), cpp_oda_units(Us, Os, Vs0), nb_getval('$cpp_oda_done', Ds), findall(V, ( member(U, Vs0), ( U = unit(Js) -> cpp_oda_strip(Js, Ds, Ks), V = unit(Ks) ; V = U ) ), Vs) ).
cpp_oda_strip([], _, []).
cpp_oda_strip([I|Is], Ds, [J|Js]) :- ( cpp_tc_block(I, H, Bs) -> cpp_oda_strip(Bs, Ds, Cs), H =.. HL, append(HL, [Cs], IL), J =.. IL
    ; cpp_oda_of(I, P, N, Ps), member(D, Ds), D =@= o(P, N, Ps) -> findall(param(T, X), ( member(Q, Ps), arg(1, Q, T), arg(2, Q, X) ), Ps1), ( I = function(L, S, R, F, _, V, B) -> J = function(L, S, R, F, Ps1, V, B) ; I = ctor_def(L, C, Q1, _, In, B), J = ctor_def(L, C, Q1, Ps1, In, B) ) ; J = I ), cpp_oda_strip(Is, Ds, Js).
cpp_oda_of(function(_, _, _, scoped(P, N), Ps, _, _), P, N, Ps) :- is_list(P), is_list(Ps).
cpp_oda_of(ctor_def(_, C, _, Ps, _, _), P, '$ctor', Ps) :- is_list(Ps), ( atom(C) -> P = [C] ; C = scoped(P0, N), is_list(P0) -> append(P0, [N], P) ).
cpp_oda_units([], _, []).
cpp_oda_units([U|Us], Os, [V|Vs]) :- ( U = unit(Is) -> cpp_oda_items(Is, [], Os, Js), V = unit(Js) ; V = U ), cpp_oda_units(Us, Os, Vs).
cpp_oda_items([], _, _, []).
cpp_oda_items([I|Is], P, Os, [J|Js]) :- ( cpp_tc_block(I, H, Bs) -> ( H = namespace(_, N), atom(N), N \== anon -> append(P, [N], P1) ; P1 = P ), cpp_oda_items(Bs, P1, Os, Cs), H =.. HL, append(HL, [Cs], IL), J =.. IL
    ; I = declare(L, base(Q, [class(K, A, Ss, Ms)])), atom(A), is_list(Ms), append(P, [A], PA), member(o(PO, _, _), Os), append(_, PO, PA) -> nb_setval('$cpp_oda_ms', Ss-Ms), cpp_oda_members(Ms, PA, Os, Ns), J = declare(L, base(Q, [class(K, A, Ss, Ns)])) ; J = I ), cpp_oda_items(Is, P, Os, Js).
cpp_oda_members([], _, _, []).
cpp_oda_members([M|Ms], P, Os, [N|Ns]) :- ( ( M = method(L, Q, R, F, Ps0, V, none), N = method(L, Q, R, F, Ps, V, none) ; M = ctor(L, Q, Ps0, I, none), N = ctor(L, Q, Ps, I, none), F = '$ctor' ), member(o(PO, F0, Ps1), Os), F0 == F, append(_, PO, P), cpp_oda_params(Ps0, Ps1, Ps), \+ ( member(param(_, _, D1), Ps1), cpp_oda_wrong(D1) ) -> nb_getval('$cpp_oda_done', Ds), nb_setval('$cpp_oda_done', [o(PO, F0, Ps1)|Ds]) ; N = M ), cpp_oda_members(Ms, P, Os, Ns).
%% ... a default whose name is a non-static data member of the class or is nowhere in the program stays at the definition, whose line its error says (1.6.219)
cpp_oda_wrong(D) :- nb_getval('$cpp_oda_ms', Ss-Ms), cpp_rc_free_names(D, Ns, []), member(N, Ns), atom(N), ( member(member(T, N, _), Ms), \+ cpp_static_type(T, _) -> true ; Ss == [], dr_tok_undeclared(N), \+ ( ck_sub_term(X, Ms), X == N ) ), !.
cpp_oda_params([], [], []).
cpp_oda_params([A|As], [B|Bs], [C|Cs]) :- arg(1, A, T0), arg(1, B, T1), T0 =@= T1, arg(2, A, N), ( B = param(_, _, D) -> A = param(_, _), C = param(T0, N, D) ; C = A ), cpp_oda_params(As, Bs, Cs).   % (none where the class has one there already, `redefinition of default argument')
%% A FRIEND DECLARED ONLY IN ITS CLASS IS A FUNCTION OF THE CLASS'S NAMESPACE (1.6.148; [class.friend]/7, [namespace.memdef]/3): `struct H {
%% friend int peek(const H &); };' declares `peek', which a call finds by its argument; the friend was split out of the class and
%% nothing declared it, so a unit that only declares it called no function (clang++'s `_Z4peekRK1H' of another unit) and a call
%% before the definition was refused. The friend is declared after its class, at the class's namespace, as the program would write
%% it there; one whose types name the class's own member types, one with a requires-clause, a friend template and a class
%% template's friend stay as they were
cpp_friend_decls([], []).
cpp_friend_decls([unit(Is)|Us], [unit(Js)|Vs]) :- !, cpp_fd_items(Is, Js), cpp_friend_decls(Us, Vs).
cpp_friend_decls([U|Us], [U|Vs]) :- cpp_friend_decls(Us, Vs).
cpp_fd_items([], []).
cpp_fd_items([namespace(L, N, Js0)|Is], [namespace(L, N, Js)|Os]) :- is_list(Js0), !, cpp_fd_items(Js0, Js), cpp_fd_items(Is, Os).
cpp_fd_items([include(A, B, file(F, raw, unit(Js0)))|Is], [include(A, B, file(F, raw, unit(Js)))|Os]) :- is_list(Js0), !, cpp_fd_items(Js0, Js), cpp_fd_items(Is, Os).
cpp_fd_items([I|Is], [I|Os]) :- I = declare(_, base(_, [class(_, C, _, Ms)])), atom(C), is_list(Ms), !, findall(D, cpp_fd_decl(Ms, D), Ds), append(Ds, Os1, Os), cpp_fd_items(Is, Os1).
cpp_fd_items([I|Is], [I|Os]) :- cpp_fd_items(Is, Os).
cpp_fd_decl(Ms, declaration(L, none, R, [var(N, fn(R, Ps, V), none)])) :- findall(X, ( member(M, Ms), cpp_fd_member_name(M, X) ), Xs),
    member(friend(_, Fs), Ms), is_list(Fs), member(method(L, Qs, R, N, Ps, V, none), Fs), is_list(Ps), \+ memberchk(requires(_), Qs),
    ( atom(N) -> true ; N = operator(Op), \+ cpp_alloc_op(Op), \+ Op = conv(_), \+ Op = literal(_) ),
    \+ ( member(X, Xs), cpp_fd_names(R-Ps, X) ).
cpp_fd_member_name(nested(base(_, [S])), X) :- cpp_nested_type_name(S, X).
cpp_fd_member_name(typedef(_, Vs), X) :- member(var(X, _, _), Vs), atom(X).
cpp_fd_member_name(template(_, _, M), X) :- cpp_fd_member_name(M, X).
cpp_fd_names(T, X) :- compound(T), ( T = typedef(X) -> true ; T =.. [_|As], member(A, As), cpp_fd_names(A, X) ), !.

%% ---- items ----------------------------------------------------------------------
cpp_items([], []).
cpp_items([I|Is], Out) :- ( compound(I), arg(1, I, IL), integer(IL) -> nb_setval('$cpp_item_line', IL) ; nb_setval('$cpp_item_line', 0) ), cpp_late_now, cpp_late_enums, cpp_rc_item(I, Js), append(Js, Out1, Out), cpp_items(Is, Out1).   % the item's line, a closure's where no statement is walked (1.6.56, cpp_closure_line/1)
%% a class: the struct, the statics, then its members as functions
%% A FILE'S FUNCTION THAT A LIBRARY HEADER'S USING-DECLARATION NAMES ALREADY (1.6.196; [namespace.udecl]/14, clang's err_using_decl_conflict_reverse):
%% libc++'s <math.h> writes `using std::__math::sqrt;' at file scope, so `float sqrt(float x) { ... }' of the program after <cmath> is
%% `declaration conflicts with target of using declaration already in scope', and `long double abs(long double)' after <cstdlib>, whose
%% <stdlib.h> has abs's alone; each built. The library's overload of the same parameters, no template and none under `enable_if' (isinf's and isnan's of a double), whose
%% header is in force where the C library's sqrt, or its abs, was read ('$cpp_hdr_ast_ns'/2's `c')
cpp_item(declare(L, base(_, [S])), _) :- cpp_ice_record(S, C, Ms), ( catch('$cpp_inst'(C, _), _, fail) -> cpp_ice_members(inst, L, Ms) ; cpp_ice_members(plain, L, Ms) ), fail.   % (1.6.218)
cpp_item(I, _) :- cpp_file_fn(I, L, N, Ps), cpp_math_target(N, Ps, TL), !, ( cpp_header_c_name(sqrt) -> H = 'math.h' ; H = 'stdlib.h' ), nb_setval('$ir_fail_note', math_using(N, TL, H)), cpp_refuse(L, using_conflict).
cpp_item(declaration(L, _, _, Vs), _) :- nb_getval('$cpp_in_lib', no), ccl_std_at_least(20), integer(L), is_list(Vs),   % C++20'S VOLATILE PARAMETER AND RESULT OF A PROTOTYPE (1.6.183;
    ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', L),   % a definition's are the lowering's, ir_vol_sig_warn/2)
    forall(( member(var(N, fn(Ret, Ps, _), _), Vs), atom(N), is_list(Ps) ), ( forall(( member(P, Ps), ( P = param(T, PN) ; P = param(T, PN, _) ), PN \== this, ir_vol_top(T, A) ), cpp_warn(vol_param(A))), ( ir_vol_top(Ret, A) -> cpp_warn(vol_ret(A)) ; true ) )),
    nb_setval('$cpp_line', L0), fail.
cpp_item(declare(L, base(_, [S])), _) :- cpp_member_enums_check(L, S), fail.   % a class's enumerator that is no constant (1.6.218)
cpp_item(declare(_, base(_, [S])), []) :- compound(S), nb_getval('$cpp_in_lib', no), cpp_qd_split(S, Qs, T, _), Qs = [_|_], atom(T), catch(cpp_scope_class(Qs, C), _, fail), atomic_list_concat([C, '.', T], Name), catch('$cpp_nested'(Name, _, _, _, _), _, fail), !.   % one made where it was registered (1.6.283, cpp_nested_def/3)
cpp_item(declare(L, base(Q, [class(K, C0, Bs, Ms)])), Items) :- ( cpp_class_item_name(C0, C) -> true ; C = C0 ), '$cpp_friends'(C, Fs), Fs \== [], !,   % the program's hidden friends, emitted with their class
    retract('$cpp_friends'(C, Fs)), assertz('$cpp_friends'(C, [])),
    cpp_item(declare(L, base(Q, [class(K, C0, Bs, Ms)])), Items0),
    (   nb_current('$cpp_reg_open', [_|_]), catch('$cpp_inst'(C, _), _, fail) -> assertz('$cpp_friends_wait'(C, Fs)), Items = Items0   % an instance's that a class being registered asked for (cpp_registering/2)
    ;   cpp_in_class(C, cpp_friends_items(C, Fs, FItems)), cpp_note_inline_defs(FItems), append(Items0, FItems, Items) ).   % their bodies walked in the class (0.115)
cpp_item(declare(L, base(Q, [class(Kc, C0, Bs0, Ms0)])), Items) :- !, cpp_unknown_members_check(L, Ms0), cpp_incomplete_members_check(L, C0, Ms0), cpp_abstract_members_check(L, C0, Ms0), ( cpp_class_item_name(C0, C9) -> true ; C9 = C0 ), cpp_member_enums_deferred(L, C9, Ms0), cpp_bases_check(L, Kc, C0, Bs0), cpp_member_specs_check(L, C0, Bs0, Ms0), cpp_members_defaults_check(C0, Ms0), cpp_defaulted_check(C0), cpp_ref_default_members_check(L, Ms0), ( cpp_class_item_name(C0, C) -> true ; C = C0 ), cpp_late_bounds(C),   % ... each member's bound that waited for the functions before the class (1.6.214)
    ( cpp_class(C, cls(Base, Data, Ms, Statics, Defaults, Slots)) -> true ; cpp_trace(item_no_class(C)), fail ),
    cpp_base_layout(C, Base, Data, Data1), cpp_class_words(L, Kc, C, Ms0), cpp_dmi_note(C, Base, Data, Ms0, Defaults),
    (   cpp_is_lazy(C) -> Fns0 = []                                                                  % a LAZY class's statics come as they are named (cpp_use_static, 0.112)
    ;   cpp_statics_wait(L, C, Statics) -> Fns0 = []
    ;   cpp_statics_waited(C), cpp_in_class(C, cpp_static_decls(L, C, Statics, Fns0)) -> true ; cpp_trace(item_statics(C)), fail ),   % IN ITS CLASS: a static's type is written in the class's own words, `static constexpr const type __max'
    ( cpp_is_lazy(C), Slots == [] -> Fns1 = []
    ; cpp_is_lazy(C), cpp_slots_wait(C, Base, Defaults, Slots, Ms) -> Fns1 = []
    ; cpp_is_lazy(C) -> ( cpp_slot_fns(C, Base, Defaults, Slots, Ms, Fns1) -> true ; cpp_trace(item_member_fns(C)), fail )   % a lazy POLYMORPHIC class emits what its table names -- its own slot implementations -- and nothing else
    ; cpp_in_class(C, cpp_member_fns(Ms, C, Base, Defaults, Fns1)) -> true ; cpp_trace(item_member_fns(C)), fail ),   % a lazy class's members come as they are used
    ( ( cpp_early_inst(C) ; cpp_impl_enclosed(ctor, L, C, Base, Defaults) ; \+ cpp_implicit_ctor_needed(C) ; cpp_impl_waits(ctor, L, C, Base, Defaults) ; cpp_impl_left(ctor, L, C, Base, Defaults, Fns2) ) -> ( var(Fns2) -> Fns2 = [] ; true ) ; cpp_in_class(C, cpp_inst_dctor(L, C, Base, Defaults, Fns2)) -> cpp_mangle(C, C, [], ICName), cpp_instance_note(ICName, C), assertz('$cpp_implicit_ctor'(ICName)) ; cpp_trace(item_implicit_ctor(C)), fail ),   % ... and the implicit one is NOTED where the class emits it, so a later naming does not emit it again (cpp_use_member takes a written `C()' of a lazy class by the same name: two identical definitions, which LLVM refuses)
    ( ( cpp_early_inst(C) ; cpp_impl_enclosed(dtor, L, C, Base, Defaults) ; \+ cpp_implicit_dtor_needed(C) ; cpp_impl_waits(dtor, L, C, Base, Defaults) ; cpp_impl_left(dtor, L, C, Base, Defaults, Fns3) ) -> ( var(Fns3) -> Fns3 = [] ; true ) ; cpp_in_class(C, cpp_implicit_dtor(L, C, Fns3)) -> cpp_nx_note_dtor(C, Fns3) ; cpp_trace(item_implicit_dtor(C)), fail ),   % BOTH IMPLICIT MEMBERS ARE MADE IN THE CLASS (0.113), as its written members are: a default member initializer is written in the class's words ([class.mem]/7, a complete-class context), and libc++'s view sentinels write `sentinel_t<_Base> __end_ = sentinel_t<_Base>();' over their own alias `_Base' -- made outside, the implicit constructor named nothing and the instance was not emitted. `sentbase.cpp'.
    ( cpp_is_lazy(C) -> true ; cpp_note_inline_defs(Fns1), cpp_note_inline_defs(Fns2), cpp_note_inline_defs(Fns3) ),   % defined in the class: inline ([dcl.inline]/4; 1.6.156)
    append(Fns0, Fns1, Fns01), append(Fns01, Fns2, Fns012), append(Fns012, Fns3, FnsA),
    cpp_own_fns(FnsA),   % a class's methods, where the constexpr evaluator finds them: `q.sum()' over a constant q (0.98)
    cpp_align_tag(C, Ms, Data1, Data20), cpp_pod_mark(C, Data20, Data2),   % the `$nonpod' mark rides with the struct (0.135): the passes note the tags again from the items
    ( '$cpp_union'(C) -> Spec = union(C, [union_tag|Data2]) ; Spec = struct(C, Data2) ),   % a union-class shares its members' storage, and its tag says so wherever it is noted from (ccl_is_union_tag)
    ( cpp_nv_form(C, Data2, NVData) -> cpp_nv_tag(C, NV), Fns = [declare(L, base([], [struct(NV, NVData)]))|FnsA] ; Fns = FnsA ),   % the base-subobject form beside the class (0.110), a holder's too (0.163)
    (   Slots == [], \+ cpp_has_table(C) -> Items = [declare(L, base(Q, [Spec]))|Fns]   % a class with no slot has a table still where it holds a virtual base (0.160): the base's offset, the offset to top, the type_info
    ;   cpp_vt_struct(L, C, Slots, VtDecl), cpp_vtable(L, C, Slots, Tables00), nb_getval('$cpp_pthunks', PTh), append(PTh, Tables00, Tables0), cpp_secondary_tables(L, C, Secs0), cpp_ctor_tables(L, C, CTs), append(Secs0, CTs, Secs), append(Tables0, Secs, Tables),
        cpp_own_fns(Tables),   % ... and the functions its tables name, its deleting destructor and its thunks, where a virtual call in a constant evaluation finds them (0.257)
        Items = [VtDecl, declare(L, base(Q, [Spec]))|Fns1x], append(Fns, Tables, Fns1x) ).
%% A FREE FUNCTION'S CONDITIONAL NOEXCEPT (0.199; [except.spec]/2): `nxif(E, Sto)' in its storage slot (the reader's
%% ccl_nx_sto/3) is taken off where the function is emitted, and E goes to the emission's own clause below through
%% '$cpp_nx_def', which that clause reads first (its terminate guard, cpp_fn_nx_guarded/4); the emitted function's name keeps
%% E for the operator `noexcept' ('$cpp_nxdef', evaluated where it is asked, cpp_nx_named_value/2)
cpp_item(function(L, nxif(E, Sto), Ret, N, Ps, V, Body), Out) :- !, ( cpp_class_ctx(Cx0) -> Cx = Cx0 ; Cx = none ),
    ccl_global('$cpp_nx_def', D0, none), nb_setval('$cpp_nx_def', def(Cx, E)),
    (   catch(cpp_item(function(L, Sto, Ret, N, Ps, V, Body), Out), X, ( nb_setval('$cpp_nx_def', D0), throw(X) )) -> nb_setval('$cpp_nx_def', D0)
    ;   nb_setval('$cpp_nx_def', D0), fail ),
    ( Out = [function(_, _, _, Name, Ps1, _, _)|_], atom(Name) -> assertz('$cpp_nxdef'(Name, Cx, E, Ps1)) ; true ).
%% a declaration of SEVERAL declarators, one of them a class's member defined out of its class (`int Tag::made = 0, Tag::gone = 0;'), is one item per declarator
%% AN EXPLICIT SPECIALIZATION'S DEFINITION IS ITS UNIT'S, FOR EVERY OTHER ([temp.expl.spec]/12; 1.6.214): a member of a class template's
%% instance, `template <> int N<int>::id() { ... }' and `int V<int>::a() { ... }', its static data member and a function template's
%% `template <> int f<int>(int) { ... }' -- made whether the unit uses it or not, an external definition as clang++'s, `inline' alone
%% linkonce (cpp_strong_note/2, ir_odr_link/2): each was the unit's own where it was used and nothing where it was not
cpp_item(template(_, [], I0), Out) :- I0 = template(_, _, _), nb_getval('$cpp_in_lib', no), cpp_deep_fulls(I0, I), cpp_deep_path(I, Pth), append(Fr, [X], Pth), append(_, [tmpl(_, _)], Fr), X = tmpl(_, _), !, arg(1, I, L),   % ... two templates deep and more (1.6.285, cpp_deep_item/8)
    (   cpp_mfspec_scoped(I, _, M, Args, method(_, Qs, Ret, _, Ps, V, Body)), Args \== none -> ( Body == none -> Out = [] ; cpp_spec_here(cpp_at_line(L, cpp_inst_own(( cpp_type(base([], [typedef(scoped(Fr, X))]), T), cpp_class_of_type(T, C), cpp_mfspec_def(L, C, none, M, Args, Qs, Ret, Ps, V) ))), Out) )
    ;   cpp_deep_member(I, Member) -> cpp_spec_here(cpp_at_line(L, cpp_inst_own(cpp_spec_member_def(L, scoped(Fr, X), Member))), Out)
    ;   Out = [] ).
cpp_item(I, Out) :- nb_getval('$cpp_in_lib', no), ( I = template(_, [], I1) -> true ; I1 = I ), compound(I1), cpp_spec_member(I1, C, Pat, Member), \+ cpp_mfspec_item(I1, _, _, _, _, _), !, arg(1, I1, L), cpp_spec_here(cpp_at_line(L, cpp_inst_own(cpp_spec_member_def(L, tmpl(C, Pat), Member))), Out).
cpp_item(template(_, [], I), Out) :- nb_getval('$cpp_in_lib', no), cpp_mfspec_item(I, C, Pat, M, Args, method(L, Qs, Ret, _, Ps, V, Body)), Body \== none, !, cpp_spec_here(cpp_at_line(L, cpp_inst_own(cpp_mfspec_def(L, C, Pat, M, Args, Qs, Ret, Ps, V))), Out).
cpp_item(template(_, [], function(L, Sto, Ret, N, Ps, V, Body)), Out) :- nb_getval('$cpp_in_lib', no), ( atom(N) -> F = N ; N = tmpl(F, _), atom(F) ), Body = block(_), '$cpp_tmpl'(F, _, _), !, cpp_spec_here(cpp_at_line(L, cpp_inst_own(cpp_fspec_def(L, Sto, N, Ret, Ps, V))), Out).
%% A MEMBER DEFINED OUT OF ITS CLASS BY A QUALIFIED NAME OF SEVERAL SEGMENTS (0.166; [class.mfct]/2, [namespace.memdef]/2):
%% `int n::C::m() {...}' of a class in a namespace, `int Outer::Inner::f() {...}' of a nested class, `int n::C::count = 3;'
%% -- its class found through the whole path, as a qualified type's is (cpp_scope_class/2), and the item taken as the
%% one-segment definition below. Only `C::m' was taken: the others reached the lowering, `member_of_class(scoped([n, 'C'], m))'.
cpp_item(I0, Out) :- cpp_ool_default(I0, I), !, cpp_item(I, Out).   % `N::N() = default;' (1.6.214)
cpp_item(function(L, Sto, Ret, scoped(Path, M), Ps, V, Body), Out) :- cpp_member_path_class(Path, C), !, cpp_item(function(L, Sto, Ret, scoped([C], M), Ps, V, Body), Out).
cpp_item(function(L, _, _, Nd, Ps, _, _), _) :- nb_getval('$cpp_in_lib', no), is_list(Ps), member(param(_, _, D), Ps), nonvar(D), D \== none, \+ ( atom(Nd), catch('$cpp_inst_at'(Nd, _, _), _, fail) ), cpp_at_line(L, cpp_param_default_refs(Ps)), fail.   % a reference parameter's default argument (1.6.133, cpp_param_default_refs/1)
cpp_item(declaration(L, _, _, Vs), _) :- nb_getval('$cpp_in_lib', no), is_list(Vs), member(var(_, FT, _), Vs), nonvar(FT), FT = fn(_, Ps, _), is_list(Ps), member(param(_, _, D), Ps), nonvar(D), D \== none, cpp_at_line(L, cpp_param_default_refs(Ps)), fail.   % ... and a declaration's
cpp_item(declaration(L, _, B, _), _) :- nb_getval('$cpp_in_lib', no), cpp_decl_record_members(B, Ms), cpp_decl_record_checks(L, Ms), fail.   % A RECORD DEFINED IN AN OBJECT'S DECLARATION, ITS MEMBERS ASKED (1.6.92, cpp_decl_record_members/2); then the declaration's own road
cpp_item(declaration(L, Sto, _, Vs), _) :- cpp_fn_array_decl(L, Sto, Vs), fail.
cpp_item(declaration(L, Sto, _, Vs), _) :- nb_getval('$cpp_in_lib', no), is_list(Vs), member(var(_, T, _), Vs), nonvar(T), T = arr(_, _), cpp_abstract_decl_check(L, Sto, Vs), fail.   % an array of an abstract class, before its elements are made (1.6.214): `allocating an object of abstract class type'
cpp_item(declaration(L, Sto, B, [var(N, HT, '$bind_obj'(E, Qs))]), Out) :- !, cpp_at_line(L, cpp_file_bind_obj(none, HT, E, Qs, HT1, E1)), ( HT1 = arr(_, _) -> ccl_gdeclare([N-HT1]) ; true ), cpp_item(declaration(L, Sto, B, [var(N, HT1, E1)]), Out).   % a structured binding's hidden object at namespace scope (1.6.214)
cpp_item(declaration(L, _, _, [var(N, _, '$bind_at'(id(O), _, _, _))]), ['$refused'(L, K)]) :- cpp_rc_on, ( nb_getval('$cpp_poison', Ps), memberchk(O, Ps) -> true ; \+ ( catch(ccl_gdeclared(O, T), _, fail), T \== unknown, \+ cpp_has_auto(T) ) ), !, ccl_gdeclare([N-base([], [int])]), cpp_rc_poison([N]), cpp_rc_err(silent, [N], K).   % (its hidden object refused: the name's uses say nothing)
cpp_item(declaration(L, Sto, B, [var(N, VT, '$bind_at'(O, I, Ns, Qs))]), Out) :- B = base(BQ, _), memberchk(constexpr, BQ), !, cpp_at_line(L, cpp_file_binding(L, O, I, Ns, Qs, _, E, _)), cpp_item(declaration(L, Sto, B, [var(N, VT, E)]), Out).   % C++26's (1.6.287)
cpp_item(declaration(L, Sto, B, [var(N, _, '$bind_at'(O, I, Ns, Qs))]), Out) :- !, cpp_at_line(L, cpp_file_binding(L, O, I, Ns, Qs, VT, E, RT)), ( RT == none -> true ; assertz('$cpp_gbind'(N, RT)) ), cpp_item(declaration(L, Sto, B, [var(N, VT, E)]), Out).
cpp_item(declaration(L, _, _, Vs), _) :- nb_getval('$cpp_in_lib', no), is_list(Vs), member(var(_, RT, I), Vs), nonvar(RT), RT = ref(_, base(Q, [auto])), \+ memberchk(const, Q), nonvar(I), I \== none, I \= init(_), \+ cpp_string_literal(I, _),   % (a string literal is an lvalue) `static auto &x = f();' at namespace scope (1.6.214; [dcl.init.ref]/5): it was built, the reference to a temporary
    cpp_at_line(L, ( catch(( cpp_unevaluated(cpp_expr(none, I, I1)), cpp_arg_type(I1, T), T \== unknown, \+ T = ref(_, _), \+ cpp_lvalue(I1), ir_type_aka(T, S) ), _, fail) -> cpp_refuse_prog(ref_temp_bind('non-const', S, S)) ; fail )).
cpp_item(declaration(L, Sto, B, Vs0), Out) :- nb_getval('$cpp_in_lib', no), cpp_alias_targets(Vs0, Vs), Vs \== Vs0, !, cpp_item(declaration(L, Sto, B, Vs), Out).   % GCC's alias of the program's mangled name (1.6.58, cpp_alias_targets/2)
%% CLASS TEMPLATE ARGUMENT DEDUCTION OF A GLOBAL (1.6.111; [dcl.type.class.deduct]): `Box w{5};', `Box w(5);', `Box w = Box(5);' at
%% namespace scope, as a local's (cpp_decl_pieces/6): the template's name as the type, its arguments deduced from the initializer.
%% Each was `variable has incomplete type 'Box''
cpp_item(declaration(L, Sto, B0, [var(N, base(Q, [typedef(TN0)]), I)|Vs]), Out) :- atom(N), cpp_ctad_name(TN0, TN), \+ cpp_class_l(TN, _), \+ ccl_typedef_of(TN, _),
    cpp_init_args(I, As), ( As \== [] ; I == init([]) ), cpp_ctad_init(TN, I, As, Args), !, cpp_at_line(L, cpp_ctad_ext(TN)),
    ( Vs == [], catch('$cpp_split'(L, N, Vs1), _, fail) -> true ; Vs1 = Vs ), cpp_ctad_one(L, N, TN, Args, Vs1),
    T1 = base(Q, [typedef(tmpl(TN, Args))]), ( B0 = base(Q0, [typedef(TN0)]) -> B1 = base(Q0, [typedef(tmpl(TN, Args))]) ; B1 = B0 ),
    cpp_item(declaration(L, Sto, B1, [var(N, T1, I)|Vs]), Out).
cpp_item(declaration(L, Sto, B, Vs0), Out) :- member(var(_, _, I0), Vs0), nonvar(I0), cpp_set_one(I0, _, _), nb_setval('$cpp_line', L), cpp_set_vars(Vs0, Vs), !, cpp_item(declaration(L, Sto, B, Vs), Out).   % `FP p{g};', `int (&r)(int) = h;' over an overload set or a function template (1.6.214)
cpp_item(declaration(L, Sto, B, Vs0), Out) :- ( member(var(_, _, init([_])), Vs0) -> true ; member(var(_, _, ctor([_])), Vs0) -> true ), cpp_own_brace_vars(none, Vs0, Vs), !, cpp_item(declaration(L, Sto, B, Vs), Out).   % `B q{p};' (1.6.196)
cpp_item(declaration(L, Sto, B, Vs0), Out) :- cpp_class_casts(Vs0, Vs), !, cpp_item(declaration(L, Sto, B, Vs), Out).   % `S g = (S)C();' of a class that converts is `S g = S(C());' (1.6.294)
cpp_item(declaration(L, Sto, B, Vs0), Out) :- cpp_paren_list_vars(Vs0, Vs), !, cpp_item(declaration(L, Sto, B, Vs), Out).   % `N g({S{9}, 1});' (1.6.196)
cpp_item(declaration(L, Sto, B, [var(N, T0, init(Items))]), Out) :- ( atom(N) -> true ; N = scoped([C9], _), cpp_class_l(C9, _) ), Items = [_|_], cpp_il_written(T0), nb_getval('$cpp_in_lib', no), !, cpp_type(T0, T), cpp_class_of_type(T, C), cpp_at_line(L, cpp_il_array(file, L, B, C, Items, As, Ds)), cpp_item(declaration(L, Sto, B, [var(N, T0, ctor(As))]), Ds1), append(Ds, Ds1, Out).   % `std::initializer_list<int> g = {1, 2};' at file scope (1.6.214, cpp_il_array/7)
cpp_item(declaration(L, _, _, Vs0), _) :- member(var(_, T0, I), Vs0), compound(I), I = init(_), cpp_braces_barred(L, T0, I), !.
cpp_item(declaration(L, _, _, Vs0), _) :- member(var(_, T0, ctor(As)), Vs0), cpp_paren_agg_early(L, T0, As), !.   % ... BELOW C++20 none, `no matching constructor' (1.6.89, cpp_paren_agg_early/3)
cpp_item(declaration(L, Sto, B, Vs0), Out) :- ccl_std_at_least(20), cpp_paren_agg_vars(Vs0, Vs), Vs \== Vs0, !, cpp_item(declaration(L, Sto, B, Vs), Out).   % C++20'S PARENTHESIZED AGGREGATE INITIALIZATION AT NAMESPACE SCOPE (cpp_paren_aggregate/2, 0.197): `P g(1, 2);' reached the lowering as `global_init(ctor([1, 2]))'
cpp_item(declaration(L, Sto, B, Vs0), Out) :- member(var(scoped(Path, _), _, _), Vs0), cpp_member_path_class(Path, _), !,
    findall(V1, ( member(V, Vs0), ( V = var(scoped(P, N), T, I), cpp_member_path_class(P, C) -> V1 = var(scoped([C], N), T, I) ; V1 = V ) ), Vs), cpp_item(declaration(L, Sto, B, Vs), Out).
cpp_item(declaration(L, Sto, B, Vs), Out) :- Vs = [_, _|_], member(var(scoped([C], _), _, _), Vs), cpp_class_l(C, _), !,
    findall(declaration(L, Sto, B, [V]), member(V, Vs), Ds), cpp_items(Ds, Out).
cpp_item(declaration(L, Sto, B, [var(scoped([C], N), T, ctor([X]))]), Out) :- nb_getval('$cpp_in_lib', no), nonvar(X), X \= init(_), catch(ccl_resolve_type(T, ptr(_, _)), _, fail), !, cpp_item(declaration(L, Sto, B, [var(scoped([C], N), T, X)]), Out).   % `int *G::p(&c);' (1.6.294)
cpp_item(declaration(L, _, _, [var(scoped([C], N), T, I0)]), _) :- nb_getval('$cpp_in_lib', no), atom(N), I0 \== none, ( T = ref(_, _) ; T = rref(_, _) ), cpp_class_l(C, _), cpp_at_line(L, cpp_in_class(C, cpp_ref_init_check(T, I0))), fail.   % what its reference binds (1.6.214, as a namespace's object's)
cpp_item(declaration(L, Sto, B, [var(scoped([C], N), T00, I0)]), Out) :- cpp_class_l(C, _), I0 \== none, catch(cpp_in_class(C, cpp_ref_written(T00, T0)), _, fail),   % A STATIC DATA MEMBER THAT IS A REFERENCE THE RUN TIME BINDS (1.6.196, cpp_static_ref/5)
    atomic_list_concat([C, '.', N], Name), cpp_in_class(C, cpp_global_ref_decls(L, C, Sto, B, Name, T0, I0, Out)), !.
cpp_item(declaration(L, Sto, B, [var(scoped([C], N), T0, Init)]), Out) :- cpp_class_l(C, _), nb_getval('$cpp_in_lib', no), Init = init(_), atomic_list_concat([C, '.', N], Name),   % AN ARRAY OF OBJECTS THAT CONSTRUCT IS MADE AS A NAMESPACE'S IS (1.6.214; [dcl.init.aggr]/5): `const S H::u[2] = {8, 9};' was data of no class, LLVM's error
    catch(cpp_in_class(C, ( cpp_type(T0, T1), cpp_size_by_init(T1, Init, T), ( ccl_resolve_type(T, arr(_, _)), cpp_elem_class(T, EC), cpp_has_ctors(EC) -> true ; \+ ( B = base(QB, _), memberchk(constexpr, QB) ), cpp_fill_late(T, Init) ) )), _, fail), !,
    cpp_static_elems(L, Sto, B, C, Name, T, Init, Out).   % the items that the run time makes are walked in the class too (cpp_ginit_put/4)
cpp_item(declaration(L, Sto, B, [var(scoped([C], N), T0, Init)]), [declaration(L, Sto1, B, Vs1)]) :- cpp_class_l(C, _), !, ( nb_getval('$cpp_in_lib', no), integer(L), L > 0 -> nb_setval('$cpp_line', L) ; true ),   % what its object's constructor says stands here (1.6.214)
    ( catch(cpp_in_class(C, cpp_type(T0, T1)), _, fail) -> T = T1 ; T = T0 ), atomic_list_concat([C, '.', N], CN), cpp_array_completed(CN, T),   % ITS TYPE RESOLVED IN ITS CLASS'S SCOPE (0.218; [basic.scope.class]): `std::vector<int> K::all;' reached the lowering as `typedef(scoped([std], tmpl(vector, ...)))', and no constructor ran; `int K::arr[N]' over the class's N was `global_init(arr(id('N'), ...))'; a type it does not resolve goes on as before
    atomic_list_concat([C, '.', N], Name), cpp_at_line(L, cpp_in_class(C, cpp_with_access_scope(C, cpp_static_walk(C, N, T, Init, Init1)))), cpp_static_enum_check(L, T0, Name, T, Init, Init1), cpp_static_fits(L, C, Name, T0, T, Init, Init1), cpp_static_narrows(L, C, T, Init),   % a literal for its enumeration (1.6.121), a list's narrowing (1.6.196)   % the initializer is in the class's scope ([basic.scope.class]): its private statics are the program's to name (0.117)
    nb_setval('$cpp_ctor_av', none), cpp_static_object_init(C, Sto, Name, T, Init, Init1, Init2a), cpp_set_items(Init2a, T, Init2b), cpp_static_def_const(L, C, Sto, B, Name, T, Init2b, Init2),                                    % a class-typed one constructed (0.186)
    cpp_dynamic_scalars(L, C, Sto, B, [var(Name, T, Init)], [var(Name, T, Init2)], Vs1), cpp_global_plain_dtors(Sto, [var(Name, T0, Init)], [var(Name, T, Init1)]), cpp_static_array_dtor(Sto, Name, T0, T),   % one of a class with a destructor that no constructor makes is destroyed at exit, and an array of objects (1.6.172)
    ( Sto == inline -> Sto1 = linkonce ; Sto1 = Sto ).   % an inline one linkonce (0.192); a const one keeps its class's external linkage
%% ... ITS NAMES ARE LOOKED UP IN ITS CLASS ([basic.lookup.unqual]/8 -- the result's after the declarator-id too, [dcl.fct]/1;
%% 1.6.63): its result, its parameters and its body run in the class's context (cpp_in_class/2), as an in-class one does --
%% `int O::h() { N n{1}; }' over O's nested `struct N' was 1.6.60's `variable has incomplete type 'N'', `I i = 3;' over its
%% alias `unknown type name 'I'', and `O::N O::make()' `not lowered yet: typedef(scoped(['O'],'N'))'
cpp_item(function(L, Sto, R, scoped(C, M), Ps, V, B), Out) :- B \== none, cpp_ool_own(path(C), Ps, Ps1), !, cpp_item(function(L, Sto, R, scoped(C, M), Ps1, V, B), Out).   % a parameter's `decltype' over the parameters before it (1.6.214)
cpp_item(ctor_def(L, C0, Qs, Ps, Is, B), Out) :- B \== none, cpp_ool_own(class(C0), Ps, Ps1), !, cpp_item(ctor_def(L, C0, Qs, Ps1, Is, B), Out).
cpp_item(function(L, Sto, R, scoped([C], M), Ps, V, B), Out) :- B \== none, atom(C), cpp_class_l(C, _), cpp_ool_written(C, method(M), Ps, Ps1), !, cpp_item(function(L, Sto, R, scoped([C], M), Ps1, V, B), Out).
cpp_item(I, []) :- ( I = ctor_def(_, C, _, _, _, _) ; I = dtor_def(_, C, _, _) ), atom(C), nb_getval('$cpp_in_lib', no), \+ catch(cpp_class_l(C, _), _, fail), catch(ccl_tag(C, _), _, fail), !.   % one of a plain struct, which declares none: the read's word (1.6.214, ccl_ool_implicit/4)
cpp_item(ctor_def(L, C0, Qs, Ps, Is, B), Out) :- B \== none, catch(cpp_class_item_name(C0, C), _, fail), cpp_class_l(C, _), cpp_ool_written(C, ctor, Ps, Ps1), !, cpp_item(ctor_def(L, C0, Qs, Ps1, Is, B), Out).
%% ... ONE WITH AN EXPLICIT OBJECT PARAMETER (1.6.281; [dcl.fct]/6), whose body has no `this': `int W::g(this W s) { ... }' was `not lowered yet: type(this(...))'. No function of no class has one
cpp_item(function(L, Sto, Ret0, scoped([C], M), [param(this(T), N)|Ps], V, Body), Fs) :- cpp_class_l(C, _), !,
    cpp_sto_quals(Sto, Qs, _), cpp_in_class(C, cpp_member_fns([method(L, [explicit_this(N, T)|Qs], Ret0, M, Ps, V, Body)], C, none, [], Fs)), cpp_own_fns(Fs).
cpp_item(function(L, _, _, N, Ps, _, _), _) :- ( atom(N) ; N = operator(_) ), is_list(Ps), member(P, Ps), nonvar(P), arg(1, P, T), nonvar(T), T = this(_), !, cpp_refuse(L, fault(['an explicit object parameter cannot appear in a non-member function'])).
cpp_item(function(L, Sto, Ret0, scoped([C], M), Ps, V, Body), [function(L, Sto0, Ret, Name, [param(ThisT, this)|Ps1], V, Body1)|Extra]) :- cpp_class_l(C, _), !,
    cpp_sto_quals(Sto, Qs1, Sto0), cpp_member_va_quals(C, M, Ps, V, Qs1, Qs),
    cpp_pf_decl_quals(C, M, Ps, Qs, FQs0), ( cpp_sto_word(Sto, inline) -> FQs = FQs0 ; FQs = [out_of_line|FQs0] ),   % defined out of its class and not inline: its closures are clang's `$_N' (0.236)
    cpp_in_class(C, ( cpp_mangle_q(C, M, Qs, Ps, Name), cpp_plain_params(Ps, Ps1), cpp_this_type(C, Qs, ThisT), cpp_lorder(fsig(member, C, M, Ret0, Ps, V, FQs, none), Body),
        cpp_with_fsig(fsig(member, C, M, Ret0, Ps, V, FQs, none), cpp_method_ret(C, Ret0, [param(ThisT, this)|Ps1], Body, Ret)),
        ( cpp_auto_result(Ret0) -> ccl_declare(Name, fn(Ret, [param(ThisT, this)|Ps1], V)) ; true ),
        cpp_with_fsig(fsig(member, C, M, Ret, Ps, V, FQs, none), cpp_method_body(C, Ret, [param(ThisT, this)|Ps1], Body, Body1)) )),
    cpp_own_fns([function(L, Sto0, Ret, Name, [param(ThisT, this)|Ps1], V, Body1)]), cpp_note_nce_free(L, M, Ps, Name), cpp_note_fnword(C, M, Name),
    cpp_static_va_clone(C, M, Qs, function(L, Sto0, Ret, Name, [param(ThisT, this)|Ps1], V, Body1), Extra).
cpp_item(ctor_def(L, C0, Qs0, Ps, Inits, Body), Out) :- Body \== none, catch(cpp_class_item_name(C0, C), _, fail), cpp_class(C, cls(B, _, _, _, Ds, _)), !,   % A CONSTRUCTOR DEFINED OUT OF ITS CLASS (0.133): `P::P() { v = 3; }', `P::P(int k) : v(k) {}', `Outer::Inner::Inner()' -- the catch-all clause passed the item through raw, the lowering made nothing of it, and every call named `P.P.0', defined nowhere (a link error; no fixture had one). Built as an in-class one is (cpp_ctor_fn: the bases, the table pointer, the member initializers, the body), its declaration in the class a declaration
    cpp_take_pattern(Qs0, _, Qs),
    cpp_in_class(C, ( cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F), cpp_nv_twin(C, F, cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F2), F2, Out, Out1), cpp_vbv_twin(C, F, cpp_ctor_fn(L, C, B, Ds, Ps, Inits, Body, F3), F3, Out1, []) )), cpp_own_fns(Out),   % in its class's names, as a member function defined out of it (1.6.63)
    ( F = function(_, _, _, CName, _, _, _) -> cpp_note_consteval(C, Qs, CName), cpp_note_nce(C, Qs, Body, CName), cpp_note_fnword(C, ctor, CName) ; true ).
cpp_item(dtor_def(L, C0, _, Body), Out) :- ( catch(cpp_class_item_name(C0, C), _, fail) -> true ; C = C0 ), !,   % a nested class's by its dotted name too (0.133)
    cpp_in_class(C, ( cpp_dtor_fn(L, C, Body, F), cpp_nv_twin(C, F, cpp_dtor_fn(L, C, Body, F2), F2, Out, []) )), cpp_own_fns(Out).   % in its class's names (1.6.63), and its base variant beside it, as a constructor's (1.6.151): `XD::~XD() {}' over a virtual base had no D2
cpp_item(function(_, _, _, operator(_), Ps, _, _), []) :- nb_getval('$cpp_in_lib', no), cpp_auto_params(Ps, 0, _, TPs), TPs \== [], !.   % ... and an operator's (1.6.284)
cpp_item(function(L, Sto, Ret0, operator(Op), Ps, V, Body), [function(L, Sto, Ret, Name, Ps1, V, Body1)]) :- !,   % the result type resolved, as a plain function's is: a program's friend inserter returns `std::ostream &'
    cpp_nx_def_take(_), cpp_free_operator(Op, Ps, N0), cpp_fn_name(N0, Ps, yes, Name), cpp_plain_params(Ps, Ps1),
    ( cpp_auto_result(Ret0) -> cpp_fsig_marks(Sto, operator(Op), FMs0), cpp_with_fsig(fsig(free, none, operator(Op), Ret0, Ps, V, FMs0, none), cpp_with_fn(operator(Op), cpp_fn_auto_ret(Ret0, Ps1, Body, Ret))), ccl_declare(Name, fn(Ret, Ps1, V)) ; cpp_decltype_ret(Ret0, Ps, Ret) -> ccl_declare(Name, fn(Ret, Ps1, V)) ; cpp_type_or_self(Ret0, Ret), cpp_declare_resolved(Name, Ret0, Ret, Ps1, V) ),   % an `auto' operator DEDUCES, as a plain function does (0.113): `friend auto operator<=>(...)'
    cpp_fsig_marks(Sto, operator(Op), FMs), cpp_lorder(fsig(free, none, operator(Op), Ret0, Ps, V, FMs, none), Body),   % (its result deduced in its own name, as a plain function's: 1.6.287, a class of its body was two)
    cpp_with_fsig(fsig(free, none, operator(Op), Ret0, Ps, V, FMs, none), cpp_with_fn(operator(Op), cpp_method_body(none, Ret, Ps1, Body, Body1))),
    cpp_own_fns([function(L, Sto, Ret, Name, Ps1, V, Body1)]), cpp_note_nce_free(L, operator(Op), Ps, Name), cpp_note_fnword(none, operator(Op), Name).
cpp_item(function(_, _, _, N, Ps, _, _), []) :- atom(N), cpp_auto_params(Ps, 0, _, TPs), TPs \== [], !.   % an abbreviated template: instantiated on use
cpp_item(declaration(_, _, _, [var(N, fn(_, Ps, _), _)]), []) :- atom(N), nb_getval('$cpp_in_lib', no), is_list(Ps), cpp_auto_params(Ps, 0, _, TPs), TPs \== [], !.
cpp_item(function(L, Sto, Ret0, N, Ps, V, Body), [function(L, Sto, Ret, Name, Ps1, V, Body1)]) :- !, cpp_free_specs_check(L, Sto), cpp_bef_sig(L, Ret0, Ps), cpp_abstract_params_check(L, Ps, Body), cpp_unknown_decl_check(L, [var(N, fn(Ret0, Ps, V), none)]), cpp_default_arg_check(L, Ps),
    cpp_nx_def_take(NxD),                                                                          % its conditional noexcept (0.199), from the clause above
    cpp_fn_body_mark(Body, D), cpp_fn_name_va(N, Ps, V, D, Name),                                  % an overloaded name's definition carries its parameters' keys, and an ellipsis's (1.6.38)
    cpp_fsig_marks(Sto, N, FMs), cpp_fsig_own(N, fsig(free, none, N, Ret0, Ps, V, FMs, none), Sig), cpp_lorder(Sig, Body),   % what its own name says (0.166): an instance's, its pattern's; inline, static, C's linkage for its local names (0.236)
    %% ... the result deduced in the function's own name, by which a class that names it a friend knows it (1.6.214): `friend auto cmp(Q a, Q b) { return a.v_ < b.v_ ? 1 : 0; }' was refused with no word
    cpp_plain_params(Ps, Ps1), ( cpp_auto_result(Ret0) -> cpp_with_fsig(Sig, cpp_with_fn(N, cpp_fn_auto_ret(Ret0, Ps1, Body, Ret))), cpp_ret_constrained(L, Ret0, Ret), ccl_declare(Name, fn(Ret, Ps1, V)) ; cpp_decltype_ret(Ret0, Ps, Ret) -> ccl_declare(Name, fn(Ret, Ps1, V)) ; cpp_type(Ret0, Ret9), cpp_unconsteval(Ret9, Ret), cpp_declare_resolved(Name, Ret0, Ret, Ps1, V) ),   % C++14: auto f(...): the first return's type -- DECLARED under the deduced type (0.100): the table held the raw `auto', so `auto f = make(3)' in a later function typed the call as `auto' and asked again without end; [dcl.spec.auto]: such a function is defined before its type is used, so the item order serves
    ( cpp_fn_nx_guarded(NxD, N, Ps1, Body) -> cpp_nx_wrap(L, Body, BodyG) ; BodyG = Body ), cpp_with_fsig(Sig, cpp_with_fn(N, cpp_method_body(none, Ret, Ps1, BodyG, Body1))),   % the function's own name is what a friend declaration names (0.117)
    cpp_nx_note_fn(NxD, N, Name, Ps1),   % noexcept: its calls are plain (0.232)
    ( ( cpp_cx_fn(N) ; '$cpp_inline_decl'(N, _), catch(cpp_params_key(Ps, KP), _, fail), '$cpp_inline_decl'(N, KP) ) -> cpp_note_inline_defs([function(L, Sto, Ret, Name, Ps1, V, Body1)]) ; true ),   % a constexpr function is inline ([dcl.constexpr]/1; 1.6.156), the reader's set of the names declared so (ccl_note_cxfn/2), of one definition
    assertz('$cpp_ownfn'(Name, function(L, Sto, Ret, Name, Ps1, V, Body1))), cpp_ask_anew,   % THE PROGRAM'S OWN FUNCTION, DESUGARED, where a constant fold can find it (0.95): `constexpr int N = twice(21);' at file scope
    ( Ret0 = base(Q0, _), memberchk(consteval, Q0) -> assertz('$cpp_consteval'(Name)) ; true ), cpp_note_nce_free(L, N, Ps, Name), cpp_note_fnword(none, N, Name).   % C++20's IMMEDIATE FUNCTION: every call of it is folded (cpp_free_call), or refused (0.99)
cpp_item(declare(L, base(Q, [struct(N, Ms)])), Items) :- atom(N), '$cpp_promoted'(N), Ms \== none, !, cpp_item(declare(L, base(Q, [class(struct, N, [], Ms)])), Items), cpp_trace(promoted_items(N, Items)).   % promoted at registration (cpp_struct_promotes); one with no body, `struct F;' before it, defines nothing (1.6.214): F's constructor was emitted twice, and the unit was no IR
cpp_item(declare(L, base(Q, [union(N, Ms)])), Items) :- atom(N), '$cpp_union'(N), cpp_class_l(N, _), cpp_union_class_decl(Ms), !, cpp_item(declare(L, base(Q, [class(union, N, [], Ms)])), Items).   % a union class (cpp_register_): its struct, its members as functions
cpp_item(declare(L, base(Q, [struct(N, Ms)])), [declare(L, base(Q, [struct(N, Ms1)]))]) :- atom(N), Ms \== none, !, cpp_unknown_members_check(L, Ms), cpp_incomplete_members_check(L, N, Ms), cpp_abstract_members_check(L, N, Ms),       % a plain struct: its member types resolved in place (`std::size_t n')
    cpp_plain_members(Ms, Ms1), cpp_bound_refused(N, Ms1), ( Ms1 == Ms -> true ; ccl_note_tag(N, Ms1) ).
cpp_item(declaration(L, Sto, B, Vs0), Out) :- nb_getval('$cpp_in_lib', no), Sto \== typedef, cpp_slice_vars(Vs0, Vs), Vs \== Vs0, !, cpp_item(declaration(L, Sto, B, Vs), Out).   % a plain struct made of a derived class's object (1.6.214, cpp_slice_init/4)
cpp_item(declare(L, base(Q, [union(N, Ms)])), [declare(L, base(Q, [union(N, Ms1)]))]) :- atom(N), is_list(Ms), member(member(T, _, _), Ms), ( cpp_unfolded_bound(T, _) -> true ; nb_getval('$cpp_in_lib', no), cpp_term_mentions_functor(T, decltype) ), !, cpp_plain_members(Ms, Ms1), cpp_bound_refused(N, Ms1), ( Ms1 == Ms -> true ; ccl_note_tag(N, Ms1) ).   % a plain union's (1.6.214, cpp_unfolded_bound/2)
cpp_item(declaration(_, _, _, Vs), _) :- is_list(Vs), member(var(N, T, _), Vs), atom(N), nonvar(T), T = arr(_, _), cpp_array_completed(N, T), fail.
cpp_item(declaration(L, Sto, B, Vs0), Out) :- nb_getval('$cpp_in_lib', no), is_list(Vs0), cpp_at_line(L, cpp_named_vars(Sto, Vs0, Vs)), Vs \== Vs0, !, cpp_item(declaration(L, Sto, B, Vs), Out).   % (1.6.219, cpp_named_vars/3)
cpp_item(declaration(L, Sto, B, Vs), Out) :- !, ( Sto == linkonce -> true ; cpp_ice_vars(L, file, Sto, B, Vs) ), cpp_at_line(L, ( cpp_src_note_vars(none, Vs), cpp_explicit_vars(none, L, Sto, Vs), cpp_global_decl(L, Sto, B, Vs, Out) )).   % at the declaration's line, as the reader noted the calls it saw (1.6.74, ccl_externals/4)
cpp_item(typedef(L, Vs), _) :- nb_getval('$cpp_in_lib', no), member(var(_, T, _), Vs), cpp_decl_record_members(T, Ms), cpp_decl_record_checks(L, Ms), fail.   % ... and in a typedef's (1.6.92)
cpp_item(typedef(_, Vs), _) :- nb_getval('$cpp_in_lib', no), member(var(N, T, _), Vs), cpp_note_const_td(N, T), fail.   % (1.6.214, cpp_type_const/1)
cpp_item(typedef(L, Vs00), [typedef(L, Vs1)]) :- !, cpp_td_members(Vs00, Vs), cpp_unknown_decl_check(L, Vs), cpp_named_vars(typedef, Vs, Vs0), cpp_vars(none, Vs0, Vs1), ccl_note_typedefs(Vs1).   % the table learns the instance's name at once
%% THE MEMBER FUNCTIONS OF AN EXPLICIT SPECIALIZATION OF A CLASS TEMPLATE ARE A CLASS'S, NOT AN INSTANCE'S (1.6.214; [temp.expl.spec]/5): each is made and its body asked, whether anything calls
%% it or not; `template <> struct B<int> { int v() { int *p = 3; return 1; } };' was built with no word
cpp_item(template(_, [], declare(L, base(_, [S]))), Out) :- nb_getval('$cpp_in_lib', no), ( S = class(_, T, _, Ms0) ; S = struct(T, Ms0) ; S = union(T, Ms0) ), nonvar(T), T = tmpl(N, _), is_list(Ms0), member(M0, Ms0), ( M0 = static_assert(_, _, _) ; cpp_explicit_member(M0) ), \+ catch('$cpp_lib'(N), _, fail), !, cpp_spec_here(cpp_at_line(L, cpp_spec_class_def(T)), Out).
cpp_item(template(_, TPs, I), _) :- cpp_ice_template(TPs, I), fail.   % (1.6.218)
cpp_item(template(_, _, _), []) :- !.
cpp_item(explicit_instantiation(L, declaration(_, _, _, [var(N, fn(R, Ps, V), _)])), []) :- nb_getval('$cpp_in_lib', no), N \= scoped(_, _), !, cpp_at_line(L, cpp_explicit_fn_def(L, N, R, Ps, V)).
cpp_item(explicit_instantiation(L, declare(_, base(_, [S]))), []) :- nb_getval('$cpp_in_lib', no), ( S = class(Tm, none) ; S = struct(Tm, none) ), ( Tm = tmpl(_, _) ; Tm = scoped(_, tmpl(_, _)) ), !, cpp_at_line(L, cpp_explicit_class_def(L, Tm)).
cpp_item(explicit_instantiation(L, declaration(_, _, _, [var(scoped(Path, M), T, _)])), []) :- nb_getval('$cpp_in_lib', no), atom(M), is_list(Path), last(Path, Tm), Tm = tmpl(_, _), !, cpp_at_line(L, cpp_explicit_member_def(L, Tm, M, T)).
cpp_item(explicit_instantiation(L, declaration(_, _, _, [var(scoped(Path, tmpl(M, TArgs)), fn(_, _, _), _)])), []) :- nb_getval('$cpp_in_lib', no), atom(M), is_list(Path), TArgs \== [], !,
    cpp_at_line(L, cpp_explicit_mt_def(L, Path, M, TArgs)).   % a member template's instance (1.6.171)
cpp_item(explicit_instantiation(L, declaration(_, _, _, [var(scoped(Path, M), fn(R, Ps, V), _)])), []) :- nb_getval('$cpp_in_lib', no), atom(M), is_list(Path), !,   % ... whose arguments the declarator alone gives, and a namespace's function template by its qualified name (1.6.172)
    cpp_at_line(L, ( catch(cpp_scope_class(Path, C), _, fail) -> cpp_explicit_mt_deduced(L, C, M, R, Ps, V) ; ( catch(cpp_ns_key(Path, M, K), _, fail) -> true ; K = M ), cpp_explicit_fn_def(L, K, R, Ps, V) )).
cpp_item(explicit_instantiation(L, ctor_def(_, N, [pattern(Args)], Ps, _, none)), []) :- nb_getval('$cpp_in_lib', no), atom(N), !, cpp_at_line(L, cpp_explicit_member_def(L, tmpl(N, Args), '$ctor', fn(none, Ps, false))).
cpp_item(explicit_instantiation(L, declaration(_, _, _, [var(tmpl(N, Args), T, none)])), []) :- nb_getval('$cpp_in_lib', no), atom(N), \+ T = fn(_, _, _), ( cpp_variable_template(N) -> true ; cpp_names_nothing(N) ), !,   % A VARIABLE TEMPLATE'S (1.6.214; [temp.explicit]/3): `template int v<int>;' was refused by name
    ( cpp_variable_template(N) -> cpp_at_line(L, cpp_explicit_var_def(L, N, Args, T)) ; cpp_refuse(L, explicit_names_none(N)) ).
cpp_item(explicit_instantiation(L, _), _) :- nb_getval('$cpp_in_lib', no), !, cpp_refuse(L, explicit_instantiation).   % a nested class's: refused by name, where it was dropped (1.6.148)
cpp_item(concept(_, _, _), []) :- !.                                                               % C++20: a constraint, checked where a template is instantiated
cpp_item(namespace(L, N, Is), Out) :- ( nb_current('$cpp_ns_at', At0) -> true ; At0 = [] ), atom(N), N \== anon, !, append(At0, [N], At1), nb_setval('$cpp_ns_at', At1),   % the namespaces around the item (1.6.196)
    ( catch(cpp_ns_item_in(L, N, Is, Out), E, ( nb_setval('$cpp_ns_at', At0), throw(E) )) -> nb_setval('$cpp_ns_at', At0) ; nb_setval('$cpp_ns_at', At0), fail ).
cpp_item(namespace(L, N, Is), Out) :- !, cpp_ns_item_in(L, N, Is, Out).
cpp_item(extern_c(L, Is), [extern_c(L, Js)]) :- !, cpp_main_c_warn(Is), cpp_items(Is, Js).
cpp_item(using(L, U), Is) :- cpp_cplxlit_using(U, Sx), \+ cpp_cplxlit_covered(Sx), !, nb_getval('$cpp_cplxlit', C0), cpp_relops_join(C0, Sx, C), nb_setval('$cpp_cplxlit', C), cpp_item(using(L, U), Is).   % <complex>'s literal operators made visible at namespace scope (0.179): noted, and the using taken as before
cpp_item(using(L, U), [using(L, U)]) :- ( cpp_hdr_using(U, Us) ; cpp_hdr_type_using(U, Us) ), !, ( nb_current('$cpp_usings', U0) -> true ; U0 = [] ), append(Us, U0, U1), nb_setval('$cpp_usings', U1).   % a header namespace's names at namespace scope (0.160): in force for the rest of the unit -- and a using-declaration of its keyed TYPE (0.161), which a block takes by the substitution of 0.121 (cpp_stmts)
cpp_item(using(L, U), [using(L, U)]) :- cpp_relops_using(U, Ops), !, nb_getval('$cpp_relops', R0), cpp_relops_join(R0, Ops, R), nb_setval('$cpp_relops', R).   % `using namespace std::rel_ops;' at namespace scope (0.136): in force for the rest of the unit
cpp_item(declare(L, base(Q, [E0])), Out) :- compound(E0), ( E0 = enum(Tag, Es0) ; E0 = enum_class(Tag, Es0) ), is_list(Es0),   % AN UNDERLYING TYPE NAMED BY A QUALIFIED NAME (0.194): `enum class Color : std::uint8_t' -- resolved here, so the table the passes build again from the output holds the type the lowering sizes the enum by (it met `typedef(scoped([std], uint8_t))')
    Es0 = [enum_base(B0)|Rest], B0 = base(_, [typedef(scoped(_, _))]), catch(cpp_type(B0, B), error(not_lowered(_), _), fail), B \== B0, !,
    functor(E0, F, 2), Es1 = [enum_base(B)|Rest], E1 =.. [F, Tag, Es1], ( atom(Tag) -> ccl_note_tag(Tag, Es1) ; true ), cpp_item(declare(L, base(Q, [E1])), Out).
cpp_item(declare(L, base(Q, [E0])), [declare(L, base(Q, [E]))]) :- compound(E0), ( E0 = enum(Tag, Es0) ; E0 = enum_class(Tag, Es0) ), is_list(Es0),
    cpp_enum_unfolded(Es0, 0, []), !, functor(E0, F, 2), ( F == enum_class -> W = scoped(Tag) ; W = bare ), cpp_enum_fixed_note(Es0), cpp_fold_enumerators(L, W, Es0, 0, [], Es), findall(M, ( member(enumerator(M, X0), Es0), memberchk(enumerator(M, X1), Es), X1 \== X0 ), Fd), cpp_enum_fits(L, none, Es, Fd), E =.. [F, Tag, Es], cpp_enum_values_own(Tag, Es).
cpp_item(static_assert(L, E, M), [static_assert(L, E, M)]) :- !, cpp_static_assert(none, L, E, M).   % checked (0.198, cpp_static_assert/4)
cpp_item(I, [I]).
%% ... A MEMBER THAT IS NOT STATIC HAS NO OBJECT IN A STATIC MEMBER'S INITIALIZER (1.6.214; [expr.prim.id.general]/3): `int A::n = x + 1;' over a data member x was `use of undeclared identifier
%% 'this''; it has a static member function's words, `invalid use of non-static data member 'x''
cpp_static_walk(C, N, T, Init0, Init1) :- nb_getval('$cpp_in_lib', no), ck_sub_term(X, Init0), nonvar(X), X = sizeof(_), cpp_static_szs(C, no, Init0, Init), Init \== Init0, !, cpp_static_walk(C, N, T, Init, Init1).   % `int A::n = sizeof(x);' names the member with no object, [expr.prim.id.general]/4
cpp_static_walk(C, N, T, Init, Init1) :- nb_getval('$cpp_in_lib', no), \+ ( ck_sub_term(Y, Init), compound(Y), functor(Y, F, _), atom(F), sub_atom(F, 0, _, _, lambda) ),
    ck_sub_term(X, Init), nonvar(X), ( X == this ; ( X = id(M) ; X = scoped([_|_], M) ), atom(M), \+ cpp_local(M), ( catch(cpp_data_member(C, M, _), _, fail) ; catch(cpp_method_at(C, M, _), _, fail) ) ), !, cpp_with_fsig(fsig(member, C, N, T, [], false, [static, '$init'], none), cpp_expr(C, Init, Init1)).
cpp_static_walk(C, _, _, Init, Init1) :- cpp_expr(C, Init, Init1).
cpp_static_szs(C, U, sizeof(scoped([P], M)), Y) :- atom(P), atom(M), catch(cpp_scope_class([P], C1), _, fail), C1 == C, !, cpp_static_szs(C, U, sizeof(id(M)), Y).
cpp_static_szs(C, _, sizeof(X), sizeof_type(T)) :- findall(M-MT, ( ck_sub_term(Z, X), nonvar(Z), Z = id(M), atom(M), catch(cpp_data_member(C, M, _), _, fail), catch(ccl_member_type(base([], [typedef(C)]), M, MT), _, fail) ), Ts), Ts \== [], ccl_cls_sz_type(X, Ts, T), !.
cpp_static_szs(C, _, sizeof(X), sizeof(Y)) :- !, cpp_static_szs(C, yes, X, Y).
cpp_static_szs(C, yes, id(M), scoped([C], M)) :- atom(M), \+ cpp_local(M), catch(cpp_data_member(C, M, _), _, fail), !.
cpp_static_szs(C, yes, arrow(this, M), scoped([C], M)) :- atom(M), catch(cpp_data_member(C, M, _), _, fail), !.
cpp_static_szs(C, U, X, Y) :- compound(X), !, X =.. [F|As], findall(B, ( member(A, As), cpp_static_szs(C, U, A, B) ), Bs), Y =.. [F|Bs].
cpp_static_szs(_, _, X, X).
%% ... the program's entry given C's linkage, clang++'s -Wmain (1.6.214; [basic.start.main]/3: `main' of a language linkage is a conforming extension)
cpp_main_c_warn(Is) :- nb_getval('$cpp_in_lib', no), member(I, Is), ( I = function(L, _, _, main, _, _, _) ; I = declaration(L, _, _, Vs), member(var(main, _, _), Vs) ), integer(L), !,
    ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', L), cpp_warn(say('\'main\' should not be \'extern "C"\'', ' [-Wmain]', [])), nb_setval('$cpp_line', L0).
cpp_main_c_warn(_).
%% THE MEMBERS OF A TYPEDEF'S STRUCT OF DATA ALONE NAME THEIR TYPES IN THEIR SCOPES (1.6.214; [basic.lookup.qual]): `typedef struct nd { int k; n::P val; } nd;' kept
%% `n::P' as it was written, and each use of the member was `no member named 'val' in 'nd'' -- a type macro's instance over a namespace's type is one
cpp_td_members([], []).
cpp_td_members([V0|Vs0], [V|Vs]) :- ( V0 = var(N, base(Q, [S0]), I), compound(S0), S0 =.. [K, Tag, Ms0], memberchk(K, [struct, union]), is_list(Ms0), ( nb_getval('$cpp_in_lib', no), cpp_members_own([], Ms0, Ms1), Ms1 \== Ms0 -> true ; Ms1 = Ms0, cpp_has_scoped(Ms0) ) -> cpp_td_scoped(Ms1, Ms), S =.. [K, Tag, Ms], V = var(N, base(Q, [S]), I) ; V = V0 ), cpp_td_members(Vs0, Vs).
cpp_td_scoped([], []).
cpp_td_scoped([M0|Ms0], [M|Ms]) :- ( M0 = member(T0, F, B), cpp_has_scoped(T0), catch(cpp_type(T0, T), error(not_lowered(_), _), fail) -> M = member(T, F, B) ; M = M0 ), cpp_td_scoped(Ms0, Ms).
%% ... AN ARRAY OF NO BOUND HAS A LATER DECLARATION'S AFTER IT (1.6.214; [dcl.array]/8): `int S::q[] = { 1, 2 };' of a class's `static int q[];' and `int
%% a[3];' after `extern int a[];', whose `sizeof' and range-for were refused, valid programs
cpp_array_completed(N, T) :- ( T = arr(B, _), B \== none, catch(( ccl_gdeclared(N, T1), ccl_resolve_type(T1, arr(none, _)) ), _, fail) -> ccl_gdeclare([N-T]) ; true ).
cpp_ns_item_in(L, N, Is, [namespace(L, N, Js)]) :- cpp_with_cplxlit([], cpp_with_usings([], cpp_items(Is, Js))).   % a using of a header's namespace INSIDE a namespace ends with it (0.160): `namespace d { using namespace b; }' was in force for the rest of the unit; <complex>'s literals' too (0.179)
cpp_own_literal_var(var(N, T, I), var(N, T, init(Is))) :- atom(N), nonvar(I), ( I = ctor([X]) -> true ; I = init([item([], X)]) -> true ; X = I ), cpp_own_literal(X, T1, Is), Is \== [],
    catch(( cpp_type(T1, T2), cpp_class_of_type(T2, C1), cpp_type(T, T3), \+ T3 = ref(_, _), \+ T3 = rref(_, _), cpp_class_of_type(T3, C) ), _, fail), C1 == C, cpp_ctorless(C), cpp_dtor(C, _), !.
cpp_own_literal(X, T, Is) :- nonvar(X), ( X = compound_lit(T, init(Is)) -> true ; X = braced_temp(call(F, As)), ( F = id(N) -> atom(N) ; F = scoped(_, N0), N = F, atom(N0) ), T = base([], [typedef(N)]), is_list(As), findall(item([], A), member(A, As), Is) ).
cpp_ref_place_var(var(N, T, I), var(N, T, E)) :- nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), ( cpp_ref_place(none, I, E) ; cpp_ref_braced(T, I, E) ), !.
%% A FILE-SCOPE DECLARATION IS WALKED AT ITS LINE (1.6.74; [basic.lookup.unqual]/4, cpp_seen_cands/3): `int g =' over `later(1);' on
%% the next line called the later `later(int)', where clang++ calls the `later(double)' that the declaration saw -- a silent wrong
%% answer; the desugaring's line was the last statement's that it walked. The program's alone: a library's refusal names the
%% program's line ('$cpp_prog_line')
%% AN ANONYMOUS UNION'S BIT-FIELD AT NAMESPACE SCOPE (1.6.134, 1.6.193; [class.union.anon]/1, [basic.lookup]) is declared by the reader as
%% the union's other members are, `static unsigned &q = <object>.q;', so that the namespaces' keys, a class's member of the name,
%% a local and a using take the name as they take any; no reference binds a bit-field, so the declaration is dropped here and its name
%% noted, and each use that the lookup gives this name is the member of the object (cpp_anon_bit_use/2). It was a note of the bare
%% name alone, taken before the lookup: `return q;' in a class with a member q of its own read the union's, and two
%% namespaces' unions with a q were the last one's, each with no word
cpp_global_decl(L, Sto, B, Vs0, Out) :- nb_getval('$cpp_in_lib', no), member(V9, Vs0), cpp_own_literal_var(V9, _), !,   % `S g = S{8};', `S g(S{h()});' of an aggregate with a destructor: the temporary is the object (1.6.214; [dcl.init.general]/16.6.1)
    findall(V, ( member(V0, Vs0), ( cpp_own_literal_var(V0, V) -> true ; V = V0 ) ), Vs), cpp_global_decl(L, Sto, B, Vs, Out).
cpp_global_decl(L, Sto, B, Vs0, Out) :- member(var(_, T9, I9), Vs0), ( cpp_own_braces(T9, I9, _) -> true ; cpp_own_lists(T9, I9, _) ), !,   % `R g2{ g };' (1.6.196, cpp_own_braces/3)
    findall(V, ( member(V0, Vs0), ( V0 = var(N, T, I), ( cpp_own_braces(T, I, E) -> true ; cpp_own_lists(T, I, E) ) -> V = var(N, T, E) ; V = V0 ) ), Vs), cpp_global_decl(L, Sto, B, Vs, Out).
cpp_global_decl(L, Sto, B, Vs0, Out) :- member(V9, Vs0), cpp_ref_place_var(V9, _), !,   % `int &g = n::v;' (1.6.194)
    findall(V, ( member(V0, Vs0), ( cpp_ref_place_var(V0, V1) -> V = V1 ; V = V0 ) ), Vs), cpp_global_decl(L, Sto, B, Vs, Out).
cpp_global_decl(_, _, _, [var(N, ref(Q, _), member(id(Obj), F))], []) :- is_list(Q), memberchk('$anon_bit', Q), !,
    nb_setval('$cpp_anon_bits', yes), assertz('$cpp_anon_bit'(N, Obj, F)).
cpp_global_decl(L, Sto, B, [var(N, T00, I0)], Out) :- Sto \== extern, atom(N), I0 \== none, cpp_ref_written(T00, T0), \+ cpp_thread_local_q(B),   % A REFERENCE THAT THE RUN TIME BINDS (1.6.196, cpp_static_ref/5)
    cpp_unknown_decl_check(L, [var(N, T0, I0)]), cpp_global_ref_check([var(N, T0, I0)]), ( cpp_global_ref_decls(L, none, Sto, B, N, T0, I0, Out) -> true ; cpp_static_ref_note(N, T0, I0), fail ), !.
cpp_global_decl(L, Sto, B, Vs, Out) :- Vs = [_, _|_], Sto \== extern, member(var(N9, T90, I9), Vs), atom(N9), cpp_ref_written(T90, T9), catch(cpp_static_ref(none, T9, I9, _, _), _, fail), !,   % ... each declarator a declaration of its own where one is
    findall(declaration(L, Sto, B, [V]), member(V, Vs), Ds), cpp_items(Ds, Out).
cpp_global_decl(L, extern, B, Vs, Out) :- Vs \== [],   % AN `extern' DEFINITION WHOSE INITIALIZER THE RUN TIME MAKES (1.6.172; [basic.def]/2, [basic.start.dynamic]/1): `extern const int dyn = f();', `extern const Pt p = {f(), 2};', `extern int e = f();' and `extern const S es(3);' over a constructor that is no constexpr define objects of external linkage ('$cpp_extern_var') and are made before main, as the declarations with no `extern' are; they were `not lowered yet: global_init(call(id(f),[]))' and `dynamic_initialization_of_global(es,'S')', the dynamic roads being the plain definitions' alone
    forall(member(var(N, T, I), Vs), ( atom(N), I \== none, T \= fn(_, _, _) )),
    member(var(N1, T1, I1), Vs), ( cpp_runtime_init(I1) -> true ; catch(cpp_global_object(none, N1, T1, I1, _), _, fail) ), !,
    forall(( member(var(_, T2, _), Vs), \+ ( catch(ccl_resolve_type(T2, R2), _, fail), ir_const_object_type(R2) ) ), cpp_warn(extern_init)),   % clang++'s `'extern' variable has an initializer' of one that is not const, which the lowering says of a declaration that it gets as `extern' (ir_globals/2)
    cpp_global_decl(L, none, B, Vs, Out).
cpp_global_decl(L, Sto, B, [var(N, T0, I0)], [declaration(L, Sto1, B, [var(N, T, I1)])]) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no), B = base(Q, _), memberchk(const, Q), I0 = init([_|_]),   % A CONSTANT ARRAY OF OBJECTS THAT A CONSTEXPR CONSTRUCTOR MAKES IS DATA (1.6.196, cpp_const_array/3), where the evaluator runs each
    catch(( cpp_type(T0, T1), cpp_size_by_init(T1, I0, T), ccl_resolve_type(T, arr(_, _)), cpp_elem_class(T, EC) ), _, fail), ( cpp_has_ctors(EC) -> true ; cpp_class_with_members(EC) ), cpp_const_array(T, I0, V), cpp_eval_init_term(V, I1), !, cpp_folded_words(I0, I1),
    ccl_gdeclare([N-T]), ccl_tables_changed, ( cpp_dtor(EC, _) -> cpp_member_dtor(T, id(N), 0, Ds), cpp_gdtor_reg_stmts(N, Ds, Reg), cpp_ginit_put(Sto, N, T0, [Reg]) ; true ),   % (destroyed after main as one object is, 1.6.218)
    ( cpp_agg_usable(B) -> atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, I1, global)) ; true ), cpp_inline_storage(Sto, [var(N, T, I1)], Sto1).
cpp_global_decl(L, Sto, B, [var(N, T0, I0)], [declaration(L, Sto1, B, [var(N, T, none)])]) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no), I0 = init(Items0),   % AN AGGREGATE WHOSE MEMBERS ARE BORN OR BOUND WHERE THEY STAND (1.6.196; [dcl.init.aggr]/4): `R rs[2] = {{.s = S(1), .k = 2}, ...};' over a member of a class was each member's temporary, copied and destroyed, `m1 d1' for clang++'s `m1', with no word, and `A x = {v, c};' of a struct of references was refused by its assignment operator
    catch(( cpp_type(T0, T1), cpp_size_by_init(T1, I0, T), ( Items0 \== [], cpp_fill_type(T) -> true ; \+ ( B = base(QB, _), memberchk(constexpr, QB) ), cpp_fill_late(T, I0) ) ), _, fail),
    ( ccl_resolve_type(T, arr(_, _)) -> cpp_items_placed(Items0, Items), cpp_global_elems(T, id(N), Items, [], Es), cpp_global_elem_type(T, T0, ETr), findall(S, ( member(Place-X, Es), ( X = some(X1) -> true ; X1 = init([]) ), S = expr(L, '$cpp_fill'(Place, ETr, X1)) ), Ss) ; Ss = [expr(L, '$cpp_fill'(id(N), T, I0))] ), !, cpp_default_objects(ctor, L, Sto, [var(N, T0, I0)]),   % a reference member that no item gives
    ccl_gdeclare([N-T]), ccl_tables_changed, cpp_fill_value(B, N, T, I0),
    ( catch(cpp_elem_class(T, EC), _, fail), cpp_dtor(EC, _) -> cpp_member_dtor(T, id(N), 0, Ds), cpp_gdtor_reg_stmts(N, Ds, Reg), append(Ss, [Reg], Ss1) ; Ss1 = Ss ),
    cpp_ginit_put(Sto, N, T0, Ss1), cpp_inline_storage(Sto, [var(N, T, none)], Sto1).
cpp_global_decl(L, Sto, B, [var(N, T0, I0)], [declaration(L, Sto1, B, [var(N, T, none)])]) :- Sto \== extern, atom(N), nb_getval('$cpp_in_lib', no),   % A GLOBAL ARRAY OF OBJECTS IS CONSTRUCTED ELEMENT BY ELEMENT BEFORE MAIN AND DESTROYED AFTER IT (1.6.172; [dcl.init.aggr]/4, [basic.start.dynamic]/1, [basic.start.term]/1): `std::string names[2] = {"alpha", "beta"};' was `not lowered yet: case(str(...))', `C ca[2] = {C(1), C(2)};' `undeclared('$tmp_1')', and `K kz[2];' over a default constructor was the array's zero bytes, never constructed and never destroyed. Each element is made in its place in the unit's initialization function, in order -- of its item, a braced list its arguments, and of nothing past the items --, and the array's destruction, its elements in reverse, is registered after them
    catch(( cpp_type(T0, T1), cpp_size_by_init(T1, I0, T2), ccl_resolve_type(T2, arr(_, ET)), cpp_elem_class(ET, EC) ), _, fail), ( cpp_has_ctors(EC) -> Agg = no ; I0 = init(_), cpp_agg_member_constructs(EC), Agg = yes ),
    ( I0 == none -> \+ cpp_trivial_default(EC), Items = [], T = T2 ; I0 = init(Items00), cpp_items_placed(Items00, Items0), cpp_items_braced(ET, Items0, Items), cpp_braced_bound(T1, T2, Items, T), cpp_bound_excess(T, Items) ),
    \+ ( T1 = arr(none, ET1), ccl_resolve_type(ET1, arr(_, _)), member(item(_, X0), Items), X0 \= init(_) ),   % a bound that elided braces give is not counted here
    cpp_default_objects(ctor, L, Sto, [var(N, T0, I0)]), cpp_default_objects(dtor, L, Sto, [var(N, T0, I0)]),   % its elements' constructor and destructor there (1.6.214)
    cpp_global_elems(T, id(N), Items, [], Es), \+ ( Agg == yes, member(_-some(X8), Es), X8 \= init(_), \+ cpp_global_elem_whole(EC, X8) ), !, cpp_global_elem_type(T0, ET, ETr),   % ... AN AGGREGATE'S TOO, one of whose members constructs (1.6.196, '$agg_at'); a list that elides an element's braces is not of this road
    findall(S, ( member(Place-X, Es), ( ( X = some(init(XIs)), ( Agg == yes -> true ; cpp_designated(XIs), cpp_aggregate_class(EC) ) ; Agg == yes, X == none, XIs = [] ) -> S = expr(L, '$agg_at'(Place, EC, XIs)) ; ( X = some(X1) -> cpp_global_elem_args(EC, X1, As) ; As = [] ), ( Agg == no, X = some(X2), X2 \= init(_), As == [X2] -> TW = '$copied'(ETr) ; TW = ETr ), S = expr(L, new_at([addr(Place)], new(TW, As))) ) ), Ss),
    ccl_gdeclare([N-T]), ccl_tables_changed,
    ( cpp_dtor(EC, _) -> cpp_member_dtor(T, id(N), 0, Ds), cpp_gdtor_reg_stmts(N, Ds, Reg), append(Ss, [Reg], Ss1) ; Ss1 = Ss ),
    cpp_ginit_put(Sto, N, T0, Ss1), cpp_inline_storage(Sto, [var(N, T, none)], Sto1).
cpp_global_decl(L, Sto, B, Vs, [declaration(L, Sto1, B, Vs3)]) :- cpp_unknown_decl_check(L, Vs), cpp_global_ref_check(Vs), cpp_auto_decl_check(L, Sto, Vs), cpp_inc_bounds(L, Vs), cpp_bef_vars(L, Sto, Vs), cpp_abstract_decl_check(L, Sto, Vs), cpp_register_check(L, Sto, Vs), forall(member(var(_, fn(_, FPs, _), _), Vs), cpp_default_arg_check(L, FPs)), cpp_literal_objects(L, B, Vs), cpp_default_objects(ctor, L, Sto, Vs), cpp_const_class_defaults(L, Sto, Vs), cpp_default_objects(dtor, L, Sto, Vs), cpp_gvar_walk(Sto, Vs, cpp_vars(none, Vs, Vs1)), cpp_auto_ptrs_same(L, Vs, Vs1), cpp_ub_watched(B, L, Vs, cpp_fold_const_inits(B, Sto, Vs, Vs1, Vs2)), cpp_redeclare_globals(Vs, Vs1),
    ( nb_current('$cpp_in_lib', yes) -> true ; ccl_note_own_constant(declaration(L, Sto, B, Vs2)) ),   % the program's named constant, its constexpr call folded (0.195)
    cpp_global_record_scalar(L, Vs1), cpp_dynamic_scalars(L, none, Sto, B, Vs, Vs2, Vs3), cpp_consteval_values(declaration(L, Sto, B, []), Vs2), cpp_global_plain_dtors(Sto, Vs, Vs1), cpp_inline_storage(Sto, Vs3, Sto1).
%% ... a constexpr one's value (1.6.218): `constexpr R r = {x}; static_assert(&r.r == &x);' over a member of reference type was no constant, the object made
%% before main and its value nowhere
cpp_fill_value(B, N, T, I) :- ( cpp_agg_usable(B), catch(cpp_with_ce(cpp_eval_init(T, I, [], _, V)), _, fail) -> atom_concat('$cpp_gagg:', N, GK), nb_setval(GK, agg(T, '$value'(V), global)), nb_setval('$cpp_cx_seen', yes) ; true ).
%% ... AN ARRAY OF ARRAYS TOO (1.6.193; [dcl.init.aggr]/4, /13 to /16): `P g[2][2] = {{P(1, 2), P(3, 4)}, {P(5, 6)}};' was `undeclared('$tmp_1')'. Each
%% element of the innermost arrays has its place and its item, a nested braced list its sub-array's, an item with none the next
%% elements' in order, the braces elided; an element past the items is value-initialized. cpp_global_elems(+Type, +Place, +Items, -Rest, -Es):
%% Es the Place-some(Item) or Place-none; a designated item keeps the road that it had
cpp_global_elems(T, Place, Items0, Rest, Es) :- ccl_resolve_type(T, arr(Bd, ET)), catch(ccl_const_eval(Bd, K), _, fail), integer(K), ( ccl_resolve_type(ET, arr(_, _)) -> Sub = yes ; Sub = no ), cpp_global_elems_(0, K, Sub, ET, Place, Items0, Rest, Es).
cpp_global_elems_(K, K, _, _, _, Items, Rest, []) :- !, Rest = Items.
cpp_global_elems_(I, K, no, ET, Place, Items0, Rest, [index(Place, int(I))-X|Es]) :- !, ( Items0 = [item(D, X0)|Items1] -> D == [], ( X0 == '$hole' -> X = none ; X = some(X0) ) ; Items1 = [], X = none ),
    I1 is I + 1, cpp_global_elems_(I1, K, no, ET, Place, Items1, Rest, Es).
cpp_global_elems_(I, K, yes, ET, Place, Items0, Rest, Es) :- P = index(Place, int(I)),
    (   Items0 = [item(D, init(Is))|Items1] -> D == [], cpp_global_elems(ET, P, Is, [], Es0)
    ;   cpp_global_elems(ET, P, Items0, Items1, Es0) ),
    I1 is I + 1, cpp_global_elems_(I1, K, yes, ET, Place, Items1, Rest, Es1), append(Es0, Es1, Es).
%% the items in their places, a designated one at its index (GNU's in C++; 1.6.196), a place that no item names '$hole'
cpp_items_placed(Items, Items) :- \+ ( member(item([D|_], _), Items), D = at(_) ), !.
cpp_items_placed(Items0, Items) :- cpp_items_at(Items0, 0, Ps), findall(K, member(K-_, Ps), Ks), max_list(Ks, M), numlist(0, M, Ns), findall(item([], X), ( member(K, Ns), findall(Y, member(K-Y, Ps), Ys), ( Ys == [] -> X = '$hole' ; last(Ys, X) ) ), Items).
cpp_items_at([], _, []).
cpp_items_at([item(D, X)|Is], K0, [K-X|Ps]) :- ( D == [] -> K = K0 ; D = [at(E)], ccl_const_eval(E, K), integer(K) ), K1 is K + 1, cpp_items_at(Is, K1, Ps).
%% an aggregate, or an array of them, one of whose members is a reference, or an object that a constructor makes
cpp_fill_type(T) :- ccl_resolve_type(T, arr(_, E)), !, ( ccl_resolve_type(E, arr(_, _)) -> cpp_fill_type(E) ; cpp_fill_elem(E) ).
cpp_fill_type(T) :- cpp_fill_refs(T, 6).
cpp_fill_elem(E) :- cpp_class_of_type(E, C), cpp_aggregate_class(C), cpp_agg_member_constructs(C), !.
cpp_fill_elem(E) :- cpp_fill_refs(E, 6).
cpp_fill_refs(T, D) :- D > 0, \+ ( cpp_class_of_type(T, C), cpp_has_ctors(C) ), catch(ccl_resolve_type(T, R), _, fail), ( R = arr(_, E) -> D1 is D - 1, cpp_fill_refs(E, D1) ; R = base(_, [_|_]), catch(ccl_members_of(R, Ms), _, fail), is_list(Ms), D1 is D - 1, member(member(MT, _, _), Ms), ( ( MT = ref(_, _) ; MT = rref(_, _) ) -> true ; cpp_fill_refs(MT, D1) ) ), !.
%% ... AND ONE WHOSE DEFAULTS THE RUN TIME MAKES (1.6.214; [class.mem.general]/12): `struct F { int a = two(); int b = 3; }; F f{};' at file scope was `not lowered yet' or
%% held zero, with no word. An item that gives the member leaves the object data
cpp_fill_late(T, I) :- ccl_resolve_type(T, arr(B, ET)), !, ccl_resolve_type(ET, ER), ER \= arr(_, _), I = init(Is), cpp_late_class(ET), !, ( member(item(_, X), Is), cpp_fill_late(ET, X) -> true ; ccl_const_eval(B, K), length(Is, N), N < K, cpp_fill_late(ET, init([])) ).
cpp_fill_late(T, I) :- I = init(_), cpp_late_class(T), cpp_class_of_type(T, C), once(cpp_unevaluated(cpp_expr(none, I, I1))), ( cpp_unevaluated(cpp_agg_constant(C, I1, I2)) -> cpp_runtime_items(none, T, I2) ; true ).
cpp_late_class(T) :- cpp_class_of_type(T, C), \+ cpp_lib_class(C), cpp_aggregate_class(C), cpp_late_defs(C, 5), !.
cpp_late_defs(C, D) :- D > 0, cpp_class_l(C, cls(none, Data, _, Defs, _)), ( member(_-D0, Defs), \+ cpp_plain_default(D0) -> true ; member(member(MT0, _, _), Data), cpp_elem_type(MT0, MT), cpp_class_of_type(MT, C1), D1 is D - 1, cpp_late_defs(C1, D1) ).
cpp_plain_default(E) :- compound(E), functor(E, F, _), memberchk(F, [int, str, chr, bool, float, long, uint, ulong]), !.
cpp_plain_default(nullptr).
cpp_plain_default(neg(E)) :- cpp_plain_default(E).
%% ... an element of the class itself: a prvalue or an object
cpp_global_elem_whole(C, X) :- catch(cpp_quiet_type(none, X, _, T0), _, fail), ccl_unref(T0, T), cpp_class_of_type(T, D), ( D == C -> true ; cpp_derives(D, C) ).
cpp_global_elem_type(arr(_, T), _, E) :- !, cpp_global_elem_type_(T, E).
cpp_global_elem_type(_, T, E) :- cpp_global_elem_type_(T, E).
cpp_global_elem_type_(T, E) :- ( T = arr(_, T1) -> true ; catch(ccl_resolve_type(T, arr(_, T1)), _, fail) ), !, cpp_global_elem_type_(T1, E).
cpp_global_elem_type_(T, T).
cpp_global_elem_args(C, X, As) :- compound(X), ( X = call(F, As0), IP = ctor(As0) ; X = braced_temp(call(F, Vs)), findall(item([], V), member(V, Vs), Items), IP = init(Items) ),   % a prvalue of the class is the element ([dcl.init.general]/16.6.1): `K(1)', `K{5}' and `std::string("two")' make no temporary
    ( F = id(TN) -> atom(TN) ; TN = F ), catch(cpp_class_of_type(base([], [typedef(TN)]), C1), _, fail), C1 == C, !, cpp_global_elem_args(C, IP, As).
cpp_global_elem_args(C, X, As) :- compound(X), cpp_il_arg(C, X, A), !, As = [A].   % (1.6.214, cpp_il_object/2)
cpp_global_elem_args(C, X, As) :- compound(X), X = init(Items), cpp_il_ctor_for(C, Items, _), !, As = [X].   % a braced list for a class with an initializer_list constructor is one argument
cpp_global_elem_args(_, X, As) :- compound(X), ( X = init(_) ; X = ctor(_) ), !, cpp_init_args(X, As).
cpp_global_elem_args(_, X, [X]).
cpp_at_line(L, G) :- nb_current('$cpp_in_lib', no), integer(L), L > 0, !, ( nb_current('$cpp_line', L0) -> true ; L0 = 0 ), nb_setval('$cpp_line', L),
    ( catch(G, E, ( nb_setval('$cpp_line', L0), throw(E) )) -> nb_setval('$cpp_line', L0) ; nb_setval('$cpp_line', L0), fail ).
cpp_at_line(_, G) :- call(G).
%% THE PROGRAM'S FUNCTIONS WHERE THE EVALUATOR FINDS THEM ('$cpp_ownfn', 0.95, 0.98): a class's members and the functions its tables name,
%% a free function, and since 0.258 a member and a constructor defined out of the class and a free operator -- `constexpr int S::m5() const
%% {...}', `constexpr T2::T2(int k) : w(k * 2) {}' and `constexpr bool operator<(const S &, const S &)' had no body to it, and a static
%% assertion over a call of one, which clang++ takes, was refused (since 0.257) or passed unasked (before it)
cpp_own_fns(Fns) :- forall(( member(Fn, Fns), Fn = function(_, _, _, FN, _, _, _), atom(FN) ), assertz('$cpp_ownfn'(FN, Fn))), cpp_ask_anew.
