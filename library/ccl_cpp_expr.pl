%% ccl_cpp_expr.pl -- expressions, bottom up: cpp_expr/3, member pointers, immediate functions, noexcept, the
%% awaiter, new and delete and the array cookie, calls and argument-dependent lookup, class template argument
%% deduction, the math builtins, temporaries, operators over classes and enums, the allocation functions. A part of
%% the C++ desugaring that ccl_cpp.pl loads (0.223): its rules as they stood there, in their order.

cpp_expr(Ctx, '$lkno'(F, Sg), E) :- !, cpp_lk_none(Ctx, none, F, Sg, none, E).   % a value's name that its place does not find (1.6.299, cpp_lk_value/4)
cpp_expr(Ctx, scoped(P, N), scoped(P, N)) :- atom(N), nb_current('$cpp_in_lib', no), ( cpp_local_object(N) -> true ; cpp_member_hides(N) -> true ; atom(Ctx), Ctx \== none, catch(cpp_has_member(Ctx, N), _, fail) ), \+ cpp_scope_class(P, _), ( cpp_fn_set_src(scoped(P, N)) -> true ; cpp_fn_template_ref(scoped(P, N), _) ), !.   % ... and a set's or a template's stays by its path, whose target chooses (1.6.300): `ap(n::t)' beside a local t was `no matching function'
cpp_expr(Ctx, scoped(Path, '$lkno'(F, Sg)), E) :- !, cpp_lk_none(Ctx, Path, F, Sg, none, E).
cpp_expr(Ctx, E, X) :- cpp_sub_in(E, O), !, ( cpp_expr(Ctx, E, X) -> b_setval('$cpp_xline', O) ; b_setval('$cpp_xline', O), fail ).   % a part of a statement of several lines (1.6.270, ccl_sub_note/3)
cpp_expr(_, assign(_, '$cap_const'(W), _), _) :- !, cpp_refuse_prog(assign_to_capture(W)).   % (1.6.214, cpp_lambda_dep_writes/5)
cpp_expr(_, typeid(_), _) :- nb_getval('$cpp_in_lib', no), ( cpp_std_absent -> true ; \+ cpp_rc_known(type_info), \+ catch('$cpp_lib'(type_info), _, fail) ), !, cpp_refuse_stmt(fault(['you need to include <typeinfo> before using the \'typeid\' operator'])).   % (1.6.214; [expr.typeid]/7)
cpp_expr(_, typeid(type(T0)), E) :- !, cpp_rtti_needed(typeid_requires_rtti), cpp_type(T0, T), cpp_rtti_of_type(T, E).
cpp_expr(Ctx, typeid(id(N)), E) :- atom(N), \+ cpp_local(N), \+ catch(ccl_declared(N, _), _, fail), catch(ccl_typedef_of(N, _), _, fail), !, cpp_expr(Ctx, typeid(type(base([], [typedef(N)]))), E).   % a library header's typedef, which the reader took for an object (1.6.196): `typeid(div_t)' was `typeid_of(id(div_t))'
cpp_expr(Ctx, typeid(X), E) :- !, cpp_rtti_needed(typeid_requires_rtti), cpp_unevaluated(cpp_expr(Ctx, X, X1)),   % unevaluated ([expr.typeid]/4; 1.6.214): `typeid(f(S(1)))' destroyed at the statement's end an S that nothing had made, with no word
    (   cpp_class_of_type_of(X1, C), cpp_poly_class(C), ( cpp_lvalue(X1) -> true ; cpp_xvalue_object(X1) ) -> ( ck_sub_term(S, X1), nonvar(S), ( S = call(_, _) ; S = assign(_, _, _) ; S = preinc(_) ; S = predec(_) ; S = postinc(_) ; S = postdec(_) ), \+ cpp_warn_fn(_) -> cpp_warn(typeid_effects) ; true ), cpp_expr(Ctx, X, X2), E = rtti_dyn(X2)            % ... but a glvalue of a polymorphic class: its DYNAMIC type, through its table's prefix
    ;   nb_getval('$cpp_in_lib', no), ccl_typeid_class(X1), ccl_cpp_effect(X), \+ cpp_warn_fn(_), cpp_warn(uneval_side(none, none, none)), fail
    ;   X1 == nullptr -> E = rtti(ext('_ZTIDn'))   % `nullptr' is a std::nullptr_t (0.180)
    ;   ccl_type_of(X1, T), T \== unknown -> cpp_rtti_of_type(T, E)
    ;   cpp_refuse(0, typeid_of(X)) ).
%% dynamic_cast: an upcast is the plain conversion; a downcast or a cross-cast asks libc++abi's __dynamic_cast over
%% the two type_info objects, null for a null pointer; `dynamic_cast<void *>' is the complete object (offset-to-top);
%% a reference that does not convert aborts, as a throw of bad_cast with exceptions off would
cpp_expr(_, X, _) :- cpp_cast_type_of(X, K, T0), nb_getval('$cpp_in_lib', no), cpp_type_unknown(T0, W0), !, cpp_cast_unknown_words(K, T0, W0, W), cpp_refuse_prog(W).   % A CAST TO A TYPE NAME THAT NOTHING DECLARES (1.6.63, cpp_type_unknown/2): a named cast's `unknown type name', a C-style cast's `use of undeclared identifier'
%% AN ELEMENT OF A GLOBAL ARRAY OF AGGREGATES FROM ITS BRACES, member by member as a local's (1.6.196; [dcl.init.aggr]; cpp_global_decl/5): `A ga[2] =
%% {{3}, {4, 5}};' over `struct A { W w; int k = 4; }' and a W with a constructor left the default of k, 0, with no word, and `{"x", 5}' over
%% `W(const char *)' was LLVM's parser's error
cpp_expr(Ctx, '$agg_at'(Place, C, Items), stmt_expr(block(Ss))) :- !, cpp_class_l(C, cls(_, Data, _, _, _)), cpp_agg_values(Data, Items, Es), cpp_exprs(Ctx, Es, Es1), ( nb_getval('$cpp_in_lib', no), nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), cpp_aggregate_inits(Data, Es1, Place, L, Ss0), append(Ss0, [expr(0, int(0))], Ss).   % its items' faults at the statement's line (1.6.214)
cpp_expr(Ctx, ccast(dynamic, T0, X), E) :- !, cpp_type(T0, T), cpp_expr(Ctx, X, X1), cpp_dynamic_cast(T, X1, E).
cpp_expr(_, throw(none), eh_rethrow) :- !, cpp_eh_needed(throw_requires_exceptions), nb_setval('$cpp_eh_used', yes).
cpp_expr(Ctx, throw(E), stmt_expr(block([declaration(0, none, VP, [var(X, VP, eh_alloc(sizeof_type(T)))]), expr(0, NewE), expr(0, eh_throw(id(X), R, D))]))) :- !,
    cpp_eh_needed(throw_requires_exceptions), nb_setval('$cpp_eh_used', yes),
    (   E = call(id(C), As), atom(C), cpp_class_l(C, _), cpp_has_ctors(C)                % `throw E(2)': the object made IN the exception's memory, C++17's guaranteed elision (0.110) -- it had been built in a temporary and copied, and the temporary never destroyed
    ->  cpp_type(base([], [typedef(C)]), T), cpp_exprs(Ctx, As, Args), cpp_functional_del_check(C, Args)
    ;   cpp_expr(Ctx, E, E1), cpp_throw_set_check(E1),
        ( ccl_type_of(E1, T0), T0 \== unknown -> true ; cpp_refuse(0, throw_of_untyped(E)) ), ( T0 = ref(_, T01) -> true ; T0 = rref(_, T01) -> true ; T01 = T0 ), cpp_inc_handler(throw, T01),
        ccl_unref(T0, T1), ccl_resolve_type(T1, T2), ( T2 = arr(_, El) -> T3 = ptr([], El) ; T2 = fn(_, _, _) -> T3 = ptr([], T2) ; T3 = T2 ), cpp_strip_top(T3, T), ( cpp_throw_movable(E) -> H0 = local ; H0 = copy ), cpp_value_copied_check(T, E1, H0), ( cpp_class_of_type(T, EC), \+ cpp_has_ctors(EC), cpp_own_prvalue(E1, EC) -> cpp_temp_elide(E1, E2) ; H0 == local, cpp_class_of_type(T, _), \+ cpp_type_const(T1), cpp_lvalue(E1) -> E2 = move(E1) ; E2 = E1 ), Args = [E2] ),   % a function by its pointer (1.6.214; [except.throw]/3): `throw f;' was `invalid application of 'sizeof' to a function type' ... a local's name is moved into the exception (1.6.214; [class.copy.elision]/3): it was copied, and refused where the copy is deleted
          % an aggregate's temporary is the exception object (1.6.196)
    cpp_throw_dtor(Ctx, T), VP = ptr([], base([], [void])), ccl_gensym('$exn', X), ccl_declare(X, VP),
    cpp_new_at([id(X)], T, Args, NewE), ( Args == [nullptr] -> R = rtti(ext('_ZTIDn')) ; cpp_rtti_of_type(T, R) ),   % `throw nullptr' throws a std::nullptr_t (0.180), which a pointer handler catches as null
    ( cpp_class_of_type(T, C), cpp_dtor(C, DName) -> D = id(DName) ; D = nullptr ).
cpp_expr(Ctx, arrow(this, N), arrow(id(this), N)) :- atom(N), cpp_closure_this(Ctx, _), \+ ( cpp_fsig_now(fsig(member, C, operator('()'), _, _, _, _, _)), C == Ctx ), cpp_class_l(Ctx, cls(_, Data, _, _, _)), memberchk(member(_, N, _), Data), !.   % every member of it in its own copy, assignment and destruction (1.6.196): `[this, q]' over a class's value
cpp_expr(Ctx, arrow(this, '$this'), arrow(id(this), '$this')) :- cpp_closure_this(Ctx, _), !.   % the closure's OWN member holding the captured object, named by a generated body (its destructor's, its copy's): the closure's this, never the enclosing object's (0.101)
cpp_expr(Ctx, arrow(this, N), arrow(id(this), N)) :- atom(N), cpp_closure_this(Ctx, _), nb_current('$cpp_fsig', F), cpp_closure_special(F, Ctx), cpp_class_l(Ctx, cls(_, Data, _, _, _)), memberchk(member(_, N, _), Data), !.   % ... and a capture in the closure's own destructor and copy (1.6.196): `[name = name, this]' destroyed the enclosing object's `name', and its own never
cpp_expr(Ctx, this, E) :- cpp_closure_this(Ctx, _), !, cpp_closure_object([], E).      % inside a lambda that captured it, `this' is the enclosing object's address
cpp_expr(Ctx, '$cpp_fill'(P0, T0, A), stmt_expr(block(Ss1))) :- !, cpp_expr(Ctx, P0, P), cpp_type(T0, T1), cpp_tls_plain(T1, T), cpp_expr(Ctx, A, V), cpp_elem_from(T, P, V, 0, Ss, []), append(Ss, [expr(0, cast(base([], [void]), int(0)))], Ss1).   % an aggregate made member by member where it stands (1.6.196)
cpp_expr(Ctx, '$cpp_make'(P0, _, A), E) :- !, cpp_expr(Ctx, P0, P), cpp_expr(Ctx, A, A1), ( cpp_prvalue_in_place(A1, P, S) -> E = stmt_expr(block([S, expr(0, cast(base([], [void]), int(0)))])) ; cpp_temp_elide(A1, A2), E = born(P, A2) ).   % an object made by a prvalue of its class, where it stands (1.6.196, cpp_made_by/3)
cpp_expr(Ctx, compound_lit(_, init('$il'(ET, Items))), E) :- !, cpp_init_list(Ctx, ET, Items, E).   % a list of objects that waited for the walk (1.6.214, cpp_init_list/3)
cpp_expr(_, '$cpp_walked'(E, Ts), E) :- !, ( nb_current('$cpp_temps', Ts0), is_list(Ts0) -> append(Ts, Ts0, Ts1), nb_setval('$cpp_temps', Ts1) ; true ).   % ... its temporaries the full-expression's that it stands in now (1.6.300)
cpp_expr(_, '$cpp_walked'(E), E) :- !.                                                  % walked already, by the `auto' deduction
cpp_expr(Ctx, '$member_init'(E), E1) :- !, cpp_expr(Ctx, E, E1).
cpp_expr(Ctx, '$own_init'(P0, E0), E) :- !, cpp_expr(Ctx, P0, P), cpp_expr(Ctx, E0, E1), ( E1 = move(X) -> true ; X = E1 ),   % (cpp_init_set/5)
    (   cpp_class_of_type_of(P, C), cpp_class_of_type_of(X, D), ( D == C -> Y = X ; cpp_class_fits(D, C), cpp_base_sub(D, C, X, Y) )
    ->  ( cpp_prvalue_in_place(E1, P, S) -> E = stmt_expr(block([S, expr(0, cast(base([], [void]), int(0)))])) ; cpp_temp_elide(Y, A2), E = born(P, A2) )
    ;   cpp_expr(Ctx, assign('=', P0, E0), E) ).
cpp_expr(Ctx, '$cpp_arr_same'(A, B), E) :- !, cpp_expr(Ctx, A, A1), cpp_arg_type(A1, T0), ccl_unref(T0, T), ( catch(ccl_resolve_type(T, arr(Bd, _)), _, fail), catch(cpp_const_value(Bd, K), _, fail), integer(K) -> true ; cpp_refuse(0, comparison_of_arrays) ), K1 is K - 1,   % (1.6.214, cpp_cmp_pieces/4)
    findall(pc(index(A, int(I)), index(B, int(I)), none), between(0, K1, I), Ps), cpp_eq_conj(Ps, C), cpp_expr(Ctx, C, E).
cpp_expr(Ctx, '$value_from'(K, T, E), E1) :- !, cpp_expr(Ctx, E, X), cpp_value_from(K, T, X, E1).   % (1.6.214, cpp_member_value/4)
cpp_expr(_, '$direct_null', nullptr) :- !.   % (1.6.214, cpp_direct_bool/3)
cpp_expr(_, '$paren_list'(TX, I), _) :- !, cpp_item_at(I, cpp_refuse_stmt(paren_init_list(TX))).   % 1.6.196 (cpp_braced_args/3)
cpp_expr(Ctx, '$narrow_checked'(T, X), X1) :- !, cpp_expr(Ctx, X, X1), cpp_item_at(X, cpp_narrow_direct(cpp_narrow_check(T, X1))).   % a braced scalar's item, its narrowing asked (1.6.75, cpp_narrow_check/2)                         % a scalar member's initializer, which the desugaring writes as an assignment (1.6.29, cpp_assign_int_ptr/3)
%% A USER-DEFINED LITERAL ([lex.ext], [over.literal]; 0.117): the call of its literal operator over the literal as the standard hands it
%% over -- an integer literal as an `unsigned long long', a floating one as a `long double', a string as its pointer and its length,
%% a character as itself. The operator is a free operator, `op.literal_<suffix>.<arity>', the program's own or a header's
%% (cpp_index_name), chosen among its overloads by the argument types: libc++'s `operator""s(const char *, size_t)', `operator""ms(
%% unsigned long long)' beside `operator""ms(long double)'. A NUMERIC LITERAL WHOSE SUFFIX HAS NO COOKED OPERATOR (1.6.88; [lex.ext]/3,
%% /4) -- none of an `unsigned long long' for an integer, none of a `long double' for a floating one -- is the RAW operator's call
%% over its text, `operator""_r("42")', and else the NUMERIC LITERAL OPERATOR TEMPLATE's over its characters, `operator""_t<'1',
%% '2', '3'>()' (cpp_udl_raw/3): each was `not lowered yet' or `no matching function'. An integer's text is its value's decimal
%% digits, which a hexadecimal, an octal or a binary literal's spelling is not.
cpp_expr(Ctx, udl(any(Ss), Lit), E) :- !, findall(S, ( member(S, Ss), catch(cpp_unevaluated(cpp_expr(Ctx, udl(S, Lit), _)), error(not_lowered(_), _), fail) ), Fs), ( Fs = [_, _|_] -> Fs = [S1|_], cpp_lit_real(S1, S2), cpp_refuse_stmt(fault(['call to \'operator""', S2, '\' is ambiguous'])) ; Fs = [S1] -> true ; Ss = [S1|_] ), cpp_expr(Ctx, udl(S1, Lit), E).   % the operators that a literal's place finds in several namespaces (1.6.295, cpp_lit_units/2)
cpp_expr(Ctx, udl(Sfx, spelled(Lit, A)), E) :- !, ( atom_codes(A, Cs), cpp_udl_raw(Sfx, Lit, Cs, G) -> cpp_expr(Ctx, G, E) ; cpp_expr(Ctx, udl(Sfx, Lit), E) ).   % an integer's own spelling, `0x1F_r' (1.6.100, ccl_udl_spelled/4)
cpp_expr(_, udl(Sfx, int(big(A))), _) :- nb_getval('$cpp_in_lib', no), sub_atom(Sfx, 0, 1, _, '_'), pp_big_past64(A), !, cpp_refuse_stmt(big_literal).   % a cooked operator's literal past 64 bits; a raw one's is its text (1.6.214)
cpp_expr(Ctx, udl(Sfx, Lit), E) :- memberchk(Sfx, [i, if, il]), \+ cpp_cplxlit_visible(Sfx), !, cpp_udl_imag(Sfx, Lit, G), cpp_expr(Ctx, G, E).   % `3i', `2.0i': GNU's imaginary literal where no literal operator of <complex> is visible (0.179, cpp_cplxlit_visible/1)
cpp_expr(Ctx, udl(Sfx, Lit), E) :- cpp_udl_raw(Sfx, Lit, G), !, cpp_expr(Ctx, G, E).
cpp_expr(Ctx, udl(Sfx, Lit), E) :- !, cpp_udl_args(Lit, As), length(As, K), length(Qs, K), cpp_free_operator(literal(Sfx), Qs, Name), cpp_udl_check(Sfx, Lit), cpp_expr(Ctx, call(id(Name), As), E).
%% A LITERAL OPERATOR TEMPLATE CALLED BY ITS NAME WITH ITS ARGUMENTS WRITTEN ([over.literal]/5; 1.6.98), `operator""_t<'1', '2'>()', is
%% the template keyed as a free operator of no parameter, as `12_t' calls it (cpp_udl_raw/3); its read was `syntax error'
%% ... a literal operator called by its name, `operator""_a(3)' ([over.literal]/8; 1.6.218): a valid program that stopped with cocolog's type_error
cpp_expr(Ctx, call(id(operator(literal(Sfx))), As), E) :- atom(Sfx), length(As, K), length(Qs, K), cpp_free_operator(literal(Sfx), Qs, Name), !, cpp_expr(Ctx, call(id(Name), As), E).
cpp_expr(Ctx, F, E) :- ( F = id(operator(literal(Sfx))) ; F = scoped(_, operator(literal(Sfx))) ), atom(Sfx), findall(Ps, cpp_udl_fn(Sfx, Ps), [Ps1]), cpp_free_operator(literal(Sfx), Ps1, Name), !, cpp_expr(Ctx, id(Name), E).   % ... and as a value, the one that the program has
cpp_expr(Ctx, call(id(operator(Op)), As), E) :- nb_getval('$cpp_in_lib', no), \+ cpp_alloc_op(Op), Op \= literal(_), Op \= conv(_), Op \== '()', Op \== '[]', Op \== '->', Op \== '=',
    \+ ( Ctx \== none, catch(cpp_has_member(Ctx, operator(Op)), _, fail) ), !, cpp_free_operator(Op, As, N), cpp_expr(Ctx, call(id(N), As), E).   % A FREE OPERATOR CALLED BY ITS NAME, `operator+(s, t)' (1.6.196; [over.oper.general]/5): it was `undeclared(operator(+))'
cpp_expr(Ctx, call(scoped(_, tmpl(operator(literal(Sfx)), Ts)), As), E) :- atom(Sfx), !, cpp_expr(Ctx, call(tmpl(operator(literal(Sfx)), Ts), As), E).   % ... by its namespace, whose suffix it is (1.6.295)
cpp_expr(Ctx, call(tmpl(operator(literal(Sfx)), Ts), As), E) :- atom(Sfx), cpp_free_operator(literal(Sfx), [], TN), catch('$cpp_tmpl'(TN, _, _), _, fail), !, cpp_expr(Ctx, call(tmpl(TN, Ts), As), E).
%% A BIT-FIELD OF AN ANONYMOUS UNION IS THE MEMBER OF THE UNION'S OBJECT (1.6.134; [class.union.anon]/1): no reference names a
%% bit-field's place, so each use of the name is written `<object>.name' here -- a block's by the mark in its frame, which an
%% inner declaration of the name hides, a namespace's by its fact, which a local of the name hides
cpp_expr(Ctx, id(N), E) :- nb_current('$cpp_anon_bits', yes), atom(N), cpp_anon_bit(N, at(X)), !, cpp_expr(Ctx, X, E).
cpp_expr(Ctx, id(N), E) :- nb_current('$cpp_anon_bits', yes), atom(N), cpp_anon_bit(N, Obj), !, cpp_expr(Ctx, member(id(Obj), N), E).
%% A QUALIFIED NAME OF AN OBJECT THAT A LOCAL OF THE NAME HIDES IS THE NAMESPACE'S (1.6.193; [basic.lookup.qual], [basic.scope.hiding]/4): `n::t'
%% and `::t' beside a local `t' were the local, with no word, since the tables hold one name. The object is reached through a
%% reference of the unit's own, `static T &$glob.t = t;', whose initializer stands where no local does (cpp_hidden_global/3); an
%% integer constant is its value
%% A TYPE OF THE PATH'S NAMESPACE WHOSE NAME ANOTHER SCOPE'S FUNCTIONS HAVE IS THE TYPE (1.6.214; [expr.type.conv]/1): `n::f(3)' over `namespace n { typedef
%% long f; }' beside two functions ::f called one of them, with no word
cpp_expr(Ctx, call(scoped(P, N), As), E) :- atom(N), nb_current('$cpp_in_lib', no), catch('$cpp_ns_ty'(_, N), _, fail), cpp_ns_only(P), findall(S, ( member(S, P), S \== global ), NP), NP \== [], '$cpp_ns_ty'(R, N), append(_, NP, R), \+ catch(cpp_ns_key(P, N, _), _, fail), \+ ( nb_current('$ccl_prog_nsdecl', Nds), memberchk(R-N, Nds) ),   % (a function that the namespace has beside it is the name's)
    \+ catch('$cpp_own_ns'(N, R), _, fail), \+ cpp_class_l(N, _), catch(ccl_gdeclared(N, FT), _, fail), catch(ccl_resolve_type(FT, fn(_, _, _)), _, fail), !, ( As = [A] -> true ; As == [], A = int(0) ), cpp_expr(Ctx, ccast(functional, base([], [typedef(N)]), A), E).
%% ... AND A NAME THAT THE PATH'S NAMESPACE HAS NOT IS REFUSED (1.6.214, cpp_ns_lacks/3)
cpp_expr(_, X, _) :- ( X = scoped(P, N) ; X = addr(scoped(P, N)) ; X = call(scoped(P, N), _) ), atom(N), nb_current('$cpp_in_lib', no), cpp_ns_lacks(P, N, Q), !,
    cpp_ns_words(P, T), ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( cpp_local(N) -> L1 is L + 1, PL = decl(N, L1) ; PL = any_decl(N, L) ), ( ( Q == [] ; cpp_local(N) ) -> G = simply(N), G1 = N ; append(Q, [N], Q1), atomic_list_concat(Q1, '::', G), G1 = G ), cpp_refuse_prog(with_notes(no_member_but(N, T, G), [n(PL, ['''', G1, ''' declared here'])])).
%% THE ADDRESS OF A MEMBER'S NAME IN PARENTHESES IS NO POINTER TO MEMBER ([expr.unary.op]/4; 1.6.284): `&(A::f)' was one, and is the address of a member named with no object
cpp_expr(Ctx, addr(paren(X)), E) :- !, ( Ctx == none, X = scoped(P, N), nb_getval('$cpp_in_lib', no), catch(cpp_scope_class(P, C), _, fail), atom(C), \+ cpp_lib_class(C), ( cpp_method_only(C, N) -> W = nonstatic_no_object ; catch(cpp_data_member(C, N, _), _, fail), W = fault(['invalid use of non-static data member \'', N, '\'']) ) -> cpp_refuse_prog(W) ; cpp_expr(Ctx, addr(X), E) ).
cpp_expr(_, addr(scoped(P, N)), addr(id(G))) :- atom(N), cpp_hidden_global(P, N, T), !, cpp_glob_alias(N, T, G).
cpp_expr(Ctx, call(scoped(P, N), As), E) :- atom(N), cpp_hidden_global(P, N, T), !, cpp_glob_alias(N, T, G), ( catch(cpp_class_of_type(T, _), _, fail) -> cpp_expr(Ctx, call(member(id(G), operator('()')), As), E) ; cpp_expr(Ctx, call(id(G), As), E) ).   % `n::fp(3)' of a pointer to a function or an object with an operator()
cpp_expr(_, scoped(P, N), E) :- atom(N), cpp_hidden_enumerator(P, N, V), !, ( cpp_ns_enum_tag(P, N, _, Tag) -> E = cast(base([], [typedef(Tag)]), int(V)) ; ccl_enumerator_tag(N, Tag) -> E = cast(base([], [typedef(Tag)]), int(V)) ; E = int(V) ).   % an enumerator hidden so, its value
cpp_expr(_, scoped(P, N), E) :- atom(N), cpp_hidden_through(P, N, T), !, cpp_glob_accessor(N, T, G), E = call(id(G), []).   % a reference and a thread's object, by a function that gives it
cpp_expr(_, scoped(P, N), E) :- atom(N), cpp_hidden_global(P, N, T), !, ( catch(ccl_named_constant(N, V), _, fail), integer(V) -> E = cast(T, int(V)) ; cpp_glob_alias(N, T, G), E = id(G) ).
cpp_expr(Ctx, X, E) :- nb_current('$cpp_anon_bits', yes), ( X = id(N), atom(N), \+ cpp_local(N) -> true ; X = scoped(_, N), atom(N) ), !,   % ... a namespace's, after the lookup of the name (1.6.193)
    nb_setval('$cpp_anon_bits', looked), ( catch(cpp_expr(Ctx, X, E0), Err, ( nb_setval('$cpp_anon_bits', yes), throw(Err) )) -> nb_setval('$cpp_anon_bits', yes) ; nb_setval('$cpp_anon_bits', yes), fail ),
    ( ( E0 = id(K) ; E0 = scoped(P, K0), atom(K0), ( cpp_ns_key(P, K0, K) -> true ; K = K0 ) ), atom(K), catch('$cpp_anon_bit'(K, Obj, F), _, fail) -> cpp_expr(Ctx, member(id(Obj), F), E) ; E = E0 ).
cpp_expr(Ctx, this, _) :- ( cpp_static_body_now(Ctx) -> true ; Ctx == none, nb_getval('$cpp_in_lib', no), cpp_fsig_now(fsig(free, none, _, _, _, _, _, _)), \+ cpp_local(this) ), !, ( cpp_xobj_body_now -> cpp_refuse_prog(fault(['invalid use of \'this\' in a function with an explicit object parameter'])) ; cpp_refuse_prog(static_this) ).   % `this' IN A STATIC MEMBER FUNCTION (1.6.28; [expr.prim.this]/3), below
cpp_expr(Ctx, this, _) :- cpp_closure_uncaptured(Ctx, _, K), !, cpp_unthis_refuse(Ctx, K, this).
cpp_expr(Ctx, this, E) :- nb_current('$cpp_uneval', yes), cpp_closure_unthis(Ctx, EC, K), !, ( K == member -> cpp_null_object(EC, E) ; cpp_unthis_words(K, this, W), cpp_refuse_prog(W) ).   % ... unevaluated, typed (1.6.31)   % ... AND IN A LAMBDA THAT CAPTURED NO `this' (1.6.29), below
cpp_expr(_, this, id(this)) :- !.
cpp_expr(_, E, E) :- \+ compound(E), !.
%% A LOCAL OBJECT THAT IS NO FUNCTION HIDES THE FILE'S FUNCTION OF ITS NAME IN A CALL TOO (1.6.218; [basic.lookup.unqual]/1, [expr.call]/1): `int f = 3; f(3);' beside
%% `int f(int)' called the file's f, with no word, the lowering's road for a path's call whose name is flat (ir_call/4); the program's own term is asked here
cpp_expr(_, call(id(F), _), _) :- atom(F), nb_current('$cpp_in_lib', no), ccl_fr_find('$ccl_scope', F, LT), nonvar(LT), catch(ccl_gdeclared(F, GT), _, fail), nonvar(GT), GT = fn(_, _, _),
    ccl_unref(LT, LT1), catch(ccl_resolve_type(LT1, R), _, fail), ( ccl_is_arith(R) -> true ; R = arr(_, _) -> true ; R = ptr(_, _), \+ ir_callable_type(R) ), catch(ir_val_text(id(F), LT1, B), _, fail), !, cpp_refuse_prog(not_callable(B)).
cpp_expr(Ctx, call(addr(id(N)), As), E) :- atom(N), nb_current('$cpp_in_lib', no), '$cpp_consteval'(N), \+ cpp_local(N), !, cpp_expr(Ctx, call(id(N), As), E).   % `(&sq)(4)', an immediate invocation (1.6.196)
cpp_expr(_, id(N), _) :- nb_current('$cpp_amb_any', yes), '$cpp_amb'(N, _, _), !, cpp_amb_refuse(N).   % (1.6.282)
cpp_expr(Ctx, id(N), E) :- cpp_block_used(Ctx, N), !, cpp_expr(none, id(N), E).
cpp_expr(Ctx, id(N), E) :- !,
    (   cpp_local(N) -> E = id(N)
    ;   ccl_func_name(N) -> cpp_fsig_literal(N, E)                                             % `__func__', `__FUNCTION__', `__PRETTY_FUNCTION__': the function's own name, as clang spells it (0.166, below)
    ;   Ctx = self(C, SN), cpp_data_member(C, N, []) -> E = member(id(SN), N)                   % C++23: a capture, through the closure's explicit object parameter
    ;   cpp_static_body_now(Ctx), cpp_data_member(Ctx, N, _) -> cpp_static_use_refuse(N)   % ... a member that is not static, in a static member function (1.6.28), below
    ;   Ctx \== none, nb_current('$cpp_uneval', yes), cpp_xobj_body_now, cpp_data_member(Ctx, N, Hops) -> cpp_null_object(Ctx, P9), cpp_access(P9, N, Hops, E)   % ... unevaluated, in a function with an explicit object parameter, which has no `this' (1.6.281)
    ;   Ctx \== none, cpp_data_member(Ctx, N, Hops) -> cpp_check_access(Ctx, Ctx, N), cpp_access(id(this), N, Hops, E)
    ;   Ctx \== none, cpp_static_value(Ctx, N, V) -> E = V                                    % a static const with a constant, named bare inside its class: the constant, as `C::value' already folds
    ;   Ctx \== none, cpp_static_use(Ctx, N, Name) -> E = id(Name)
    ;   \+ nb_current('$cpp_uneval', yes), cpp_nested_use(Ctx, N, data, W) -> cpp_refuse_prog(W)   % ... an enclosing class's, which no object of the nested class has (1.6.214, below)
    ;   nb_current('$cpp_uneval', yes), cpp_nested_use(Ctx, N, data, _), cpp_nested_outer(Ctx, N, EN), cpp_data_member(EN, N, HN) -> cpp_null_object(EN, PN), cpp_access(PN, N, HN, E)   % ... typed in an operand that is not evaluated
    ;   Ctx == none, cpp_class_ctx(Cx), cpp_static_value(Cx, N, V) -> E = V                    % A HIDDEN FRIEND is in the scope of the class it is written in ([class.friend]/7; 0.117): its body is walked with no `this', in the class's words, and a static const named bare there is the class's (libc++'s `__bit_iterator::__bits_per_word' in the friend `operator-')
    ;   Ctx == none, cpp_class_ctx(Cx), cpp_static_use(Cx, N, Name) -> E = id(Name)
    ;   cpp_closure_this(Ctx, EC), cpp_data_member(EC, N, Hops) -> cpp_closure_member(N, Hops, E)   % a lambda's captured this: the enclosing object's member
    ;   cpp_closure_this(Ctx, EC), cpp_static_use(EC, N, Name) -> E = id(Name)
    ;   cpp_closure_uncaptured(Ctx, EC, K), cpp_data_member(EC, N, _) -> cpp_unthis_refuse(Ctx, K, use(N))   % ... a member of the enclosing class in a lambda that captured no `this' (1.6.29), below
    ;   nb_current('$cpp_uneval', yes), cpp_closure_unthis(Ctx, EC, _), cpp_data_member(EC, N, Hops) -> cpp_null_object(EC, P), cpp_access(P, N, Hops, E)   % ... unevaluated, typed (1.6.31)
    ;   cpp_lconsts_now(LCf), memberchk('$cvf'(N)-flt(FK, FX), LCf) -> ( FK == wide -> cpp_eval_wide_term(FX, E) ; FK == float -> E = cast(base([], [float]), float(FX)) ; E = float(FX) )   % ... a floating one's too
    ;   nb_getval('$cpp_in_lib', no), cpp_encl_path(Ctx, id(N), T9, V9), cpp_encl_term(T9, V9, E9) -> E = E9   % (1.6.219)
    ;   ccl_body_constant(N, V0), V0 \= agg(_, _) -> cpp_lconst_typed(N, V0, E)                              % A CONSTANT OF THE FUNCTION A CLOSURE OR A LOCAL CLASS IS MADE IN, read with no capture (0.258; [expr.prim.lambda.capture]/7): its value -- `undeclared(n)' in the body's function
    ;   cpp_static_fn_value(Ctx, N, E0) -> E = E0                                           % A STATIC MEMBER FUNCTION NAMED BARE AS A VALUE (0.126), below
    ;   nb_current('$cpp_uneval', yes), cpp_outer_named(Ctx, N, EC, Hops) -> cpp_null_object(EC, P), cpp_access(P, N, Hops, E)   % ... unevaluated, typed (1.6.214, cpp_outer_named/4)
    ;   cpp_outer_member(Ctx, N, data, W) -> cpp_refuse_prog(W)                              % a member of the class around a nested or a local one, which has no object of it (1.6.214), below
    ;   cpp_using_key(N, K), cpp_using_value(K, E0) -> E = E0                                  % A HEADER'S KEYED OBJECT OR FUNCTION NAMED BARE through a using of its namespace (0.161; cpp_using_value)
    ;   cpp_global_const(N, V) -> E = V                                                       % a file-scope `const' of integral type with a constant initializer: the constant (below)
    ;   cpp_global_var(N, GName) -> E = id(GName)                                            % a library header's extern global: the symbol the shipped binary exports
    ;   cpp_lazy_fn_value(N, Name) -> E = id(Name)                                          % A HEADER'S FUNCTION NAMED AS A VALUE -- `cout << std::hex', the manipulator handed to the inserter as a pointer -- is emitted as a call would emit it: it was declared, never defined, and the link named nineteen manipulators
    ;   nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_uneval', yes), cpp_name_no_value(Ctx, N, W) -> cpp_refuse_prog(W)
    ;   E = id(N) ).
%% A FUNCTION TEMPLATE-ID NAMED AS A VALUE -- `&__thread_proxy<_Gp>', handed to pthread_create by libc++'s std::thread, or `f<int>' given to a
%% function-pointer parameter -- is the function of the instance its EXPLICIT arguments name ([temp.arg.explicit]/4, [over.over]/2; 0.117):
%% there is no call to deduce from, so every template parameter must be given or defaulted, and the first overload of the name whose
%% constraints hold is the one (cpp_explicit_instance). The instance is emitted as any is; the value is its name, the address under `&'.
%% ... A STATIC MEMBER TEMPLATE'S NAMED BARE IN ITS CLASS FIRST (1.6.214; [basic.lookup.unqual]/8): `static int (*const t[])(int) = { sz<Ts>... };' and `&sz<char>' in a
%% member function were `not lowered yet'
cpp_expr(Ctx, tmpl(M, TArgs0), E) :- cpp_bare_mt_value(Ctx, M, TArgs0, E), !.
cpp_expr(_, addr(X), addr(id(Name))) :- cpp_fn_template_id(X, F, TArgs), !, cpp_call_targs(TArgs, TArgs1), cpp_explicit_instance(F, TArgs1, Name).
cpp_expr(_, X, id(Name)) :- cpp_fn_template_id(X, F, TArgs), !, cpp_call_targs(TArgs, TArgs1), cpp_explicit_instance(F, TArgs1, Name).
%% A STATIC MEMBER TEMPLATE-ID NAMED AS A VALUE -- `dispatcher<Is...>::template dispatch<F, Vs...>', which libc++ 18's std::visit stores in
%% an array of function pointers -- is the function of the instance its explicit arguments name, as a free function template's is (above):
%% a thunk over the instance's own parameters, as a static method named as a value is (cpp_static_thunk; the instance takes a null `this').
cpp_expr(_, addr(scoped(Path, tmpl(M, TArgs0))), addr(id(Thunk))) :- cpp_member_template_id(Path, M, C), !,
    cpp_targ_values(TArgs0, TArgs), cpp_member_explicit_instance(C, M, TArgs, Name), cpp_instance_thunk(C, Name, Thunk).
cpp_expr(_, scoped(Path, tmpl(M, TArgs0)), id(Thunk)) :- cpp_member_template_id(Path, M, C), !,
    cpp_targ_values(TArgs0, TArgs), cpp_member_explicit_instance(C, M, TArgs, Name), cpp_instance_thunk(C, Name, Thunk).
%% ... AND A MEMBER TEMPLATE'S THAT IS NOT STATIC, `&V::mine<char>', is a pointer to the instance ([temp.arg.explicit]/4; 1.6.214): it was a type error with no line
cpp_expr(Ctx, addr(scoped(Path, tmpl(M, TArgs0))), E) :- atom(M), catch(cpp_scope_class(Path, C), error(not_lowered(_), _), fail), cpp_mt_owner(C, M, O), !, cpp_check_access(Ctx, O, M), cpp_mt_address(O, M, TArgs0, E).
%% `&C::f' OF A STATIC MEMBER FUNCTION IS AN ORDINARY POINTER TO FUNCTION ([expr.unary.op]/3: a pointer to member is only
%% for a non-static member; 0.160): the thunk the function's name as a value is (cpp_static_thunk). It took the member
%% pointer road, `{ ptr, i64 }', and `int (*p)(int, int) = &M::sum;' was an `inttoptr' of a struct that LLVM refused
cpp_expr(_, addr(X), addr(E)) :- compound(X), ( X = tmpl(_, _) ; X = scoped(_, tmpl(_, _)) ), catch(cpp_vt_address(X, E), error(not_lowered(_), _), fail), !.   % a constant variable template's object (1.6.196)
cpp_expr(_, addr(scoped(Path, N)), _) :- atom(N), nb_getval('$cpp_in_lib', no), catch(cpp_scope_class(Path, C), _, fail), atom(C), catch('$cpp_mem_del'(C, N, _, Ps, _), _, fail), cpp_member_deleted_alone(C, N), !, cpp_del_mark(use, C, N, Ps), cpp_refuse_stmt(deleted_use).   % `&A::q' of a deleted one (1.6.284)
cpp_expr(Ctx, addr(scoped(Path, N)), E) :- atom(N), cpp_scope_class(Path, C0), cpp_static_method_class(C0, N, C), cpp_static_method(C, N, Name), !,
    cpp_check_access(Ctx, C, N), ( cpp_static_set(C, N) -> E = '$staticfn'(C, N) ; cpp_static_thunk(C, N, Name, Thunk), E = addr(id(Thunk)) ).   % several of the name: the target chooses (1.6.38, cpp_static_set/2)
cpp_expr(Ctx, addr(scoped(Path, N)), addr(id(Name))) :- ( atom(N) ; N = operator(_) ), nb_getval('$cpp_in_lib', no), cpp_scope_class(Path, C0), catch(cpp_method_at(C0, N, C), _, fail), \+ cpp_lib_class(C), cpp_xobj_method(C, N, Name), !, cpp_check_access(Ctx, C, N).   % ... AND OF ONE WITH AN EXPLICIT OBJECT PARAMETER THE FUNCTION'S (1.6.281; [expr.unary.op]/3): `int (*p)(V &) = &V::f;' was refused, a pointer to a member
cpp_expr(Ctx, addr(scoped(Path, N)), '$staticfn'(C, N)) :- atom(N), cpp_scope_class(Path, C0), cpp_static_mt_of(C0, N, C), !, cpp_check_access(Ctx, C, N).   % a static member function template's (1.6.214)
%% `&C::m' IS A POINTER TO MEMBER ([expr.unary.op]/4): the address of the one function this compiler emits for
%% that method, wrapped in a cast to the member-pointer type so the deduction and the traits read it for what it
%% is (cpp_type's memptr clause). A method with several overloads has no target here to choose by, a VIRTUAL one
%% would need a table index in the value, and a DATA member an offset: each is refused by name.
cpp_expr(Ctx, addr(scoped(Path, N)), E) :- atom(N), cpp_scope_class(Path, C), \+ cpp_static_member(C, N, _), !, cpp_ptm_access(Ctx, C, N), ( nb_getval('$cpp_in_lib', no), cpp_bits_member(C, N) -> cpp_refuse_stmt(address_of_bitfield) ; true ), cpp_member_address(C, N, E).   % the member's ACCESS where its address is taken (0.127)
cpp_expr(Ctx, addr(scoped(Path, N)), E) :- N = operator(_), cpp_scope_class(Path, C), \+ cpp_static_method(C, N, _), !, cpp_check_access(Ctx, C, N), cpp_member_address(C, N, E).   % ... AN OPERATOR's (0.201): `&_Fp::operator()', which libc++'s std::function guide strips to the call's signature (`std::function g{[](int x) { ... }};'), raised a type error
%% `&C::s' AND A BARE `&s' OF A STATIC DATA MEMBER ARE ITS OBJECT'S ADDRESS ([expr.unary.op]/3; 0.191): a static that folds to a
%% constant is still an object, defined linkonce with its class (cpp_static_decls), a lazy class's where its address is taken
%% (cpp_static_use). It folded to its value, and the address of `int(0)' reached the lowering (`lvalue(int(0))'): libc++'s
%% no-RTTI std::any tells its types apart by `&__unique_typeinfo<_Tp>::__id', a `static constexpr int' of each.
cpp_expr(Ctx, addr(scoped(Path, N)), addr(id(Name))) :- atom(N), cpp_scope_class(Path, C), cpp_static_member(C, N, _), !,
    cpp_check_access(Ctx, C, N), cpp_static_use(C, N, Name).
cpp_expr(Ctx, addr(id(N)), addr(id(Name))) :- atom(N), \+ cpp_local(N), cpp_bare_static_class(Ctx, N, C), !, cpp_static_use(C, N, Name).
%% `x.*pm' and `p->*pm' AS VALUES ([expr.mptr.oper]): for a pointer to a DATA member, the object's bytes at the
%% offset, as the member's type -- `*(T *) ((char *) &x + pm)'; a pointer to a member FUNCTION means something only
%% when it is called (cpp_call's memptr clauses), and named bare is refused
cpp_expr(Ctx, memptr_get(X0, F0), E) :- !, cpp_expr(Ctx, X0, X), cpp_expr(Ctx, F0, F), cpp_pm_check('.*', X, F), ( X = move(X1) -> true ; X1 = X ), cpp_memptr_read(addr(X1), F, E0), cpp_memptr_qualify(obj, X, E0, E).
cpp_expr(Ctx, memptr_arrow(X0, F0), E) :- !, cpp_expr(Ctx, X0, X), cpp_expr(Ctx, F0, F), ( cpp_op_operand(X), nb_getval('$cpp_in_lib', no), cpp_operator('->*', X, [F], none, E1), E1 \== none -> E = E1 ; cpp_arrow_star(X, F, E) ).   % a class's own `->*' first (1.6.214; [over.oper])
%% A TYPE ARGUMENT IS A TYPE (0.93): the reader gives a builtin trait's type arguments as `type(T)', and the generic walk
%% below took the term apart and read `typename add_const<_Tp>::type' inside it as an EXPRESSION -- a scoped name, which
%% is the nested type's NAME as an id -- so libc++ 18's is_copy_constructible, `__is_constructible(_Tp,
%% __add_lvalue_reference_t<typename add_const<_Tp>::type>)', compared a name with a type and answered 0 for every
%% pointer and every plain struct, and `__unwrap_iter' (guarded by is_copy_constructible of the iterator) held for nothing
cpp_expr(_, type(T0), type(T)) :- !, cpp_type(T0, T).
cpp_expr(_, sizeof(id(N)), sizeof_type(T)) :- cpp_enumr_size(N, T), !.
cpp_expr(Ctx, sizeof(X), sizeof(X1)) :- cpp_dep_operand(X), nb_current('$cpp_cur_fn', F), atom(F), F \== none, !, cpp_unevaluated(cpp_expr(Ctx, X, X1)), cpp_dep_uneval(X1).   % ... a call of a deprecated or an unavailable function under it, said as decltype's is (1.6.214): the lowering has no code of it
cpp_expr(Ctx, sizeof(X), _) :- nb_getval('$cpp_in_lib', no), ( X = id(_) ; X = member(_, _) ; X = arrow(_, _) ; X = scoped(_, _) ), catch(( cpp_operand_named(Ctx, X, X1), ccl_type_of(X1, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, arr(none, _)), \+ ( X1 = id(PN), ccl_arr_param(PN) ), ir_type_aka(T, W) ), _, fail), !, cpp_refuse_prog(incomplete_sizeof(W)).   % an array of no bound at this place (1.6.214; [expr.sizeof]/1): it was 0; a parameter's `int w[]' is a pointer ([dcl.fct]/5)
cpp_expr(Ctx, sizeof(X), _) :- nb_getval('$cpp_in_lib', no), nonvar(X), X \= sizeof(_), X \= call(_, _), catch(( cpp_unevaluated(cpp_expr(Ctx, X, X1)), cpp_inc_use_of(value, X1, C) ), _, fail), !, cpp_inc_refuse(sizeof, C).   % ... and one of a class that is not complete (1.6.214)
cpp_expr(Ctx, sizeof(X), sizeof(X1)) :- X = call(F0, _), ( F0 = id(F) ; F0 = tmpl(F, _) ), atom(F), nb_getval('$cpp_in_lib', no), catch('$cpp_fspec'(F, _, _), _, fail), !, cpp_unevaluated(cpp_expr(Ctx, X, X1)).   % a function template's call that asks no body, which a specialization may follow (1.6.214, cpp_spec_made/2)
cpp_expr(Ctx, sizeof(X), E) :- \+ nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), \+ \+ ( ck_sub_term(Y, X), nonvar(Y), Y = id(N), atom(N), \+ cpp_local(N), cpp_outer_named(Ctx, N, _, _) ), !, cpp_unevaluated(cpp_expr(Ctx, sizeof(X), E)).   % ... and in a nested class's functions, a member of the class around it (1.6.214)
cpp_expr(Ctx, sizeof(X), E) :- ( cpp_static_body_now(Ctx) ; cpp_closure_uncaptured(Ctx, _, _) ; \+ nb_current('$cpp_uneval', yes), cpp_nested_named(Ctx, X) ), !, cpp_unevaluated(cpp_expr(Ctx, sizeof(X), E)).   % ... sizeof's operand unevaluated there and in a lambda that captured no `this' (1.6.29), a member that is not static named in it ([expr.prim.id.general]/4)
cpp_expr(Ctx, sizeof(X), E) :- nb_getval('$cpp_in_lib', no), X = deref(_), catch(cpp_unevaluated(( cpp_expr(Ctx, X, X1), ccl_type_of(X1, T) )), _, fail), T = base(_, [typedef(C)]), atom(C), catch('$cpp_inst'(C, _), _, fail), catch(cpp_incomplete_class(C), _, fail), !, cpp_expr(Ctx, sizeof_type(T), E).   % AN INSTANCE THAT ONLY A POINTER NAMED IS MADE FOR ITS OBJECT'S SIZE (1.6.196; [temp.inst]/2): `sizeof(*p)' over one whose body is refused said the lowering's `sizeof(deref(id(p)))', the kept fault of the instance is its own words
cpp_expr(_, sizeof(scoped(Path, N)), sizeof_type(T)) :- atom(N), \+ memberchk(nonclass(_), Path), catch(cpp_scope_class(Path, C), _, fail), catch(cpp_class_typedef(C, N, _), _, fail), !,   % `sizeof(C::type)' OF A MEMBER TYPE IS A TYPE'S SIZE ([expr.sizeof]/1; 0.201): `sizeof(decltype(v)::value_type)' was the size of a static `vector.int.allocator.int.value_type' that is no object
    cpp_type(base([], [typedef(scoped(Path, N))]), T).
cpp_expr(Ctx, sizeof(scoped(Path, N)), sizeof(X)) :- atom(N), \+ memberchk(nonclass(_), Path), catch(cpp_scope_class(Path, C), _, fail), atom(C), catch(cpp_data_member(C, N, _), _, fail), !, cpp_unevaluated(cpp_expr(Ctx, scoped(Path, N), X)).   % `sizeof(S::a)' OF A DATA MEMBER, unevaluated (1.6.31; [expr.prim.id.general]/4): typed through a null S where no object is at hand -- it was `undeclared('S.a')'
cpp_expr(_, sizeof(scoped(Path, N)), sizeof_type(T)) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_plain_scoped(Path, N, T0), !, ccl_unref(T0, T).   % ... a plain struct's (1.6.214): `invalid use of non-static data member'
cpp_expr(Ctx, sizeof(X), E) :- \+ cpp_uneval_now, \+ \+ ( ck_sub_term(S, X), nonvar(S), S = call(_, _) ), !, cpp_unevaluated(cpp_expr(Ctx, sizeof(X), E)).   % ... AND A CALL'S (1.6.214; [expr.context]/1): `if (sizeof(f(S(1))) == 4 && g(S(9)) == 9)' destroyed at its end an S that nothing had made, with no word
cpp_expr(_, scoped(Path, N), _) :- memberchk(nonclass(A), Path), !, cpp_no_prior(A), cpp_refuse(0, no_member(A, N)).   % `_Tp::value' with _Tp a scalar: no members (cpp_subst_path)
cpp_expr(_, scoped(Path, N), id(K)) :- atom(N), cpp_ns_key(Path, N, K), K \== N, ccl_enum_value(K, _), !.   % `n2::x', an enumerator two namespaces declare: its key (cpp_qualify_enum, 0.127)
cpp_expr(Ctx, scoped(Path, N), E) :- atom(N), cpp_enumerator(Ctx, Path, N, V), !, cpp_enum_scope_access(Ctx, Path), ( ( cpp_enum_path_tag(Ctx, Path, Tag) -> true ; cpp_ns_enum_tag(Path, N, _, Tag) -> true ; cpp_hdr_enum_tag(Path, N, Tag) ) -> E = cast(base([], [typedef(Tag)]), int(V)) ; E = int(V) ).   % ... OF ITS ENUM'S TYPE (0.127): a bare `int(V)', `k(Fruit::Pear)' chose `k(long)' over `k(Fruit)', and a template deduced an int   % A QUALIFIED ENUMERATOR IS ITS VALUE WHATEVER A LOCAL IS NAMED (0.94): `Kind::ptr' asks the enumerators' table directly, since flattened to `id(ptr)' it would meet the local that now shadows the bare name
%% ... an enumerator of a namespace's enumeration of no name, where another scope's enumeration has the namespace's name (1.6.300)
cpp_expr(_, scoped(Path, N), int(V)) :- atom(N), cpp_path_is_ns(Path), ccl_last(Path, S), catch(ccl_tag(S, _), _, fail), \+ cpp_ns_key(Path, N, _), \+ catch(ccl_declared(N, _), _, fail), catch(ccl_enum_value(N, V), _, fail), integer(V), !.
%% A QUALIFIED NAME OF AN OBJECT OF THE PROGRAM'S THAT NO LOCAL HIDES IS THE OBJECT, BY ITS BARE NAME (1.6.214; [expr.prim.id.qual], [basic.lookup.qual]):
%% `int *p = &::v; ... *p' was refused by the safe part, `plain pointer not consumed: 'p'', and `::tab[i]' of a constexpr array was no
%% constant, since each later pass asks an id/1 what it is and the path went through to them as it was read
%% ... an overload set by its path where the class has a member of its name keeps the path (1.6.214): `struct M { int (*k)(int) = &n::k; };' over two functions n::k was `reference to overloaded function could not be resolved'
cpp_expr(_, scoped(P, N), scoped(P, N)) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_member_hides(N), cpp_ns_only(P), ( cpp_ns_key(P, N, F) -> true ; F = N ), cpp_fn_valset(F), !.
cpp_expr(_, scoped(P, N), E) :- atom(N), cpp_plain_global(P, N), !, cpp_in_class(none, cpp_expr(none, id(N), E)).   % ... in no class's words (1.6.214): `::N' beside an enumerator N of the class was the enumerator
cpp_expr(_, scoped(Path, N), id(GName)) :- atom(N), ( cpp_ns_key(Path, N, K) -> true ; K = N ), cpp_global_var(K, GName), !.   % ... a deeper namespace's colliding object by its key (0.100)   % `std::cout': a library header's extern GLOBAL, by the symbol the shipped binary exports (a scoped name is flattened in the lowering, so it must be taken here)
cpp_expr(_, scoped(P, N), global_fn(N)) :- atom(N), cpp_hidden_function(P, N), !.   % `::k' NAMED AS A VALUE beside a local of its name, the file's function (1.6.34, cpp_global_callee/2): it was the local's value
cpp_expr(_, scoped(Path, N), id(Name)) :- atom(N), nb_getval('$cpp_in_lib', no), ( Path = [std|_] ; Path = [global, std|_] ), cpp_fn_twin_value(N, Name), !.   % `std::uncaught_exceptions' as a value beside the program's own (1.6.218)
cpp_expr(_, scoped(Path, N), E) :- atom(N), \+ cpp_scope_class(Path, _), cpp_qualified_name(N, cpp_lazy_fn_value(N, Name)), !, ( Name == N, cpp_local_object(N) -> E = global_fn(N) ; E = id(Name) ).   % `std::hex' named as a value: the header's function, emitted (the bare name's road below)
cpp_expr(_, scoped(Path, tmpl(N, Args0)), E) :- atom(N), cpp_member_vt(Path, N, MN), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(MN, Args, E).   % a member variable template's (1.6.196)
cpp_expr(_, scoped(Path, tmpl(N0, Args0)), E) :- atom(N0), \+ cpp_scope_class(Path, _), ( cpp_ns_key(Path, N0, K), cpp_variable_template(K) -> N = K ; cpp_variable_template(N0), N = N0 ), !,   % A NAMESPACE-QUALIFIED VARIABLE TEMPLATE IS ITS VALUE (0.104): `std::is_same_v<A, B>' in an expression had its value put back INSIDE the scoped path, `scoped([std], bool(false))', which the lowering met as a name
    cpp_targ_values(Args0, Args), cpp_instantiate_variable(N, Args, E).   % ... BY ITS NAMESPACE KEY FIRST (0.132): `views::empty<int>' is `views.empty', libc++'s variable template, and the bare `empty' is the function template std::empty, whose instance over `int' named `__c.empty()'
cpp_expr(Ctx, scoped(Path, N), cast(base([], [typedef(Tag)]), int(V))) :- atom(N), cpp_enum_class_tag(Path, N, Tag), cpp_enum_value(Tag, N, V), !, cpp_enum_scope_access(Ctx, Path), ( catch(cpp_scope_class(Path, AC), _, fail) -> cpp_check_access(Ctx, AC, N) ; true ).   % `Shape::Circle': of its enum's type, through the class that holds the enum (0.127)
cpp_expr(_, scoped(Path, _), _) :- cpp_inc_scope(Path), fail.   % (1.6.214)
cpp_expr(_, scoped(Path, N), _) :- cpp_path_gone(Path, N, W), !, cpp_refuse_prog(W).
cpp_expr(Ctx, scoped(Path, N), E) :- cpp_scope_class(Path, C), !, cpp_check_access(Ctx, C, N),   % the member's access (1.6.102)
    (   cpp_static_value(C, N, V) -> E = V                                                        % C::value, a static const with a constant: the constant
    ;   cpp_static_use(C, N, Name) -> E = id(Name)
    ;   cpp_static_method_class(C, N, SC), cpp_static_method(SC, N, Name) -> ( cpp_static_set(SC, N) -> E = '$staticfn'(SC, N) ; cpp_static_thunk(SC, N, Name, Thunk), E = id(Thunk) )   % `_Traits::eq' NAMED AS A VALUE: a plain function (below); several of the name wait for the target (1.6.38)
    ;   cpp_static_mt_of(C, N, SC1) -> E = '$staticfn'(SC1, N)   % ... and a member template's (1.6.214)
    ;   cpp_static_body_now(Ctx), cpp_data_member(C, N, _) -> cpp_static_use_refuse(N)   % ... and `S::a' so (1.6.28)
    ;   cpp_qualified_data_member(Ctx, C, N, E) -> true
    ;   nb_current('$cpp_uneval', yes), atom(C), cpp_data_member(C, N, Hops) -> cpp_null_object(C, P), cpp_access(P, N, Hops, E)   % AN UNEVALUATED OPERAND'S `S::a' with no object (1.6.31; [expr.prim.id.general]/4): typed through a null S -- in a lambda that captured no `this' it was `undeclared('S.a')'
    ;   Ctx == none, nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), cpp_method_only(C, N) -> cpp_refuse_prog(nonstatic_no_object)   % `A::f;' and `(A::f)()' (1.6.284; [expr.prim.id.general]/4)
    ;   cpp_scoped_none(C, N, W) -> cpp_refuse_prog(fault(W))
    ;   atomic_list_concat([C, '.', N], Name), E = id(Name) ).
%% ... an enumerator that its enumeration has not, `E::B' (1.6.214)
cpp_expr(_, scoped(Path, N), _) :- atom(N), nb_getval('$cpp_in_lib', no), last(Path, Q), atom(Q), \+ catch(cpp_scope_class(Path, _), _, fail), \+ cpp_known_namespace(Q), catch(ccl_resolve_type(base([], [typedef(Q)]), base(_, [En])), _, fail), nonvar(En), ( En = enum(T, Es) ; En = enum_class(T, Es) ), atom(T), is_list(Es),
    \+ ( member(Y, Es), compound(Y), arg(1, Y, N0), N0 == N ), \+ catch(ccl_enum_value(N, _), _, fail), !, ( Es = [enum_base(_)] -> cpp_refuse_prog(fault(['incomplete type \'', T, '\' named in nested name specifier'])) ; cpp_refuse_prog(fault(['no member named \'', N, '\' in \'', T, '\''])) ).
%% A QUALIFIED NAME WHOSE PATH NAMES NOTHING, OR WHOSE NAMESPACE HAS NOT THE NAME (1.6.214; [basic.lookup.qual]): `n::y' of no such member was `use of undeclared identifier 'y'', the bare name's
%% words, and `nosuch::x' too, where clang++ says the first part of the path that is not there; `s::a' over an object names what is no scope (cpp_qual_fault/2)
cpp_expr(_, scoped(Path, N), _) :- atom(N), nb_getval('$cpp_in_lib', no), ( cpp_qual_fault(Path, W) -> true ; cpp_ns_only(Path), cpp_declared_nowhere(Path, N), cpp_ns_words(Path, NS), W = no_member_in(N, NS) ), !, cpp_refuse_prog(W).
cpp_expr(_, base(_, [typedef(X)]), E) :- cpp_template_id(X, N, Args0), cpp_variable_template(N), !,   % a variable template READ AS A TYPE in an expression: `!__has_max_size_v<const _Ap>' -- the reader cannot tell, and unevaluated it made the negation false
    cpp_targ_values(Args0, Args), cpp_instantiate_variable(N, Args, E).
cpp_expr(_, tmpl(N, Args0), E) :- atom(N), cpp_nested_template(N, MN), cpp_variable_template(MN), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(MN, Args, E).
cpp_expr(Ctx, member(O, tmpl(N, Args0)), E) :- atom(N), cpp_unevaluated(cpp_expr(Ctx, O, O1)), cpp_class_of_type_of(O1, C), cpp_nested_template_of(C, N, MN), cpp_variable_template(MN), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(MN, Args, E).
cpp_expr(Ctx, arrow(P, tmpl(N, Args0)), E) :- atom(N), cpp_unevaluated(cpp_expr(Ctx, deref(P), O1)), cpp_class_of_type_of(O1, C), cpp_nested_template_of(C, N, MN), cpp_variable_template(MN), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(MN, Args, E).
cpp_expr(_, tmpl(N, Args0), E) :- cpp_template(N, _, declaration(_, _, _, _)), !,               % a variable template: its instance's value
    cpp_targ_values(Args0, Args), cpp_instantiate_variable(N, Args, E).
%% A BRACED TEMPORARY `T{a, b}' (the reader's braced_temp/1, version 113) of a class WITH an initializer_list constructor takes the
%% list through it FIRST ([over.match.list]/1): `std::vector<int>{5}' is one element and `std::vector<std::string>{"a", "b"}' two
%% strings, never the (size, value) or (first, last) constructors the items would fit as arguments. Any other class, a scalar, a bound
%% type parameter: the call it was, where the braces and the parentheses mean one thing.
%% AN EMPTY BRACED TEMPORARY, `T{}' (reader 224): an array's of no item, each element zero, and any other the call road's,
%% which took it as `T()' before -- the parenthesized form's own check of the value it makes not asked (cpp_paren_value_fault/2).
%% A TEMPORARY OF A CLASS TEMPLATE'S INSTANCE OVER A LAMBDA, a string literal or a class's value (1.6.294; [temp.arg.nontype]/1, [expr.type.conv]/1): `Fn<[](int a) { return a * 2; }>{}(6)' was `expected '(' for function-style cast or type construction', the
%% closure being made where a type is resolved alone
cpp_expr(Ctx, X0, E) :- ( X0 = braced_temp(call(F0, Vs)) -> B = yes ; X0 = call(F0, Vs), B = no ), nonvar(F0), ( F0 = tmpl(N, As) -> Sc = no ; F0 = scoped(_, tmpl(N, As)), Sc = yes ), atom(N), is_list(As), nb_getval('$cpp_in_lib', no), member(A, As), compound(A), functor(A, AF, _), memberchk(AF, [lambda, str, wstr, u8str, u16str, u32str, braced_temp, compound_lit]),
    ( Sc == yes -> catch(cpp_type(base([], [typedef(F0)]), T), error(not_lowered(_), _), fail) ; catch(( cpp_class_template(N, _, It), cpp_template_class_def(It) ), _, fail), cpp_type(base([], [typedef(F0)]), T) ), ( cpp_class_of_type(T, C) -> true ; cpp_rec_tag(T, C) ), !, ( B == yes -> cpp_expr(Ctx, braced_temp(call(id(C), Vs)), E) ; cpp_expr(Ctx, call(id(C), Vs), E) ).
%% A braced list that a member of the program's aggregate takes no item of is the list's fault (cpp_default_ctor_fault/3: `Y{}'
%% over a reference member, 1.6.62), of the braces with items too
cpp_expr(Ctx, X0, E) :- ( X0 = braced_temp(call(F, [V])) ; X0 = call(F, [V]) ), ( F = id(N) ; F = scoped(_, N) ), atom(N), nb_getval('$cpp_in_lib', no), V \= init(_), cpp_value_called_type(F, T), cpp_empty_copy(Ctx, T, V, E), !.
cpp_expr(Ctx, X0, E) :- ( X0 = cast(T, V) ; X0 = ccast(K, T, V), memberchk(K, [functional, static]) ; X0 = braced_temp(ccast(functional, T, V)) ), T = base(_, [typedef(_)]), nb_getval('$cpp_in_lib', no), cpp_empty_copy(Ctx, T, V, E), !.
cpp_expr(Ctx, braced_temp(ccast(functional, base([], [typedef(N)]), X)), E) :- atom(N), nb_getval('$cpp_in_lib', no), catch(cpp_type(base([], [typedef(N)]), T), _, fail), ( cpp_plain_record(T) -> true ; cpp_class_of_type(T, C9), \+ cpp_lib_class(C9), cpp_aggregate_class(C9) ), cpp_quiet_type(Ctx, X, _, XT0), \+ cpp_list_copies(XT0, T), !, cpp_expr(Ctx, braced_temp(call(id(N), [X])), E).   % `T{1}' of a template over a plain record (1.6.214): a list, and no cast
cpp_expr(_, braced_temp(call(F, Vs)), _) :- nb_getval('$cpp_in_lib', no), cpp_value_called_type(F, T), findall(item([], V), member(V, Vs), Items), cpp_ctad_caller(cpp_default_ctor_fault(T, init(Items), W)), !, cpp_refuse_stmt(W).
%% ... and one item's by a block's alias, which its substitution had written as a functional cast (1.6.214): `using L = P; L{4}.id' over `struct P { int id; };' was `no conversion from 'int' to 'L''
%% `T{k}' AND C++20'S `T(k)' OF A TEMPLATE'S INSTANCE OVER A PLAIN STRUCT IS ITS AGGREGATE (1.6.214; [expr.type.conv]/2): the read gives a functional cast, `no conversion from 'int' to 'Pl''
cpp_expr(Ctx, braced_temp(ccast(functional, T0, X)), E) :- nb_getval('$cpp_in_lib', no), X \== none, cpp_cast_agg(T0, X, C), !, cpp_expr(Ctx, braced_temp(call(id(C), [X])), E).
cpp_expr(Ctx, ccast(functional, T0, X), E) :- ccl_std_at_least(20), nb_getval('$cpp_in_lib', no), X \== none, cpp_cast_agg(T0, X, C), !, cpp_expr(Ctx, call(id(C), [X]), E).
cpp_expr(Ctx, braced_temp(call(F, [])), E) :- !, ( F = id(N), atom(N), ccl_typedef_of(N, _), cpp_array_named(id(N), T) -> cpp_expr(Ctx, compound_lit(T, init([])), E) ; cpp_call_expr(Ctx, F, [], E) ).
cpp_expr(_, compound_lit(T, init([item([field(_)|_], _)|_])), _) :- nb_getval('$cpp_in_lib', no), catch(cpp_class_of_type(T, C), _, fail), atom(C), \+ cpp_lib_class(C), cpp_not_aggregate(C), !, dr_class_spelled(C, S), cpp_refuse_stmt(fault(['initialization of non-aggregate type \'', S, '\' with a designated initializer list'])).   % (1.6.284)
cpp_expr(Ctx, braced_temp(call(F, Vs)), E) :- Vs = [_|_], nb_getval('$cpp_in_lib', no), cpp_value_called_type(F, TF), ( ( F = scoped(_, _) ; F = tmpl(_, _) ) -> catch(cpp_type(TF, T), error(not_lowered(_), _), fail) ; T = TF ), cpp_plain_record(T), \+ ( ( F = id(N9) ; F = scoped(_, N9) ), atom(N9), catch(cpp_class_template(N9, _, _), _, fail), \+ cpp_class_l(N9, _), \+ ( catch('$cpp_file_has'(N9), _, fail), catch(cpp_lib_origin(N9, yes), _, fail), catch(ccl_tag(N9, MsT), _, fail), is_list(MsT) ) ), \+ ( Vs = [V1], cpp_quiet_type(Ctx, V1, _, VT0), cpp_list_copies(VT0, T) ), !,   % OF A PLAIN STRUCT OR A UNION,
    findall(item([], V), member(V, Vs), Items0), cpp_list_sans_empty(keep, T, init(Items0), init(Items)), ( cpp_list_excess(T, Vs), ( ccl_members_of(T, []) -> true ; nb_current('$cpp_uneval', yes) ) -> cpp_refuse_stmt(excess_elements(struct)) ; true ), cpp_ns_items(Items, ItemsN), cpp_list_itemwise(T, ItemsN), cpp_narrow_list(T, init(ItemsN)), cpp_expr(Ctx, compound_lit(T, init(Items)), E).   % its list as a declaration's (1.6.214): `P{1.5, 2}' built and `P{1, 2, 3}' was `use of undeclared identifier 'P''; a class template's name is no record here, `Pr{1, "two"}' deduces it
cpp_expr(_, braced_temp(call(F, Vs)), _) :- Vs = [_|_], nb_getval('$cpp_in_lib', no), cpp_value_called_type(F, TF), ( F = tmpl(_, _) -> catch(cpp_type(TF, T), error(not_lowered(_), _), fail) ; T = TF ), catch(cpp_class_of_type(T, C), _, fail), \+ cpp_lib_class(C), cpp_aggregate_class(C), findall(item([], V), member(V, Vs), Items),   % ... and of an aggregate class
    ( cpp_list_excess(T, Vs) -> cpp_refuse_stmt(excess_elements(struct)) ; true ), cpp_ns_items(Items, ItemsN), cpp_list_itemwise(T, ItemsN), cpp_narrow_list(T, init(ItemsN)), fail.
cpp_expr(Ctx, braced_temp(call(F, Vs)), E) :- cpp_braced_ctad(F, TN, Args, F1), \+ cpp_class_l(TN, _), \+ ccl_typedef_of(TN, _),   % A BRACED TEMPORARY OF A CLASS TEMPLATE'S NAME deduces as a braced declaration does, the list first (cpp_ctad_init/4; 0.201): `std::vector{4, 5}' is a vector<int> of two, where the call road deduced through `vector(size_type, const value_type &)' and made four copies of 5
    findall(item([], V), member(V, Vs), Items), cpp_ctad_init(TN, init(Items), Vs, Args), !, cpp_ctad_ext(TN), cpp_expr(Ctx, braced_temp(call(F1, Vs)), E).
cpp_expr(_, braced_temp(call(F, Vs)), _) :- Vs = [_|_], nb_getval('$cpp_in_lib', no), F = id(Nm), atom(Nm), findall(item([], V), member(V, Vs), Items), cpp_braces_barred(prog, base([], [typedef(Nm)]), init(Items)), !.   % (1.6.214)
cpp_expr(Ctx, braced_temp(call(F, Vs)), E) :- Vs \== [], cpp_braced_class(F, _, C), '$cpp_inst'(C, inst(initializer_list, [ET])), \+ ( Vs = [V], cpp_value_related(V, C) ), !, findall(item([], V1), member(V1, Vs), Items), cpp_init_list(Ctx, ET, Items, E).   % a written list, `std::initializer_list<int>{1, 2}' (1.6.214): `no matching constructor'
cpp_expr(Ctx, braced_temp(call(F, Vs)), E) :- cpp_braced_class(F, T, C), findall(item([], V), member(V, Vs), Items), cpp_il_braced(C, Items, ET), !,
    cpp_il_of(C, cpp_init_list(Ctx, ET, Items, IL)), cpp_temporary(T, C, [IL], E).
cpp_expr(Ctx, braced_temp(call(F, [X])), E) :- X \= init(_), X \= pack(_), nb_getval('$cpp_in_lib', no), cpp_braced_class(F, _, C), cpp_aggregate_class(C), cpp_arg_class_is(Ctx, X, C, K), !,   % `P{P{4, 5}}' and `P{p}' of an aggregate class: the one item of the class itself is the object, or its copy (1.6.196; [dcl.init.list]/3.2), where it was the first member's item
    ( K == prvalue -> cpp_expr(Ctx, X, E) ; cpp_expr(Ctx, call(F, [X]), E) ).
cpp_expr(Ctx, braced_temp(call(F, Vs)), E) :- cpp_vector_named(F, T), !, findall(item([], V), member(V, Vs), Items), cpp_expr(Ctx, compound_lit(T, init(Items)), E).   % A BRACED VECTOR, `_VecT{x...}' (0.162): its lanes, the rest zero, as a C compound literal is
cpp_expr(Ctx, braced_temp(call(F, Vs)), E) :- cpp_array_named(F, T0), !, findall(item([], V), member(V, Vs), Items), cpp_size_by_init(T0, init(Items), T), cpp_expr(Ctx, compound_lit(T, init(Items)), E).   % AN ARRAY'S BRACED TEMPORARY, `A3{1, 2, 3}' (1.6.56): a compound literal of the array (cpp_array_named/2), `int[]''s bound its items' count
%% A BRACED FUNCTIONAL CAST TO A decltype TYPE, `decltype(v){7, 8}' (1.6.31; [expr.type.conv]/2): a class's braced temporary by
%% its own name, so that an initializer_list constructor comes first ([over.match.list]); a scalar's the parenthesized
%% cast's (cpp_call/4). The reader refused it, `syntax error: could not read this item'
cpp_expr(Ctx, braced_temp(call(decltype_expr(D), Vs)), E) :- !, cpp_type(base([], [decltype(D)]), T),
    ( cpp_class_of_type(T, C) -> cpp_expr(Ctx, braced_temp(call(id(C), Vs)), E) ; Vs = [X], cpp_braced_scalar_type(T) -> cpp_expr(Ctx, call(decltype_expr(D), ['$narrow_checked'(base([], [decltype(D)]), X)]), E) ; cpp_expr(Ctx, call(decltype_expr(D), Vs), E) ).   % a scalar's one item narrows not (1.6.80)
%% AN AGGREGATE BY VALUES IN PARENTHESES BELOW C++20 (1.6.214; [dcl.init.general]/16.6.2, P0960): `S(1, 2)', `S(1)', `(S)1', `static_cast<S>(1)' and `new S(1)' make none there;
%% each was built. Its words are the construction's, a cast's of one value
cpp_expr(_, call(F, As), _) :- \+ ccl_std_at_least(20), As = [_|_], nb_getval('$cpp_in_lib', no), \+ cpp_written_fn(F), cpp_value_called_type(F, T), cpp_paren_agg_none(functional, F, T, As, W), !, cpp_refuse_prog(W).
cpp_expr(_, ccast(functional, T, A), _) :- \+ ccl_std_at_least(20), A \== none, nb_getval('$cpp_in_lib', no), \+ cpp_written_fn(T), cpp_paren_agg_none(functional, T, T, [A], W), !, cpp_refuse_prog(W).   % ... `T(k)' of a template's instance
cpp_expr(_, N, _) :- ( N = new_default(T) -> true ; N = new_array(T, _) ), nb_getval('$cpp_in_lib', no), cpp_new_const(N, T, W), !, cpp_refuse_prog(W).
cpp_expr(_, new(T, As), _) :- \+ ccl_std_at_least(20), As = [_|_], nb_getval('$cpp_in_lib', no), cpp_paren_agg_none(new, T, T, As, W), !, cpp_refuse_prog(W).
cpp_expr(_, call(F, [init([item(_, _)])]), _) :- nb_getval('$cpp_in_lib', no), cpp_value_called_type(F, T), \+ cpp_class_of_type(T, _), catch(cpp_braced_scalar_type(T), _, fail), !, ir_type_aka(T, TS), cpp_refuse_prog(scalar_paren_list(TS)).   % `C({5})' over a scalar type (1.6.196)
cpp_expr(Ctx, braced_temp(call(F, [X])), E) :- cpp_value_called_type(F, T), \+ cpp_class_of_type(T, _), catch(cpp_braced_scalar_type(T), _, fail), !, cpp_call_expr(Ctx, F, ['$narrow_checked'(T, X)], E).   % A SCALAR'S BRACED FUNCTIONAL CAST THROUGH A TYPE'S NAME, `I{d}' over `using I = int;' (1.6.80; [expr.type.conv]/2): its item narrows not, as a basic type's (1.6.79)
%% ... AN AGGREGATE'S, `A{1}', TAKES ITS ITEMS AND ASKS NO CONSTRUCTOR (1.6.214; [dcl.init.list]/3.4): the parenthesized form's checks refused it
cpp_expr(_, braced_temp(call(F, [A])), _) :- nb_getval('$cpp_in_lib', no), cpp_value_called_type(F, T), catch(cpp_class_of_type(T, C), _, fail), atom(C), '$cpp_mem_del'(C, '$ctor', _, _, _), \+ cpp_lib_class(C), cpp_deleted_ctor_check(C, [A]), fail.   % `N{1.5}' over a deleted constructor: the constructor's words, no cast's (1.6.214)
cpp_expr(Ctx, braced_temp(call(F, As)), E) :- As = [_|_], nb_getval('$cpp_in_lib', no), cpp_braced_agg_named(F, C0), !,
    ( nb_current('$cpp_braced_agg', B0) -> true ; B0 = none ), nb_setval('$cpp_braced_agg', C0), ( F = scoped(_, FX), atom(FX), C0 \== FX, atom_concat('.', FX, DX), \+ sub_atom(C0, _, _, 0, DX) -> F1 = id(C0) ; F1 = F ),   % a scoped name's too, `n::s{3, {4}}', and a class's typedef's by what it names (1.6.214)
    ( catch(cpp_call_expr(Ctx, F1, As, E), X, ( nb_setval('$cpp_braced_agg', B0), throw(X) )) -> nb_setval('$cpp_braced_agg', B0) ; nb_setval('$cpp_braced_agg', B0), fail ).
cpp_expr(Ctx, braced_temp(call(F, As)), E) :- !, ( As \== [], nb_getval('$cpp_in_lib', no), \+ ( F = id(C0), atom(C0), cpp_local(C0) ), catch(cpp_braced_class(F, _, C), _, fail), cpp_class_l(C, _), \+ cpp_lib_class(C) -> cpp_unevaluated(cpp_exprs(Ctx, As, As1)), ( F == id(C) -> cpp_plain_ctor_check(C, As1) ; true ), cpp_braced_ctor_narrow(C, As1) ; true ), cpp_call_expr(Ctx, F, As, E).   % a braced call the call road, past the parenthesized form's checks below (1.6.66)
%% ... and through a template's parameter, `T{x}' of an int T (1.6.294), which its instance had written as a cast: `decltype(T{dv<U>()})' held for a double U, and `return T{d};' cut it with no word
cpp_expr(Ctx, braced_temp(ccast(functional, T0, X)), E) :- nb_getval('$cpp_in_lib', no), compound(X), X \= init(_), X \= '$narrow_checked'(_, _), catch(( cpp_type(T0, T), cpp_braced_scalar_type(T) ), _, fail), \+ cpp_class_of_type(T, _), !, cpp_list_itemwise(T, value, [item([], X)]), cpp_expr(Ctx, ccast(functional, T0, '$narrow_checked'(T, X)), E).
cpp_expr(Ctx, braced_temp(X), E) :- !, cpp_expr(Ctx, X, E).
%% `T({ a, b })' OF AN AGGREGATE IS THE COPY OF `T{ a, b }' ([dcl.init.general]/16.6.2, [over.best.ics]/4; 1.6.196): the list makes the
%% parameter of T's copy or move constructor, which the elision takes away -- `Q({ 4, 3, 2, 1 })' and `new Q({ 1, 2, 3, 4 })' over a plain struct
%% gave the list to the first member, `excess elements in scalar initializer'
cpp_expr(Ctx, ccast(functional, T, init(Items)), E) :- cpp_paren_list(T, Items), !, T = base(_, [typedef(C)]), cpp_expr(Ctx, call(id(C), [init(Items)]), E).   % ... by a template's parameter, `X({ a, b })'
cpp_expr(Ctx, new(T, [init(Items)]), E) :- cpp_paren_list(T, Items), \+ cpp_designated_items(Items), !, findall(V, member(item([], V), Items), Vs), cpp_expr(Ctx, new_brace(T, Vs), E).
%% A PARENTHESIZED `T()' VALUE-INITIALIZES ([dcl.init]/9, [expr.type.conv]/2; 1.6.62): a class by its default constructor,
%% whatever its braces would do -- C++17's aggregate `struct X { X() = delete; int a; }' is `call to deleted constructor of
%% 'X'' for `X()', and a plain struct with a const or a reference member `call to implicitly-deleted default constructor of
%% 'P''; and an array type is none, `array types cannot be value-initialized'. Each built, the reader's `T()' and `T{}' one
%% form until its version 224, and `A3()' a compound literal or LLVM's parser's error. The program's code alone; the library's
%% `A3()' stays the array of no item
cpp_expr(_, call(F, []), _) :- ( nb_getval('$cpp_in_lib', no) -> true ; cpp_called_own_class(F) ), cpp_paren_value_fault(F, W), !, cpp_refuse_prog(W).
cpp_expr(Ctx, call(id(N), []), E) :- atom(N), ccl_typedef_of(N, _), cpp_array_named(id(N), T), !, cpp_expr(Ctx, compound_lit(T, init([])), E).   % ... AND `A3{}', which the reader wrote as `A3()' (1.6.56): the array of no item, each element zero
cpp_expr(_, call(F, [A]), _) :- nb_getval('$cpp_in_lib', no), cpp_value_called_type(F, T), catch(cpp_cast_value_words(functional, F, T, A, W), _, fail), !, cpp_refuse_stmt(W).   % A CLASS'S VALUE CAST (1.6.66): `M(f())', `::M(f())', `I(s)'
cpp_expr(_, call(scoped(Path, _), _), _) :- cpp_inc_scope(Path), fail.   % (1.6.214)
cpp_expr(_, call(scoped(Path, N), _), _) :- cpp_path_gone(Path, N, W), !, cpp_refuse_prog(W).
cpp_expr(_, call(id(N), _), _) :- atom(N), nb_getval('$cpp_in_lib', no), ir_cpp_class_spelled(N), \+ cpp_local(N), \+ cpp_fn_hides_class(N), \+ cpp_class_fn_named(N), cpp_inc_type(invalid, base([], [typedef(N)])), fail.   % `I()' of a class declared alone
cpp_expr(_, call(tmpl(N, As), _), _) :- atom(N), nb_getval('$cpp_in_lib', no), '$cpp_tmplh'(N, _, other, _), catch('$cpp_tmpl'(N, _, declare(_, _)), _, fail), \+ '$cpp_tmplh'(N, _, class, _), cpp_inc_type(invalid, base([], [typedef(tmpl(N, As))])), fail.   % ... and of a class template that nothing defines
%% THE OBJECT OF A MEMBER CALL THAT IS WALKED ALREADY IS NO ADDRESS THAT THE PROGRAM WRITES (1.6.300): `constexpr Q u = f(4).neg();' and `constexpr M t[] = {-4_s};' at file scope, whose initializers are walked twice, were `taking the address of a temporary
%% object of type 'Q'' since 1.6.296, or no constants
cpp_expr(Ctx, call(id(K), [addr(X)|As]), E) :- atom(K), nonvar(X), ( X = call(_, _) ; X = cond(_, _, _) ; X = compound_lit(_, _) ), \+ nb_current('$cpp_in_lib', yes), catch(ccl_gdeclared(K, fn(_, [P|_], _)), _, fail), arg(2, P, this), !, cpp_expr(Ctx, call(id(K), [addr('$cpp_walked'(X))|As]), E).
cpp_expr(Ctx, call(F, As), E) :- !, cpp_call_expr(Ctx, F, As, E), cpp_auto_undefined(call(F, As), E).
%% A MEMBER NAMED THROUGH AN OBJECT BY ITS QUALIFIED NAME ([expr.ref]/7, [class.qual]; 0.112): `b.A::v' is the member
%% v of b's A sub-object -- a base's data member the derived class hides -- and `b.A::f()', `p->A::f()' call A's f
%% over that sub-object and never virtually, which is 0.73's rule for a qualified call inside a class, through an
%% object. The qualifier names the object's class or a base of it; anything else is refused by name.
cpp_expr(Ctx, member(X, scoped(Path, N)), E) :- atom(N), !, cpp_expr(Ctx, X, X1), cpp_qual_object(X1, Path, N, C, B), cpp_qual_member(B, C, N, E).
cpp_expr(Ctx, arrow(X, scoped(Path, N)), E) :- atom(N), !, cpp_expr(Ctx, X, X0), cpp_arrow_object(X0, X1), cpp_qual_object(deref(X1), Path, N, C, B), cpp_qual_member(B, C, N, E).
cpp_expr(Ctx, X, E) :- cpp_encl_path(Ctx, X, T, V), cpp_encl_term(T, V, E), !.   % A PART OF A CONSTEXPR OBJECT OF THE ENCLOSING FUNCTION, read in a closure's body or a local class's with no capture (0.258, 1.6.219): its value
%% A MEMBER OF A CAST TO A REFERENCE TO THE OBJECT'S OWN TYPE IS THE OBJECT'S (1.6.214; [expr.static.cast]/2, [expr.const.cast]/4): `int *m = &static_cast<P &>(p).v;' was
%% `plain pointer not consumed', and `return &static_cast<P &>(l).v;' of a local l built with no word
cpp_expr(Ctx, member(X, N), E) :- ( X = ccast(_, ref(_, T), Y) ; X = cast(ref(_, T), Y) ), nb_getval('$cpp_in_lib', no), ( Y = id(_) ; Y = member(_, _) ), cpp_same_object_type(Ctx, Y, T), !, cpp_expr(Ctx, member(Y, N), E).
cpp_expr(Ctx, member(X, N), E) :- !, cpp_expr(Ctx, X, X100), cpp_cast_opened(X100, X10), cpp_inc_use(access, X10, value), cpp_prvalue_temp(X10, X1, Init, E0, E),   % a call's class value with a destructor, a temporary of the statement (1.6.149, cpp_prvalue_temp/5)
    ( nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(X1, CA) -> cpp_check_access_obj(Ctx, CA, N), cpp_uncalled(CA, N) ; true ),   % the member's access, where the program names it (0.117)
    ( var(Init) -> E0 = E ; true ),
    (   cpp_class_of_type_of(X1, C), cpp_data_member(C, N, Hops), Hops \== [] -> cpp_hops(X1, Hops, B), cpp_xvalue_member(member(B, N), E0)
    ;   atom(N), cpp_class_of_type_of(X1, C), \+ cpp_data_member(C, N, _), catch(cpp_static_method_class(C, N, _), _, fail) -> cpp_expr(Ctx, scoped([C], N), E1), E0 = E1   % ... and a static member function's address, `s.h' (1.6.214)
    ;   cpp_class_of_type_of(X1, C), \+ cpp_data_member(C, N, _), cpp_static_through_object(C, N, E1) -> cpp_static_object_kept(X, X1, E1, E0)   % A STATIC NAMED THROUGH AN OBJECT, `__ct.space', which C++ allows: ctype_base's masks through a facet
    ;   atom(N), ccl_type_of(X1, XT0), ccl_unref(XT0, XT), cpp_scalar_object(XT) -> cpp_no_member(N, X1, XT)   % a scalar has no member (0.127)
    ;   cpp_xvalue_member(member(X1, N), E0) ).
cpp_expr(Ctx, arrow(X, N), E) :- !, cpp_expr(Ctx, X, X0), cpp_arrow_object(X0, X1), cpp_inc_use(access, X1, pointee),
    ( nb_getval('$cpp_in_lib', no), cpp_pointee_class_of(X1, CA) -> cpp_check_access_obj(Ctx, CA, N), cpp_uncalled(CA, N) ; true ),
    (   cpp_pointee_class_of(X1, C), cpp_data_member(C, N, Hops), Hops \== [] -> cpp_access(X1, N, Hops, E)
    ;   atom(N), cpp_pointee_class_of(X1, C), \+ cpp_data_member(C, N, _), catch(cpp_static_method_class(C, N, _), _, fail) -> cpp_expr(Ctx, scoped([C], N), E)
    ;   cpp_pointee_class_of(X1, C), \+ cpp_data_member(C, N, _), cpp_static_through_object(C, N, E0) -> cpp_static_object_kept(X, X1, E0, E)
    ;   atom(N), nb_getval('$cpp_in_lib', no), cpp_scalar_arrow(X1, XT) -> cpp_no_arrow(N, X1, XT)   % ... nor has a scalar's pointer (1.6.283): `decltype(p->zz, 1)' over an int * was no substitution failure
    ;   E = arrow(X1, N) ).
cpp_expr(Ctx, X, E) :- X = bin(Op, _, _), nb_current('$cpp_fold_cmps', Rs), Rs = [_|_], nb_getval('$cpp_in_lib', no), select(R0, Rs, Rs1), R0 == X, !, nb_setval('$cpp_fold_cmps', Rs1), cpp_expr(Ctx, X, E), nb_setval('$cpp_fold_cmps', Rs),   % (held for the body's next walk, an `auto' function's)
    ( E = bin(Op, A1, _), \+ ( catch(ccl_type_of(A1, T1), _, fail), catch(cpp_class_of_type(T1, _), _, fail) ) -> cpp_refuse_prog(fault(['comparison in fold expression would evaluate to \'(X ', Op, ' Y) ', Op, ' Z\' which does not behave the same as a mathematical expression [-Wparentheses]'])) ; true ).   % (1.6.294, cpp_fold_cmp_note/2)
cpp_expr(Ctx, bin('<=>', A, B), E) :- !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, B, B1),         % C++20: the three-way comparison, an int for scalars (-1, 0, 1); a class's operator<=> when it has one
    (   nb_getval('$cpp_in_lib', no), ( cpp_op_operand(A1) -> true ; cpp_op_operand(B1) ) -> ( cpp_operator('<=>', A1, [B1], none, E0), E0 \== none -> E = E0 ; cpp_rev_ordering(A1, B1, E) -> true ; cpp_no_ordering(A1, B1) )   % ... of the program's code as each operator is (1.6.280)
    ;   cpp_class_of_type_of(A1, C) -> ( cpp_method(C, operator('<=>'), [B1], Name, Hops) -> cpp_hops(A1, Hops, Base), cpp_object_arg(Name, addr(Base), Obj), cpp_op_dispatched(A1, C, operator('<=>'), Hops, call(id(Name), [Obj, B1]), E) ; cpp_free_operator_call('<=>', A1, [B1], E0) -> E = E0 ; cpp_refuse(0, three_way_comparison_of_a_class(C)) )
    ;   ( cpp_op_operand(A1) ; cpp_op_operand(B1) ) -> ( cpp_free_operator_call('<=>', A1, [B1], E0) -> E = E0 ; cpp_arg_type(A1, TA), cpp_refuse(0, three_way_comparison_of_a_class(TA)) )
    ;   ( nb_getval('$cpp_in_lib', no) -> cpp_uneval_operands('<=>', A1, B1), cpp_scoped_op_check('<=>', A1, [B1]) ; true ), cpp_scalar_ordering(A1, B1, E) ).   % a FREE `operator<=>' too (0.113), a hidden friend among them ([over.match.oper]/3), and a plain struct with none is no scalar: `friendreq.cpp'
%% ... an ordering beside a number that is no zero, `(1 <=> 2) == 1' (1.6.291; [cmp.categories.pre]/3): the library's operators take a literal zero alone, and the one of an int was asked as a zero's
cpp_ordering_operand(Op, A, B) :- ( nb_getval('$cpp_in_lib', no), memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ( cpp_ordering_typed(A) -> N = B ; cpp_ordering_typed(B), N = A ), N \== int(0), catch(( cpp_arg_type(N, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, R) ), _, fail), ccl_is_arith(R), cpp_arg_words(A, SA), cpp_arg_words(B, SB) -> cpp_refuse_stmt(binary_operands(SA, SB)) ; true ).
cpp_ordering_typed(X) :- catch(cpp_class_of_type_of(X, C), _, fail), memberchk(C, [strong_ordering, weak_ordering, partial_ordering]), !.
%% ... THE OPERANDS IN THE OTHER ORDER (1.6.280; [over.match.oper]/3.4.4, /9): `3 <=> v' over `std::strong_ordering operator<=>(int) const' is `0 <=> (v <=> 3)', which was
%% `not lowered yet: three_way_comparison_of_a_class', a valid program refused; and two operands that no candidate takes are clang++'s `invalid operands to binary expression'
cpp_rev_ordering(A, B, E) :- ccl_std_at_least(20), cpp_op_operand(B), cpp_operator('<=>', B, [A], none, E0), E0 \== none, cpp_ordering_mirror(A, B, E0, E).
cpp_ordering_mirror(A, B, E0, E) :- ( cpp_class_of_type_of(E0, _) -> cpp_operator('<=>', int(0), [E0], none, E1), E1 \== none, E = E1
    ; catch(cpp_scalar_ordering(int(0), E0, E), error(not_lowered(W), H), ( findall(P, ( cpp_class_of_type_of(B, C) -> cpp_op_class(C, '<=>', D), cpp_class_method(D, operator('<=>'), _, _, _, _), cpp_member_line(D, operator('<=>'), L), P = in(D, L) ; E0 = call(id(F0), _), cpp_op_free_fn('<=>', [B, A], L, _, _, F-K), ( F0 == F -> true ; atomic_list_concat([F, '.', K], F0) ), P = fn(operator('<=>'), L) ), [P1]), nb_getval('$cpp_in_lib', no)
        -> cpp_noted(W, [n(P1, ['while rewriting comparison as call to ''operator<=>'' declared here'])], W1), throw(error(not_lowered(W1), H)) ; throw(error(not_lowered(W), H)) )) ).
cpp_no_ordering(A, B) :- ( cpp_src_words(cpp_builtin_op_words('<=>', A, [B], W)) -> cpp_self_cmp_warn('<=>', A, [B]), cpp_refuse_stmt(W) ; cpp_arg_type(A, T), cpp_refuse(0, three_way_comparison_of_a_class(T)) ).
%% `noexcept(e)' ([expr.unary.noexcept]; 0.109): libc++ is compiled without exceptions here (0.50) and nothing it calls
%% throws, so the operator is true unless its operand holds a `throw' -- `integral_constant<bool,
%% noexcept(declval<_Tp>().~_Tp())>' keyed its instance by the unfolded form and ranges::begin's constraint failed
%% A CONCEPT-ID IN AN EXPRESSION is a prvalue of type bool ([temp.names]/8; 0.109): `(int) std::same_as<A, B>'
cpp_expr(_, X, bool(V)) :- ( X = id(tmpl(C, Args)) ; X = tmpl(C, Args) ; X = scoped(_, tmpl(C, Args)) ; X = id(scoped(_, tmpl(C, Args))) ), atom(C), cpp_concept_known(C), !,
    ( catch(cpp_concept_holds(C, Args), error(not_lowered(_), _), fail) -> V = true ; V = false ).
cpp_expr(Ctx, requires_expr(Ps, Rs), bool(V)) :- !, cpp_req_hard(Ctx, Ps, Rs), ( Ctx == none -> cpp_req_ctx(C) ; C = Ctx ), ( catch(cpp_with_req_ctx(C, cpp_satisfied(requires_expr(Ps, Rs))), error(not_lowered(_), _), fail) -> V = true ; V = false ).   % (in the class whose member function it stands in, 1.6.287: `requires { d + t; }' of a data member was false)
%% ...   % A REQUIRES-EXPRESSION IS A bool PRVALUE ([expr.prim.req]/1; 0.110): `enable_view = derived_from<T, view_base> || requires { ... }', taken apart as code it folded to nothing
cpp_expr(Ctx, noexcept_expr(E), bool(V)) :- !, ( cpp_dep_operand(E), catch(cpp_isolated(cpp_expr(Ctx, E, E1)), _, fail) -> cpp_dep_uneval(E1) ; true ), ( cpp_nx_throws(Ctx, E) -> V = false ; V = true ).
cpp_expr(Ctx, co_await(E), X) :- !, cpp_coro_operand(E, Op0), cpp_coro_awaiter(Ctx, Op0, Op), cpp_expr(Ctx, co_await_raw(Op, normal), X).
cpp_expr(Ctx, co_yield(E), X) :- !, cpp_expr(Ctx, co_await_raw(call(member(id('$promise'), yield_value), [E]), normal), X).
cpp_expr(Ctx, co_await_raw(Op00, Kind), X) :- !, ( ccl_declared('$promise', PT) -> true ; cpp_refuse(0, co_await_outside_a_coroutine) ),
    ccl_gensym('$aw', N), ( cpp_coro_lvalue(Op00) -> VT = ref([], base([], [auto])), Op = Op00 ; Kind == normal, cpp_coro_held(Ctx, Op00, Op, AT) -> VT = ref([], AT) ; VT = base([], [auto]), Op = Op00 ),
    H = call(scoped([std, tmpl(coroutine_handle, [PT])], from_address), [call(id('__builtin_coro_frame'), [])]),
    cpp_expr(Ctx, stmt_expr(block([declaration(0, none, base([], [auto]), [var(N, VT, Op)]),
        if(0, not(call(member(id(N), await_ready), [])), coro_suspend(0, Kind, call(member(id(N), await_suspend), [H])), none),
        expr(0, call(member(id(N), await_resume), []))])), X).
%% a UNARY operator on a class goes to the class's operator, as a binary one already did: `*it', `++it', `it++'
%% (postfix takes the int C++ marks it with), `!x', `-x', `+x', `~x'; anything not a class keeps the form it had.
%% `+x' since 1.6.1 ([over.match.oper]/2): the form was its operand, so `+v' over a class whose `operator+()' gives
%% another value gave v itself, with no word, and a free `operator+(W)' was never called
cpp_expr(Ctx, deref(A), E)  :- !, cpp_expr(Ctx, A, A1), ( cpp_enum_deref(A1, E1) -> E = E1 ; cpp_deref_operand(A1), cpp_operator('*', A1, [], deref(A1), E) ).
cpp_expr(Ctx, preinc(A), E) :- !, cpp_expr(Ctx, A, A1), cpp_const_static_write(Ctx, A), ( cpp_step_null(A1) -> cpp_refuse_stmt(step_record(add, 'std::nullptr_t')) ; true ), cpp_assignable_named(A, A1), cpp_ptr_step(A1), cpp_bool_step(A1, inc), cpp_operator('++', A1, [], preinc(A1), E).
cpp_expr(Ctx, predec(A), E) :- !, cpp_expr(Ctx, A, A1), cpp_const_static_write(Ctx, A), ( cpp_step_null(A1) -> cpp_refuse_stmt(step_record(sub, 'std::nullptr_t')) ; true ), cpp_assignable_named(A, A1), cpp_ptr_step(A1), cpp_bool_step(A1, dec), cpp_operator('--', A1, [], predec(A1), E).
cpp_expr(Ctx, postinc(A), E) :- !, cpp_expr(Ctx, A, A1), cpp_const_static_write(Ctx, A), ( cpp_step_null(A1) -> cpp_refuse_stmt(step_record(add, 'std::nullptr_t')) ; true ), cpp_assignable_named(A, A1), cpp_ptr_step(A1), cpp_bool_step(A1, inc), ( ( cpp_op_operand(A1) ; cpp_enum_typed(A1, _) ) -> cpp_operator('++', A1, [int(0)], postinc(A1), E) ; E = postinc(A1) ).
cpp_expr(Ctx, postdec(A), E) :- !, cpp_expr(Ctx, A, A1), cpp_const_static_write(Ctx, A), ( cpp_step_null(A1) -> cpp_refuse_stmt(step_record(sub, 'std::nullptr_t')) ; true ), cpp_assignable_named(A, A1), cpp_ptr_step(A1), cpp_bool_step(A1, dec), ( ( cpp_op_operand(A1) ; cpp_enum_typed(A1, _) ) -> cpp_operator('--', A1, [int(0)], postdec(A1), E) ; E = postdec(A1) ).
cpp_expr(Ctx, not(A), E)    :- !, cpp_expr(Ctx, A, A1), ( cpp_vector_operand(A1) -> E = bin('==', A1, int(0)) ; cpp_ics_op('!', A1, [], F9, V9), V9 = best(Id9), Id9 \= bi(_), cpp_ics_op_made(V9, '!', A1, [], F9, none, E9) -> E = E9 ; cpp_to_bool(A1, A2), cpp_operator('!', A1, [], not(A2), E), ( A2 == A1, E == not(A1), cpp_no_bool(A1, _, UT) -> cpp_refuse_stmt(unary_operand(UT)) ; true ) ).
cpp_expr(Ctx, neg(A), E)    :- !, cpp_expr(Ctx, A, A1), cpp_null_unary(A1), cpp_uneval_unary('-', A1), cpp_operator('-', A1, [], neg(A1), E).
cpp_expr(Ctx, pos(A), E)    :- !, cpp_expr(Ctx, A, A1), cpp_null_unary(A1), cpp_operator('+', A1, [], pos(A1), E0), cpp_pos_pointer(E0, E).
cpp_expr(Ctx, bitnot(A), E) :- !, cpp_expr(Ctx, A, A1), cpp_null_unary(A1), cpp_uneval_unary('~', A1), cpp_operator('~', A1, [], bitnot(A1), E).
cpp_expr(Ctx, bin(Op, A, B), E) :- memberchk(Op, ['&&', '||']), !, cpp_expr(Ctx, A, A1), cpp_expr_logic(Ctx, Op, A1, B, E).
cpp_expr(Ctx, bin(Op, A, B), E) :- !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, B, B1), cpp_bin_expr(Op, A1, B1, E).
cpp_expr(Ctx, X, E) :- ( X = cond(_, _, _) ; X = comma(_, _) ), cpp_moved_cast(X, X1), !, cpp_expr(Ctx, X1, E).   % the casts that the moves are (1.6.214, cpp_moved_cast/2)
cpp_expr(Ctx, bind_ref(A, B), bind_ref(A1, B1)) :- !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, B, B1).   % a reference member BOUND in a constructor: the slot takes the address
cpp_expr(Ctx, assign('=', '$init'(id(V)), E0), assign('=', '$init'(id(V)), E)) :- cpp_promoted_object(V), !, cpp_expr(Ctx, E0, E).   % a temporary that the read made of a struct that is a class here (1.6.214, ccl_promoted/2)
%% A BRACED LIST GIVEN TO A SCALAR BY AN ASSIGNMENT, a compound one too (1.6.214; [expr.assign]/8): `k += {1}' was `not lowered yet: expr(init(...))', valid C++, and so was the word of `k = {1, 2}'.
%% Its one item has the words of an initialization, each pair of braces past the first its own, and what an error leaves is the item's value
cpp_expr(Ctx, assign(Op, A, init(Items)), E) :- nb_getval('$cpp_in_lib', no), is_list(Items), \+ ( member(item(D, _), Items), D \== [] ), cpp_quiet_type(Ctx, A, _, TA0), TA0 \== unknown, ccl_unref(TA0, TA), cpp_braced_scalar_type(TA), \+ cpp_class_of_type(TA, _), !, cpp_scalar_list(Ctx, Op, A, TA, Items, E).
cpp_expr(Ctx, assign(Op, A, B), E) :- Op \== '=', !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, B, B1), cpp_compound_expr(Ctx, Op, A, A1, B1, E).
cpp_expr(Ctx, assign('=', A, init(Items)), E) :- \+ ( member(item(D, _), Items), D \== [] ), cpp_expr(Ctx, A, A1), cpp_class_of_type_of(A1, C),   % A BRACED LIST ASSIGNED TO A CLASS ([expr.ass]/9; 0.132): where the class's own operator= takes no list, `x = {a, b}' is `x = C{a, b}', the temporary through the constructors, then the assignment -- libc++'s split_view writes `__next_ = {__cur_, __cur_};' over a subrange, and the list reached the lowering
    ( nb_getval('$cpp_in_lib', no), cpp_own_assigns(C) -> true ; \+ catch(cpp_method(C, operator('='), [init(Items)], _, _), error(not_lowered(_), _), fail) ), !,   % ... and a class whose operators = are its copy and its move takes the temporary by the move (1.6.196)
    findall(V, member(item(_, V), Items), Vs), ( nb_getval('$cpp_in_lib', no), T9 = base([], [typedef(C)]), ( cpp_aggregate_class(C), ( cpp_list_excess(T9, Vs) -> true ; cpp_list_misfit(T9, Vs) ) -> true ; Items \== [], cpp_explicit_ctor_of(Ctx, C, Items, _, _) ) -> cpp_list_unfit(C, T9) ; true ),
    ( Vs == [] -> T = call(id(C), []) ; T = braced_temp(call(id(C), Vs)) ),
    (   nb_getval('$cpp_in_lib', no), cpp_has_ctors(C), \+ ( cpp_class(C, cls(_, _, MsC, _, _, _)), member(method(_, _, _, operator('='), _, _, _), MsC) ) -> catch(cpp_expr(Ctx, assign('=', A, T), E0), Er, true), ( var(Er) -> E = E0 ; Er = error(not_lowered(Wr), _), ck_sub_term(Wn, Wr), compound(Wn), ( Wn = no_constructor(C, _) ; Wn = no_matching_ctor(C) ) -> cpp_list_unfit(C, base([], [typedef(C)])) ; throw(Er) )   % no constructor takes the list: no operator= does ([over.best.ics]; 1.6.214)
    ;   cpp_expr(Ctx, assign('=', A, T), E) ).
cpp_expr(Ctx, assign('=', A, init(Items)), E) :- ( Items = [item([], _)] ; Items == [] ), cpp_expr(Ctx, A, A1), catch(ccl_type_of(A1, TA0), _, fail), nonvar(TA0), TA0 \== unknown, ccl_unref(TA0, TA),
    cpp_braced_scalar_type(TA), \+ cpp_class_of_type(TA, _), !, ( Items = [item(_, X)] -> X2 = '$narrow_checked'(TA, X) ; cpp_zero_of(TA, X2) ), cpp_expr(Ctx, assign('=', A, X2), E).   % A BRACED LIST ASSIGNED TO A SCALAR is its one item, or its zero ([expr.assign]/8; 1.6.75): `x = {4}' was `not lowered yet: expr(init(...))'
cpp_expr(Ctx, assign('=', A, init(Items)), E) :- cpp_quiet_type(Ctx, A, _, T0), ccl_unref(T0, T1), cpp_list_target(T1, Items), ir_unqual(T1, T), !,   % A BRACED LIST ASSIGNED TO A PLAIN STRUCT OR A UNION, and one with designators to an aggregate class, is a value of it
    cpp_list_value(T, Items, B), cpp_expr(Ctx, assign('=', A, B), E).   % ([expr.assign]/8; 1.6.214): `p = {1, 2};' was `not lowered yet: expr(init(...))'
cpp_expr(Ctx, assign('=', A, B), E) :- !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, B, B100), ( nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(A1, CA), \+ cpp_ics_assigns(CA), cpp_via_derived(base([], [typedef(CA)]), B100, B10) -> true ; B10 = B100 ), cpp_place_checked(( cpp_arr_target(A1), cpp_const_static_write(Ctx, A), cpp_assignable_named(A, A1), cpp_assign_int_ptr(B, A1, B10), cpp_assign_sliced(A1, B10, B1), cpp_const_object_check(A, A1, B1), cpp_deleted_assign_check(A1, B1), cpp_assign_access(A, A1, B1) ), A1, B10, E3),
    (   nonvar(E3) -> E = E3
    ;   cpp_class_of_type_of(A1, C), cpp_ics_assigns(C), cpp_ics_assign(C, A1, B10, V), \+ ( V = best(imp(Ki)), Ki \== gone ) -> cpp_ics_assign_made(V, C, A1, B10, Name),   % the operator= that the sequences choose (1.6.296)
        cpp_object_arg(Name, addr(A1), Obj), cpp_ref_args_of(Name, [B10], [B2]), cpp_copies(call(id(Name), [Obj, B2]), E00), cpp_op_dispatched(A1, C, operator('='), [], E00, E0), cpp_rhs_first(E0, E)
    ;   cpp_class_of_type_of(A1, C), cpp_assign_from_own(B1, C, B0), ( \+ cpp_written_copy_assign(C) -> Kd = any ; cpp_assign_defaulted(C, B1, Kd) ),   % THE IMPLICIT COPY OR MOVE ASSIGNMENT where the class writes operator= for other types only (0.112), or the other of the two (1.6.294)
        ( ( cpp_dtor(C, _) ; cpp_dynamic_class(C) ; cpp_assigns_parts(C) ) -> ( Kd == any -> cpp_implicit_assign(C, B1, Name) ; cpp_implicit_assign_(C, Kd, Name) ) ; Name = none )   % ... made where it can be: a class holding OWNERS takes the roads below (`d[n] = move(x)', the holder's fresh slot); A CLASS WITH A TABLE assigns memberwise (0.135, cpp_dynamic_class/1)
    ->  ( Name \== none -> cpp_object_arg(Name, addr(A1), Obj), cpp_ref_args_of(Name, [B1], [B2]), cpp_assign_called(call(id(Name), [Obj, B2]), B2, E1), cpp_rhs_first(E1, E) ; E = assign('=', A1, B0) )   % a call's value is a temporary of the statement, destroyed at its end (1.6.196)
    ;   cpp_class_of_type_of(A1, C), cpp_assign_method(C, A1, B1, Name, Hops), \+ cpp_op_misfits(C, operator('='), Name, [B1])              % the class's operator=, copy or move by the value category
    ->  cpp_hops(A1, Hops, Base), cpp_object_arg(Name, addr(Base), Obj), cpp_ref_args_of(Name, [B1], [B2]), cpp_copies(call(id(Name), [Obj, B2]), E00), cpp_op_dispatched(A1, C, operator('='), Hops, E00, E0), cpp_rhs_first(E0, E)   % THROUGH THE CALL'S ARGUMENT PASS (0.132), as any call: `l = {4, 5, 6};' over `operator=(std::initializer_list<int>)' left the braced list raw for the lowering
    ;   cpp_class_of_type_of(A1, C), \+ cpp_dtor(C, _), ccl_type_of(B1, BT), BT \== unknown, \+ cpp_class_of_type_of(B1, C), cpp_converting_ctor(C, B1)   % A VALUE OF ANOTHER TYPE ASSIGNED converts through the class's converting constructor, as a call's argument (0.66) and a return (0.79) do: libc++'s `__f = erase(__f)' stores an `iterator' into a `const_iterator', and taken raw the lowering cast one struct to the other
    ->  cpp_ambig_assign(C, A1, cpp_as_copy_init(C, cpp_temporary(base([], [typedef(C)]), C, [B1], B2))), cpp_deleted_assign_check(A1, cast(base([], [typedef(C)]), B1)), cpp_assign_made_value(C, A1, B2, E)   % (the temporary's own assignment, deleted or private, 1.6.214)
    ;   cpp_class_of_type_of(A1, C), \+ cpp_dtor(C, _), cpp_class_of_type_of(B1, D), D \== C, ccl_type_of(A1, AT), AT \== unknown, cpp_conv_to(B1, AT, B2), B2 \== B1   % ... OR THROUGH THE VALUE'S OWN CONVERSION OPERATOR ([over.match.copy]/1.2; 0.216): `sv = s' over a std::string is `sv = s.operator string_view()' -- taken raw, the lowering cast the string's struct to the view's
    ->  cpp_assign_made_value(C, A1, B2, E)
    ;   ccl_type_of(A1, AT), AT \== unknown, ccl_resolve_type(AT, arr(_, _)) -> ( ( B1 = move(B0) ; B1 = ccast(static, rref(_, _), B0) ) -> true ; B0 = B1 ), E = call(id(memcpy), [addr(A1), addr(B0), sizeof_type(AT)])   % an array assigned (the memberwise assignment's): its bytes
    ;   cpp_class_of_type_of(A1, C), cpp_dtor(C, _), cpp_class_of_type_of(B1, C), cpp_implicit_assign(C, B1, Name)   % THE IMPLICIT MEMBERWISE ASSIGNMENT, where no operator= is written
    ->  cpp_object_arg(Name, addr(A1), Obj), cpp_ref_args_of(Name, [B1], [B2]), cpp_assign_called(call(id(Name), [Obj, B2]), B2, E1), cpp_rhs_first(E1, E)
    ;   nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(A1, C), cpp_dtor(C, _), \+ cpp_lib_class(C), \+ cpp_class_of_type_of(B1, C), ccl_type_of(B1, BT), BT \== unknown, ( cpp_deep_copied(C) -> true ; cpp_plain_copied(C) ), cpp_converting_ctor(C, B1)   % ... of a class with a destructor that its members' own assignments serve (1.6.283): `k = 7;'
    ->  cpp_ambig_assign(C, A1, cpp_as_copy_init(C, cpp_temporary(base([], [typedef(C)]), C, [B1], B2))), cpp_implicit_assign(C, B2, Name), cpp_object_arg(Name, addr(A1), Obj), cpp_ref_args_of(Name, [B2], [B3]), cpp_assign_called(call(id(Name), [Obj, B3]), B3, E1), cpp_rhs_first(E1, E)
    ;   cpp_class_of_type_of(A1, C), cpp_dtor(C, _), \+ B1 = move(_) -> ( nb_getval('$cpp_in_lib', no), cpp_assign_apart(C, B1) -> cpp_assign_words(A1, B1, Wa), cpp_refuse_stmt(Wa) ; cpp_refuse(0, assignment_to_a_class_with_destructor(C)) )   % the old value would never be destroyed, the new freed twice; a move into a fresh slot is the holder's business
    ;   nb_getval('$cpp_in_lib', no), cpp_overload_marker(B1), ccl_type_of(A1, AT0), AT0 \== unknown, ccl_unref(AT0, AT), \+ ( cpp_conv_to(B1, AT, B2), B2 \== B1, \+ cpp_set_ret_other(B2, AT) ), cpp_set_misfit(B1, AT, W0)   % ... and one that has none of the place's type (1.6.214)
    ->  ( B = '$member_init'(_) -> W = W0 ; ir_type_aka(AT, AS), ( W0 = with_notes(_, Ns) -> true ; Ns = [] ), cpp_noted(cpp_no_conversion(assigning, '<overloaded function type>', AS), Ns, W) ), cpp_refuse_stmt(W)
    ;   cpp_overload_marker(B1), ccl_type_of(A1, AT), AT \== unknown, cpp_conv_to(B1, AT, B2), B2 \== B1 -> E = assign('=', A1, B2)   % AN OVERLOAD SET ASSIGNED, or a member initialized from one (0.126): the target chooses ([over.over]; cpp_conv_to), as an argument's and a declaration's already did
    ;   \+ cpp_class_of_type_of(A1, _), cpp_class_of_type_of(B1, _), ccl_type_of(A1, AT), AT \== unknown   % A CLASS VALUE ASSIGNED TO A SCALAR converts through its conversion operator (0.112), as a declaration's and an argument's have since 0.78: a member of function-pointer type initialized from a captureless lambda
    ->  cpp_conv_to(B1, AT, B2), E = assign('=', A1, B2)
    ;   E = assign('=', A1, B1) ).
cpp_expr(Ctx, index(A, args(Is)), E) :- !, cpp_expr(Ctx, A, A1), cpp_exprs(Ctx, Is, Is1),        % C++23: a[i, j] is the class's operator[](i, j)
    ( cpp_operator('[]', A1, Is1, none, E), E \== none -> true ; length(Is1, N), cpp_refuse(0, subscript_arity(N)) ).
cpp_expr(Ctx, index(A, I), E) :- !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, I, I1), cpp_inc_use(subscript, A1, pointee), cpp_uneval_index(A1, I1), ( nb_getval('$cpp_in_lib', no), cpp_void_place(index(A1, I1), _, Vd) -> cpp_refuse_stmt(fault(['subscript of pointer to incomplete type \'', Vd, '\''])) ; true ), ( cpp_index_no_int(A1, I1, W) -> cpp_refuse_stmt(W) ; true ), ( nb_getval('$cpp_in_lib', no), \+ cpp_class_of_type_of(A1, _), cpp_scoped_enum_typed(I1, _) -> cpp_refuse_stmt(fault(['array subscript is not an integer'])) ; true ), ( cpp_xvalue_array(A1, A2) -> cpp_move_value(index(A2, I1), E) ; cpp_operator('[]', A1, [I1], index(A1, I1), E) ).   % (an element of an xvalue's array is an xvalue, [expr.sub]/2; 1.6.218)
cpp_expr(Ctx, decay_copy(X), E) :- !, cpp_expr(Ctx, X, X1),                                       % C++23: auto(x), auto{x}: a copy of the decayed value
    (   ccl_type_of(X1, T0), T0 \== unknown
    ->  cpp_decayed(T0, T), ( cpp_class_of_type(T, C) -> ( cpp_dtor(C, _), cpp_lvalue(X1) -> cpp_refuse(0, copy_of_a_class_with_destructor(C)) ; E = X1 ) ; E = cast(T, X1) )
    ;   E = X1 ).
cpp_expr(Ctx, global(X), E) :- !, cpp_new_expr(Ctx, yes, [], X, E).   % `::new', `::delete': the global allocation and deallocation functions alone ([expr.new]/12, [expr.delete]/9; 0.202)
cpp_expr(Ctx, X, E) :- cpp_new_form(X), !, cpp_new_expr(Ctx, no, [], X, E).   % a new- or a delete-expression (cpp_new_expr/5, the allocation functions' section)
cpp_expr(_, coro_size, coro_size) :- !.                               % a coroutine state's size and block, the lowering's (0.202)
cpp_expr(_, coro_mem, coro_mem) :- !.
cpp_expr(_, alloc(M, T, C), alloc(M, T, C)) :- !.                    % the allocation and the deallocation the desugaring makes, whole where it makes them (0.202)
cpp_expr(_, dealloc(D, F, X), dealloc(D, F, X)) :- !.
%% ... and in C++20 a scalar's cast to a plain aggregate is its parenthesized initialization ([dcl.init.general]/16.6.2.2, P0960; 1.6.218): `(T)i' and `static_cast<T>(5)' were `no conversion',
%% and over a class with a default member initializer too
cpp_expr(Ctx, cast(T0, X), E) :- cpp_cast_agg20(T0, X, C), !, cpp_expr(Ctx, call(id(C), [X]), E).   % C++20's value of an aggregate (1.6.214): `(S)n' over `struct S { int a; int b = 4; };'
cpp_expr(_, cast(T0, X), _) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), catch(cpp_cast_value_words(cstyle, T0, T, X, W), _, fail), !, cpp_refuse_stmt(W).   % ... `(M)s' (1.6.66)
%% `(T &&)t' OVER AN OBJECT OF THE CLASS, OR OF ONE DERIVED FROM IT, IS THE static_cast ([expr.cast]/4; 1.6.196): the xvalue that a return, an
%% argument, a new-expression and an item move from; it was a cast that no road knew, and the object's bits were copied
cpp_expr(Ctx, cast(T0, X), E) :- T0 = rref(_, R0), nb_getval('$cpp_in_lib', no), catch(( cpp_type(R0, R), cpp_rec_tag(R, C) ), _, fail), cpp_quiet_type(Ctx, X, _, XT0), ccl_unref(XT0, XT), cpp_rec_tag(XT, D), ( D == C -> true ; cpp_derives(D, C) ), !,
    cpp_expr(Ctx, ccast(static, T0, X), E).
cpp_expr(Ctx, X0, E) :- ( X0 = cast(T0, X) ; X0 = ccast(static, T0, X) ), nb_getval('$cpp_in_lib', no), catch(cpp_cast_by_arg(Ctx, T0, X, C), _, fail), !, cpp_expr(Ctx, call(id(C), [X]), E).   % `(Wr)5' and `static_cast<Wr>(5)' over `Wr(Tr)' and `Tr(int)' are `Wr(5)' ([expr.type.conv]/1; 1.6.214): `no conversion from 'int' to 'Wr''
cpp_expr(Ctx, cast(T0, X), E) :- !, cpp_type(T0, T), cpp_expr(Ctx, X, X1), cpp_cast_named_check(cstyle, T0, T, X, X1), cpp_cast_set_check(cstyle, T, X1), cpp_void_cast_check(cstyle, T, X1), cpp_cast_way_check(cstyle, T, X1), cpp_named_cast_check(cstyle, T, X1), cpp_fp_ptr_cast_check(cstyle, T0, T, X1), cpp_ambig_cast(cstyle, cpp_cast_to(X1, T, X2)), ( cpp_cast_made(T, X1, X2) -> cpp_const_shed(T, X2, E) ; T = base(_, [void]) -> cpp_dropped(X2, X3), E = cast(T, X3) ; cpp_cast_held(T, X2, X3), E = cast(T, X3) ).   % `(long) pos': a class value through its conversion operator, an explicit one too
cpp_expr(_, tmpl(N, Args0), E) :- atom(N), cpp_variable_template(N), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(N, Args, E).   % A VARIABLE TEMPLATE'S ID AS A BARE EXPRESSION, `__is_tuple_v<_Tuple1>' in a conjunction (0.50 had the form read as a type): unevaluated it kept the whole `&&' from folding, and the enable_if behind libc++'s piecewise key extraction came out false for every string key
cpp_expr(_, ccast(functional, base(_, [void]), none), cast(base([], [void]), int(0))) :- !.   % `void()', which the reader gives as a functional cast of nothing: the void value
cpp_expr(_, ccast(functional, T0, none), ccast(functional, T, Z)) :- \+ T0 = base(_, [typedef(_)]), !, cpp_type(T0, T), cpp_zero_of(T, Z).   % `int()', `char{}' WRITTEN, value-initialization ([expr.type.conv]/2, [dcl.init]/8): the type's zero (0.201) -- the reader gives a functional cast of nothing, which reached the lowering (`expr(none)') wherever the program wrote one: `int k = int();', `std::string s(3, char());', libc++'s wstring_convert::to_bytes; a bound template parameter's `T()' was cpp_type_called/3's
cpp_expr(_, construct(base(_, [void]), []), cast(base([], [void]), int(0))) :- !.   % `void()' is the void value: libc++ writes `for (__pp = __cp, void(), __cp = ...)' to keep an overloaded comma out, and desugared to nothing the lowering met a missing operand
cpp_expr(Ctx, construct(T0, As0), E) :- !,                                                   % `typename X::y(args)', the reader's construct/2 (0.44), never desugared until libc++'s string wrote `__self_view(typename __self_view::__assume_valid(), data(), size())': the type resolved, then the type-call road (a class's temporary, a scalar's cast)
    ( T0 = base(Q, [typedef(id(N))]) -> T1 = base(Q, [typedef(N)]) ; T1 = T0 ), cpp_type(T1, T), cpp_exprs(Ctx, As0, As), cpp_type_call(T, As, E).
cpp_expr(_, alignof_type(T0), alignof_type(T)) :- !, cpp_type(T0, T1), ccl_sized_type(T1, T), cpp_load_type_class(T), cpp_inc_type(alignof, T).   % the type goes through the hook, so `alignof(__max_align_impl<...>)' names its instance
cpp_expr(_, X, _) :- ( X = sizeof_type(T0), U = sizeof ; X = alignof_type(T0), U = alignof ), nb_current('$cpp_bef_cls', [_|_]), ( T0 = arr(_, T) -> true ; T = T0 ), cpp_bef_type(T, N, _), !, cpp_inc_refuse(U, fwd(N)).   % ... of a class that a later line completes (1.6.214)
cpp_expr(Ctx, sizeof_type(base([], [typedef(X)])), E) :- ( X = tmpl(N, _) -> atom(N), ( cpp_variable_template(N) ; cpp_nested_template(N, MN), cpp_variable_template(MN) ) ; X = scoped(P, tmpl(N, _)), atom(N), ( cpp_member_vt(P, N, _) ; cpp_ns_key(P, N, K), cpp_variable_template(K) ) ), !, cpp_expr(Ctx, sizeof(X), E).   % `sizeof(ta<char>)' of a variable template's instance, which the read takes for a type (1.6.196)
cpp_expr(_, sizeof_type(T0), sizeof_type(T)) :- !, cpp_type(T0, T1), ccl_sized_type(T1, T), cpp_load_type_class(T),   % ... and a header's class that nothing else named is loaded (1.6.68): `sizeof(std::runtime_error)' was `not lowered yet'
    ( T = base(_, [typedef(C)]), atom(C), catch('$cpp_nest_bad'(C), _, fail) -> cpp_refuse_stmt(typedef(C)) ; T = base(_, [typedef(C)]), atom(C), cpp_incomplete_class(C) -> ( catch('$cpp_inst_fault'(C, IE), _, fail) -> throw(IE) ; cpp_inc_class(T, I) -> cpp_inc_refuse(sizeof, I) ; cpp_refuse(0, incomplete_type(C)) ) ; true ).   % sizeof AN INCOMPLETE TYPE IS ILL-FORMED ([expr.sizeof]/1), and in a template argument that is the substitution failure libc++'s `__has_default_three_way_comparator<L, R, sizeof(__default_three_way_comparator<L, R>) >= 0>' detects by; folded to a size it said every pair had a default comparator and the eager road called an operator() of nothing
cpp_expr(Ctx, compound_lit(T0, init(Items)), E) :- ( cpp_designated(Items) -> Ds = yes ; Ds = no, Items \== [] ), cpp_type(T0, T), cpp_class_of_type(T, C), cpp_class_l(C, cls(_, Data, _, _, _)), ( Ds == yes -> cpp_agg_slots(Items, Data, 0, [], _) ; cpp_aggregate_class(C), ( cpp_temp_ends(C) -> true ; cpp_temp_elems(C, Data) ) ), !,   % ... and one with a nested list, `D{{22}, 4}', of a class with a destructor (1.6.196)
    cpp_agg_values(Data, Items, Vs0), cpp_exprs(Ctx, Vs0, Vs), cpp_agg_temp(T, C, Data, Vs, E).
%% AN ARRAY OF OBJECTS MADE BY ITS TYPE, `D2{1, 2}' and `(D[2]){1, 2}' ([expr.type.conv]/2, [dcl.init.aggr]/4; 1.6.196): each element is built in
%% place from its item, one past the items from none, and all are destroyed at the end of the full-expression, the last first (cpp_obj_array/5,
%% a braced argument's road). The items' bytes were copied and no constructor and no destructor ran, in every version, with no word
cpp_expr(Ctx, compound_lit(T0, init(Items)), stmt_expr(block(Ss))) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), \+ cpp_designated(Items), cpp_type(T0, T), ccl_resolve_type(T, arr(NB, ET0)), cpp_type(ET0, ET),
    cpp_elem_class(ET, EC), cpp_elem_made(EC), !, length(Items, N), ( NB == none -> K = 0 ; ccl_const_eval(NB, NV), K is max(0, NV - N) ), length(Ps, K), maplist(=(item([], init([]))), Ps), append(Items, Ps, Is),
    findall(E2, ( member(item(_, E1), Is), once(cpp_expr(Ctx, E1, E10)), once(cpp_il_item(ET, E10, E2)) ), Es), cpp_obj_array(ET, Es, Arr, _, Ss0), append(Ss0, [expr(0, id(Arr))], Ss).
cpp_expr(Ctx, '$cpp_dyn_record'(T0, I0), compound_lit(T, I2)) :- !, cpp_type(T0, T), cpp_list_sans_empty(drop, T, I0, I), cpp_expr(Ctx, I, I9), cpp_set_items(I9, T, I1), cpp_items_elide(T, I1, I2).   % a global record's list, its value the object and no temporary (cpp_dyn_record_value/3); a closure and an overload set by their member's type (1.6.214), `Op op = { [](int a) { return a; }, f() };' being refused
cpp_expr(Ctx, ccast(functional, base([], [typedef(K)]), X), E) :- nb_getval('$cpp_in_lib', no), cpp_alias_record(K, K1), !, cpp_expr(Ctx, call(id(K1), [X]), E).   % ... `L(4)' too
cpp_expr(Ctx, compound_lit(T0, I), E) :- !, cpp_type(T0, T), ( nb_getval('$cpp_in_lib', no), I = init([_|_]) -> cpp_narrow_list(T, I) ; true ), cpp_expr(Ctx, I, I2), ( cpp_list_converts(I2) -> nb_setval('$cpp_raw_items', none), cpp_init_convs(T, I2, I1) ; cpp_set_items(I2, T, I1) ), cpp_ref_items_held(T, I1, I3), cpp_held_list(T, I3, E).   % an item that names an overload set, by its member's type (1.6.214): `P{g, g}'
%% `Gen{h}' inside the class template Gen is read as a functional cast (the reader knows Gen as a template there):
%% to an AGGREGATE of another class's value it is LIST-INITIALIZATION ([dcl.init.list]), the first member from it --
%% a coroutine's `return Gen{handle}' (0.108)
cpp_expr(Ctx, ccast(functional, T0, X), E) :- cpp_type(T0, T), ( cpp_class_of_type(T, C) -> true ; T = base(_, [typedef(C)]), atom(C), '$cpp_iname'(_, _, C) ),   % ... the instance still being registered, its nested class walked
    ( cpp_class_l(C, _) -> cpp_aggregate_class(C) ; true ),
    cpp_expr(Ctx, X, X1), cpp_class_of_type_of(X1, XC), XC \== C, !, cpp_expr(Ctx, compound_lit(T, init([item([], '$cpp_walked'(X1))])), E).
cpp_expr(Ctx, ccast(functional, base(Q, [typedef(C)]), X), E) :- cpp_class_l(C, _), !, cpp_expr(Ctx, X, X1), cpp_functional_misfit_check(C, [X1]), cpp_void_cast_check(functional, base(Q, [typedef(C)]), X1), ( nb_getval('$cpp_in_lib', no), catch(cpp_del_cast_word(functional, C, X1, W9), _, fail) -> cpp_refuse_stmt(W9) ; true ), cpp_ambig_cast(functional, cpp_temporary(base(Q, [typedef(C)]), C, [X1], E)).
%% A STATIC CAST TO AN LVALUE REFERENCE THAT ITS OPERAND DOES NOT BIND (1.6.133; [expr.static.cast]/4, [dcl.init.ref]/5):
%% `static_cast<double &>(x)' over an int bound the int's bytes as a double, and `static_cast<double &>(5)' a temporary --
%% clang++'s `non-const lvalue reference to type 'double' cannot bind to a value of unrelated type 'int'' and `... cannot bind to
%% a temporary of type 'int'', and one that drops a qualifier `binding reference of type 'int' to value of type 'const int' drops
%% 'const' qualifier'. The operand's typing leaves the statement's temporaries as they were
cpp_expr(_, ccast(static, T0, X), _) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), catch(ccl_resolve_type(T, RT), _, fail), ( RT = ref(_, X0), \+ cpp_type_const(X0) -> true ; ( RT = ref(_, _) ; RT = rref(_, _) ), cpp_down_ref(T, X, _, _, _, _, _) ), \+ cpp_generated_init(X),
    ccl_global('$cpp_temps', Ts, none),
    (   catch(cpp_cast_ref_words(T, X, W), _, fail) -> ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ), !, cpp_refuse_stmt(W)
    ;   ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ), fail ).
cpp_expr(Ctx, ccast(static, T0, X), E) :- cpp_cast_agg20(T0, X, C), !, cpp_expr(Ctx, call(id(C), [X]), E).
cpp_expr(_, ccast(K, T0, X), _) :- memberchk(K, [static, reinterpret, const]), nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), _, fail), catch(cpp_cast_value_words(K, T0, T, X, W), _, fail), !, cpp_refuse_stmt(W).   % ... `static_cast<C::D>(s)' (1.6.66)
cpp_expr(_, ccast(functional, T0, X), _) :- nb_getval('$cpp_in_lib', no), X \= init(_), catch(cpp_type(T0, T), _, fail), T = base(_, _), catch(cpp_cast_value_words(functional, T0, T, X, W), _, fail), !, cpp_refuse_stmt(W).   % (1.6.214)
cpp_expr(Ctx, ccast(K, T0, X), E) :- !, cpp_type(T0, T), cpp_expr(Ctx, X, X1), cpp_cast_named_check(K, T0, T, X, X1), ( ( K == static ; K == dynamic ) -> cpp_inc_type(complete, T) ; true ), cpp_cast_set_check(K, T, X1), cpp_void_cast_check(K, T, X1), cpp_static_ptr_check(K, T, X1), cpp_cast_way_check(K, T, X1), cpp_named_cast_check(K, T, X1), cpp_fp_ptr_cast_check(K, T0, T, X1), ( K == reinterpret -> X2 = X1 ; cpp_ambig_cast(K, cpp_cast_to(X1, T, X2)) ), ( cpp_cast_made(T, X1, X2) -> cpp_const_shed(T, X2, E) ; T = base(_, [void]) -> cpp_dropped(X2, X3), E = ccast(K, T, X3) ; cpp_cast_held(T, X2, X3), E = ccast(K, T, X3) ).
cpp_expr(Ctx, paren(X), E) :- !, cpp_expr(Ctx, X, E).   % a returned name's parentheses, which only decltype(auto)'s deduction reads (0.197)
cpp_expr(Ctx, move(X), E) :- !, cpp_expr(Ctx, X, X1), cpp_move_value(X1, E).
%% ... A TEMPORARY THAT IS MADE ALREADY IS AS IT IS (1.6.294): a braced argument's items are walked with the argument and once more where the parameter's `std::initializer_list<F>' is made, `f({F(1), F(2)})', `w({F{1}})', and the second
%% walk made the temporary's own declaration a default construction: `no matching constructor for initialization of 'F'', and one construction more where F has a default constructor
cpp_expr(_, E, E) :- E = stmt_expr(block(Is0)), cpp_made_first(Is0, Is), Is = [declaration(0, none, T, [var(Tmp, T1, none)]), expr(0, call(id(_), [addr(id(Tmp1))|_]))|_], atom(Tmp), Tmp1 == Tmp, T1 == T, sub_atom(Tmp, 0, 4, _, '$tmp'), !.
cpp_expr(Ctx, stmt_expr(block(Is0)), stmt_expr(block(Js))) :- !, ( append(Is1, [expr(L, E)], Is0) -> append(Is1, [expr(L, '$value'(E))], Is) ; Is = Is0 ), cpp_in_frame(cpp_stmts(Ctx, Is, Js0)), cpp_no_splice(Js0, Js).
cpp_expr(Ctx, '$dropped'(E), E1) :- !, cpp_expr(Ctx, E, E0), cpp_dropped(E0, E1).
%% THE COMMA OF A CLASS OR AN ENUMERATION OPERAND IS THE PROGRAM'S `operator,' WHERE ONE TAKES THE OPERANDS ([over.match.oper]/2 and /9;
%% 1.6.196): `(a, b)' over `A operator,(A, B)' was the built-in comma, b's own value, with no word -- a wrong value built. None is
%% the built-in's. The tree groups a list to the left, `comma(comma(a, b), c)' (ccl_expr//1): the operator takes the last operand of what
%% the built-in ones made so far, and the values before it are thrown away
cpp_expr(Ctx, comma(A, B), E) :- !, cpp_expr(Ctx, A, A0), cpp_comma_last(A0, L), cpp_comma_two(Ctx, A0, L, B, E).
cpp_expr(Ctx, lambda(Caps, Ps0, Ret, block(Ss)), E) :- cpp_rc_on, is_list(Ps0), findall(TN, ( is_list(Caps), member(tparams(TPs), Caps), member(TP, TPs), arg(2, TP, TN) ), Ex), ( nb_current('$cpp_line', L) -> true ; L = 0 ), cpp_rc_unk_ps(Ps0, Ex, L, Ps, Fs, Ns), Fs \== [], !,   % ... said, and the body walked (1.6.214)
    cpp_rc_unk_said(Fs, Ns, R), nb_getval('$cpp_poison', Pz), cpp_rc_poison(Ns), cpp_expr(Ctx, lambda(Caps, Ps, Ret, block([R|Ss])), E), nb_setval('$cpp_poison', Pz).
cpp_expr(_, lambda(Caps, Ps, _, _), _) :- nb_getval('$cpp_in_lib', no), is_list(Ps), findall(TN, ( is_list(Caps), member(tparams(TPs), Caps), member(TP, TPs), arg(2, TP, TN) ), Ex), member(P, Ps), compound(P), arg(1, P, PT), cpp_type_unknown_(PT, Ex, W), !, cpp_refuse_prog(W).   % ... a lambda's parameter's, at the statement that makes it (1.6.63), where its call operator was refused at the function's end
cpp_expr(Ctx, lambda(Caps, Ps, Ret, Body0), E) :- nb_current('$cpp_anon_bits', yes), cpp_lambda_anon_bits(Ps, Body0, Body), Body \== Body0, !, cpp_expr(Ctx, lambda(Caps, Ps, Ret, Body), E).   % a block's static anonymous union's bit-field in a lambda's body (1.6.134, cpp_lambda_anon_bits/3)
cpp_expr(Ctx0, lambda(Caps, Ps, Ret, Body0), E) :- !, ( Ctx0 == none, nb_getval('$cpp_in_lib', no), cpp_class_ctx(Cx) -> Ctx = Cx ; Ctx = Ctx0 ), cpp_lambda_uses(Ctx, Body0, Body),   % (a question of an item's type with no class, in a member function, 1.6.294: `return {[r = run](int s) { ... }};' made a closure with no capture, `use of undeclared identifier 'r'')
    cpp_lambda(Ctx, Caps, Ps, Ret, Body, E).
cpp_expr(_, str(S), str(S)) :- !.
cpp_expr(_, u8str(S), u8str(S)) :- !.   % C++20's u8 literal (0.196)
%% C++: A VECTOR AS A CONDITION, UNDER ! AND BETWEEN && AND || IS TAKEN LANE BY LANE (1.6.196; clang's vector extensions, GCC's in
%% C++): `m ? a : b' is LLVM's select over the lanes of m that are not zero, an ext vector's whose top bit is set; `!v' is `v == 0', `a
%% && b' `(a != 0) & (b != 0)', each lane all ones or none, both operands made. `a < b ? a : b' was `not lowered yet:
%% vector_condition(<)' and `!k' LLVM's `integer/byte constant must have integer/byte type'
cpp_expr(Ctx, cond(C, A, B), E) :- cpp_expr(Ctx, C, C1), !, cpp_set_arm(A), cpp_set_arm(B), cpp_expr_cond(Ctx, C1, A, B, E), ( nb_current('$cpp_in_lib', no), C = bin(Op, _, _), C1 \= bin(_, _, _), catch(ir_cond_prec(C, Op), _, fail) -> cpp_warn_nth(prec_cond(Op)) ; true ).   % the program's own operator in a condition, `cout << b ? "y" : "n"' (1.6.196, ir_cond_prec/2)
%% C++: A SCALAR PRVALUE HAS NO ADDRESS AND IS NO PLACE (1.6.22; [expr.unary.op]/3, [expr.ass]/1, [expr.pre.incr]/1): `&h()',
%% `h() = 4', `h() += 1' and `h()++' over `int h()' are refused in clang++'s words, `cannot take the address of an rvalue of
%% type 'int'' and `expression is not assignable'; the assignment and the step ran on a temporary, and the address was the
%% safe part's `plain pointer not consumed'. A call whose result is a reference is a place, and a class's prvalue takes its
%% own operators. C's are the check's and the lowering's (ccl_c_no_lvalue/1)
cpp_expr(Ctx, '$addr_op'(X), E) :- !, (   catch(cpp_unevaluated(( cpp_expr(Ctx, X, X1), ( cpp_ics_op('&', X1, [], _, V9) -> V9 \== none ; cpp_class_of_type_of(X1, C), cpp_method_on(X1, C, operator('&'), [], _, _) -> true ; cpp_free_operator_call('&', X1, [], _) ) )), error(not_lowered(_), _), fail) -> cpp_expr(Ctx, X, X2), cpp_operator('&', X2, [], none, E)
    ;   cpp_expr(Ctx, addr(X), E) ).   % a written `&x' where the program overloads the unary `&' (1.6.214, cpp_addr_ops/2)
%% THE ADDRESS OF A CONDITIONAL OF TWO PLACES, AND OF ITS MEMBER, IS THE CONDITIONAL OF THE ARMS', AND A COMMA'S ITS RIGHT SIDE'S ([expr.unary.op]/3, [expr.cond]/4; 1.6.300): `int *p = &(b ? a : c);' was `plain pointer not consumed', since no rule
%% saw the two borrows
cpp_expr(Ctx, addr(cond(C, A, B)), E) :- nb_getval('$cpp_in_lib', no), cpp_addr_arm(A), cpp_addr_arm(B), !, cpp_expr(Ctx, cond(C, addr(A), addr(B)), E).
cpp_expr(Ctx, addr(comma(X, B)), E) :- nb_getval('$cpp_in_lib', no), cpp_addr_arm(B), !, cpp_expr(Ctx, comma(X, addr(B)), E).
cpp_expr(Ctx, addr(member(X0, F)), E) :- atom(F), nb_getval('$cpp_in_lib', no), ( X0 = paren(X) -> true ; X = X0 ), X = cond(C, A, B), cpp_addr_arm(A), cpp_addr_arm(B), cpp_addr_arm(member(A, F)), !, cpp_expr(Ctx, cond(C, addr(member(A, F)), addr(member(B, F))), E).
cpp_expr(Ctx, addr(this), _) :- nb_getval('$cpp_in_lib', no), cpp_expr(Ctx, this, X), X == id(this), catch(( ccl_type_of(X, T), ir_type_text(T, A) ), _, fail), !, cpp_refuse_stmt(address_of_rvalue(A)).   % `this' is a prvalue ([expr.prim.this]/1; 1.6.214): `&this' and `this = 0' built
cpp_expr(Ctx, addr(X), E) :- \+ nb_current('$cpp_in_lib', yes), ( X = ccast(_, ref(_, _), _) ; X = cast(ref(_, _), _) ), cpp_expr(Ctx, X, X1), cpp_ref_cast_addr(X1, E), !.   % THE ADDRESS OF A CAST TO A REFERENCE IS THE CAST OF THE ADDRESS (1.6.214; [expr.static.cast]/2, /11, [expr.reinterpret.cast]/11): `const int *a = &static_cast<const int &>(y);' was new memory to the safe part, `plain pointer not consumed: 'a''
cpp_expr(_, addr(X), _) :- cpp_swizzle_addr(X), fail.
cpp_expr(Ctx, addr(X), _) :- \+ nb_current('$cpp_in_lib', yes), cpp_cxx_strict, cpp_addr_form(X, K), catch(cpp_addr_of_value(K, Ctx, X, W), error(not_lowered(_), _), fail), !, cpp_refuse_stmt(W).   % ... A CLASS'S VALUE'S, AND AN XVALUE'S (1.6.296)
cpp_expr(Ctx, addr(X), _) :- \+ nb_current('$cpp_in_lib', yes), cpp_cxx_strict, cpp_prvalue_scalar_form(X), cpp_expr(Ctx, X, X1), cpp_prvalue_scalar_form(X1), catch(ccl_type_of(X1, T), _, fail), nonvar(T), T \== unknown, \+ cpp_class_of_type(T, _), !,   % ... A LITERAL'S, AN ARITHMETIC RESULT'S (1.6.76; [expr.unary.op]/3)
    ( catch(ir_type_text(T, A), _, fail) -> true ; A = '?' ), cpp_refuse_stmt(address_of_rvalue(A)).
%% ... NOR OF A MEMBER OF A CLASS'S VALUE, OR OF AN XVALUE (1.6.214; [expr.unary.op]/3, [expr.ref]/7.2): `int *p = &pv().v;' over `P pv()' and `&static_cast<P>(p).v' built with no word, the
%% pointer into a temporary that is gone
cpp_expr(Ctx, addr(X), _) :- cpp_part_of_value(X), \+ nb_current('$cpp_in_lib', yes), cpp_cxx_strict, catch(cpp_unevaluated(cpp_expr(Ctx, X, X1)), error(not_lowered(_), _), fail), ( X1 = member(_, _) ; X1 = index(_, _) ),
    ( cpp_value_part_named(X) -> true ; cpp_value_part(X1) -> true ; cpp_xvalue_part(X) ), catch(ccl_type_of(X1, T0), _, fail), nonvar(T0), T0 \== unknown, !,
    ( catch(cpp_obj_const(X1, const), _, fail), ccl_unref(T0, base(Q, S)), \+ memberchk(const, Q) -> T = base([const|Q], S) ; T = T0 ), ( catch(ir_type_text(T, A), _, fail) -> true ; A = '?' ), cpp_refuse_stmt(address_of_rvalue(A)).
cpp_expr(Ctx, addr(X), E) :- X = call(_, _), !, cpp_expr(Ctx, X, X1),
    ( cpp_scalar_prvalue_call(X1, T) -> ( catch(ir_type_text(T, A), _, fail) -> true ; A = '?' ), cpp_refuse_stmt(address_of_rvalue(A)) ; E = addr(X1) ).
%% C++: A COMPOUND LITERAL IS A PRVALUE, AND ITS ADDRESS IS NOT TAKEN (1.6.31; GNU's compound literal as clang++ takes it,
%% [expr.unary.op]/3, cpp_complit_addr_words/2): `&(p){ 3, 4 }' of a class, a struct or an array is clang++'s `taking the
%% address of a temporary object of type 'p'', the type as written with its (aka ...), and `&(int){ 7 }' of a scalar
%% `cannot take the address of an rvalue of type 'int''; each built, the pointer past its object's end. C's compound
%% literal is an lvalue of its block, and its address C's (ck_va_value/1); an array's that decays and a member's value stay
cpp_expr(Ctx, addr(X), _) :- ( X = member(X0, F) ; X = arrow(X0, F) ), atom(F), nb_getval('$cpp_in_lib', no), catch(( cpp_unevaluated(cpp_expr(Ctx, X0, X1)), ccl_type_of(X1, T0), T0 \== unknown, ccl_unref(T0, T1), ( X = arrow(_, _) -> ccl_resolve_type(T1, ptr(_, T)) ; T = T1 ), cpp_class_of_type(T, C) ), _, fail), cpp_uncalled_word(C, F, _), !,
    cpp_refuse_stmt(fault(['cannot create a non-constant pointer to member function'])).   % a member function through an object (1.6.214; [expr.unary.op]/4)
cpp_expr(Ctx, addr(X), E) :- ( X = member(X0, _) ; X = index(X0, _) ), nb_getval('$cpp_in_lib', no), ck_sub_term(Y, X0), compound(Y), ( Y = call(_, _) ; Y = ccast(_, _, _) ; Y = cast(_, _) ; Y = braced_temp(_) ), !, cpp_expr(Ctx, X, X1),   % ... of a member of a class's value (1.6.214): `&fr(1).a' was the safe part's `plain pointer not consumed'
    ( cpp_no_place(X1), catch(ccl_type_of(X1, T), _, fail) -> ( catch(ir_type_text(T, A), _, fail) -> true ; A = '?' ), cpp_refuse_stmt(address_of_rvalue(A)) ; E = addr(X1) ).
cpp_expr(Ctx, addr(X), E) :- X = compound_lit(T, _), \+ nb_current('$cpp_in_lib', yes), catch(cpp_complit_addr_words(T, W), _, fail), !, cpp_expr(Ctx, X, X1), cpp_refuse_stmt(W), E = addr(X1).
cpp_expr(Ctx, E, E1) :- E =.. [F|As], cpp_exprs(Ctx, As, Bs), E1 =.. [F|Bs].
%% ... a made temporary's declaration behind a comma's first operand, which the walk of the comma wrote before it (1.6.300): `Q l = (g(), Q(3)).neg();' at namespace scope, walked twice, was `no matching constructor for initialization of 'Q'' in every version
cpp_made_first([expr(0, _)|Is0], Is) :- !, cpp_made_first(Is0, Is).
cpp_made_first(Is, Is).
%% A STATEMENT EXPRESSION'S OBJECT THAT A CONSTRUCTOR MAKES IS DECLARED IN ITS BLOCK (1.6.218): its declaration and the call stood in one '$splice', which the type of the block's value
%% does not read, and `Len(Len{1}).count()' and `({ Len a(1); a; }).count()' were `no member named 'count' in 'Len''
cpp_no_splice([], []).
cpp_no_splice(['$splice'(Js)|Is], Os) :- is_list(Js), member(D, Js), nonvar(D), D = declaration(_, _, _, _), !, append(Js, Is, Is1), cpp_no_splice(Is1, Os).
cpp_no_splice([I|Is], [I|Os]) :- cpp_no_splice(Is, Os).
%% the value that std::move makes of a walked place
cpp_move_value(X1, E) :-
    (   ccl_type_of(X1, T2), T2 \== unknown, cpp_pointee_unowned(T2, T), ( cpp_holds_owners(T) ; ccl_unref(T, T1), cpp_class_of_type(T1, _) ) -> E = move(X1)
    ;   cpp_plain_xvalue(X1, RT) -> E = ccast(static, RT, X1)                                                  % THE MOVE OF A PLAIN STRUCT (a C struct: no constructor, destructor or owner) IS AN XVALUE TOO (0.122): `static_cast<S &&>(s)', so `f(const S &)' beside `f(S &&)' chooses the second for `f(std::move(s))' as it does for a class; it was the value, an lvalue, and the first declared won
    ;   cpp_scalar_xvalue(X1, RT) -> E = ccast(static, RT, X1)                                                 % THE MOVE OF A SCALAR IS AN XVALUE (0.201): `static_cast<int &&>(x)', as libc++'s std::move is -- it was the value, an lvalue to every rule that reads a category, so a forwarding reference deduced `int &' (`kind(std::move(x))' an lvalue's answer, libc++ 18's `__reduce(..., std::move(__init), ...)' an `optional<long &>') and `f(int &&)' beside `f(int &)' took the second
    ;   E = X1 ).   % move of an int is the int (a template's T); OF A CLASS VALUE IT STAYS ([expr.xvalue]): the value category is what overload resolution reads, and dropped here `t.insert(std::move(nh))' found no `insert(node_type &&)' and took `insert(const value_type &)' through the handle's `operator bool'
%% `std::move(a)[i]' and `static_cast<T (&&)[N]>(a)[i]' (1.6.218): the element of the array itself, moved; the subscript was asked of the cast, `subscripted value is not an array, pointer, or vector'
cpp_xvalue_array(A, X) :- ( A = ccast(_, rref(_, T), X) ; A = move(X), catch(ccl_type_of(X, T), _, fail), T \== unknown ), catch(ccl_resolve_type(T, arr(_, _)), _, fail), !.
%% the helpers of the conditional and of && and || (1.6.196, above): a vector operand lane by lane, else as before
cpp_expr_logic(Ctx, Op, A1, B, E) :- cpp_cond_branch(Ctx, B, B0, Tb), cpp_cond_flag(Tb, B0, B1), ( cpp_ics_op(Op, A1, [B1], F, V), V = best(Id), Id \= bi(_), cpp_ics_op_made(V, Op, A1, [B1], F, none, E0) -> E = E0 ; cpp_logic_expr(Op, A1, B1, E) ).
cpp_logic_expr(Op, A1, B1, E) :- cpp_logic_bool(Op, A1, B1, A2, B2), cpp_operator(Op, A1, [B1], bin(Op, A2, B2), E).   % the right operand's temporaries flagged (cpp_cond_branch, 0.201)
cpp_expr_cond(Ctx, C1, A, B, call(id('__builtin_ccl_select'), [C1, A1, B1])) :- cpp_vector_operand(C1), !, cpp_expr(Ctx, A, A1), cpp_expr(Ctx, B, B1).
cpp_expr_cond(Ctx, C1, A, B, cond(C2, A1, B1)) :- cpp_cond_bool(C1, C2), cpp_cond_branch(Ctx, A, A00a, Ta0), cpp_cond_branch(Ctx, B, B00b, Tb0), cpp_cond_set_arm(A00a, B00b), cpp_cond_classes_check(A00a, B00b), cpp_cond_base_arm(A00a, B00b, A0), cpp_cond_base_arm(B00b, A00a, B0), cpp_cond_arms_convert(A0, Ta0, B0, Tb0, A0d, Ta0c, B0d, Tb0c), cpp_cond_const_arm(A0d, B0d, A0c), cpp_cond_const_arm(B0d, A0d, B0c),
    cpp_cond_copy_arm(A0c, B0c, Ta0c, A00, Ta), cpp_cond_copy_arm(B0c, A0c, Tb0c, B00, Tb), cpp_cond_flag(Ta, A00, A1), cpp_cond_flag(Tb, B00, B1).   % each arm's temporaries flagged (cpp_cond_branch, 0.201), an lvalue arm beside a prvalue arm copied (cpp_cond_copy_arm); THE CONDITION CONTEXTUALLY CONVERTED TO BOOL ([expr.cond]/1; 0.137), through a class's `operator bool' as `if' and `!' have it: `l ? 1 : 0' over an `optional' compared the struct with zero
%% AN XVALUE BESIDE A CONST LVALUE OF ITS CLASS IS CONST TOO ([expr.cond]/4.3; 1.6.247): `c ? cs : std::move(s)' over a `const S cs' is a prvalue of
%% const S, each arm copied, as clang++ has it; the second was moved from
cpp_cond_const_arm(X, Other, ccast(static, rref([], T), X)) :- nb_getval('$cpp_in_lib', no), cpp_xvalue_object(X), cpp_lvalue(Other), \+ cpp_xvalue_object(Other), cpp_class_of_type_of(X, C), cpp_class_of_type_of(Other, C), cpp_obj_const(Other, const), !, T = base([const], [typedef(C)]).
cpp_cond_const_arm(X, _, X).
cpp_vector_operand(E) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, nonvar(T), catch(ccl_unref(T, T1), _, fail), T1 = base(_, S), S = [S1|_], ( S1 = vec(_, _, _) ; S1 = typedef(_) ), catch(ccl_vector_type(T1), _, fail), !.
%% a scalar's prvalue as the program wrote it, its address no place: a number's or a character's literal, an arithmetic, a
%% comparison's or a logical operator's result over scalars, a unary minus, plus, not or complement (1.6.76); `&5' and `&(x + 1)'
%% were the safe part's `plain pointer not consumed'
%% ... and the address of an ext vector's components, no place (1.6.196; clang's words, as C's lowering has them): it was the initializer's
%% mismatch with a pointer to the swizzle's type
cpp_swizzle_addr(X) :- nb_current('$ccl_vecs', yes), ( X = member(E, N) -> true ; X = arrow(E0, N), E = deref(E0) ), atom(N), ir_ext_swizzle(E, N, _, _), !, cpp_refuse_stmt(address_of_vector_element).
cpp_prvalue_scalar_form(X) :- compound(X), X =.. [F, V], memberchk(F, [int, uint, long, ulong, llong, ullong, float, ldbl, chr, bool]), atomic(V), !.
cpp_prvalue_scalar_form(nullptr) :- !.
cpp_prvalue_scalar_form(bin(Op, _, _)) :- memberchk(Op, ['+', '-', '*', '/', '%', '<<', '>>', '&', '|', '^', '<', '>', '<=', '>=', '==', '!=', '&&', '||']), !.
cpp_prvalue_scalar_form(X) :- compound(X), functor(X, F, 1), memberchk(F, [neg, pos, not, bitnot]), !.
%% A CONDITIONAL OF TWO CLASSES THAT CONVERT TO NEITHER ONE'S TYPE ([expr.cond]/4; 1.6.114): the program's classes, neither the other's
%% base, neither arm taken by the other's class -- its own constructor through one user conversion, or the arm's conversion function
%% -- are clang++'s `incompatible operand types ('Plain' and 'Tag')': `b ? Plain(1) : Tag{7}' over `Plain(int)' and `Tag::operator
%% int()' took both conversions. A library's class, a constructor template, or an arm that converts either way is not asked
cpp_cond_classes_check(A, B) :- ( ccl_throw_arm(A) ; ccl_throw_arm(B) ), !.   % a throw arm has the other arm's type ([expr.cond]/2.1): `c ? throw x : x' over a plain struct was refused
cpp_cond_classes_check(A, B) :- nb_getval('$cpp_in_lib', no), \+ cpp_void_value(A), \+ cpp_void_value(B),
    catch(( ccl_type_of(A, TA0), TA0 \== unknown, ccl_type_of(B, TB0), TB0 \== unknown, ccl_unref(TA0, TA), ccl_unref(TB0, TB),
            cpp_class_of_type(TA, CA), cpp_class_of_type(TB, CB), CA \== CB, \+ cpp_lib_class(CA), \+ cpp_lib_class(CB),
            \+ cpp_derives(CA, CB), \+ cpp_derives(CB, CA), \+ '$cpp_mt'(CA, ctor, _, _), \+ '$cpp_mt'(CB, ctor, _, _),
            \+ cpp_cond_arm_converts(A, CA, CB), \+ cpp_cond_arm_converts(B, CB, CA),
            ir_type_aka(TA, AS), ir_type_aka(TB, BS) ), _, fail), !,
    cpp_refuse_stmt(cond_incompatible(AS, BS)).
cpp_cond_classes_check(A, B) :- nb_getval('$cpp_in_lib', no),   % ... AND A POINTER BESIDE AN INTEGER ([expr.cond]/7; 1.6.114): `c ? p : 7' is clang++'s `incompatible operand types ('int *' and 'int')'; it built
    catch(( ccl_type_of(A, TA0), ccl_type_of(B, TB0), ccl_arm_decay(TA0, TA), ccl_arm_decay(TB0, TB),
            \+ cpp_cond_null_arm(A), \+ cpp_cond_null_arm(B), ( ccl_is_pointer(TA), ccl_is_arith(TB) ; ccl_is_arith(TA), ccl_is_pointer(TB) ),   % a floating arm too; `b ? 5 : NULL' is none
            ir_type_aka(TA, AS), ir_type_aka(TB, BS) ), _, fail), !,
    cpp_refuse_stmt(cond_incompatible(AS, BS)).
%% ... AND TWO POINTERS THAT NO COMPOSITE TYPE JOINS, A PLAIN STRUCT BESIDE WHAT DOES NOT CONVERT, A SCOPED ENUMERATION BESIDE ANOTHER TYPE (1.6.214;
%% [expr.cond]/6 and /7, [expr.type]/3): `(p ? s : q)->a' over an `S *' and an `int *' took the first's type with no word
cpp_cond_classes_check(A, B) :- nb_getval('$cpp_in_lib', no), \+ cpp_cond_null_arm(A), \+ cpp_cond_null_arm(B), \+ cpp_void_value(A), \+ cpp_void_value(B),
    catch(( ccl_type_of(A, TA0), TA0 \== unknown, ccl_type_of(B, TB0), TB0 \== unknown, ccl_unref(TA0, TA1), ccl_unref(TB0, TB1), ccl_arm_decay(TA1, TA), ccl_arm_decay(TB1, TB), once(ccl_resolve_type(TA, RA)), once(ccl_resolve_type(TB, RB)),
            cpp_ncast_kind(RA, KA), cpp_ncast_kind(RB, KB), cpp_cond_no_join(KA, KB, RA, RB, A, B), cpp_cond_arm_text(TA, AS), cpp_cond_arm_text(TB, BS) ), _, fail), !,
    cpp_refuse_stmt(cond_incompatible(AS, BS)).
cpp_cond_classes_check(A, B) :- nb_getval('$cpp_in_lib', no), ( cpp_scoped_enum_typed(A, SA) -> true ; cpp_scoped_enum_typed(B, SB) ),   % ... and a scoped enumeration beside any other type (1.6.214)
    ( nonvar(SA) -> cpp_arm_text(B, SB) ; cpp_arm_text(A, SA) ), SA \== SB, !, cpp_refuse_stmt(cond_incompatible(SA, SB)).
cpp_cond_classes_check(_, _).
cpp_cond_arm_text(T, A) :- ( cpp_ncast_own_text(T, A) -> true ; ( ir_unqual(T, U) -> true ; U = T ), ir_type_aka(U, A) ).
cpp_cond_no_join(ptr, ptr, ptr(_, P0), ptr(_, Q0), _, _) :- !, ccl_resolve_type(P0, P), ccl_resolve_type(Q0, Q), \+ ccl_void_typed(P), \+ ccl_void_typed(Q), \+ cpp_ncast_same(P, Q), \+ ( cpp_ncast_class(P0, C), cpp_ncast_class(Q0, D), ( cpp_class_fits(C, D) -> true ; cpp_class_fits(D, C) ) ).
cpp_cond_no_join(ptr, fnptr, _, _, _, _) :- !.
cpp_cond_no_join(fnptr, ptr, _, _, _, _) :- !.
cpp_cond_no_join(class, K, RA, _, _, B) :- K \== class, !, cpp_cond_no_class(RA, B).
cpp_cond_no_join(K, class, _, RB, A, _) :- K \== class, !, cpp_cond_no_class(RB, A).
cpp_cond_no_join(enum, KB, RA, _, _, _) :- memberchk(KB, [int, float]), cpp_cond_scoped(RA), !.
cpp_cond_no_join(KA, enum, _, RB, _, _) :- memberchk(KA, [int, float]), cpp_cond_scoped(RB).
%% ... an argument of a scoped enumeration for a parameter of a number or of another enumeration, by value or by a reference to const
cpp_scoped_unmet(PT, A) :- ( A = cast(base(_, [typedef(E)]), _) -> true ; compound(A), A \= call(_, _), catch(ccl_type_of(A, T), _, fail), nonvar(T), ccl_unref(T, base(_, [typedef(E)])) ), atom(E), ccl_scoped_enum(E),
    ccl_unref(PT, PT1), \+ PT1 = base(_, [typedef(E)]), catch(once(ccl_resolve_type(PT1, R)), _, fail), cpp_ncast_kind(R, K), memberchk(K, [int, float, enum]), \+ ( K == enum, cpp_enum_place(R, E1), E1 == E ).
cpp_cond_scoped(base(_, [S])) :- ( S = typedef(E) ; S = enum_class(E, _) ; S = enum(E, _) ), atom(E), catch(ccl_scoped_enum(E), _, fail), !.
%% ... a class that is not the library's, takes the other arm by no constructor and converts to no other type
cpp_cond_no_class(R, X) :- cpp_ncast_class(R, C), \+ cpp_lib_class(C), ( catch(cpp_class(C, _), _, fail) -> \+ cpp_converts_out(C), ( \+ cpp_has_ctors(C) -> true ; cpp_class_arg_none(base([], [typedef(C)]), X) ) ; true ).
%% ... AN ARM OF A CLASS THAT DERIVES FROM THE OTHER'S IS ITS BASE PART (1.6.214; [expr.cond]/4.1, /4.3): `p ? d : s' was `no conversion from 'S' to 'D''
cpp_cond_base_arm(A, B, A1) :- nb_getval('$cpp_in_lib', no), catch(( ccl_type_of(A, TA0), TA0 \== unknown, ccl_type_of(B, TB0), TB0 \== unknown, ccl_unref(TA0, TA), ccl_unref(TB0, TB), TB = base(Q, _), cpp_class_of_type(TA, CA), cpp_ncast_class(TB, CB), CA \== CB, cpp_class_fits(CA, CB) ), _, fail), !,
    A1 = deref(cast(ptr([], base(Q, [typedef(CB)])), addr(A))).
cpp_cond_base_arm(A, _, A).
cpp_arm_text(X, S) :- X \= call(id('__cxa_throw'), _), catch(( ccl_type_of(X, T0), T0 \== unknown, ccl_arm_decay(T0, T1), \+ cpp_class_of_type(T1, _), ir_unqual(T1, T), ir_type_aka(T, S0), cpp_enum_text(S0, S) ), _, fail).
cpp_cond_null_arm(X) :- ( ccl_null_constant(X) ; X == nullptr ), !.   % a literal zero and `__null' (1.6.68)
%% ... a cast of one to a type that none of its functions has ([expr.static.cast], [over.over]/1.6; 1.6.214), static_cast's words its own
cpp_cast_set_check(K, T, X) :- ( compound(X), cpp_set_arg_misfit(T, X), cpp_set_misfit(X, T, W0) -> ( K == static -> ( W0 = with_notes(overload_address(F, _), Ns0) -> findall(n(P, ['candidate function']), member(n(P, _), Ns0), Ns) ; W0 = overload_address(F, _), Ns = [] ), ir_type_aka(T, TS), cpp_noted(overload_cast(F, TS), Ns, W) ; W = W0 ), cpp_refuse_stmt(W) ; true ).
cpp_throw_set_check(X) :- ( nb_getval('$cpp_in_lib', no), compound(X), cpp_fn_set_src(X), cpp_set_name(X, F), findall(n(fn(F, L), ['candidate function']), cpp_fn_cand(F, L, _, _), Ns0), Ns0 \== [] -> reverse(Ns0, Ns), cpp_refuse_stmt(with_notes(overload_address(F, '<overloaded function type>'), Ns)) ; true ).
%% ... an overload set's name is no arm: nothing chooses among its functions there ([over.over]/1 has no conditional; 1.6.214)
cpp_cond_set_arm(A, B) :- ( nb_getval('$cpp_in_lib', no), ( X = A ; X = B ), compound(X), cpp_fn_set_src(X), cpp_set_name(X, F), cpp_set_unresolved(F, W) -> cpp_refuse_stmt(W) ; true ).
cpp_cond_arms_check(Ctx, A, B) :- nb_getval('$cpp_in_lib', no), catch(( cpp_unevaluated(cpp_expr(Ctx, A, A1)), cpp_unevaluated(cpp_expr(Ctx, B, B1)) ), _, fail), !, cpp_cond_classes_check(A1, B1).   % ... and a return's, whose arms are returned each on its own
cpp_cond_arms_check(_, _, _).
%% A CONDITIONAL'S ARM IS NO RETURN OF A LOCAL BY ITS NAME ([class.copy.elision]/3, [expr.prim.id.unqual]/4: the return's operand is a possibly parenthesized
%% id-expression; 1.6.214): `return c ? a : b;' copies the local that it chooses, an lvalue. Each arm returned on its own moved from it, in 1.6.213 too, with no word
cpp_ret_arm(paren(E), R) :- !, cpp_ret_arm(E, R).
cpp_ret_arm(id(N), ccast(static, ref([], T), id(N))) :- atom(N), catch(ccl_type_of(id(N), T0), _, fail), T0 \== unknown, ccl_unref(T0, T), !.
cpp_ret_arm(E, E).
cpp_ret_arm_stmt(L, A, S) :- ( cpp_ret_unparen(A, throw(X)) -> S = expr(L, throw(X)) ; S = return(L, A) ).
cpp_ret_unparen(paren(A), B) :- !, cpp_ret_unparen(A, B).
cpp_ret_unparen(A, A).
%% THE ARMS OF TWO TYPES, ONE A CLASS, CONVERTED ([expr.cond]/4; 1.6.114): where one arm converts to the other's type and the other
%% does not, that arm is converted in its own branch -- `b ? Plain(1) : 7' constructs a Plain of the 7, `b ? Plain(2) : Conv{3}'
%% takes Conv's `operator Plain()', `b ? std::string("x") : "yz"' makes a string of the literal, and `b ? t : 6' of `Tag t' takes
%% Tag's `operator int()'. They were `no conversion from 'int' to 'Plain'' and kin, and the lowering's `not lowered yet:
%% lvalue(cond(...))'. A class that derives from the other, a conversion both ways (clang++'s ambiguity) and the library's code
%% are not asked
cpp_cond_arms_convert(A, Ta, B, Tb, A1, Ta1, B1, Tb1) :- nb_getval('$cpp_in_lib', no),
    catch(( ccl_type_of(A, TA0), TA0 \== unknown, ccl_type_of(B, TB0), TB0 \== unknown, ccl_unref(TA0, TA), ccl_unref(TB0, TB),
            \+ ccl_void_typed(TA), \+ ccl_void_typed(TB), ( cpp_class_of_type(TA, CA) -> true ; CA = none ), ( cpp_class_of_type(TB, CB) -> true ; CB = none ),
            ( CA \== none ; CB \== none ), CA \== CB, \+ ( CA \== none, CB \== none, ( cpp_derives(CA, CB) ; cpp_derives(CB, CA) ) ) ), _, fail),
    ( cpp_cond_to(A, CA, TB, CB) -> GA = yes ; GA = no ), ( cpp_cond_to(B, CB, TA, CA) -> GB = yes ; GB = no ), GA \== GB,
    ( GA == yes -> cpp_cond_arm_conv(A, Ta, TB, CB, A1, Ta1), B1 = B, Tb1 = Tb ; cpp_cond_arm_conv(B, Tb, TA, CA, B1, Tb1), A1 = A, Ta1 = Ta ), !.
cpp_cond_arms_convert(A, Ta, B, Tb, A, Ta, B, Tb).
cpp_cond_to(E, D, T, C) :- C \== none, !, ( D \== none, catch(cpp_conv_result(D, T, _), _, fail) -> true
                                          ; catch(cpp_converting_ctor(C, E), _, fail), ( '$cpp_mt'(C, ctor, _, _) -> true ; \+ cpp_copy_init_misfit(C, E) ) ).
cpp_cond_to(_, D, T, none) :- D \== none, catch(cpp_conv_result(D, T, _), _, fail).
cpp_cond_arm_conv(E, Te, T, C, E1, Te1) :- ccl_global('$cpp_temps', R, none), is_list(R), !, nb_setval('$cpp_temps', Te),   % the arm's temporaries, as cpp_cond_branch/4 keeps them
    ( catch(cpp_cond_arm_conv_(E, T, C, E1), X, ( nb_setval('$cpp_temps', R), throw(X) )) -> nb_getval('$cpp_temps', Te1), nb_setval('$cpp_temps', R) ; nb_setval('$cpp_temps', R), fail ).
cpp_cond_arm_conv(E, Te, T, C, E1, Te) :- cpp_cond_arm_conv_(E, T, C, E1).
cpp_cond_arm_conv_(E, T, none, E1) :- !, cpp_conv_to(E, T, E1), E1 \== E.
cpp_cond_arm_conv_(E, T, C, E1) :- ( T = base(Q, _), memberchk(const, Q) -> Q1 = [const] ; Q1 = [] ), cpp_implicit_temp(base(Q1, [typedef(C)]), C, E, E1).   % as a functional cast makes it (cpp_call/4); its consumer elides it. It has the class arm's const (1.6.288; [expr.cond]/4.3): `false ? p : cs' over a `const std::string &cs' was a std::string, `std::common_reference_t<const char *const &, const std::string &>' with it, and std::equality_comparable_with<std::string, const char *> false
cpp_cond_arm_converts(_, D, C) :- catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail), !.
cpp_cond_arm_converts(E, _, C) :- catch(cpp_converting_ctor(C, E), _, fail), \+ cpp_copy_init_misfit(C, E), !.
%% the call road: its arguments, their checks, the call by its kind, the copies and the result's
%% a cast's type as written and its kind, a C-style cast's `cstyle' (1.6.63); the words of a C-style cast to an unknown name
cpp_cast_type_of(cast(T0, _), cstyle, T0).
cpp_cast_type_of(ccast(K, T0, _), K, T0) :- K \== functional.
cpp_cast_type_of(sizeof_type(T0), cstyle, T0).   % ... a size's and an alignment's in the same words (1.6.214): `sizeof(Q *)' was built
cpp_cast_type_of(alignof_type(T0), cstyle, T0).
%% ... `(Q *)n' is an expression to clang's parser, whose `*' finds no operand; a qualifier before the name makes it a type
cpp_cast_unknown_words(cstyle, T, unknown_type(N), W) :- cpp_cast_unknown_lead(T, no, P), !, ( P == yes -> W = undeclared_star(N) ; W = undeclared_use(N) ).
cpp_cast_unknown_words(_, _, W, W).
cpp_cast_unknown_lead(base([], [typedef(_)]), P, P).
cpp_cast_unknown_lead(ptr(_, T), _, P) :- cpp_cast_unknown_lead(T, yes, P).
cpp_cast_unknown_lead(arr(_, T), P0, P) :- cpp_cast_unknown_lead(T, P0, P).
cpp_call_expr(Ctx, F, As, E) :- cpp_where(args(F), cpp_exprs(Ctx, As, As1)), cpp_void_args(F, As1), cpp_undeclared_args(F, As1), cpp_dep_unfound(F, As1), cpp_friend_unfound(F, As1), cpp_where(call(F), cpp_call_adl(Ctx, F, As1, E0)), cpp_copies(E0, E1), cpp_result_dtor_check(E1), cpp_result_inc_check(F, E1), cpp_args_inc_check(E1), cpp_consteval_fold(E1, E).
%% the fault of a parenthesized `T()' of the program's type T (cpp_default_ctor_fault/3's `paren'), and the type that a callee
%% names: a plain name that no local hides, a typedef's or a class's
cpp_paren_value_fault(F, W) :- cpp_value_called_type(F, T), ( catch(once(ccl_resolve_type(T, arr(_, _))), _, fail) -> W = array_value_init ; cpp_default_ctor_fault(T, paren, W) ).
cpp_value_called_type(id(N), base([], [typedef(N)])) :- atom(N), \+ cpp_local(N), \+ cpp_fn_hides_class(N), (   % (a function's name hides a class's, 1.6.285: `int hash(int)' beside std::hash)
        catch(ccl_typedef_of(N, _), _, fail) -> true ; catch(cpp_class_l(N, _), _, fail) -> true ; catch(ccl_tag(N, _), _, fail) ), !.   % a plain struct's or union's tag, which C++ names as its type
cpp_value_called_type(F, base([], [typedef(F)])) :- ( F = scoped(P, N), is_list(P), atom(N) ; F = tmpl(N, _), atom(N), catch(( cpp_class_template(N, _, Item), cpp_template_class_def(Item) ), _, fail) ), cpp_object_class(base([], [typedef(F)]), _, _, _), !.   % ... a class by its qualified name or its template-id (1.6.65): `n::P()', `B<int>()'
%% ... the aggregate that a braced temporary's name is, by its tag: a plain name, a typedef's, and one through a scope (1.6.218), `n::s{3, {4}}' of a namespace's
%% struct, which was `no matching constructor for initialization of 'n::s'' in 1.6.214, a valid program
cpp_braced_agg_named(id(N), C) :- atom(N), \+ cpp_local(N), ( cpp_class_l(N, _) -> catch(cpp_aggregate_class(N), _, fail), C = N ; catch(ccl_tag(N, Ms), _, fail) -> is_list(Ms), C = N ), !.
cpp_braced_agg_named(F, C) :- ( F = id(N), atom(N), \+ cpp_local(N) ; F = scoped(P, _), is_list(P) ), catch(cpp_value_called_type(F, T0), _, fail), catch(cpp_type(T0, T1), _, fail), ccl_resolve_type(T1, base(_, [struct(C, _)])), atom(C), ( cpp_class_l(C, _) -> catch(cpp_aggregate_class(C), _, fail) ; true ), !.
cpp_braced_agg_is(T) :- nb_current('$cpp_braced_agg', C), atom(C), C \== none, catch(once(ccl_resolve_type(T, base(_, [S]))), _, fail), ( S = struct(C, _) -> true ; S = class(_, C, _, _) ).   % the class that a braced list makes just now, `PP{6}', which no cast is
cpp_scalar_list(_, _, _, _, [_, _|_], _) :- !, cpp_refuse_stmt(fault(['excess elements in scalar initializer'])).
cpp_scalar_list(Ctx, Op, A, TA, Items, E) :- ( Items = [item(_, X0)] -> cpp_brace_strip(X0, X), ( X = init(Is) -> cpp_scalar_list(Ctx, Op, A, TA, Is, E1) ; X2 = '$narrow_checked'(TA, X) ) ; X = none, cpp_zero_of(TA, X2) ),
    (   nonvar(E1) -> E = E1
    ;   X \== none, cpp_scalar_from_class(Ctx, X, TA, W) -> cpp_refuse_stmt(W)
    ;   ( Op == '=' -> X3 = X2 ; X3 = cast(TA, X2), ( X == none -> true ; cpp_expr(Ctx, X, X1), cpp_int_ptr_check(value, TA, X1) ) ), cpp_expr(Ctx, assign(Op, A, X3), E) ).
%% ... a class's value that no conversion function gives the scalar is an initialization's `no viable conversion', where `k = s' is `assigning to ... from incompatible type'
cpp_scalar_from_class(Ctx, X, TA, fault(['no viable conversion from \'', SX, '\' to \'', ST, '\''])) :- X \= init(_), cpp_quiet_type(Ctx, X, _, TX0), TX0 \== unknown, ccl_unref(TX0, TX), ( cpp_plain_record(TX) -> true ; cpp_class_of_type(TX, C), \+ cpp_lib_class(C), \+ cpp_has_conversion(C) ), cpp_top_unqual(TX, TX1), ir_type_aka(TX1, SX), ir_type_aka(TA, ST).
cpp_list_target(T, _) :- cpp_plain_record(T), !.
cpp_list_target(T, Items) :- member(item([_|_], _), Items), catch(cpp_class_of_type(T, C), _, fail), cpp_aggregate_class(C), !.
%% ... the value as `T{...}' writes it, whose words of a narrowing are its own; a list that the struct does not take is clang++'s `no viable overloaded '=''
cpp_list_value(T, [item([], V)], V) :- V \= init(_), catch(( cpp_aggregate_arg_type(V, T0), ccl_unref(T0, T1), cpp_strip_quals(T1, _, T2), cpp_same_type(T2, T) ), _, fail), !.   % `s = {s};' is its copy ([dcl.init.list]/3.2; 1.6.214); it was `no viable overloaded '='', valid C++
cpp_list_value(T, Items, B) :- cpp_rec_tag(T, N), atom(N), N \== anon, \+ member(item([_|_], _), Items), cpp_value_called_type(id(N), _), !, findall(V, member(item(_, V), Items), Vs),
    ( nb_getval('$cpp_in_lib', no), Vs = [_|_], ( cpp_list_excess(T, Vs) -> true ; cpp_list_misfit(T, Vs) -> true ; \+ catch(cpp_aggregate_args(Vs, T), _, true) ) -> cpp_list_unfit(N, T) ; true ), ( Vs == [] -> B = call(id(N), []) ; B = braced_temp(call(id(N), Vs)) ).
cpp_list_value(T, Items, compound_lit(T, init(Items))).
%% ... more items than an aggregate of scalar members has
cpp_list_excess(T, Vs) :- nb_getval('$cpp_in_lib', no), Vs = [V], V \= init(_), cpp_past_type(V, VT), cpp_list_copies(VT, T), !, fail.   % its copy (1.6.294): `E{d}' of a D derived from an empty E was `excess elements in struct initializer'
cpp_list_excess(T, Vs0) :- cpp_list_grouped(T, Vs0, Vs), \+ cpp_list_based(T), catch(( ccl_resolve_type(T, RT), RT = base(_, [struct(_, _)]), ccl_members_of(RT, Ms0), ccl_initialized_members(Ms0, Ms), findall(MT, member(member(MT, _, _), Ms), MTs) ), _, fail), length(MTs, N), length(Vs, K), K > N, \+ ( member(MT, MTs), ( \+ cpp_scalar_member_type(MT) ; catch(ccl_resolve_type(MT, arr(_, _)), _, fail) ) ).   % no member takes several by its elided braces, an array's elements among them
cpp_list_excess(T, Vs) :- nb_getval('$cpp_in_lib', no), Vs = [_|_], \+ ( member(V, Vs), ( V = init(_) ; V = pack(_) ; V = '$no_item' ) ), once(( member(V1, Vs), cpp_past_type(V1, VT), ccl_unref(VT, VT1), cpp_class_of_type(VT1, _) )), cpp_past_parts(T, MTs), catch(cpp_past_mem(MTs, Vs, Rest), _, fail), Rest = [_|_], !.
%% ... AND WHERE AN ITEM OF A CLASS CONVERTS TO ITS MEMBER, IT IS THAT MEMBER'S WHOLE ITEM ([dcl.init.aggr]/15; 1.6.294): `requires { T{Any{}, Any{}, Any{}}; }' over a struct of two members, one of a
%% class, held, so that the count of an aggregate's fields by an object that converts to any type had no end
cpp_past_parts(T, MTs) :- catch(ccl_resolve_type(T, R), _, fail), ( R = arr(B, ET) -> B \== none, catch(ccl_const_eval(B, N), _, fail), integer(N), N > 0, N =< 256, length(MTs, N), maplist(=(ET), MTs)
    ;   cpp_class_of_type(T, C) -> \+ cpp_lib_class(C), cpp_aggregate_class(C), \+ '$cpp_union'(C), cpp_direct_bases(C, Bs), cpp_class_l(C, cls(_, Data, _, _, _)), findall(MT, ( member(B1, Bs), MT = base([], [typedef(B1)]) ; member(member(MT, N1, _), Data), N1 \== anon, \+ ( atom(N1), sub_atom(N1, 0, _, _, '$') ), \+ cpp_static_type(MT, _) ), MTs)
    ;   R = base(_, [struct(_, Ms)]), is_list(Ms), findall(MT, ( member(member(MT, N1, _), Ms), N1 \== anon ), MTs) ).
cpp_past_type(V, T) :- ( catch(ccl_type_of(V, T0), _, fail), T0 \== unknown -> T = T0 ; ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_quiet_type(Cx, V, _, T) ), !.
cpp_past_mem(_, [], []) :- !.
cpp_past_mem([], Vs, Vs).
cpp_past_mem([MT|MTs], [V|Vs], Rest) :- ( cpp_past_one(MT, V) -> Vs1 = Vs ; cpp_past_parts(MT, Ts), cpp_past_mem(Ts, [V|Vs], Vs1) ), cpp_past_mem(MTs, Vs1, Rest).
cpp_past_one(MT, V) :- ( cpp_scalar_member_type(MT), \+ catch(ccl_resolve_type(MT, arr(_, _)), _, fail) -> true ; ( MT = ref(_, _) ; MT = rref(_, _) ) -> true
    ;   cpp_past_type(V, T0), ccl_unref(T0, T1), ( cpp_same_type(T1, MT) -> true ; cpp_class_of_type(MT, C), ( \+ cpp_aggregate_class(C) -> true ; cpp_class_of_type(T1, D), cpp_derives(D, C) ) -> true ; cpp_class_of_type(T1, D1), cpp_conv_op(implicit, V, D1, MT, _, _) ) ), !.
%% ... an empty base's copy of a derived value (1.6.294), which has no part of it: `E(d)', `(E)d', `E{d}' were `no conversion from 'D' to 'E''
cpp_empty_copy(Ctx, T, V, E) :- ( cpp_class_of_type(T, C) -> true ; catch(cpp_rec_tag(T, C), _, fail) ), ccl_members_of(T, []), \+ cpp_lib_class(C), cpp_quiet_type(Ctx, V, _, VT0), ccl_unref(VT0, VT), cpp_class_of_type(VT, D), D \== C, cpp_derives(D, C), cpp_empty_class(C),
    \+ ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(M, Ms), compound(M), functor(M, MF, _), memberchk(MF, [ctor, dtor]) ),
    cpp_expr(Ctx, V, V1), ( V1 = id(_) -> E = compound_lit(T, init([])) ; E = comma(V1, compound_lit(T, init([]))) ).
%% ... a list of one value of the class itself or of one derived from it is its copy ([dcl.init.list]/3.2); a value of another class is the first member's item, `S{C{}}' over a C that converts to S and to int (1.6.294)
cpp_list_copies(T0, T) :- ccl_unref(T0, T1), ( cpp_same_type(T1, T) -> true ; cpp_strip_quals(T1, [_|_], T2), cpp_same_type(T2, T) -> true ; cpp_class_of_type(T1, D), ( cpp_class_of_type(T, C) -> true ; catch(cpp_rec_tag(T, C), _, fail) ), ( D == C -> true ; cpp_derives(D, C) ) ), !.
%% ... or an item that a scalar member takes not (1.6.214): `s = {"a"};' over `int a, b;' stored the address's bits with no word
%% A list with no inner braces is held to the scalars of the aggregate in their order, those of its arrays and its inner structs too; one of its own type is its copy ([dcl.init.list]/3.2)
cpp_list_misfit(T, Vs0) :- Vs0 = [_|_], cpp_list_grouped(T, Vs0, Vs), catch(( ccl_resolve_type(T, RT), ccl_members_of(RT, Ms0), ( RT = base(_, [struct(_, _)]) -> ccl_initialized_members(Ms0, Ms) ; RT = base(_, [union(_, _)]), Ms0 = [M1|_], Ms = [M1] ) ), _, fail), \+ cpp_list_based(T),
    (   \+ member(init(_), Vs), \+ ( member(V, Vs), \+ ( catch(ccl_type_of(V, VT), _, fail), cpp_list_scalar(VT) ) ), findall(MT, member(member(MT, _, _), Ms), MTs), catch(cpp_list_leaves(MTs, Ls, []), _, fail) -> length(Ls, N), length(Vs, K), ( K > N -> true ; nth0(I, Vs, V1), nth0(I, Ls, L1), catch(cpp_int_ptr_words(value, L1, V1, _), _, fail) )
    ;   cpp_list_misfit_(Ms, Vs) ), !.
%% ... WHETHER A BRACED LIST INITIALIZES AN AGGREGATE, IN AN UNEVALUATED OPERAND ([temp.deduct]/5, [dcl.init.aggr]/4 and /15, [dcl.init.list]/3 and /7; 1.6.294): `decltype(void(T{dv<U>()}))' held for every U, A
%% WRONG VALUE of each detection idiom over a list, which a class as std::variant's finds its alternatives by. Each item is held to the scalar, the class or the member that it goes to, the
%% braces elided where its type is not the aggregate's; what this walk does not know it leaves
cpp_new_list_bad(new(T0, [init(Is)])) :- catch(cpp_type(T0, T), _, fail), cpp_list_bad(T, value, Is, _), !.
cpp_new_list_bad(new_brace(T0, Vs)) :- Vs = [_|_], catch(cpp_type(T0, T), _, fail), findall(item([], V), member(V, Vs), Is), cpp_list_bad(T, value, Is, _), !.
cpp_new_list_bad(new_array_init(T0, _, Is0)) :- is_list(Is0), catch(cpp_type(T0, T), _, fail), findall(X, ( member(I, Is0), ( I = item(_, _) -> X = I ; X = item([], I) ) ), Is), findall(T, member(_, Is), Ts), cpp_bad_walk(Ts, element, Is, _, Ps), Ps \== [], !.
%% ... and as an argument through a pointer to a function, `static_cast<T (*)(T)>(nullptr)({dv<U>()})'
cpp_callee_list_bad(F, As) :- nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), member(init([_|_]), As), cpp_callee_params(F, Ps), nth0(I, As, A), nonvar(A), A = init(Is), nth0(I, Ps, P), ( P = param(T, _) ; P = param(T, _, _) ), cpp_list_bad(T, member_init, Is, _), !.
cpp_list_itemwise(T, Is) :- cpp_list_itemwise(T, member_init, Is).
cpp_list_itemwise(T, S, Is) :- ( nb_getval('$cpp_in_lib', no), cpp_list_bad(T, S, Is, Ps) -> ( nb_current('$cpp_uneval', yes) -> cpp_refuse_stmt(fault(['no matching constructor for initialization'])) ; cpp_list_words(Ps, Ws), Ws \== [] -> cpp_list_refuse(Ws) ; true ) ; true ).
%% ... the items that name a namespace's object or function by its path are asked as the walk has them (1.6.300): `M{0, n::k}' over a function n::k beside the file's constant k was `cannot initialize a member subobject
%% of type 'int (*)(int)' with an rvalue of type 'const int'', the constant's, since 1.6.291
cpp_ns_items([], []).
cpp_ns_items([item(D, V)|Is], [item(D, V1)|Js]) :- ( ( V = scoped(P, N) ; V = addr(scoped(P, N)) ), is_list(P), atom(N), cpp_ns_only(P), \+ cpp_overload_marker(V), ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(cpp_quiet_type(Cx, V, V0, _), _, fail) -> V1 = V0 ; V1 = V ), cpp_ns_items(Is, Js).
%% ... and in an evaluated one each such scalar's word, in the items' order: `(void)H{i};' over `struct H { int *t; };' and an int i was taken with no word
cpp_list_words([], []).
cpp_list_words([empty|Ps], [fault(['initializer for aggregate with no elements requires explicit braces'])|Ws]) :- !, cpp_list_words(Ps, Ws).
cpp_list_words([P|Ps], Ws) :- ( P = p(S, T, V), ( catch(cpp_int_ptr_words(S, T, V, W), _, fail) -> true ; catch(cpp_narrow_words(T, V, W), _, fail) ) -> Ws = [W|Ws1] ; Ws = Ws1 ), cpp_list_words(Ps, Ws1).
cpp_list_refuse([W]) :- !, cpp_refuse_stmt(W).
cpp_list_refuse(Ws) :- ( nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), findall(L-W, member(W, Ws), Fs), cpp_refuse_stmt(faults(Fs)).
cpp_list_bad(T0, S, Is, Ps) :- \+ ( member(item(D, _), Is), D \== [], D \== none ), ccl_unref(T0, T), \+ ( Is = [item(_, V1)], V1 \= init(_), cpp_past_type(V1, VT1), VT1 \== unknown, cpp_list_copies(VT1, T) ), cpp_bad_kind(T, K),
    (   K = scalar -> ( Is = [item(_, V)] -> ( V = init(Js) -> cpp_list_bad(T, S, Js, Ps) ; S == value, cpp_fixed_enum_takes(T, V) -> fail ; cpp_item_bad(T, V), Ps = [p(S, T, V)] ) ; Is = [_, _|_], Ps = [excess] )
    ;   K = parts(S1, Ts) -> cpp_ics_grouped(T, Is, Is1), cpp_bad_walk(Ts, S1, Is1, Rest, Ps0), ( Rest == [] -> Ps = Ps0 ; append(Ps0, [excess], Ps) ), Ps \== [] ), !.
%% ... an enumeration of a fixed type is made of a value of any arithmetic type that does not narrow ([dcl.init.list]/3.8; 1.6.294), `G{d}' of an int for `enum class G : int', in a template's instance too
cpp_fixed_enum_takes(T, V) :- catch(( ccl_resolve_type(T, R), cpp_enum_type(R, _), cpp_enum_fixed(R), cpp_arg_type(V, VT0), VT0 \== unknown, ccl_unref(VT0, VT), ccl_resolve_type(VT, RV), ccl_is_arith(RV), \+ cpp_scoped_enum_value(RV) ), _, fail), !.
cpp_bad_kind(T, K) :- catch(ccl_resolve_type(T, R), _, fail),
    (   ( ccl_is_arith(R) ; R = ptr(_, _) ; cpp_enum_type(R, _) ) -> K = scalar
    ;   R = arr(N0, E) -> cpp_list_bound(N0, N), N =< 64, findall(E, between(1, N, _), Ts), K = parts(element, Ts)
    ;   cpp_class_of_type(T, C), \+ cpp_aggregate_class(C) -> K = class(C)
    ;   cpp_list_based(T) -> cpp_class_of_type(T, C), \+ '$cpp_vbase'(C), cpp_direct_bases(C, Bs), cpp_class(C, cls(_, Ds0, _, _, _, _)), ccl_initialized_members(Ds0, Ds), \+ ( member(member(DT, _, _), Ds), ( DT = ref(_, _) ; DT = rref(_, _) ) ), findall(BT, ( member(B, Bs), BT = base([], [typedef(B)]) ; member(member(BT, _, _), Ds) ), Ts), K = parts(member_init, Ts)   % (its bases first, [dcl.init.aggr]/4.2; 1.6.295)
    ;   R = base(_, [struct(_, _)]), ccl_members_of(R, Ms0), ccl_initialized_members(Ms0, Ms), \+ ( member(member(MT, _, _), Ms), ( MT = ref(_, _) ; MT = rref(_, _) ) ), findall(MT1, member(member(MT1, _, _), Ms), Ts), K = parts(member_init, Ts) ), !.
cpp_bad_walk([], _, Is, Is, []) :- !.
cpp_bad_walk(_, _, [], [], []) :- !.
cpp_bad_walk([T|Ts], S, Is0, Is, Ps) :- cpp_bad_take(T, S, Is0, Is1, Ps1), cpp_bad_walk(Ts, S, Is1, Is, Ps2), append(Ps1, Ps2, Ps).
cpp_bad_take(T, S, [item(_, init(Js))|Is], Is, Ps) :- !, ( cpp_list_bad(T, S, Js, Ps0) -> Ps = Ps0 ; Ps = [] ).
cpp_bad_take(T, S, [item(D, V)|Is0], Is, Ps) :- ( cpp_past_type(V, VT) -> true ; VT = unknown ),
    (   \+ cpp_bad_kind(T, _) -> Is = Is0, Ps = []
    ;   cpp_bad_kind(T, scalar) -> Is = Is0, ( cpp_item_bad(T, V) -> Ps = [p(S, T, V)] ; Ps = [] )
    ;   ( VT == unknown ; cpp_list_copies(VT, T) ; cpp_string_literal(V, _), catch(ccl_resolve_type(T, arr(_, _)), _, fail) ) -> Is = Is0, Ps = []
    ;   cpp_bad_kind(T, class(_)) -> Is = Is0, ( ( catch(cpp_convertible(VT, T), _, true) -> true ; ccl_unref(VT, VT2), cpp_item_conv_tmpl(VT2, V, T) ) -> Ps = [] ; Ps = [p(S, T, V)] )
    ;   ccl_unref(VT, VT1), cpp_class_of_type(VT1, _), ( \+ \+ catch(cpp_convertible(VT, T), _, fail) -> true ; cpp_item_conv_tmpl(VT1, V, T) ) -> Is = Is0, Ps = []
    ;   cpp_bad_kind(T, parts(_, [])) -> Is = Is0, Ps = [empty]   % (an aggregate with no elements takes no item, 1.6.295)
    ;   cpp_bad_kind(T, parts(S1, Ts)), cpp_bad_walk(Ts, S1, [item(D, V)|Is0], Is, Ps) ).
cpp_item_bad(_, V0) :- ( V0 = scoped(_, _) ; V0 = addr(scoped(_, _)) ), nb_getval('$cpp_in_lib', no), cpp_overload_marker(V0), !, fail.   % (a set's name by its target alone, 1.6.300)
cpp_item_bad(T, V0) :- ( cpp_past_type(V0, VT0) -> true ; VT0 = unknown ), ( ( VT0 == unknown ; catch(ccl_type_of(V0, X0), _, fail), X0 \== unknown ) -> V = V0 ; ccl_unref(VT0, VX), V = deref(cast(ptr([], VX), int(0))) ),   % (a call that no walk has met, by its type)
    ( catch(cpp_int_ptr_words(value, T, V, _), _, fail) -> true ; catch(cpp_narrow_words(T, V, _), _, fail) -> true ; VT0 \== unknown, ccl_unref(VT0, VT), ( cpp_plain_record(VT) -> true ; cpp_class_of_type(VT, _) ), \+ catch(cpp_convertible(VT0, T), _, true), \+ cpp_item_conv_tmpl(VT, V, T) ), !.
%% ... nor by a conversion function template, `struct Any { template <class T> operator T() const; };', which counts an aggregate's members
cpp_item_conv_tmpl(VT, V, T) :- cpp_class_of_type(VT, C), once(catch('$cpp_mt'(C, operator(conv(_)), _, _), _, fail)), catch(cpp_unevaluated(cpp_conv_to(V, T, _)), _, fail), !.
%% ... an anonymous struct's own braces hold its members' items (1.6.196, cpp_grp_values/3): `s = { 1, { 2 }, 4 }' over `struct S { int a; struct {
%% int b, c; }; int d; };', in an assignment and an argument, was `no viable overloaded '='', the inner list held to b and the 4 to c
cpp_list_grouped(T, Vs0, Vs) :- cpp_list_holed(T, Vs0, Vs1), ( Vs1 == Vs0 -> Vs = Vs0 ; findall(V, ( member(V1, Vs1), ( V1 == '$no_item' -> V = init([]) ; V = V1 ) ), Vs) ).
cpp_list_holed(T, Vs0, Vs) :- member(V0, Vs0), nonvar(V0), V0 = init(_), catch(( cpp_class_of_type(T, C), '$cpp_anon_grp'(C, _, _), cpp_class_l(C, cls(_, Data, _, _, _)) ), _, fail), !, cpp_grp_values(Data, Vs0, Vs).
cpp_list_holed(_, Vs, Vs).
%% ... a class of bases, whose first items are theirs
cpp_list_based(T) :- cpp_class_of_type(T, C), cpp_class(C, cls(B, _, _, _, _, _)), B \== none, !.
cpp_list_bound(N0, N) :- ( integer(N0) -> N = N0 ; N0 = int(N), integer(N) ).
cpp_list_scalar(T) :- ccl_resolve_type(T, R), ( ccl_is_arith(R) -> true ; R = ptr(_, _) -> true ; cpp_enum_type(R, _) -> true ; R = arr(_, E), ccl_resolve_type(E, base(_, [char])) ), !.
%% ... the scalars of a list of types, none where a class, a union, a reference or an array of characters is among them
cpp_list_leaves([], R, R).
cpp_list_leaves([T|Ts], R0, R) :- ccl_resolve_type(T, RT), !, ( RT = arr(N0, E) -> cpp_list_bound(N0, N), N =< 64, \+ ccl_resolve_type(E, base(_, [char])), findall(E, between(1, N, _), Es), cpp_list_leaves(Es, R0, R1)
    ; cpp_list_scalar(RT) -> R0 = [T|R1] ; \+ cpp_class_of_type(T, _), RT = base(_, [struct(_, _)]), ccl_members_of(RT, Ms0), ccl_initialized_members(Ms0, Ms), findall(MT, member(member(MT, _, _), Ms), MTs), cpp_list_leaves(MTs, R0, R1) ), cpp_list_leaves(Ts, R1, R).
cpp_list_misfit_([member(MT, _, _)|Ms], [V|Vs]) :- catch(ccl_resolve_type(MT, RT), _, fail), ( RT = arr(N0, _), cpp_list_bound(N0, N), V = init(Is), \+ ( member(item(D, _), Is), D \== [] ), length(Is, K), K > N -> true
    ; catch(( cpp_scalar_member_type(MT), RT \= arr(_, _) ), _, fail), ( V = init(Is) -> ( Is = [_, _|_] -> true ; Is = [item(_, V1)], cpp_list_misfit_([member(MT, x, none)], [V1]) ) ; catch(cpp_int_ptr_words(value, MT, V, _), _, fail) ) -> true
    ; ( RT = base(_, _) ; RT = ptr(_, _) ; V = init(_) ), \+ ( V \= init(_), \+ catch(cpp_list_scalar(RT), _, fail) ), cpp_list_misfit_(Ms, Vs) ), !.   % (past an item with elided braces the places are not told)
cpp_list_unfit(N, T) :- ( ir_type_aka(T, S) -> true ; S = N ), findall(n(class(N), ['candidate function (the implicit ', K, ' assignment operator) not viable: cannot convert initializer list argument to ''', Q, S, '''']), member(K-Q, [copy-'const ', move-'']), Ns),
    cpp_noted(no_viable_assign('='), Ns, W), cpp_refuse_stmt(W).
cpp_step_null(A) :- A == nullptr, nb_getval('$cpp_in_lib', no).   % `nullptr++' is no step of a place (1.6.214): `cannot increment value of type 'std::nullptr_t''
cpp_assignable(A) :- ( nb_getval('$cpp_in_lib', no), A == id(this) -> cpp_refuse_stmt(not_assignable) ; nb_getval('$cpp_in_lib', no), compound(A), A \= id(_), ck_sub_term(X, A), compound(X), X = id(N), cpp_undeclared_args(none, [X], N), \+ ( ck_sub_term(D, A), compound(D), D = var(N, _, _) ) -> cpp_refuse_prog(undeclared_use(N)) ; nb_getval('$cpp_in_lib', no), catch(cpp_cast_unplaced(A, Wc), _, fail) -> cpp_refuse_stmt(Wc) ; cpp_scalar_prvalue_call(A, _) -> cpp_refuse_stmt(not_assignable) ; nb_getval('$cpp_in_lib', no), cpp_no_place(A) -> cpp_refuse_stmt(not_assignable) ; nb_getval('$cpp_in_lib', no), cpp_string_literal(A, _) -> cpp_refuse_stmt(read_only) ; cpp_const_assign(A, W), \+ cpp_record_place(A) -> cpp_refuse_stmt(W) ; true ).
%% A FUNCTION WHOSE RESULT IS DEDUCED IS CALLED AFTER ITS DEFINITION ALONE ([dcl.spec.auto.general]/12; 1.6.214): `auto h(int); int g() { return h(1); }' was `not lowered yet: auto', and
%% so was each call after the definition, `auto h(int); auto h(int x) { return x * 2L; }', a member's defined out of its class too, whose declaration's `auto' stood (cpp_auto_protos/2)
cpp_auto_undefined(F, E) :- ( nb_getval('$cpp_in_lib', no), nonvar(E), E = call(id(N), _), atom(N), catch(ccl_declared(N, fn(R, _, _)), _, fail), cpp_auto_result(R), \+ '$cpp_ownfn'(N, _), ( cpp_raw_callee_name(F, M) -> true ; F = call(scoped(_, M), _) ), atom(M) ->
        ( cpp_auto_declared(M, N, L) -> Ns = [n(L, ['\'', M, '\' declared here'])] ; Ns = [] ),
        cpp_noted(fault(['function \'', M, '\' with deduced return type cannot be used before it is defined']), Ns, W), cpp_refuse_stmt(W) ; true ).
cpp_auto_declared(M, N, L) :- atomic_list_concat(['.', M, '.'], P), sub_atom(N, B, _, _, P), sub_atom(N, 0, B, _, C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(X, Ms), X = method(L, _, _, M0, _, _, _), M0 == M, integer(L), !.   % a member's, by the class of its symbol
cpp_auto_declared(M, _, L) :- cpp_decl_seen(d(M, _, _, L, _)), integer(L), !.
%% ... a literal, an arithmetic result, a sizeof, an address and a postfix step, a comma and a conditional of one (1.6.214; [expr.assign]/1): `5 = 6;' was `not lowered yet: lvalue(int(5))'
%% ... A CAST TO A SCALAR TYPE AND AN XVALUE OF ONE ARE NO LVALUE (1.6.296; [expr.assign]/1, [expr.pre.incr]/1): `static_cast<int &&>(i) += 1', `std::move(i) = 2', `g() = 1' of `int &&g()' and `(int)i = 3' were built
cpp_cast_unplaced(paren(A), W) :- !, cpp_cast_unplaced(A, W).
cpp_cast_unplaced(A, W) :- ( A = ccast(_, T0, X) ; A = cast(T0, X) ), !, cpp_type(T0, T), \+ T = ref(_, _), ( T = rref(_, T1) -> W = not_assignable ; T1 = T, ( cpp_arg_lvalue(X) -> W = lvalue_cast ; W = not_assignable ) ), cpp_scalar_typed(T1).
cpp_cast_unplaced(move(X), not_assignable) :- ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), cpp_scalar_typed(T).
cpp_cast_unplaced(call(id(F), _), not_assignable) :- atom(F), ccl_declared(F, fn(rref(_, T), _, _)), cpp_scalar_typed(T).
cpp_scalar_typed(T) :- \+ cpp_class_of_type(T, _), ccl_resolve_type(T, R), ( R = ptr(_, _) ; ccl_is_arith(R) ; ccl_nullptr_type(R) ), !.
cpp_no_place(A) :- ( cpp_prvalue_scalar_form(A) ; A = addr(_) ; A = sizeof(_) ; A = sizeof_type(_) ; compound(A), functor(A, F, 1), memberchk(F, [postinc, postdec]) ), \+ cpp_record_place(A), !.
cpp_no_place(id(N)) :- !, atom(N), \+ cpp_local(N), ccl_enumerator_tag(N, _), \+ catch(ccl_gdeclared(N, _), _, fail).
%% ... A MEMBER OF A CLASS'S VALUE IS NO PLACE (1.6.214; [expr.ref]/6, [expr.assign]/1), nor an element of its array: `fr(1).a = 2', `S().a = 3', `fr(1).a[0]++' and
%% `static_cast<S &&>(s).a = 1' built, what the temporary held written
cpp_no_place(comma(assign('=', id(T), _), member(id(T), F))) :- atom(T), sub_atom(T, 0, _, _, '$tmp_'), !, cpp_value_member(id(T), F), \+ cpp_record_place(member(id(T), F)).
cpp_no_place(comma(_, B)) :- !, cpp_no_place(B).
cpp_no_place(A) :- ( A = member(X, F), atom(F) -> cpp_value_member(X, F) ; A = index(X, _), cpp_value_array(X) ), \+ cpp_record_place(A), !.
%% ... nor is a scalar member of a value of a class, `mk().v = 3', `P(p).v = 3', `D(5).v++' ([expr.ref]/7.2, [expr.assign]/1; 1.6.214): each was stored into the temporary with no word
cpp_no_place(E) :- cpp_value_part(E), !, catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), ( ccl_is_arith(R) ; R = ptr(_, _) ), !.
cpp_no_place(cond(_, B, C)) :- ( cpp_no_place(B) ; cpp_no_place(C) ), !.
%% ... whether an object is a class's value, and a member of one, no reference
cpp_value_object(X) :- ( X = call(id(F), _) -> atom(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), \+ R = ref(_, _) ; X = compound_lit(_, _) -> true ; X = ccast(_, T, _) -> \+ T = ref(_, _), \+ T = ptr(_, _) ; X = cast(T, _) -> \+ T = ref(_, _), \+ T = ptr(_, _)
    ; X = id(T) -> atom(T), sub_atom(T, 0, _, _, '$tmp_') ; X = stmt_expr(block(Ss)) -> append(_, [expr(_, E)], Ss), E = id(T), cpp_value_object(E) ; X = member(Y, F), atom(F), cpp_value_member(Y, F) ), !.
%% A CONST PLACE THAT A CALL GIVES (1.6.28; [expr.ass]/1): `c[0] = 7' over a `span<const int>' and `v.at(0) = 7' over a
%% const reference's result are clang++'s `cannot assign to return value because function 'operator[]' returns a const
%% value', the function by its name as the program wrote the call, where they were C's `read-only variable is not
%% assignable'. In a library's body too, and over a call alone: a dereferenced call, `*g() = 3' of `const int *g()', is C's
%% `read-only variable is not assignable', as clang++'s (1.6.32: the tests of both held nothing, 1.6.28's broken copies)
cpp_value_object(call(F, As)) :- !, \+ cpp_arg_lvalue(call(F, As)).
cpp_value_object(compound_lit(_, _)) :- !.
cpp_value_object(id(T)) :- !, atom(T), sub_atom(T, 0, _, _, '$tmp').   % ... a call's of a class with a destructor (1.6.219): `gv(1).id = 3;' over one was stored into the temporary, with no word
cpp_value_object(stmt_expr(block(Is))) :- last(Is, expr(_, E)), ( E = id(T) -> atom(T), sub_atom(T, 0, _, _, '$tmp') ; E = call(_, _), \+ cpp_lvalue(stmt_expr(block(Is))), cpp_value_object(E) ), !.   % (a reference's through a pointer to member no value, 1.6.219: `(b.*pn)().id = 60;' was refused)
cpp_value_object(comma(_, E)) :- !, cpp_value_object(E).
cpp_value_object(cond(_, A, B)) :- !, ( cpp_value_object(A) ; cpp_value_object(B) ), !.   % one arm a value, the conditional is one ([expr.cond]/4)
cpp_value_object(E) :- cpp_value_part(E).
cpp_value_member(X, F) :- cpp_value_object(X), catch(( ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), cpp_rec_tag(T, C) ), _, fail), ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; catch(ccl_tag(C, Ms), _, fail) ), is_list(Ms), memberchk(member(_, F, _), Ms), !, \+ cpp_member_is_ref(X, F).
cpp_value_array(X) :- ( X = member(Y, F), atom(F) -> cpp_value_member(Y, F) ; X = index(Y, _) -> cpp_value_array(Y) ), catch(( ccl_type_of(X, T0), ccl_resolve_type(T0, arr(_, _)) ), _, fail), !.
%% ... OVER A CLASS OR A STRUCT THE OPERATORS DECIDE (1.6.214; [over.match.oper]/2, [class.mfct.non.static.cv]): `p += 4', `++p' and `p = 7' over a const
%% object whose operators are const member functions, or free ones that take a reference to const, are calls, a proxy's assignment among them, where
%% each was `cannot assign to variable 'p' with const-qualified type 'const P''; one that no operator takes is `no viable overloaded '+=''
cpp_record_place(A) :- catch(( ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T), ( cpp_class_of_type(T, _) -> true ; cpp_record_type(T) ) ), _, fail), !.
cpp_const_object_check(A, A1, B1) :-
    (   nb_current('$cpp_in_lib', no), cpp_record_place(A1), ( cpp_const_assign(A1, _) -> true ; cpp_const_return_place(A, A1, _) ), \+ ( cpp_class_of_type_of(A1, C), catch(cpp_method_on(A1, C, operator('='), [B1], _, _), error(not_lowered(_), _), fail) )
    ->  ( catch(cpp_op_notes('=', A1, [B1], Ns), _, fail) -> true ; Ns = [] ), cpp_noted(no_viable_assign, Ns, W), cpp_refuse_stmt(W)
    ;   true ).
cpp_complit_addr_words(T, W) :- once(ccl_resolve_type(T, R)),
    (   ( R = arr(_, _) ; cpp_record_type(R) ) -> ( cpp_written_tag(T) -> ck_c_type_text(T, B) ; ir_type_aka(T, B) ), W = address_of_temporary(B)
    ;   ( catch(ir_type_text(T, A), _, fail) -> true ; A = '?' ), W = address_of_rvalue(A) ).
cpp_written_tag(base(_, [K])) :- ( K = struct(N, _) ; K = union(N, _) ), atom(N), N \== anon.   % `(struct p){ ... }' as written: `'struct p'', where a class's name is `'p''
%% THE ADDRESS OF A CLASS'S VALUE, `&mk()', `&A()', `&(b ? a : mk())', AND OF AN XVALUE, `&static_cast<A &&>(a)', `&std::move(i)' ([expr.unary.op]/3; 1.6.296, clang's CheckAddressOfOperand): each was built, a pointer to an object that is gone, and a requirement of one held
cpp_addr_form(X, K) :- nonvar(X), ( X = paren(Y) -> cpp_addr_form(Y, K) ; X = ccast(_, rref(_, T), _) -> K = xvalue(T) ; X = cast(rref(_, T), _) -> K = xvalue(T) ; X = ccast(_, T0, _), T0 \= ref(_, _), catch(cpp_type(T0, rref(_, T)), _, fail) -> K = xvalue(T) ; X = move(Y) -> K = moved(Y) ; X = call(scoped([std], move), [Y]) -> K = moved(Y) ; ( X = call(_, _) ; X = braced_temp(_) ; X = cond(_, _, _) ; X = ccast(functional, _, _) ) -> K = value ), !.
cpp_addr_of_value(xvalue(T0), _, _, address_of_rvalue(S)) :- cpp_type(T0, T), \+ T = ref(_, _), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), ir_type_aka(T, S).
cpp_addr_of_value(moved(Y), Ctx, _, address_of_rvalue(S)) :- cpp_quiet_type(Ctx, Y, _, T0), T0 \== unknown, ccl_unref(T0, T), ir_type_aka(T, S00), ( sub_atom(S00, B9, _, _, '\' (aka ') -> sub_atom(S00, 0, B9, _, S0) ; S0 = S00 ), char_code(K, 1), atomic_list_concat(['__libcpp_remove_reference_t<', S0, ' &>\' (aka \'', S0, K], S).
cpp_addr_of_value(value, Ctx, X, W) :- cpp_unevaluated(cpp_expr(Ctx, X, X1)), cpp_ics_arg(X1, v(b(_, class(_)), Cat, _, AT, _)), ( Cat == prvalue -> W = address_of_temporary(S) ; Cat == xvalue, W = address_of_rvalue(S) ), ir_type_aka(AT, S).
%% a member of such a value, no reference, and an element of its array member ([expr.sub]/2)
cpp_value_part(member(E, F)) :- atom(F), cpp_value_object(E), \+ cpp_member_is_ref(E, F), !.
cpp_value_part(index(A, _)) :- A = member(_, _), cpp_value_part(A), catch(( ccl_type_of(A, T), ccl_resolve_type(T, arr(_, _)) ), _, fail), !.
%% ... of a cast to the class as the program wrote it, whose value the desugaring takes in place: `static_cast<P>(p).v = 1'
cpp_value_part_named(member(E, F)) :- atom(F), ( ( E = ccast(_, T, _) ; E = cast(T, _) ), cpp_cast_value(T) -> true ; cpp_value_part_named(E) ), \+ cpp_member_is_ref(E, F), !.
cpp_value_part_named(index(E, _)) :- E = member(_, _), cpp_value_part_named(E), catch(( ccl_type_of(E, T), ccl_resolve_type(T, arr(_, _)) ), _, fail), !.
cpp_cast_value(T) :- nonvar(T), \+ T = ref(_, _), \+ T = rref(_, _), catch(ccl_resolve_type(T, R), _, fail), R = base(_, _), ( cpp_class_of_type(R, _) -> true ; cpp_record_type(R) ), !.
%% ... of a cast to an rvalue reference, an xvalue
cpp_xvalue_part(member(E, F)) :- atom(F), nonvar(E), ( ( E = ccast(_, rref(_, _), _) ; E = cast(rref(_, _), _) ) -> true ; cpp_xvalue_part(E) ), \+ cpp_member_is_ref(E, F), !.
cpp_xvalue_part(index(E, _)) :- nonvar(E), E = member(_, _), cpp_xvalue_part(E), catch(( ccl_type_of(E, T), ccl_resolve_type(T, arr(_, _)) ), _, fail), !.
%% the class or struct type T, the qualifiers with it, is what the place Y has
cpp_same_object_type(Ctx, Y, T0) :- catch(( cpp_type(T0, T), cpp_quiet_type(Ctx, Y, _, YT0), YT0 \== unknown, ccl_unref(YT0, YT) ), _, fail), cpp_cast_value(T), cpp_same_type(YT, T),
    ( catch(cpp_type_const(YT), _, fail) -> catch(cpp_type_const(T), _, fail) ; \+ catch(cpp_type_const(T), _, fail) ), !.
%% a member, or an element of one, whose object is no name and no pointer's target
cpp_part_of_value(member(E, _)) :- nonvar(E), ( memberchk(E, [call(_, _), cast(_, _), ccast(_, _, _), comma(_, _), cond(_, _, _), braced_temp(_), compound_lit(_, _)]) -> true ; cpp_part_of_value(E) ).
cpp_part_of_value(index(E, _)) :- nonvar(E), E = member(_, _), cpp_part_of_value(E).
cpp_assignable_named(A, _) :- cpp_own_temp_place(A), !.   % the desugaring's own store into a member of its temporary, walked again: `Node root{1, {Node{2, {}}}}' over `struct Node { int v; std::vector<Node> more; }' (1.6.218)
cpp_assignable_named(A, A1) :- cpp_star_mark(A), ( cpp_const_return_place(A, A1, N), \+ cpp_record_place(A1) -> cpp_refuse_stmt(const_return(N)) ; nb_getval('$cpp_in_lib', no), cpp_value_part_named(A), ( A1 = member(_, _) ; A1 = index(_, _) ), \+ cpp_record_place(A1) -> cpp_refuse_stmt(not_assignable) ; cpp_assignable(A1) ).
cpp_own_temp_place(A) :- nonvar(A), ( A = member(X, _) ; A = index(X, _) ), nonvar(X), ( X = id(T) -> atom(T), sub_atom(T, 0, _, _, '$tmp_') ; cpp_own_temp_place(X) ).
%% ... whether the place is written through `(*this)', which clang++ calls `read-only variable is not assignable' in a const member function, where
%% `v = 1' and `this->v = 1' are `cannot assign to non-static data member within const member function 'f'' (1.6.214)
cpp_star_mark(A) :- ( cpp_star_written(A) -> nb_setval('$cpp_star_place', yes) ; nb_setval('$cpp_star_place', no) ).
cpp_star_written(paren(E)) :- !, cpp_star_written(E).
cpp_star_written(member(E, _)) :- !, ( E = deref(T), ( T == this ; T == id(this) ) -> true ; cpp_star_written(E) ).
cpp_star_written(index(E, _)) :- cpp_star_written(E).
%% ... AND A CLASS'S CONST STATIC MEMBER, by its class, by its bare name or through an object (1.6.219): `S::a = 2' over `static const int a = 1' was
%% `expression is not assignable', its constant's words, and one defined out of its class was named by its key, `'S.b''
cpp_const_static_write(Ctx, A) :-
    (   nb_getval('$cpp_in_lib', no), ( A = scoped(P, N) -> cpp_scope_class(P, C), How = variable ; A = id(N) -> Ctx \== none, \+ cpp_local(N), C = Ctx, How = variable ; ( A = member(X, N) ; A = arrow(X0, N), X = deref(X0) ), cpp_quiet_type(Ctx, X, _, XT), cpp_class_of_type(XT, C), How = static ),
        atom(N), \+ cpp_data_member(C, N, _), cpp_static_owner(C, N, O), cpp_class_l(O, cls(_, _, Ss, _, _)), memberchk(N-T, Ss), ccl_unref(T, TV), \+ cpp_class_of_type(TV, _), ir_top_const(TV), ir_type_aka(T, TS)
    ->  ( How == variable -> W = const_var(N, TS) ; W = const_static(N, TS) ), cpp_refuse_stmt(W)
    ;   true ).
%% the implicit assignment's call, whose class value is a temporary of the statement, destroyed at its end (1.6.196), a conditional's too (1.6.219): `t = x ?
%% g(1) : g(2);' never destroyed it
cpp_assign_called(E, B, E1) :- cpp_assign_owned(B), !, cpp_copies(E, E1).
cpp_assign_called(E, _, E).
cpp_assign_owned(B) :- cpp_dtor_prvalue(B, _, _), !.
cpp_assign_owned(cond(_, X, Y)) :- nb_getval('$cpp_in_lib', no), cpp_assign_owned(X), cpp_assign_owned(Y).
cpp_const_return_place(A, A1, N) :- cpp_raw_callee_name(A, N), A1 = call(_, _), catch(ir_c_const_place(A1, _), _, fail), !.
cpp_raw_callee_name(index(_, _), 'operator[]').
cpp_raw_callee_name(call(member(_, M), _), M) :- atom(M).
cpp_raw_callee_name(call(arrow(_, M), _), M) :- atom(M).
cpp_raw_callee_name(call(id(F), _), F) :- atom(F).
%% C++: A CONST-QUALIFIED PLACE IS NO MODIFIABLE LVALUE EITHER ([expr.ass]/1, [expr.pre.incr]/1; 1.6.22), in the program's
%% own code: C's rule over the desugared place (ir_c_const_place/2) and its words, which are clang++'s too; a
%% constructor's member initializers are the desugaring's own assignments, which pass no assignment's clause here
cpp_const_assign(_, _) :- nb_current('$cpp_assign_ask', no), !, fail.   % a constructor's prologue initializes (1.6.214): `struct D : Z { D() : Z{7, 8} {} };' over a const member of Z was `cannot assign to non-static data member 'q''
cpp_const_assign(A, W) :- \+ nb_current('$cpp_in_lib', yes), \+ nb_current('$cpp_in_ginit', yes), cpp_this_rooted(A), cpp_fsig_now(F0), cpp_fsig_unwrap(F0, F), ( F = fsig(ctor, C, _, _, _, _, _, _) ; F = fsig(dtor, C, _, _, _, _, _, _) ), atom(C), !,   % ... and a constructor's or a destructor's body writes no const member (1.6.214): `F() : c(1) { c = 3; }' was built
    ( catch(ir_c_const_place(A, W0), _, fail), functor(W0, const_member, _) -> W = W0 ; catch(cpp_through_const(A, W), _, fail), \+ cpp_mutable_write(A) ), !.
cpp_const_assign(A, W) :- \+ nb_current('$cpp_in_lib', yes), \+ nb_current('$cpp_in_ginit', yes), \+ cpp_this_rooted(A), \+ cpp_ref_member_write(A), \+ cpp_mutable_write(A), catch(ir_c_const_place(A, W0), _, fail), cpp_const_words(A, W0, W).
%% ... AND A PLACE THROUGH `this' (1.6.24; [class.this]/1, [dcl.stc]/9): a const member is clang++'s `cannot assign to
%% non-static data member 'cm' with const-qualified type 'const int'' in any member function, and in a const member
%% function a member that is not `mutable' (the reader's mark, ccl_mutable_marks/3), its own or a base's, written by
%% itself, by an element of it or by a member of it, is `cannot assign to non-static data member within const member
%% function 'g''; a write through a pointer member or a reference member is no write of the object. Both built. A
%% closure's members are the lambda's rules (cpp_lambda's), and a function whose name is no plain name is passed over
cpp_const_assign(A, W) :- \+ nb_current('$cpp_in_lib', yes), \+ nb_current('$cpp_in_ginit', yes), cpp_this_rooted(A),
    cpp_fsig_now(fsig(member, C, M, _, _, _, FQs, _)), atom(C), \+ memberchk(closure, FQs), \+ catch('$cpp_pf_closure'(C, _, _), _, fail),
    catch(ir_c_const_place(A, W0), _, fail), cpp_this_const_words(A, C, M, FQs, W0, W).
%% ... AND A WRITE IN A LAMBDA'S BODY THROUGH WHAT IT CAPTURED (1.6.214): a const member of the object that a captured pointer or reference names, and a
%% captured reference's const object, `[=] { s->c = 4; }', `[&] { k = 3; }' over a const int k: each built with no word, the closure's own rules
%% (cpp_capture_written/5) asking a by-copy capture alone
cpp_const_assign(A, W) :- \+ nb_current('$cpp_in_lib', yes), \+ nb_current('$cpp_in_ginit', yes), cpp_this_rooted(A), cpp_fsig_now(fsig(member, C, _, _, _, _, FQs, _)), atom(C), memberchk(closure, FQs), \+ cpp_mutable_write(A),
    catch(ir_c_const_place(A, W0), _, fail), ( ( W0 = const_member(M0, _) ; W0 = const_member(M0, _, _) ) -> M0 \== '$this', W = W0 ; cpp_closure_root(A, N), N \== '$this', cpp_rc_data(C, N, MT), MT = ref(_, X), ( cpp_type_const(X) -> true ; X = arr(_, XE), cpp_type_const(XE) ), ( cpp_capture_was_ref(N) -> T = MT ; T = X ), catch(ir_type_aka(T, TS), _, fail), W = const_var(N, TS) ).
%% ... AND THROUGH A LAMBDA'S CAPTURED OBJECT (1.6.214; [expr.prim.this]/2, cpp_this_quals/2): `[this] { k = 5; }' in a const member
%% function is the same words, the member function's name in them, and in a lambda that is not mutable `[*this]''s copy is const,
%% `read-only variable is not assignable'; each built
cpp_const_assign(A, W) :- \+ nb_current('$cpp_in_lib', yes), \+ nb_current('$cpp_in_ginit', yes), cpp_captured_path(A, [], Path),
    cpp_fsig_now(F), F = fsig(member, C0, _, _, _, _, _, _), cpp_closure_this(C0, EC), cpp_this_of_closure(O), cpp_obj_const(O, const), cpp_member_kept(EC, Path, plain),
    (   catch(cpp_class_l(C0, cls(_, Data, _, _, _)), _, fail), memberchk(member(TT, '$this', _), Data), ( TT = ref(_, _) -> true ; TT = base(TQ, _), memberchk(const, TQ) ), \+ nb_current('$cpp_star_place', yes), cpp_closure_outer_name(F, 0, M) -> W = const_method_member(M) ; W = read_only ).
%% ... AND THROUGH A POINTER OR A REFERENCE TO WHAT IS CONST THAT THE OBJECT HOLDS OR THE LAMBDA CAPTURED (1.6.214; [expr.assign]/1): `*p = 1' and `p[0] = 1' in a member function of a class with
%% `const int *p' are `read-only variable is not assignable', `q->a = 1' and `r.a = 1' name the member, and a lambda's capture is the variable that it names; each was built
cpp_const_assign(A, W) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_in_ginit', yes), cpp_this_rooted(A), catch(cpp_through_const(A, W0), _, fail), \+ cpp_mutable_write(A), W = W0.
cpp_through_const(A, W) :- ( A = member(X, _), cpp_ref_const(X, T) -> cpp_through_named(X, T, W)
    ; ( A = member(X, _) ; A = index(X, _), cpp_array_place(X) ) -> cpp_through_const(X, W)
    ; A = arrow(P, _) -> P \== id(this), cpp_pointee_const(P, T), cpp_through_named(P, T, W)
    ; ( A = deref(P) ; A = index(P, _) ) -> cpp_pointee_const(P, _), W = read_only ).
cpp_through_named(X, T, W) :- ( ( X = arrow(O, N) ; X = member(O, N) ), atom(N), \+ sub_atom(N, 0, 1, _, '$') -> ir_type_aka(T, TS), ( O == id(this), cpp_fsig_now(fsig(member, _, _, _, _, _, Qs, _)), memberchk(closure, Qs) -> W = const_var(N, TS) ; W = const_member(N, TS) ) ; W = read_only ).
cpp_pointee_const(P, T) :- ccl_type_of(P, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, ptr(_, E)), ( cpp_type_const(E) -> true ; ccl_resolve_type(E, ptr(Q, _)), memberchk(const, Q) ).
cpp_ref_const(X, T) :- ( X = arrow(O, N), ccl_type_of(O, OT0), ccl_unref(OT0, OT1), ccl_resolve_type(OT1, ptr(_, OT)) ; X = member(O, N), ccl_type_of(O, OT0), ccl_unref(OT0, OT) ), atom(N), cpp_class_of_type(OT, C), cpp_rc_data(C, N, T), T = ref(_, E), cpp_type_const(E), !.
cpp_closure_root(arrow(id(this), N), N) :- !, atom(N).
cpp_closure_root(member(X, _), N) :- !, cpp_closure_root(X, N).
cpp_closure_root(index(X, _), N) :- cpp_closure_root(X, N).
cpp_captured_path(arrow(addr(X), F), P0, P) :- !, cpp_captured_path(member(X, F), P0, P).   % `this->v' and `(*this).v' in the lambda (1.6.214)
cpp_captured_path(member(deref(addr(X)), F), P0, P) :- !, cpp_captured_path(member(X, F), P0, P).
cpp_captured_path(E, P0, P) :- E = member(X, F), atom(F), !, ( cpp_this_of_closure(X) -> P = [F|P0] ; cpp_captured_path(X, [F|P0], P) ).
cpp_captured_path(index(X, _), P0, P) :- cpp_array_place(X), cpp_captured_path(X, P0, P).
cpp_closure_outer_name(Encl, D, M) :- D < 16, cpp_fsig_unwrap(Encl, fsig(member, C0, M0, _, _, _, _, _)), atom(C0),
    ( catch('$cpp_pf_closure'(C0, Encl1, _), _, fail) -> D1 is D + 1, cpp_closure_outer_name(Encl1, D1, M) ; M = M0 ).
%% a write through a reference member that is not a reference to const, or to a part of what it refers to, is no write of the object
%% that holds the reference (1.6.134, cpp_ref_member_of/3)
cpp_ref_member_write(member(O, M)) :- catch(cpp_obj_const(member(O, M), nonconst), _, fail), cpp_ref_member_of(O, M, _), !.
cpp_ref_member_write(arrow(P, M)) :- !, cpp_ref_member_write(member(deref(P), M)).
cpp_ref_member_write(member(O, _)) :- !, cpp_ref_member_write(O).
cpp_ref_member_write(index(O, _)) :- cpp_ref_member_write(O).
%% ... AND A WRITE OF A MUTABLE MEMBER, OR OF A PART OF ONE, IS NO WRITE OF THE CONST OBJECT THAT HOLDS IT (1.6.172; [dcl.stc]/9):
%% `cs.mu = 5' over `const S cs' with `mutable int mu', `p->mu = 1' through a pointer to const and an element of a mutable
%% array were `cannot assign to variable 'cs' with const-qualified type 'const S'', where clang++ builds each; in a const
%% member function the member's own mark was asked already (cpp_this_const_words/6)
cpp_mutable_write(member(O, M)) :- atom(M), catch(ccl_type_of(O, T), _, fail), T \== unknown, catch(cpp_class_of_type(T, C), _, fail), catch(cpp_member_kept(C, [M], K), _, fail), K == mutable, !.
cpp_mutable_write(arrow(P, M)) :- !, cpp_mutable_write(member(deref(P), M)).
cpp_mutable_write(member(O, _)) :- !, cpp_mutable_write(O).
cpp_mutable_write(index(O, _)) :- cpp_mutable_write(O).
%% the object T N of the program's that the path names, by its bare name, where a local has the name: no class's member, function, enumerator,
%% keyed name, bit-field of an anonymous union or thread's object
cpp_hidden_global(P, N, T) :- \+ nb_current('$cpp_in_lib', yes), cpp_local_object(N), cpp_ns_only(P), \+ cpp_ns_key(P, N, _),
    catch(ccl_gdeclared(N, T0), _, fail), ( T0 = base(Q, [class(_, C, _, _)]), atom(C), C \== anon -> T = base(Q, [typedef(C)]) ; T = T0 ), \+ catch('$cpp_anon_bit'(N, _, _), _, fail), \+ cpp_glob_through(T), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.
%% ... AND A LIBRARY'S OBJECT BESIDE A LOCAL OF ITS NAME (1.6.288): `std::nullopt' beside `int nullopt', `v | std::views::take(2)' beside a local take were the local's. One of a symbol of
%% its own, `std::cout', is that symbol (cpp_global_var/2)
cpp_hidden_global(P, N, T) :- nb_current('$cpp_in_lib', no), atom(N), cpp_local_object(N), is_list(P), P \== [], \+ ( member(S, P), S \== global, \+ cpp_library_namespace(S) ), \+ cpp_ns_key(P, N, _), \+ ( catch(cpp_global_var(N, GN), _, fail), GN \== N ),
    catch(cpp_hdr_item(N, _), _, fail), \+ ( catch('$cpp_tmpl'(N, _, I0), _, fail), cpp_fn_item(I0, _) ), \+ catch('$cpp_fn'(N, _, _, _, _), _, fail), catch(ccl_gdeclared(N, T0), _, fail), T0 \== unknown, \+ cpp_glob_through(T0), \+ catch(ccl_resolve_type(T0, fn(_, _, _)), _, fail), catch(cpp_type(T0, T), _, fail), !.
%% ... AND IN A CLASS THAT HAS THE NAME (1.6.214; [basic.lookup.qual.global]/1): `static int N = 3; struct C { static constexpr int N = 4; int g() { return ::N; } };' was the class's 4, with no word, and so was an
%% enumerator of the class; a type of the name was the class's too, or refused. A base's member and an enclosing class's hide it as well; an instance's own name is its template's
cpp_class_hides(N) :- nb_current('$cpp_in_lib', no), cpp_class_ctx(C), atom(C), cpp_encl_chain(C, Cs), member(X, Cs), \+ catch('$cpp_inst'(X, inst(N, _)), _, fail), ( catch(cpp_has_member(X, N), _, fail) ; catch(cpp_class_typedef(X, N, _), _, fail) ), !.
cpp_class_fn_named(N) :- cpp_class_ctx(C), atom(C), cpp_encl_chain(C, Cs), member(X, Cs), ( catch(cpp_class_method(X, N, _, _, _, _), _, fail) ; catch('$cpp_mt'(X, N, _, _), _, fail) ), !.
cpp_plain_global(P, N) :- nb_current('$cpp_in_lib', no), \+ cpp_local(N), cpp_ns_only(P), \+ cpp_ns_key(P, N, _), catch(ccl_gdeclared(N, T), _, fail), \+ catch('$cpp_anon_bit'(N, _, _), _, fail), \+ ccl_enum_value(N, _), !.
%% ... and a function's name, `n::f' and `::f' beside a local f
cpp_hidden_function(P, N) :- cpp_local_object(N), ( P == [global] -> true ; nb_current('$cpp_in_lib', no), cpp_ns_only(P), \+ cpp_ns_key(P, N, _) ), catch(ccl_gdeclared(N, T), _, fail), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), !.
%% a path of namespaces of the program's, or the global one: `Sb::a' names an enumeration's `a'
cpp_ns_only(P) :- is_list(P), P \== [], \+ ( P = [S0|_], atom(S0), catch('$cpp_ns_barecls'(S0), _, fail) ), ( catch('$cpp_ns_names'(Ns), _, fail) -> true ; Ns = [] ), \+ ( member(S, P), S \== global, \+ memberchk(S, Ns), \+ ( catch('$cpp_ns_alias'(Al), _, fail), memberchk(S, Al) ), \+ ( catch('$cpp_own_ns_full'(_, FP), _, fail), memberchk(S, FP) ) ), !.   % an inline one by its name too
cpp_glob_through(T) :- ( cpp_thread_local_q(T) ; T = ref(_, _) ; T = rref(_, _) ), !.
cpp_hidden_through(P, N, T) :- \+ nb_current('$cpp_in_lib', yes), cpp_local_object(N), cpp_ns_only(P), \+ cpp_ns_key(P, N, _),
    catch(ccl_gdeclared(N, T0), _, fail), cpp_glob_through(T0), \+ catch('$cpp_anon_bit'(N, _, _), _, fail), ccl_unref(T0, T1), ( T1 = base(Q0, S) -> exclude(==(thread_local), Q0, Q), T = base(Q, S) ; T = T1 ).
cpp_hidden_enumerator(P, N, V) :- nb_current('$cpp_in_lib', no), cpp_local_object(N), cpp_ns_only(P), \+ cpp_ns_key(P, N, _), ccl_enum_value(N, V), integer(V), \+ catch(ccl_gdeclared(N, _), _, fail), !.
cpp_glob_accessor(N, T, G) :- atom_concat('$globf.', N, G),
    (   '$cpp_math_decl'(G) -> true
    ;   assertz('$cpp_math_decl'(G)), RT = ref([], T), ccl_gdeclare([G-fn(RT, [], false)]), ccl_tables_changed,
        cpp_isolated(cpp_add_instance_items([function(0, static, RT, G, [], false, block([return(0, id(N))]))])) ).
cpp_glob_alias(N, T, G) :- atom_concat('$glob.', N, G),
    (   '$cpp_math_decl'(G) -> true
    ;   assertz('$cpp_math_decl'(G)), RT = ref([], T), ccl_gdeclare([G-RT]), ccl_tables_changed,
        cpp_isolated(cpp_add_instance_items([declaration(0, static, T, [var(G, RT, id(N))])])) ).
%% an anonymous union's bit-field by its name (1.6.134): a block's mark in the innermost frame that knows the name
cpp_anon_bit(N, Obj) :- ccl_locals(Fs), cpp_anon_bit_in(Fs, N, R), !, R = bit(Obj).
cpp_anon_bit_in([F|_], N, bit(Obj)) :- memberchk('$ab'(N)-Obj, F), !.
cpp_anon_bit_in([F|_], N, shadowed) :- memberchk(N-_, F), !.
cpp_anon_bit_in([_|Fs], N, R) :- cpp_anon_bit_in(Fs, N, R).
%% A LAMBDA'S BODY THAT NAMES SUCH A BIT-FIELD OF A BLOCK'S UNION NAMES THE UNION'S OBJECT (1.6.134): the closure's call operator
%% is a function of its own, with none of its maker's frames, so the name is written as the member of the object before the
%% body is walked -- a static union's object is a static local, which the closure reaches with no capture (cpp_static_shared/2),
%% and an automatic union's the reader refused (ccl_lambda_capture_fault/3). It was `use of undeclared identifier'
cpp_lambda_anon_bits(Ps, B0, B) :- cpp_ids(B0, Ids0), sort(Ids0, Ids), cpp_bound(B0, Bound), ccl_locals(Fs),
    findall(N-Obj, ( member(N, Ids), \+ memberchk(N, Bound), \+ ( member(P, Ps), compound(P), functor(P, param, A), A >= 2, arg(2, P, N0), N0 == N ), cpp_anon_bit_in(Fs, N, R), R = bit(Obj) ), NOs),
    cpp_anon_bits_subst(NOs, B0, B).
cpp_anon_bits_subst([], B, B).
cpp_anon_bits_subst([N-Obj|NOs], B0, B) :- cpp_subst_term(id(N), member(id(Obj), N), B0, B1), cpp_anon_bits_subst(NOs, B1, B).
%% ... a reference's name as its own type, `'const int &'', as clang++ names it, where the place's type is its referent's
cpp_const_words(_, const_var(N, _), const_var(N, T)) :- atom(N), catch('$cpp_gbind'(N, _), _, fail), \+ cpp_local(N), ccl_declared(N, R), ( R = ref(_, X) ; R = rref(_, X) ), catch(ir_type_aka(X, T), _, fail), !.   % (a binding's at namespace scope, 1.6.214)
cpp_const_words(_, const_var(N, _), const_var(N, T)) :- atom(N), ccl_locals(Fs), once(( member(F, Fs), memberchk(N-R, F) )), memberchk('$bn'(N)-_, F), ( R = ref(_, X) ; R = rref(_, X) ), catch(ir_type_aka(X, T), _, fail), !.   % ... but a structured binding's name as its referent's type (1.6.134, cpp_mark_bindings/1)
cpp_const_words(_, const_var(N, _), const_var(N, T)) :- atom(N), catch(ccl_declared(N, R), _, fail), ( R = ref(_, _) ; R = rref(_, _) ), catch(ir_type_aka(R, T), _, fail), !.   % through a member of it too, `b.data = ...' over `const Buf &b' (1.6.24)
cpp_const_words(A, read_only, const_member(M, T)) :- ( A = member(O, M) ; A = arrow(P, M), O = deref(P) ), cpp_ref_member_of(O, M, X), catch(ir_type_aka(ref([], X), T), _, fail), !.   % a plain struct's reference member to const, as the member and its type (1.6.134)
cpp_const_words(_, const_data_member(_, _), _) :- !, fail.   % a class with a const member: its copy assignment is deleted, the deleted assignment's words (cpp_deleted_assign_check/2, 1.6.24)
cpp_const_words(_, W, W).
cpp_this_const_words(_, _, _, _, const_member(F, T), const_member(F, T)) :- !.
cpp_this_const_words(_, _, _, _, const_member(F, T, C), const_member(F, T, C)) :- !.
cpp_this_const_words(A, C, M, FQs, W0, W) :- ( nb_current('$cpp_star_place', yes) -> W = read_only ; W = const_method_member(M) ), memberchk(const, FQs), atom(M), ( W0 = const_var(this, _) ; W0 == read_only ), cpp_this_path(A, [], Path),
    cpp_member_kept(C, Path, K), K == plain.
%% the members that a place through `this' names, from `this' out: `this->m' [m], `this->a[i]' over an array member
%% [a], `this->s.q' [s, q], a base's member through its subobject [$base, bm]
cpp_this_path(arrow(id(this), F), P, [F|P]) :- !, atom(F).
cpp_this_path(member(deref(id(this)), F), P, [F|P]) :- !, atom(F).
cpp_this_path(member(X, F), P0, P) :- !, atom(F), cpp_this_path(X, [F|P0], P).
cpp_this_path(index(X, _), P0, P) :- catch(ccl_type_of(X, XT), _, fail), catch(ccl_resolve_type(XT, arr(_, _)), _, fail), cpp_this_path(X, P0, P).
%% the first data member of a path, the class's own or its primary base's through `$base': `mutable', `ref' or `plain';
%% one that is not found answers nothing
cpp_member_kept(C, [F|Rest], K) :- catch(cpp_class(C, cls(B, _, Ms, _, _, _)), _, fail), !,
    (   Rest \== [], catch('$cpp_base_slot'(C, B1, F), _, fail) -> cpp_member_kept(B1, Rest, K)   % ... A BASE THAT IS NOT THE PRIMARY ONE, through its sub-object (1.6.29): its members were found nowhere, so a write of one built, and a `mutable' one's too
    ;   memberchk(member(T, F, _), Ms) -> ( memberchk(mutable(F), Ms) -> K = mutable ; ( T = ref(_, _) ; T = rref(_, _) ) -> K = ref ; K = plain )
    ;   F == '$base', Rest \== [], atom(B), B \== none, cpp_member_kept(B, Rest, K) ).
%% C++: AN INTEGER AND A POINTER DO NOT CONVERT IMPLICITLY (1.6.24; [conv], [conv.ptr]/1: no standard conversion takes a
%% pointer to an integer, nor an integer other than a null pointer constant, a literal 0, to a pointer), in the program's
%% own code, in clang++'s words: an assignment, `incompatible pointer to integer conversion assigning to 'long' from 'int
%% *'' (C's words) and `assigning to 'long' from incompatible type 'char[2]'' for an array or a function, and a scalar's
%% initializer, `cannot initialize a variable of type 'long' with an lvalue of type 'int *''. Each built, the address's
%% bits the integer: C's rule (ir_int_ptr_check/4, 0.302) is C's alone, since the desugared C mixes the two where C++
%% means it -- so the rule is the desugaring's, over the program's own assignments and initializers. A bool takes a
%% pointer and `nullptr' is passed over; an enumeration is an integer for a pointer (1.6.29), and no integer's place
%% otherwise
%% ... A MEMBER'S INITIALIZER is an initialization (1.6.29; [class.base.init]/7): `S(int a) : p(a)' is clang++'s `cannot
%% initialize a member subobject of type 'int *' with an lvalue of type 'int'', where it had an assignment's words
cpp_assign_int_ptr('$member_init'(X), _, _) :- X == '$direct_null', !.
cpp_assign_int_ptr(B0, A, B) :- ( nb_current('$cpp_in_lib', no) -> nb_setval('$cpp_assign_to', A) ; true ), ( B0 = '$member_init'(_) -> Site = member_init ; B0 = '$narrow_checked'(_, _) -> Site = value ; Site = assigning ), ( catch(ccl_type_of(A, TA0), _, fail), TA0 \== unknown -> ( ( B0 = '$member_init'('$narrow_checked'(_, _)) ; B0 = '$narrow_checked'(_, _) ) -> cpp_enum_member_call(A, cpp_enum_raw_call(B0, cpp_enum_list_call(cpp_int_ptr_check(Site, TA0, B)))) ; cpp_enum_member_call(A, cpp_enum_raw_call(B0, cpp_int_ptr_check(Site, TA0, B))) ) ; true ).
cpp_int_ptr_check(_, _, B) :- nb_current('$cpp_in_lib', no), compound(B), cpp_overload_marker(B), !.   % an overload set's name has no one type (1.6.214, cpp_set_misfit/3)
cpp_int_ptr_check(Site, TA0, B) :- nb_current('$cpp_in_lib', yes), !, ( Site == assigning, catch(( cpp_lib_ptr_mix(TA0, B), cpp_int_ptr_words(Site, TA0, B, W) ), _, fail) -> cpp_refuse_prog(W) ; true ).
cpp_int_ptr_check(Site, TA0, B) :- ( catch(cpp_int_ptr_words(Site, TA0, B, W), _, fail) -> cpp_refuse_stmt(W) ; true ).
%% ... IN A LIBRARY'S BODY AN ASSIGNMENT OF A POINTER TO AN INTEGER ALONE (1.6.214): `std::fill(v.begin(), v.end(), "x")' over a vector of ints, and std::copy of int
%% pointers over one, stored the pointers' low bits, with no word
cpp_lib_ptr_mix(TA0, B) :- B \== nullptr, ccl_unref(TA0, TA), ccl_resolve_type(TA, RA), ccl_is_arith(RA), cpp_arg_type(B, TB0), TB0 \== unknown, ccl_unref(TB0, TB), ccl_resolve_type(TB, RB), ( RB = ptr(_, _) -> true ; RB = arr(_, _) ).
cpp_int_ptr_words(Site, TA0, comma(_, B), W) :- !, cpp_int_ptr_words(Site, TA0, B, W).   % a comma's value is its last operand, `int x = (1, "a");' (1.6.214)
cpp_int_ptr_words(Site, TA0, nullptr, W) :- !, ccl_unref(TA0, TA), ccl_resolve_type(TA, RA), cpp_nullptr_misfit(RA), cpp_nullptr_words(Site, TA, W).   % ... AND A NULL POINTER FOR NO POINTER (1.6.74)
cpp_int_ptr_words(Site, TA0, B, W) :- ccl_unref(TA0, TA), B \== nullptr,
    cpp_int_ptr_source_type(B, TB0), TB0 \== unknown, ccl_unref(TB0, TB), ccl_resolve_type(TA, RA), ccl_resolve_type(TB, RB),
    (   ( RA = memptr(_, _, _) ; RB = memptr(_, _, _) )   % ... A POINTER TO MEMBER (1.6.214, cpp_memptr_misfit/4)
    ->  cpp_memptr_misfit(RA, RB, B, K), ( K = virtual(VS, VT) -> W = memptr_virtual(VS, VT) ; cpp_int_ptr_term(Site, K, ptr_ptr, TA, B, TB, W) )
    ;   ( cpp_plain_int_type(RA) ; cpp_enum_type(RA, _) ), ( RB = ptr(_, _) -> K = ptr ; ( RB = arr(_, _) ; RB = fn(_, _, _) ) -> K = other )   % an enumeration too (1.6.29): `E e = &x;' built
    ->  cpp_int_ptr_term(Site, K, ptr_int, TA, B, TB, W)
    ;   ( cpp_plain_int_type(RA) -> true ; ir_bool_type(RA) -> true ; ccl_is_float(RA) ), cpp_cond_scoped(RB)   % ... A SCOPED ENUMERATION FOR A NUMBER'S PLACE (1.6.214; [conv.integral]/1, [dcl.enum]/10): `int x = EC::A;' was built
    ->  cpp_int_ptr_term(Site, other, int_enum, TA, B, TB, W0), cpp_enum_bare_words(W0, W)
    ;   cpp_enum_place(RA, EA), \+ cpp_enum_kept(B, RA, RB), cpp_enum_misfit(B, RB, EA, TB, TB1)   % ... AN INTEGER, A FLOATING VALUE OR ANOTHER ENUMERATION FOR AN ENUMERATION'S PLACE (1.6.106)
    ->  cpp_enum_words_value(B, B1), cpp_int_ptr_term(Site, other, int_enum, TA, B1, TB1, W0), cpp_enum_bare_words(W0, W)
    ;   cpp_scoped_misfit(RA, RB)   % ... A SCOPED ENUMERATION'S VALUE FOR AN ARITHMETIC PLACE (1.6.196; [conv.integral]/1, [dcl.enum]/10): `int x = E::X;' built
    ->  cpp_scoped_words_value(B, B1), cpp_int_ptr_term(Site, other, int_enum, TA, B1, TB, W0), cpp_enum_bare_words(W0, W)
    ;   RA = ptr(_, _), RB = base(_, _), ccl_is_integer(RB), \+ cpp_null_literal(B), \+ cpp_ptr_sum_guess(B)
    ->  cpp_int_ptr_term(Site, ptr, int_ptr, TA, B, TB, W)
    ;   ( RA = memptr(_, _, _) ; RB = memptr(_, _, _) ), cpp_memptr_misfit(RA, RB, B, K)   % ... A POINTER TO A MEMBER AND ANOTHER TYPE (1.6.214; [conv.mem]): `int K::*p = &K::f;' was built
    ->  cpp_int_ptr_term(Site, K, ptr_ptr, TA, B, TB, W)
    ;   RA = ptr(_, PA0), ( RB = ptr(_, PB0) ; RB = arr(_, PB0) ), ccl_resolve_type(PA0, PA), ccl_resolve_type(PB0, PB), cpp_pointees_misfit(PA, PB)   % ... A POINTER TO ANOTHER TYPE (1.6.28; [conv.ptr])
    ->  ( cpp_similar_pointees(PA, PB) -> K = nested ; K = ptrptr ), cpp_int_ptr_term(Site, K, ptr_ptr, TA, B, TB, W), cpp_inc_note(Site, PA, PB)
    ;   RA = ptr(_, PA0), catch(once(ccl_resolve_type(PA0, PA)), _, fail), cpp_fnptr_misfit(PA, RB, B, K)   % ... A VOID POINTER AND A FUNCTION, AND A FUNCTION WITH NO noexcept FOR A POINTER TO ONE (1.6.66)
    ->  cpp_int_ptr_term(Site, K, ptr_ptr, TA, B, TB, W)
    ;   RA = ptr(_, PA0), ( RB = ptr(_, PB0) ; RB = arr(_, PB0) ), ccl_resolve_type(PA0, PA), ( cpp_lit_own(B, PA) -> PA = base(_, [void]) ; true ), ccl_resolve_type(PB0, PB), cpp_strict_misfit(PA, PB, K)   % ... A VOID POINTER, AND ONE THAT DROPS A QUALIFIER (1.6.64); a string literal is clang++'s warning alone
    ->  cpp_int_ptr_term(Site, K, ptr_ptr, TA, B, TB, W)
    ;   RA = ptr(_, _), ccl_is_float(RB)   % ... AND A FLOATING VALUE (1.6.28): `p = d' was the lowering's `no conversion from 'double' to 'int *''
    ->  cpp_int_ptr_term(Site, other, fp_ptr, TA, B, TB, W)
    ;   ccl_is_float(RA), ( RB = ptr(_, _) ; RB = arr(_, _) ; RB = fn(_, _, _) )   % ... AND A POINTER, AN ARRAY OR A FUNCTION FOR A FLOATING PLACE (1.6.67; [conv.fpint], [conv.ptr]): `double d = p;' built
    ->  cpp_int_ptr_term(Site, other, ptr_fp, TA, B, TB, W) ).
%% A POINTER TO MEMBER TAKES A NULL POINTER CONSTANT, ONE OF ITS OWN TYPE AND ONE OF A BASE'S MEMBER ([conv.mem]/1, /2; 1.6.214): `int A::*p = &B::j;', a member of another
%% type, a derived class's, one by a virtual base and an integer were built, at each site, and so was a pointer to member for an integer and a pointer
cpp_memptr_misfit(memptr(_, _, _), RB, _, _) :- cpp_rec_tag(RB, _), !, fail.   % (a class's value, by its conversion or with none, 1.6.283)
cpp_memptr_misfit(memptr(C0, _, M0), RB, B, K) :- !, B \== nullptr, \+ cpp_null_literal(B), \+ RB = base(_, [nullptr_t]), \+ cpp_fn_set_src(B),
    (   RB = memptr(D0, _, N0) -> cpp_mp_class(C0, C), cpp_mp_class(D0, D), once(ccl_resolve_type(M0, M)), once(ccl_resolve_type(N0, N)),
        (   C \== D -> ( cpp_derives(C, D) -> ( cpp_mp_types(M, N, _) -> true ; cpp_vbases_of(C, Vs), memberchk(D, Vs), V = virtual ) ; true ), ( V == virtual -> dr_class_spelled(D, S1), dr_class_spelled(C, S2), K = virtual(S1, S2) ; K = fntype(classes(C, D)) )
        ;   cpp_mp_types(M, N, K) )
    ;   K = other ).
cpp_memptr_misfit(RA, memptr(_, _, _), _, other) :- ( RA = ptr(_, _) ; ccl_is_arith(RA), \+ ir_bool_type(RA) ; cpp_enum_place(RA, _) ), !.
cpp_mp_class(C0, C) :- ( cpp_static_class(base([], [typedef(C0)]), C1) -> C = C1 ; C = C0 ).
%% ... whether the members' types are apart, with clang++'s detail of a function's
cpp_mp_types(fn(R1, P1, V1), fn(R2, P2, V2), K) :- !, ( cpp_fntype_detail(R1, P1, V1, R2, P2, V2, D) -> K = fntype(D) ; cpp_mp_cv(V1, A), cpp_mp_cv(V2, B), A \== B -> K = fntype(quals(A, B)) ; cpp_memptr_quals_differ(memptr(x, [], fn(R1, P1, V1)), memptr(x, [], fn(R2, P2, V2))) -> K = other ; cpp_fn_nx(V1), \+ cpp_fn_nx(V2), K = nx ).
cpp_mp_types(M, N, other) :- ( M = fn(_, _, _) ; N = fn(_, _, _) ), !.
cpp_mp_types(M, N, other) :- ir_unqual(M, M1), ir_unqual(N, N1), ( \+ cpp_same_type(M1, N1) -> true ; cpp_level_cv(M, Q1), cpp_level_cv(N, Q2), member(X, Q2), \+ memberchk(X, Q1) ), !.
cpp_mp_cv(V, T) :- cpp_fn_q(V, _, Qs), findall(Q, ( member(Q, [const, volatile]), memberchk(Q, Qs) ), Cs), ( Cs == [] -> T = unqualified ; atomic_list_concat(Cs, ' ', T0), atomic_list_concat(['''', T0, ''''], T) ).   % `different qualifiers ('const' vs unqualified)' (1.6.214)
%% ... AND `nullptr' FOR AN ARITHMETIC OR AN ENUMERATION'S PLACE ([conv.ptr]/1, [conv.bool]/1, [dcl.init.general]/16.9; 1.6.74): `int
%% x = nullptr;', `x = nullptr;', `return nullptr;' from an `int' function, a member's, an element's and a global's were built,
%% the null pointer's bits the integer's, and a double's and a global's were the lowering's and LLVM's words; each is clang++'s,
%% `std::nullptr_t' the source's type. A bool too, since copy-initialization takes no `nullptr' for it; `bool b(nullptr);',
%% direct, holds no `nullptr' here, its item a constructor's argument
%% ... C++: NO INTEGER CONVERTS TO AN ENUMERATION IMPLICITLY (1.6.106; [conv.integral]/1 takes an unscoped enumeration to an
%% integer, never back, [dcl.enum]/10): `U x = 6;', `x = 7;', `return 1;' from a `U' function, a member's and an element's, of an
%% integer, a bool, a floating value, an enumerator of another enumeration and a sum of enumerators, built, the value the
%% enumeration's; each is clang++'s words, the source an enumerator's enumeration, `'N''. An enumerator of the place's enumeration
%% and a conditional or a comma whose operands are, a cast and a value of the type are its own
cpp_enum_place(base(_, [X]), Tag) :- compound(X), ( X = enum(Tag, _) ; X = enum_class(Tag, _) ), atom(Tag), Tag \== anon, !.
cpp_enum_misfit(B, RB, EA, TB, TB1) :- \+ cpp_enum_source(B, RB, EA), RB = base(_, S), is_list(S), ( ccl_is_integer(RB) ; ccl_is_float(RB) ; memberchk(bool, S) ; cpp_enum_place(RB, _) ),
    \+ memberchk(nullptr_t, S), ( B = id(N), atom(N), ccl_enumerator_tag(N, T2), atom(T2) -> TB1 = base([], [typedef(T2)]) ; TB1 = TB ).
cpp_enum_source(_, RB, EA) :- cpp_enum_place(RB, E), E == EA, !.
cpp_enum_source(id(N), _, EA) :- atom(N), ccl_enumerator_tag(N, T), T == EA, !.
cpp_enum_source(cast(T, _), _, EA) :- catch(ccl_resolve_type(T, R), _, fail), cpp_enum_place(R, E), E == EA, !.
cpp_enum_source(cond(_, X, Y), _, EA) :- cpp_enum_arm(X, EA), cpp_enum_arm(Y, EA), !.
cpp_enum_source(comma(_, Y), _, EA) :- cpp_enum_arm(Y, EA), !.
cpp_enum_words_value(id(N), int(0)) :- atom(N), ccl_enumerator_tag(N, _), !.   % an enumerator is a prvalue ([expr.prim.id.unqual]/3), `an rvalue of type 'N''
cpp_enum_words_value(B, B).
%% a scoped enumeration's type beside an arithmetic one; its enumerator is a prvalue
cpp_scoped_misfit(RA, RB) :- RB = base(_, [X]), compound(X), ( X = enum_class(_, _) -> true ; X = enum(Tag, _), catch(ccl_scoped_enum(Tag), _, fail) ), \+ cpp_enum_place(RA, _), RA = base(_, S), is_list(S), ( ccl_is_integer(RA) -> true ; ccl_is_float(RA) -> true ; memberchk(bool, S) ).
cpp_scoped_words_value(B, B1) :- ( B = scoped(_, _) -> B1 = int(0) ; cpp_enum_words_value(B, B1) ).
cpp_enum_arm(X, EA) :- catch(ccl_type_of(X, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, R), _, fail), cpp_enum_source(X, R, EA), !.
%% ... WHAT THE RULE KEEPS BESIDE (mended before the chain, over the net's fixtures): an anonymous enumeration's place, which no
%% name of clang++'s words names (cpp_enum_place/2); a class's own enumerator, in the class or in its member's declaration, which
%% the desugaring folds to its value as a static
%% member's (cpp_class_enums/2), so that the place's enumeration has the integer among its values (cpp_enum_folded/2); and C++17's
%% braced item of an enumeration with a fixed type, an integer that converts to the type ([dcl.init.list]/3.8: `std::byte b{0x0F};',
%% a member's `E e{9};' and `: e{3}'), the braces marked by cpp_enum_list_call/1 where the desugaring knows them
cpp_enum_kept(B, RA, _) :- \+ cpp_enum_raw_literal, \+ cpp_enum_raw_other(RA), cpp_enum_was_folded(B, RA), !.
cpp_enum_kept(_, RA, RB) :- nb_current('$cpp_enum_list', yes), ccl_std_at_least(17), cpp_enum_fixed(RA), \+ ( RB = base(_, [X]), compound(X), arg(1, X, XT), ccl_scoped_enum(XT) ), ( ccl_is_integer(RB) ; ccl_is_float(RB) ), !.   % a floating value's word is the narrowing's, and a scoped enumeration's value converts to no other (1.6.196)
cpp_enum_was_folded(int(V), RA) :- !, integer(V), RA = base(_, [X]), compound(X), ( X = enum(Tag, Ms0) ; X = enum_class(Tag, Ms0) ), atom(Tag), ( once(sub_atom(Tag, _, 1, _, '.')), \+ '$cpp_localst'(_, Tag) -> true ; nb_current('$cpp_class_ctx', C), atom(C), C \== none ),
    catch(( ccl_enum_tag_members(Tag, Ms0, Ms), is_list(Ms), cpp_enum_walk(Ms, 0, [], Pairs) ), _, fail), memberchk(_-int(V), Pairs), !.
cpp_enum_was_folded(cond(_, X, Y), RA) :- !, cpp_enum_was_folded(X, RA), cpp_enum_was_folded(Y, RA).
cpp_enum_was_folded(comma(_, Y), RA) :- cpp_enum_was_folded(Y, RA).
cpp_enum_fixed(base(_, [X])) :- compound(X), ( X = enum_class(_, _) -> true ; X = enum(Tag, Ms0), catch(( ccl_enum_tag_members(Tag, Ms0, Ms), is_list(Ms) ), _, fail), memberchk(enum_base(_), Ms) ), !.
%% ... A LITERAL IS NO FOLDED ENUMERATOR (1.6.121): the value's form as the program wrote it is the check's beside the desugared one
%% (cpp_enum_raw_call/2, at an assignment, an initializer and a return), and one that names nothing -- `1', `'a'', `true', `1 + 0',
%% `-1' -- is no class's enumerator that the desugaring folded to its value: `d = 1;' over `enum Dir { Up, Down }' was kept
cpp_enum_raw_call(R, G) :- ( nb_current('$cpp_enum_raw', R0) -> true ; R0 = none ), nb_setval('$cpp_enum_raw', R),
    ( catch(G, X, ( nb_setval('$cpp_enum_raw', R0), throw(X) )) -> nb_setval('$cpp_enum_raw', R0) ; nb_setval('$cpp_enum_raw', R0), fail ).
cpp_enum_raw_literal :- nb_current('$cpp_enum_raw', R0), R0 \== none, cpp_enum_raw_bare(R0, R), \+ ( ck_sub_term(S, R), compound(S), ( S = id(_) ; S = scoped(_, _) ; S = member(_, _) ; S = arrow(_, _) ; S = call(_, _) ) ).
%% ... nor is a name that an enumeration of no name holds and the place's has not (1.6.196): `Dir k() { return in; }' over `enum { in }; enum Dir { l };' built
cpp_enum_raw_other(base(_, [X])) :- nb_current('$cpp_enum_raw', R0), R0 \== none, cpp_enum_raw_bare(R0, id(N)), atom(N), compound(X), ( X = enum(Tag, Ms0) ; X = enum_class(Tag, Ms0) ), catch(( ccl_enum_tag_members(Tag, Ms0, Ms), is_list(Ms) ), _, fail),
    \+ ( member(enumerator(E, _), Ms), atom(E), ( E == N -> true ; atomic_list_concat(Ps, '.', E), last(Ps, N) ) ), catch(ir_anon_enum_scoped(N, _, _), _, fail), !.
cpp_enum_raw_bare('$member_init'(E0), E) :- !, cpp_enum_raw_bare(E0, E).   % a member's initializer, `: d(1)' and `Dir e = 1;'
cpp_enum_raw_bare('$narrow_checked'(_, E0), E) :- !, cpp_enum_raw_bare(E0, E).
cpp_enum_raw_bare(E, E).
%% ... A CLASS'S DATA MEMBER'S ENUMERATION BY ITS BARE NAME (1.6.121): clang++ names a type as the declaration wrote it, and a class's
%% member of an enumeration of the class is written with the bare name in the class, `Dir d;': `s.d = 1;' and `d = 1;' are
%% `assigning to 'Dir' from incompatible type 'int'', where the words said `'S::Dir''; and so is any in a body of the class's member,
%% its local's, its return's and a constructor's member's, `Dir x = 1;'. An enumeration of another scope keeps its scope, `'N::E''
cpp_enum_member_call(A, G) :- ( cpp_enum_member_place(A, C) -> true ; C = none ), ( nb_current('$cpp_enum_member', C0) -> true ; C0 = none ), nb_setval('$cpp_enum_member', C),
    ( C \== none, ( A = member(_, M) ; A = arrow(_, M) ), cpp_member_raw_type(C, M, T0) -> G1 = cpp_enum_written_call(T0, G) ; G1 = G ),   % the member's type as its declaration writes it
    ( catch(G1, X, ( nb_setval('$cpp_enum_member', C0), throw(X) )) -> nb_setval('$cpp_enum_member', C0) ; nb_setval('$cpp_enum_member', C0), fail ).
cpp_enum_member_place(A, C) :- ( A = member(X, _) -> catch(ccl_type_of(X, T), _, fail) ; A = arrow(X, _), catch(( ccl_type_of(X, T0), ccl_resolve_type(T0, ptr(_, T)) ), _, fail) ), catch(cpp_class_of_type(T, C), _, fail), atom(C), !.
cpp_enum_bare_words(W0, W) :- nb_current('$cpp_enum_written', Sp), atom(Sp), Sp \== none, W0 =.. [F, SA0|Rest], atom(SA0), cpp_enum_respell(SA0, Sp, SA), !, W =.. [F, SA|Rest], ( sub_atom(Sp, _, _, _, '::'), nb_current('$cpp_line', L), integer(L), \+ catch('$cpp_canon_at'(Sp, L), _, fail) -> assertz('$cpp_canon_at'(Sp, L)) ; true ).   % as the declaration writes it (1.6.121), a path that the words keep (1.6.218)
cpp_enum_bare_words(W0, W) :- W0 =.. [F, SA0|Rest], atom(SA0), atomic_list_concat(Ps, '::', SA0), append(Pre, [Bare], Ps), Pre \== [], atomic_list_concat(Pre, '::', PreS),
    cpp_enum_bare_scope(C), atomic_list_concat(CPs, '.', C), atomic_list_concat(CPs, '::', CS), PreS == CS, !, W =.. [F, Bare|Rest].
cpp_enum_bare_words(W0, W) :- W0 =.. [F, SA0|Rest], atom(SA0), atomic_list_concat(Ws, ' ', SA0), append(QWs, [Last], Ws), QWs \== [], forall(member(Q, QWs), memberchk(Q, [const, volatile])),   % its qualifiers kept (1.6.121)
    W1 =.. [F, Last|Rest], cpp_enum_bare_words(W1, W2), W2 =.. [F, Bare|_], Bare \== Last, !, atomic_list_concat(QWs, ' ', QS), atomic_list_concat([QS, ' ', Bare], SA), W =.. [F, SA|Rest].
cpp_enum_bare_words(W, W).
cpp_enum_bare_scope(C) :- nb_current('$cpp_enum_member', C), atom(C), C \== none.   % the place is a data member of the class
cpp_enum_bare_scope(C) :- nb_current('$cpp_ret', R), R \== none, nb_current('$cpp_class_ctx', C), atom(C), C \== none.   % ... or the words are a body's of the class, which writes the bare name
%% ... THE TYPE AS THE PLACE'S DECLARATION WRITES IT (1.6.121; clang++ prints the declared type, its ElaboratedType): `S::Dir d;'
%% `'S::Dir'', `Dir d;' `'Dir'', a nested class's `Dir d;' `'Dir'' though its scope is another's. The written spelling W -- a
%% typedef's name or a scoped one's, `.' read as `::' -- replaces the words' qualified name where both end in one name; a
%% typedef of another name, `SD t;', keeps the words' name
cpp_enum_written_call(T0, G) :- ( cpp_enum_written_name(T0, Sp) -> true ; Sp = none ), ( nb_current('$cpp_enum_written', W0) -> true ; W0 = none ), nb_setval('$cpp_enum_written', Sp),
    ( catch(G, X, ( nb_setval('$cpp_enum_written', W0), throw(X) )) -> nb_setval('$cpp_enum_written', W0) ; nb_setval('$cpp_enum_written', W0), fail ).
cpp_enum_written_name(T0, Sp) :- compound(T0), ck_sub_term(S, T0), compound(S), ( S = typedef(X) ; S = enum(X, _) ), cpp_enum_spelled(X, Sp), !.
cpp_enum_spelled(X, Sp) :- atom(X), !, atomic_list_concat(Ps0, '.', X), findall(P, ( member(P, Ps0), \+ sub_atom(P, 0, 11, _, '_GLOBAL__N_') ), Ps), atomic_list_concat(Ps, '::', Sp).
cpp_enum_spelled(scoped(P0, N), Sp) :- atom(N), is_list(P0), forall(member(A, P0), atom(A)), findall(A, ( member(A, P0), \+ sub_atom(A, 0, 11, _, '_GLOBAL__N_') ), P), append(P, [N], Ps), atomic_list_concat(Ps, '::', Sp).
cpp_enum_respell(SA0, Sp, SA) :- atomic_list_concat(Ws, ' ', SA0), append(QWs, [QN], Ws), atomic_list_concat(QPs, '::', QN), last(QPs, B),
    atomic_list_concat(SPs, '::', Sp), last(SPs, B), append(QWs, [Sp], Ws1), atomic_list_concat(Ws1, ' ', SA).
%% a data member's type as its class's record holds it, written; a static's, `static', is none of the items' places
cpp_member_raw_type(C, M, T0) :- atom(M), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), memberchk(member(T0, M, _), Ms).
cpp_enum_list_call(G) :- nb_setval('$cpp_enum_list', yes), catch(G, X, ( nb_setval('$cpp_enum_list', no), throw(X) )), nb_setval('$cpp_enum_list', no).
cpp_nullptr_misfit(R) :- ( R = base(_, S), is_list(S), ( ccl_is_integer(R) ; ccl_is_float(R) ; memberchk(bool, S) ; cpp_enum_type(R, _) ) ), \+ R = base(_, [nullptr_t]), !.
cpp_nullptr_words(assigning, TA, incompatible_assign(SA, 'std::nullptr_t')) :- !, ir_type_aka(TA, SA).
cpp_nullptr_words(Site, TA, W) :- memberchk(Site-W, [initializing-init_mismatch(SA, rvalue, 'std::nullptr_t'), returning-return_mismatch(SA, rvalue, 'std::nullptr_t'), member_init-member_init_mismatch(SA, rvalue, 'std::nullptr_t'), element-elem_mismatch(SA, rvalue, 'std::nullptr_t'), new_value-new_mismatch(SA, rvalue, 'std::nullptr_t')]), !, ir_type_aka(TA, SA).
%% ... the words: an lvalue's address that would be the place's type is named, `; take the address with &', as clang++ does
cpp_int_ptr_term(Site, K, Dir, TA, B, TB, W) :- \+ atom(TB), catch(ir_sugar(B, S), _, fail), S \== TB, !, cpp_int_ptr_term(Site, K, Dir, TA, B, S, W).   % the type that clang gives a size, a difference, an arithmetic operator's value (1.6.214, ir_sugar/2)
cpp_int_ptr_term(Site, K, Dir, TA, B, TB, W) :- \+ atom(TB), cpp_src_type(B, TB1), TB1 \== TB, !, cpp_int_ptr_term(Site, K, Dir, TA, B, TB1, W).   % ... the source's type, and an assignment's place's, as their declarations write them (1.6.214)
cpp_int_ptr_term(assigning, K, Dir, TA, B, TB, W) :- nb_current('$cpp_assign_to', A), cpp_src_type(A, TA1), TA1 \== TA, !, cpp_int_ptr_term(assigning, K, Dir, TA1, B, TB, W).
cpp_int_ptr_term(initializing, K, Dir, TA, B, TB, W) :- nb_current('$cpp_init_var', N), N \== none, cpp_src_var_type(N, TA, TA1), !, nb_setval('$cpp_init_var', none), cpp_int_ptr_term(initializing, K, Dir, TA1, B, TB, W).   % ... a variable by its class's own typedef, `Q a = r;' in a member
cpp_int_ptr_term(returning, K, Dir, TA, B, TB, W) :- cpp_fsig_now(fsig(_, C, _, R0, _, _, _, _)), nonvar(R0), cpp_src_unref(R0, R), cpp_src_walk(R, C, TA1, [_|_]), TA1 \== TA, catch(( ccl_type_canon(TA, K1), ccl_type_canon(TA1, K2) ), _, fail), K1 == K2, !, cpp_int_ptr_term(returning, K, Dir, TA1, B, TB, W).   % ... and a function's result
cpp_int_ptr_term(Site, fntype(D), _, TA, B, TB, fn_mismatch(Site, SA, Cat, SB, DW)) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), ( ( B \== this, B \== id(this), cpp_lvalue(B) ; cpp_string_literal(B, _) ) -> Cat = lvalue ; Cat = rvalue ), cpp_fntype_words(D, DW).   % `...: type mismatch at 1st parameter ('int' vs 'double')' (1.6.73)
cpp_int_ptr_term(Site, nx, _, TA, B, TB, nx_mismatch(Site, SA, Cat, SB)) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), ( ( B \== this, B \== id(this), cpp_lvalue(B) ; cpp_string_literal(B, _) ) -> Cat = lvalue ; Cat = rvalue ).   % `...: different exception specifications' (1.6.66)
cpp_int_ptr_term(assigning, voidfn, _, TA, _, TB, assign_void_fn(SA, SB)) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB).   % `assigning to 'void (*)()' from 'void *' converts between void pointer and function pointer' (1.6.66)
cpp_int_ptr_term(assigning, ptr, _, TA, _, TB, incompatible_assign(SA, SB)) :- TB = base(_, [E]), compound(E), arg(1, E, N), atom(N), ccl_scoped_enum(N), !, ir_type_aka(TA, SA), ir_type_aka(TB, SB).   % a scoped enumeration's value is no integer (1.6.214): `assigning to 'int *' from incompatible type 'F''
cpp_int_ptr_term(assigning, ptr, Dir, TA, B, TB, W) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), cpp_fix_hinted(B, TB, TA, int_conversion(Dir, assigning, SB, SA), W).
cpp_int_ptr_term(assigning, other, _, TA, _, TB, incompatible_assign(SA, SB)) :- !, ir_type_aka(TA, SA), ( cpp_anon_enum_source(SB0) -> SB = SB0 ; ir_type_aka(TB, SB) ).
cpp_int_ptr_term(assigning, K, _, TA, _, TB, incompatible_assign(SA, SB)) :- ( K == quals ; K == ptrptr ), ccl_resolve_type(TB, arr(_, _)), !, ir_type_aka(TA, SA), ir_type_aka(TB, SB).   % an array's (1.6.214): `from incompatible type 'const int[2]''
cpp_int_ptr_term(assigning, ptrptr, _, TA, B, TB, W) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB), cpp_fix_hinted(B, TB, TA, incompatible_ptr_assign(SA, SB), W).   % `incompatible pointer types assigning to 'int *' from 'char *'' (1.6.28)
cpp_int_ptr_term(assigning, quals, _, TA, _, TB, assign_discards(SA, SB)) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB).   % `assigning to 'int *' from 'const int *' discards qualifiers' (1.6.64)
cpp_int_ptr_term(assigning, nested, _, TA, _, TB, assign_nested_discards(SA, SB)) :- !, ir_type_aka(TA, SA), ir_type_aka(TB, SB).   % `... from 'int **' discards qualifiers in nested pointer types' (1.6.64)
cpp_int_ptr_term(Site, _, _, TA, B, TB, W) :- memberchk(Site-W, [initializing-init_mismatch(SA, Cat, SB), returning-return_mismatch(SA, Cat, SB), member_init-member_init_mismatch(SA, Cat, SB), element-elem_mismatch(SA, Cat, SB), value-value_mismatch(SA, Cat, SB), new_value-new_mismatch(SA, Cat, SB)]), !, ir_type_aka(TA, SA), ( cpp_anon_enum_source(SB0) -> SB = SB0, Cat = rvalue ; cpp_src_type_text(B, TB, SB), ( ( B \== this, B \== id(this), cpp_lvalue(B) ; cpp_string_literal(B, _) ) -> Cat = lvalue ; Cat = rvalue ) ).   % a return's object, clang++'s `cannot initialize return object of type' (1.6.25)
%% ... an assignment's words with the fix that clang++ names (1.6.214, ir_fix_hint/4)
cpp_fix_hinted(B, TB, TA, W0, W) :- ir_fix_hint(B, TB, TA, H), ( H == none -> W = W0 ; W = hinted(W0, H) ).
%% ... AN ENUMERATOR OF AN ENUMERATION OF NO NAME BY ITS KEY'S PLACE (1.6.159; clang++'s `(unnamed enum at F:L:C)'): `E e = N::A;' of
%% `namespace N { enum { A, B }; }' is `... with an rvalue of type 'N::(unnamed enum at c23a.cpp:2:3)'', where the words said
%% `'int'' -- the desugaring folds the enumerator to its value, and the value's form as written ('$cpp_enum_raw') names it. The
%% place is the `enum' whose braces hold the name in the file's tokens, one that no typedef names (ir_anon_enum_loc/3); a name
%% written bare is the file scope's enumeration's alone
cpp_anon_enum_source(W) :- nb_current('$cpp_enum_raw', R0), R0 \== none, cpp_enum_raw_bare(R0, R),
    (   R = scoped(P, A), is_list(P), P \== [], forall(member(X, P), atom(X)), atom(A) -> ir_anon_enum_loc(A, _, Loc), atomic_list_concat(P, '::', PS), atomic_list_concat([PS, '::(unnamed enum at ', Loc, ')'], W)
    ;   R = id(A0), atom(A0), cpp_enum_bare_name(A0, A), ( catch(( ir_anon_enum_loc(A, 0, Loc) -> Ps = [] ; ir_anon_enum_scoped(A, Ps, Loc) ), _, fail) -> append(Ps, [''], Ps1), atomic_list_concat(Ps1, '::', PS1), atomic_list_concat([PS1, '(unnamed enum at ', Loc, ')'], W) ; ir_anon_enum_text(id(A), none, W) ) ).   % ... a bare one by the scopes that hold its enumeration (1.6.196)
%% a name that the desugaring keyed by an unnamed namespace or by its block, as the program wrote it
cpp_enum_bare_name(A0, A) :- atomic_list_concat(Ps, '.', A0), ( Ps = [A, L|_], sub_atom(L, 0, 6, _, local_) -> true ; append(_, [P, A], Ps), sub_atom(P, 0, 11, _, '_GLOBAL__N_') -> true ; A = A0 ).
%% an enumerator's enumeration by its scope, its canonical type (1.6.196): `'N::T'' of a typedef's, `'(anonymous namespace)::K''
cpp_src_type_text(B, TB, S) :- TB = base([], [typedef(T)]), atom(T), ( B == int(0) -> true ; B = cast(TC, int(_)), TC == TB ), nb_current('$cpp_enum_raw', R0), R0 \== none, cpp_enum_raw_bare(R0, R), ( R = id(_) ; R = scoped(_, _) ),
    catch(ccl_resolve_type(TB, base(_, [X])), _, fail), compound(X), functor(X, F, 2), memberchk(F, [enum, enum_class]), ir_enum_scoped_text(T, S0), ( S0 == T, X = enum(anon, _), cpp_enum_raw_bare(R0, id(A0)), cpp_enum_bare_name(A0, A), catch(ir_anon_enum_scoped(typedef, A, Ps, _), _, fail) -> append(Ps, [T], Ps1), atomic_list_concat(Ps1, '::', S) ; S = S0 ), !, ( once(sub_atom(S, _, _, _, '::')), nb_current('$cpp_line', L), integer(L) -> assertz('$cpp_canon_at'(S, L)) ; true ).   % (its scopes stand in its own namespace too, dr_ns_shown/4)
cpp_src_type_text(_, TB, S) :- ir_type_aka(TB, S).
%% ... a string literal's type is its array's, `const char[4]', where the inference answers the pointer it becomes
cpp_int_ptr_source_type(B, T) :- nonvar(B), cpp_string_literal(B, T), !.   % ... `const char16_t[2]' of a wide one's (1.6.214)
cpp_int_ptr_source_type(id(N), ptr([], T)) :- atom(N), catch(ccl_arr_param(N), _, fail), catch(ccl_type_of(id(N), T0), _, fail), ccl_resolve_type(T0, arr(_, T)), !.   % a parameter declared as an array is a pointer ([dcl.fct]/5; 1.6.214)
cpp_int_ptr_source_type(B, T) :- catch(cpp_exact_type(B, T), _, fail).   % a member of a const object is const (1.6.214): `int *q = &r.z;' over a `const C &r' built
%% ... two pointees of one shape and one type, their qualifiers aside: a nested level's qualifiers that the target drops or
%% adds with no const before it (1.6.64), clang++'s `discards qualifiers in nested pointer types' where it assigns
cpp_similar_pointees(P, A) :- ( P = ptr(_, P1), A = ptr(_, A1) -> once(ccl_resolve_type(P1, RP)), once(ccl_resolve_type(A1, RA)), cpp_similar_pointees(RP, RA) ; P = base(_, SP), A = base(_, SA), SP =@= SA ).
cpp_plain_int_type(R) :- R = base(_, S), ccl_is_integer(R), \+ memberchk(bool, S), \+ memberchk('_Bool', S), \+ ( member(X, S), compound(X), functor(X, enum, _) ).
cpp_null_literal(E) :- compound(E), E =.. [F, V], memberchk(F, [int, long, llong, uint, ulong, ullong]), V == 0, !.
cpp_null_literal(cast(base(_, S), X)) :- is_list(S), memberchk(long, S), compound(X), X =.. [F, V], memberchk(F, [long, ulong]), V == 0.   % `0LL', `0ULL': the reader's cast of a long literal (1.6.26: `int *p = 0LL;' was refused); a written `(long long)0' casts an int, and is no literal
%% ... and a sum or a difference of two pointers for a pointer is the reader's guess of a type (1.6.26): libc++ 22's `auto
%% __diff = __r.ptr - std::to_address(__first); return __first + __diff;' (autoptrdiff.cpp), whose `__diff' the reader
%% types as the pointer, since the call's `auto' result is not known where it reads -- the AST keeps no `auto', and 1.6.24
%% refused the declaration, `cannot initialize a variable of type 'char *' with an rvalue of type 'long''. A pointer that
%% a written difference initializes, `char *d = l - f;', which clang++ refuses, builds so, as it did before 1.6.24
cpp_ptr_sum_guess(bin(Op, X, Y)) :- memberchk(Op, [+, -]), catch(ccl_type_of(X, TX), _, fail), catch(ccl_type_of(Y, TY), _, fail), ccl_is_pointer(TX), ccl_is_pointer(TY), \+ ( Op == '-', nb_getval('$cpp_in_lib', no), cpp_sure_operand(X), cpp_sure_operand(Y) ).   % ... but one of two operands whose types are the program's words (1.6.214): `int *p = a - b;' built
cpp_this_rooted(id(this)) :- !.
cpp_this_rooted(E) :- ( E = member(X, _) ; E = arrow(X, _) ; E = index(X, _) ; E = deref(X) ; E = addr(X) ), !, cpp_this_rooted(X).
%% ... a static data member by its bare or its class's name is its object
cpp_operand_named(Ctx, X, X1) :- ( X = scoped(_, _) -> true ; X = id(N), atom(N), \+ cpp_local(N), ( atom(Ctx), Ctx \== none, catch(cpp_static_member(Ctx, N, _), _, fail) -> true ; \+ catch(ccl_declared(N, _), _, fail) ) ), !, cpp_unevaluated(cpp_expr(Ctx, X, X1)).   % (a class's own static hides the file's object of the name, 1.6.294)
cpp_operand_named(_, X, X).
cpp_scalar_prvalue_call(compound_lit(T0, _), T) :- nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T0, T), _, fail), ( T = ptr(_, _) ; ccl_is_arith(T) ), !.   % a compound literal's (1.6.214): `++(int){ 3 }' built
cpp_scalar_prvalue_call(call(id(F), _), T) :- atom(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), \+ R = ref(_, _), \+ R = rref(_, _),
    catch(ccl_resolve_type(R, T), _, fail), ( T = ptr(_, _) ; ccl_is_arith(T) ), !.
%% A CONSTEXPR OBJECT OF THE FUNCTION A CLOSURE OR A LOCAL CLASS IS MADE IN (0.258): its note is in the walk's constants
%% (cpp_note_local_agg/3, '$cpp_encl_consts'), and a scalar read through its name, which is neither a local nor a capture
%% there, is the value -- `[] { return p.x; }' over `constexpr P p(5, 6);' named p, undeclared in the body's function
%% ... AT ANY DEPTH, AN ELEMENT'S, A POINTER'S AND A REFERENCE'S TOO (1.6.219; [basic.def.odr]/5): `[] { return a[1]; }' over `constexpr int a[2]', `*q', `ps[1].a[0]'
%% and `struct L { int v = lr; }' over a constexpr reference were `use of undeclared identifier', valid programs: T the type of the part and V its value
cpp_encl_path(Ctx, X, T, V) :- cpp_lconsts_now(LC), LC \== [], cpp_encl_root(X, P), \+ cpp_local(P), memberchk('$lagg'(P)-agg(RT, Init), LC), \+ cpp_ctx_names(Ctx, P), cpp_encl_value(X, Ctx, Init-RT, V), cpp_in_frame(( ccl_declare(P, RT), ccl_type_of(X, T0) )), T0 \== unknown, ccl_unref(T0, T).
cpp_encl_root(id(P), P) :- !, atom(P).
cpp_encl_root(X, P) :- compound(X), ( X = member(Y, F), atom(F) ; X = arrow(Y, F), atom(F) ; X = index(Y, _) ; X = deref(Y) ), !, cpp_encl_root(Y, P).
cpp_encl_value(id(_), _, Init-T, V) :- catch(cpp_agg_value(T, Init, V0), _, fail), ( cpp_eval_ref_type(T) -> cpp_eval_load(V0, V) ; V = V0 ).
cpp_encl_value(member(Y, F), Ctx, R, V) :- cpp_encl_value(Y, Ctx, R, obj(Ps)), memberchk(F-V, Ps).
cpp_encl_value(arrow(Y, F), Ctx, R, V) :- cpp_encl_value(Y, Ctx, R, A), cpp_eval_load(A, obj(Ps)), memberchk(F-V, Ps).
cpp_encl_value(deref(Y), Ctx, R, V) :- cpp_encl_value(Y, Ctx, R, A), cpp_eval_load(A, V).
cpp_encl_value(index(Y, I), Ctx, R, V) :- cpp_encl_value(Y, Ctx, R, W), catch(( cpp_expr(Ctx, I, I1), ccl_const_eval(I1, K) ), error(not_lowered(_), _), fail), integer(K), ( W = arr(Vs) -> nth0(K, Vs, V) ; cpp_eval_padd(W, K, A), cpp_eval_load(A, V) ).
%% ... the value's term: a scalar's of its type, an address, never a whole object's, which is an odr-use of its name
cpp_encl_term(T, V, E) :- cpp_strip_quals(T, _, T1), ( cpp_eval_scalar(V) -> ( catch(ccl_resolve_type(T1, base(_, [int])), _, fail) -> E = int(V) ; E = cast(T1, int(V)) ) ; ( V = flt(_, _) ; V = ptr(_, _) ), cpp_eval_init_term(V, E) ).
cpp_ctx_names(self(C, _), P) :- !, cpp_data_member(C, P, []).
cpp_ctx_names(C, P) :- C \== none, atom(C), cpp_data_member(C, P, _).
%% TWO POINTERS TO A CLASS AND ITS BASE COMPARED IN THE COMPOSITE POINTER TYPE (0.258; [expr.eq]/3, [expr.rel]/3): the derived one
%% converted to the base's pointer first, as a cast converts it (ir_convert/6 adds a later base's offset) -- `pb == &d' over the
%% second base of `struct D : A, B' compared the B sub-object's address with the object's and was false where it is true
cpp_ptr_composite(Op, A, B, A2, B2) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), cpp_class_ptr_of(A, CA), cpp_class_ptr_of(B, CB), CA \== CB,
    ( cpp_derives(CA, CB) -> cpp_composite_cast(CA, CB, A, B, A2), B2 = B ; cpp_derives(CB, CA) -> cpp_composite_cast(CB, CA, B, A, B2), A2 = A ), !.
cpp_ptr_composite(_, A, B, A, B).
%% ... a base that is not public, or one of several, by a static_cast, whose access the lowering asks (1.6.214)
cpp_composite_cast(D, C, A, B, ccast(static, ptr([], base(Q, [typedef(C)])), A)) :- cpp_slice_asked(D, C, A, _), catch(( cpp_arg_type(B, BT0), ccl_unref(BT0, BT), ccl_resolve_type(BT, ptr(_, P0)), ccl_resolve_type(P0, base(Q, _)) ), _, fail), !.
cpp_composite_cast(_, C, A, _, cast(ptr([], base([const], [typedef(C)])), A)).
%% C++'S BUILT-IN OPERATORS OVER A POINTER TAKE THE PAIRS THAT C++ TAKES (1.6.68; [expr.add]/1-2, [expr.eq]/2-3, [expr.rel]/2,
%% [conv.ptr]/1): two pointers added, a pointer less one to an incompatible type, a pointer compared with an integer that is
%% no null pointer constant -- `false' and a character among them --, an ordered comparison with zero, two pointers to distinct
%% types compared, and a pointer to void or to a function in arithmetic, built over the operands' bits, as 1.6.28's rule left
%% them to C (ir_binary_operands/7); they are clang++'s `invalid operands to binary expression ('int *' and 'int *')', `'int *'
%% and 'long *' are not pointers to compatible types', `comparison between pointer and integer ('int *' and 'int')', `ordered
%% comparison between pointer and zero', `comparison of distinct pointer types ('int *' and 'long *')', `arithmetic on a pointer
%% to void', `arithmetic on pointers to void' and `arithmetic on a pointer to the function type 'int ()''. ASKED OF THE TYPES
%% THAT THE PROGRAM WROTE (cpp_sure_operand/1): a literal, a name not declared `auto' (cpp_note_auto_local/1), its address, an
%% element, a member and a cast; the reader's guess of an `auto' difference is a pointer, libc++ 22's `__to_buffer' adds one
%% to a pointer (autoptrdiff.cpp); a call's type is asked since 1.6.69 where the program wrote its result. A class's or a related class's pointers, a pointer to void
%% and to a qualified type compared, and C's text in a C++ program, keep their roads (cpp_cxx_strict/0)
%% ... a function's name is no pointer there, `g += 1' (1.6.196): `invalid operands to binary expression ('int ()' and 'int')'
cpp_fn_compound(A, B) :- nb_getval('$cpp_in_lib', no), A = deref(_), cpp_void_place(A, S, V), !, ( cpp_src_words(cpp_arg_words(B, TB)) -> true ; TB = '' ), cpp_refuse_stmt(both(fault(['indirection not permitted on operand of type \'', S, '\'']), binary_operands(V, TB))).   % `*v += 1' (1.6.214)
cpp_fn_compound(A, B) :- ( cpp_cxx_strict, catch(ccl_type_of(A, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), cpp_plain_operand_text(A, TA, _), cpp_plain_operand_text(B, TB, _) -> cpp_refuse_stmt(binary_operands(TA, TB)) ; true ).
%% ... WHAT A COMPOUND ASSIGNMENT GIVES BACK TO ITS PLACE (1.6.218; [expr.assign]/6): an integer beside a pointer, `k += "a"', whose sum is a pointer, an unscoped enumeration, `e += 1', whose value is an int,
%% and nullptr, each built
cpp_compound_back(Op, A, B) :- ( nb_getval('$cpp_in_lib', no), cpp_cxx_strict, catch(cpp_compound_word(Op, A, B, W), _, fail) -> cpp_refuse_stmt(W) ; true ).
cpp_compound_word(_, A, B, binary_operands(TA, 'std::nullptr_t')) :- B == nullptr, !, cpp_compound_type(A, R, T), ccl_is_arith(R), ir_type_aka(T, TA).
cpp_compound_word('+=', A, B, W) :- cpp_compound_type(A, R, T), ( ccl_is_integer(R), \+ ir_bool_type(R) ; cpp_enum_type(R) ), cpp_ptr_kind(B, ptr(_), TB0), !, ir_type_aka(T, TA), ( cpp_string_literal(B, _) -> TB = 'const char *' ; TB = TB0 ), cpp_compound_type(B, _, BT0), ir_decayed(BT0, BT),
    cpp_fix_hinted(B, BT, T, fault(['incompatible pointer to integer conversion assigning to \'', TA, '\' from \'', TB, '\'']), W).
cpp_compound_word(_, A, B, fault(['assigning to \'', TA, '\' from incompatible type \'', TB, '\''])) :- cpp_compound_type(A, R, T), cpp_enum_type(R), cpp_compound_type(B, RB, _), ( ccl_is_arith(RB) ; cpp_enum_type(RB) ),
    ( cpp_enum_type(RB) -> TB0 = base([], [int]) ; ccl_is_float(RB) -> TB0 = RB ; ccl_promote(RB, TB0) ), ir_type_aka(TB0, TB), ( cpp_src_words(ir_rc_src(A, TA)) -> true ; ir_type_aka(T, TA) ).
cpp_compound_type(X, R, T) :- catch(ccl_type_of(X, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, R).
%% AN OVERLOAD SET'S NAME, OR A FUNCTION TEMPLATE'S, UNDER A BUILT-IN OPERATOR AND AS A CONDITIONAL'S ARM HAS NO TARGET ([over.over]/1; 1.6.214): `g + 1', `1 + h'
%% had the words of its first function's pointer, and `p = c ? g : g;' built. An operand of a class or an enumeration keeps the operators that take the set,
%% `cout << endl'
cpp_set_operands(A, B) :- ( cpp_cxx_strict, member(X-Y, [A-B, B-A]), cpp_overload_marker(X), ( cpp_overload_marker(Y) -> true ; cpp_set_beside(Y) ), cpp_set_named(X, F), cpp_set_unresolved(F, W) -> cpp_refuse_stmt(W) ; true ).
cpp_set_beside(Y) :- catch(ccl_type_of(Y, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, T), _, fail), ( T = ptr(_, _) ; T = arr(_, _) ; T = base(_, _), ccl_is_arith(T), \+ cpp_enum_operand(Y) ), !.
cpp_set_arm(A) :- ( compound(A), cpp_cxx_strict, cpp_overload_marker(A), cpp_set_named(A, F), cpp_set_unresolved(F, W) -> cpp_refuse_stmt(W) ; true ).
cpp_set_named(X0, F) :- ( X0 = addr(X) -> true ; X = X0 ), ( X = id(F) ; X = scoped(P, F0), ( cpp_ns_key(P, F0, F) -> true ; F = F0 ) ), !.
%% THE OPERANDS OF A BUILT-IN OPERATOR IN AN UNEVALUATED OPERAND ([temp.deduct]/8, [expr.mul]/2, [expr.add]/1, [expr.shift]/1, [expr.bit.and]/1; 1.6.294): `decltype(std::declval<T>() % std::declval<T>())'
%% of a double and `+' of two pointers held, so that the detection idiom over them was true, A WRONG VALUE WITH NO WORD; an evaluated one is the lowering's to ask
cpp_uneval_operands(Op, A, B) :- ( nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), cpp_uneval_kind(A, KA, TA), cpp_uneval_kind(B, KB, TB), cpp_uneval_bad(Op, KA, KB, A, B) -> cpp_refuse_stmt(binary_operands(TA, TB)) ; true ).
cpp_uneval_compound(Op0, A, B) :- ( nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), atom(Op0), atom_concat(Op, '=', Op0), cpp_uneval_kind(A, KA, TA), cpp_uneval_kind(B, KB, TB), ( KA \== ptr, KB == ptr -> true ; cpp_uneval_bad(Op, KA, KB, A, B) -> true ; KA == ptr, KB == ptr ) -> cpp_refuse_stmt(binary_operands(TA, TB)) ; true ).
cpp_uneval_unary(Op, A) :- ( nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), cpp_uneval_kind(A, K, T), ( K == ptr -> true ; K == fp, Op == '~' ) -> cpp_refuse_stmt(unary_operand(T)) ; true ).
cpp_uneval_index(A, B) :- ( nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), cpp_uneval_kind(A, KA, _), cpp_uneval_kind(B, KB, _), ( KA == ptr, KB == int -> P = A ; KA == int, KB == ptr -> P = B ; P = none ), ( P == none -> true ; cpp_fn_pointer(P) ) -> cpp_refuse_stmt(index_operand) ; true ).   % (1.6.296; [expr.sub]/1): `p[1.5]', `p[q]' and a pointer to a function's
cpp_fn_pointer(P) :- catch(ccl_type_of(P, T0), _, fail), ccl_unref(T0, T1), catch(ccl_resolve_type(T1, ptr(_, T2)), _, fail), catch(ccl_resolve_type(T2, fn(_, _, _)), _, fail), !.
cpp_uneval_kind(X, K, T) :- catch(ccl_type_of(X, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, R), _, fail),
    ( ( R = ptr(_, _) ; R = arr(_, _) ) -> K = ptr ; ccl_is_float(R) -> K = fp ; R = base(_, [S|_]), ( compound(S) -> functor(S, enum, _), K = int ; S == void -> K = void ; S == nullptr_t -> K = null ; ccl_is_integer(R), K = int ) ), catch(ir_type_aka(T1, T), _, fail), !.
cpp_uneval_bad(_, KA, KB, _, _) :- ( KA == void ; KB == void ), !.
cpp_uneval_bad(Op, KA, KB, A, B) :- ( KA == null ; KB == null ), !, \+ ( memberchk(Op, ['==', '!=']), ( KA == null -> K = KB, X = B ; K = KA, X = A ), ( K == ptr ; K == null ; K == int, cpp_uneval_zero(X) ) ).   % a null pointer's (1.6.296; [expr.eq]/2, [expr.rel]/3)
cpp_uneval_bad(Op, KA, KB, _, _) :- memberchk(Op, ['*', '/']), !, ( KA == ptr ; KB == ptr ), !.
cpp_uneval_bad(Op, KA, KB, _, _) :- memberchk(Op, ['%', '&', '|', '^', '<<', '>>']), !, \+ ( KA == int, KB == int ).
cpp_uneval_bad('+', KA, KB, _, _) :- !, ( KA == ptr, KB \== int ; KB == ptr, KA \== int ), !.
cpp_uneval_bad('-', KA, KB, _, _) :- !, ( KA == ptr, KB == fp ; KB == ptr, KA \== ptr ), !.
cpp_uneval_bad(Op, KA, KB, A, B) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '<=>']), ( KA == ptr, KB \== ptr, \+ cpp_uneval_zero(B) ; KB == ptr, KA \== ptr, \+ cpp_uneval_zero(A) ), !.
%% ... a null pointer constant, `0L' and NULL too
cpp_uneval_zero(E) :- nonvar(E), ( E = cast(base(_, _), X) -> cpp_uneval_zero(X) ; E =.. [F, 0], memberchk(F, [int, uint, long, ulong, llong, ullong]) ), !.
cpp_ptr_operands(Op, A, B) :- cpp_memptr_operands(Op, A, B), fail.
cpp_ptr_operands(Op, A, B) :-
    (   memberchk(Op, ['+', '-', '==', '!=', '<', '>', '<=', '>=', '<=>']), cpp_cxx_strict, cpp_sure_operand(A), cpp_sure_operand(B),
        catch(cpp_ptr_pair_word(Op, A, B, W), _, fail), \+ ( ( cpp_enum_operand(A) ; cpp_enum_operand(B) ), catch(cpp_enum_operator_call(Op, A, [B], _), _, fail) )
    ->  ( catch(cpp_src_words(cpp_ptr_pair_word(Op, A, B, W1)), _, fail) -> true ; W1 = W ), cpp_literal_operands(W1, A, B, W2), cpp_refuse_stmt(W2)
    ;   true ).
%% ... AND `nullptr' IN ARITHMETIC, IN A SHIFT, IN A BITWISE OPERATOR, AN ORDERED COMPARISON OF TWO AND A UNARY `-', `+' OR `~' OVER IT
%% ([expr.add]/1, [expr.rel]/2, [expr.unary.op]/7-10; 1.6.74): `nullptr + 1' was the lowering's `not_a_pointer', `nullptr < nullptr'
%% built; clang++'s `invalid operands to binary expression ('std::nullptr_t' and 'int')' and `invalid argument type
%% 'std::nullptr_t' to unary expression'. Its equality with a null pointer constant or a pointer stays
cpp_null_operands(Op, A, B) :- ( ( A == nullptr ; B == nullptr ), \+ nb_current('$cpp_in_lib', yes), \+ cpp_null_overloadable(Op, A, B), cpp_null_op_bad(Op, A, B), cpp_null_side(A, TA), cpp_null_side(B, TB) -> cpp_literal_operands(binary_operands(TA, TB), A, B, W), cpp_refuse_stmt(W) ; true ).
cpp_null_op_bad(Op, _, _) :- memberchk(Op, ['+', '-', '*', '/', '%', '<<', '>>', '&', '|', '^']), !.
cpp_null_op_bad(Op, A, B) :- memberchk(Op, ['<', '>', '<=', '>=']), A == nullptr, B == nullptr, !.
cpp_null_side(X, 'std::nullptr_t') :- X == nullptr, !.
cpp_null_side(X, T) :- catch(ccl_type_of(X, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T1), catch(ir_type_aka(T1, T), _, fail), !.
%% ... AND AN OPERAND OF A CLASS KEEPS THE OVERLOADED OPERATORS, AND ONE OF AN ENUMERATION THE OPERATOR THAT THE PROGRAM DECLARES FOR
%% IT ([over.match.oper]/1-3): `os << nullptr' over libc++'s `operator<<(nullptr_t)' is no built-in operator
cpp_null_overloadable(_, A, B) :- member(X, [A, B]), cpp_null_typed(X, T), cpp_class_of_type(T, _), !.
cpp_null_overloadable(Op, A, B) :- member(X, [A, B]), cpp_null_typed(X, T), cpp_enum_type(T), catch(cpp_enum_operator_call(Op, A, [B], _), _, fail), !.
cpp_null_typed(X, T) :- X \== nullptr, catch(ccl_type_of(X, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T).
cpp_null_unary(A) :- cpp_memptr_text(A, S), !, cpp_refuse_stmt(unary_operand(S)).
cpp_null_unary(A) :- ( A == nullptr, \+ nb_current('$cpp_in_lib', yes) -> cpp_refuse_stmt(unary_operand('std::nullptr_t')) ; true ).
%% ... AND A MEMBER OPERATOR WHOSE PARAMETER FOR `nullptr' IS A SCALAR THAT IS NO POINTER ([over.match.oper]/3, [conv.ptr]/1; 1.6.80):
%% `s + nullptr' over `int operator+(int)' built with a zero; where no free operator takes the call it is clang++'s `invalid
%% operands to binary expression ('S' and 'std::nullptr_t')'
cpp_null_member_check(Op, A, Args, Name) :-
    (   nb_getval('$cpp_in_lib', no), Args = [B], B == nullptr, catch(ccl_declared(Name, fn(_, [_, P|_], _)), _, fail), cpp_param_type_of(P, PT0),
        catch(ccl_resolve_type(PT0, RT0), _, fail), ( ( RT0 = ref(_, X) ; RT0 = rref(_, X) ) -> catch(ccl_resolve_type(X, RT), _, fail) ; RT = RT0 ), cpp_null_scalar(RT), \+ catch(cpp_free_operator_call(Op, A, Args, _), _, fail), cpp_null_side(A, TA)   % a reference to one too
    ->  cpp_refuse_stmt(binary_operands(TA, 'std::nullptr_t'))
    ;   nb_getval('$cpp_in_lib', no), Args = [B], compound(B), cpp_fn_set_src(B), catch(ccl_declared(Name, fn(_, [_, P|_], _)), _, fail), cpp_param_type_of(P, PT0), cpp_set_arg_misfit(PT0, B),   % ... and one for an overload set none of whose functions it takes (1.6.214)
        \+ catch(cpp_free_operator_call(Op, A, Args, _), _, fail), cpp_builtin_op_words(Op, A, Args, W)
    ->  cpp_refuse_stmt(W)
    ;   true ).
%% ... a string literal among them is `'const char[2]'', its array's type (1.6.218)
cpp_literal_operands(binary_operands(TA0, TB0), A, B, binary_operands(TA, TB)) :- !, cpp_literal_operand(A, TA0, TA), cpp_literal_operand(B, TB0, TB).
cpp_literal_operands(W, _, _, W).
cpp_literal_operand(X, T0, T) :- ( cpp_string_literal(X, LT), ir_type_aka(LT, T1), atom(T1) -> T = T1 ; T = T0 ).
cpp_ptr_pair_word(_, A, B, _) :- ( cpp_fn_set_src(A) ; cpp_fn_set_src(B) ), !, fail.   % an overload set's name, whose words are the lowering's (1.6.214, cpp_set_bare/2)
cpp_ptr_pair_word(Op, A, B, W) :- cpp_ptr_kind(A, KA, TA), cpp_ptr_kind(B, KB, TB), ( KA = ptr(_) ; KB = ptr(_) ), !, cpp_ptr_pair_word_(Op, KA, KB, A, B, TA, TB, W0),
    ( W0 = binary_operands(_, _) -> cpp_ptr_arr_text(A, TA, TA1), cpp_ptr_arr_text(B, TB, TB1), W = binary_operands(TA1, TB1) ; W = W0 ).
%% ... an operand's array is named as one, `'int[3]' and 'double'' (1.6.214; clang's InvalidOperands), a parameter's as its pointer
cpp_ptr_arr_text(X, T0, T) :- ( \+ ( X = id(N), atom(N), ccl_arr_param(N) ), catch(( ccl_type_of(X, X0), X0 \== unknown, ccl_unref(X0, X1), ccl_resolve_type(X1, arr(_, _)), ir_type_aka(X1, T1) ), _, fail) -> T = T1 ; T = T0 ).
cpp_ptr_pair_word_('+', ptr(_), ptr(_), _, _, TA, TB, binary_operands(TA, TB)) :- !.
cpp_ptr_pair_word_(Op, ptr(PA), K, _, _, _, _, W) :- memberchk(Op, ['+', '-']), memberchk(K, [int, enum]), cpp_ptr_arith_word(PA, W), !.
cpp_ptr_pair_word_('+', K, ptr(PB), _, _, _, _, W) :- memberchk(K, [int, enum]), cpp_ptr_arith_word(PB, W), !.
cpp_ptr_pair_word_(_, ptr(_), fp, _, _, TA, TB, binary_operands(TA, TB)) :- !.   % a floating value beside a pointer, before the site's own words (1.6.214): `return q + 1.5;'
cpp_ptr_pair_word_(Op, fp, ptr(_), _, _, TA, TB, binary_operands(TA, TB)) :- Op \== '-', !.
cpp_ptr_pair_word_(Op, ptr(_), null, _, _, TA, TB, binary_operands(TA, TB)) :- memberchk(Op, ['+', '-']), !.
cpp_ptr_pair_word_('+', null, ptr(_), _, _, TA, TB, binary_operands(TA, TB)) :- !.
cpp_ptr_pair_word_('-', ptr(void), ptr(void), _, _, _, _, void_ptrs_arith) :- !.
cpp_ptr_pair_word_('-', ptr(obj(RA)), ptr(obj(RB)), _, _, TA, TB, incompatible_pointers(TA, TB)) :- cpp_ptr_targets_differ(RA, RB), !.
cpp_ptr_pair_word_(Op, KA, KB, A, B, TA, TB, W) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '<=>']), cpp_ptr_cmp_word(Op, KA, KB, A, B, TA, TB, W), !.
cpp_ptr_arith_word(void, void_ptr_arith).
cpp_ptr_arith_word(fn(F), fn_ptr_arith(F)).
cpp_ptr_cmp_word(Op, ptr(_), K, A, B, TA0, TB0, W) :- memberchk(K, [int, enum]), !, cpp_cmp_unqual(A, TA0, TA), cpp_cmp_unqual(B, TB0, TB), cpp_ptr_int_word(Op, B, TA, TB, W).
cpp_ptr_cmp_word(Op, K, ptr(_), A, B, TA0, TB0, W) :- memberchk(K, [int, enum]), !, cpp_cmp_unqual(A, TA0, TA), cpp_cmp_unqual(B, TB0, TB), cpp_ptr_int_word(Op, A, TA, TB, W).
cpp_ptr_cmp_word(_, ptr(_), fp, _, _, TA, TB, binary_operands(TA, TB)) :- !.
cpp_ptr_cmp_word(_, fp, ptr(_), _, _, TA, TB, binary_operands(TA, TB)) :- !.
cpp_ptr_cmp_word(_, ptr(obj(RA)), ptr(obj(RB)), _, _, TA, TB, distinct_ptr_compare(TA, TB)) :- cpp_ptr_targets_differ(RA, RB), !.
%% ... two pointers to functions of two types, another calling convention among them, and one beside a pointer to an object or to void (1.6.214)
cpp_ptr_cmp_word(_, ptr(fn(_)), ptr(fn(_)), A, B, TA, TB, distinct_ptr_compare(TA, TB)) :- \+ cpp_fn_set_src(A), \+ cpp_fn_set_src(B), cpp_fn_operand(A, RA, PA, VA), cpp_fn_operand(B, RB, PB, VB), cpp_fntype_detail(RA, PA, VA, RB, PB, VB, _), !.
cpp_ptr_cmp_word(Op, ptr(KA), ptr(KB), A, B, TA, TB, distinct_ptr_compare(TA, TB)) :- \+ ( memberchk(Op, ['==', '!=']), ( KA == void ; KB == void ) ), ( KA = fn(_), \+ KB = fn(_), \+ cpp_fn_set_src(A) ; KB = fn(_), \+ KA = fn(_), \+ cpp_fn_set_src(B) ), !.
cpp_fn_operand(X, R, Ps, V) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), catch(once(ccl_resolve_type(T, T1)), _, fail), ( T1 = ptr(_, P) -> catch(once(ccl_resolve_type(P, F)), _, fail) ; F = T1 ), F = fn(R, Ps, V).
%% ... a compared operand's value has no qualifier of its object's, `'char' and 'const char *'' of `*s == "a"' over a `const char *s' (1.6.214)
cpp_cmp_unqual(X, T0, T) :- ( catch(( ccl_type_of(X, Y0), Y0 \== unknown, ccl_unref(Y0, Y), ccl_resolve_type(Y, R), \+ R = arr(_, _), \+ R = fn(_, _, _), ir_unqual(Y, U), U \== Y, ir_type_aka(U, T1), atom(T1) ), _, fail) -> T = T1 ; T = T0 ).
cpp_ptr_int_word(Op, X, TA, TB, W) :- ( cpp_null_literal(X) -> memberchk(Op, ['<', '>', '<=', '>=']), W = ptr_zero_order(TA, TB) ; W = ptr_int_compare(TA, TB) ).
%% an operand's kind by its type: a pointer by what it points to (an array is its element's pointer, a function its own), an
%% integer, an unscoped enumeration, a floating value, nullptr; and its type as clang++ spells it
cpp_ptr_kind(X, K, Text) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, R), _, fail),
    (   R = ptr(_, P) -> cpp_ptr_target_kind(P, PK), K = ptr(PK), T1 = T
    ;   R = arr(_, E) -> cpp_ptr_target_kind(E, PK), K = ptr(PK), T1 = ptr([], E)
    ;   R = fn(_, _, _) -> K = ptr(fn(FT)), catch(ir_type_text(T, FT), _, fail), T1 = ptr([], T)
    ;   R = base(_, [nullptr_t]) -> K = null, T1 = base([], [typedef('std::nullptr_t')])   % clang++ spells it `std::nullptr_t'
    ;   ccl_is_float(R) -> K = fp, T1 = T
    ;   R = base(_, [enum(_, _)]) -> K = enum, T1 = T
    ;   R = base(_, [enum_class(_, _)]) -> fail
    ;   ccl_is_integer(R) -> K = int, T1 = T ),
    ( T1 == T, cpp_src_asked(X, T2) -> true ; T2 = T1 ), catch(ir_type_aka(T2, Text), _, fail), atom(Text), !.   % a typedef's name with its (aka ...), as clang++ says it (1.6.69)
cpp_ptr_target_kind(P, K) :- catch(ccl_resolve_type(P, R), _, fail), ( R = base(_, [void]) -> K = void ; R = fn(_, _, _) -> catch(ir_type_text(P, F), _, fail), K = fn(F) ; K = obj(R) ).
%% two targets that no conversion of C++'s brings together: unqualified, neither a pointer (a qualification conversion of a
%% deeper level is the composite type's), and two classes neither of which derives from the other
cpp_ptr_targets_differ(RA, RB) :- \+ RA = ptr(_, _), \+ RB = ptr(_, _), cpp_unqual_type(RA, UA), cpp_unqual_type(RB, UB), \+ ck_same_type(UA, UB),
    \+ ( cpp_class_of_type(RA, CA), cpp_class_of_type(RB, CB), ( cpp_derives(CA, CB) ; cpp_derives(CB, CA) ) ).
cpp_unqual_type(base(_, S), base([], S)) :- !.
cpp_unqual_type(T, T).
cpp_enum_operand(X) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, base(_, [enum(_, _)])), _, fail).
%% an operand whose type is the program's own words
cpp_sure_operand(X) :- X =.. [F, _], memberchk(F, [int, uint, long, ulong, chr, float, bool, str, sizeof, sizeof_type, alignof_expr, alignof_type]), !.
cpp_sure_operand(nullptr) :- !.
cpp_sure_operand(id(N)) :- !, atom(N), \+ cpp_auto_unsure(N), ( N == this -> true ; catch(ccl_declared(N, _), _, fail) -> true ; ccl_en_find(N, _) ).   % an enumerator's type is its enumeration's
cpp_sure_operand(cast(_, _)) :- !.
cpp_sure_operand(scoped(Path, N)) :- !, atom(N), is_list(Path), \+ memberchk(nonclass(_), Path), \+ catch(cpp_scope_class(Path, _), _, fail),   % a namespace's object by its qualified name, which the desugaring keeps (1.6.69)
    \+ cpp_auto_unsure(N), catch(ccl_type_of(scoped(Path, N), T), _, fail), T \== unknown.
cpp_sure_operand(call(id(N), _)) :- !, cpp_sure_callee(N).   % ... A CALL'S, A CONDITIONAL'S AND AN OPERATOR'S OF SURE OPERANDS (1.6.69)
cpp_sure_operand(cond(_, A, B)) :- !, cpp_sure_operand(A), cpp_sure_operand(B).
cpp_sure_operand(bin(Op, A, B)) :- memberchk(Op, ['+', '-', '*', '/', '%', '<<', '>>', '&', '|', '^']), !, cpp_sure_operand(A), cpp_sure_operand(B).
cpp_sure_operand(assign(_, A, _)) :- !, cpp_sure_operand(A).   % ... AN ASSIGNMENT'S VALUE, its left operand's, AND A COMMA'S, its right operand's (1.6.71; [expr.ass]/1, [expr.comma]/1)
cpp_sure_operand(comma(_, B)) :- !, cpp_sure_operand(B).
cpp_sure_operand(X) :- X =.. [F, Y], memberchk(F, [neg, pos, bitnot]), !, cpp_sure_operand(Y).
cpp_sure_operand(ccast(_, _, _)) :- !.
cpp_sure_operand(X) :- X =.. [F, Y|_], memberchk(F, [addr, deref, index, member, arrow]), !, cpp_sure_operand(Y).
cpp_note_auto_local(N, K) :- ( atom(N), nb_getval('$cpp_in_lib', no) -> ( nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), asserta('$cpp_autov'(N, L, K)) ; true ).
%% ... the last `auto' declaration of the name at or before the statement's line, the reader's and the desugaring's, is no sure one (1.6.196)
cpp_auto_unsure(N) :- findall(L-K, ( nb_current('$ccl_auto_names', AL), member(N-L-K, AL) ; catch('$cpp_autov'(N, L, K), _, fail) ), LKs), memberchk(_-unsure, LKs), !.
%% ... AND A LIBRARY FUNCTION TEMPLATE'S INSTANCE THAT THE PROGRAM'S CODE CALLS (1.6.157; [expr.add]/2): its result is the substitution's,
%% a pointer to the instance's argument, so `p - std::to_address(q)' over an `int *p' and a `long *q' is clang++'s `'int *' and 'long *'
%% are not pointers to compatible types', where it built over the operands' bits. An instance whose result is a pointer, made in the
%% program's code; a library's own body keeps its road (cpp_cxx_strict/0)
cpp_lib_sure_instance(N) :- nb_getval('$cpp_in_lib', no), sub_atom(N, _, _, _, '.'), catch(ccl_declared(N, T), _, fail), catch(ccl_resolve_type(T, fn(Ret, _, _)), _, fail),
    catch(ccl_resolve_type(Ret, ptr(_, _)), _, fail), !.   % an instance's name, `to_address.c1.long'
%% a callee whose result the program wrote: a function or a pointer to one that the program declares, a C header's function,
%% no name that `auto' declares and no library's template or member, whose result a substitution gives (1.6.69)
cpp_sure_callee(N) :- atom(N), \+ cpp_auto_unsure(N),
    ( cpp_header_c_name(N) -> true ; catch('$cpp_ita'(_, _, N), _, fail) -> true ; \+ cpp_library_function(N) -> true ; cpp_lib_sure_instance(N) ), catch(ccl_declared(N, T), _, fail), catch(ccl_resolve_type(T, R), _, fail),   % ... THE PROGRAM'S OWN FUNCTION BY ITS ITANIUM SYMBOL (1.6.146): declared as the library's (cpp_use_mangled/3), its calls' operands were asked nothing
    ( R = fn(Ret, _, _) -> true ; R = ptr(_, P), catch(ccl_resolve_type(P, fn(Ret, _, _)), _, fail) ), Ret \== unknown, \+ ccl_dependent_type(Ret), !.
%% ... A STEP OF A POINTER TO VOID OR TO A FUNCTION (1.6.69; [expr.pre.incr]/1, [expr.post.incr]/1): `vp++' and `++fp' are
%% clang++'s `arithmetic on a pointer to void' and `arithmetic on a pointer to the function type 'int ()'', where they built
%% A STEP OF A BOOL (1.6.76; [expr.pre.incr]/1, [expr.post.incr]/1): `--' never, clang++'s `cannot decrement expression of
%% type bool'; `++' not from C++17, the lowest level taken, `ISO C++17 does not allow incrementing expression of type bool
%% [-Wincrement-bool]'
%% A POINTER TO MEMBER IN ARITHMETIC, IN A STEP AND IN AN ORDERED COMPARISON ([expr.add]/1, [expr.rel]/2, [expr.pre.incr]/1, [expr.unary.op]; 1.6.284): each was taken with no word
cpp_memptr_text(A, S) :- nb_getval('$cpp_in_lib', no), compound(A), catch(ccl_type_of(A, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, memptr(_, _, _)), _, fail), ir_type_aka(T1, S).
cpp_memptr_operands(Op, A, B) :- ( memberchk(Op, ['+', '-', '*', '/', '%', '<<', '>>', '&', '|', '^', '<', '>', '<=', '>=']), ( cpp_memptr_text(A, _) -> true ; cpp_memptr_text(B, _) ), \+ cpp_op_operand(A), \+ cpp_op_operand(B), cpp_null_side(A, TA), cpp_null_side(B, TB)
    -> cpp_self_cmp_warn(Op, A, [B]), cpp_refuse_stmt(binary_operands(TA, TB)) ; true ).
cpp_bool_step(A, K) :- cpp_memptr_text(A, S), !, ( K == dec -> W = decrement ; W = increment ), cpp_refuse_stmt(fault(['cannot ', W, ' value of type \'', S, '\''])).
cpp_bool_step(A, K) :- nb_getval('$cpp_in_lib', no), catch(ccl_type_of(A, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, base(_, Ss)), _, fail),
    ( memberchk(bool, Ss) ; memberchk('_Bool', Ss) ), ( K == dec -> W = bool_dec ; W = bool_inc ), !, cpp_refuse_stmt(W).
cpp_bool_step(_, _).
cpp_ptr_step(A) :- nb_getval('$cpp_in_lib', no), A = deref(_), cpp_void_place(A, S, V), !, cpp_refuse_stmt(both(fault(['indirection not permitted on operand of type \'', S, '\'']), fault(['cannot increment value of type \'', V, '\'']))).   % `++*v' (1.6.214)
cpp_ptr_step(A) :- catch(( ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, fn(_, _, _)) ), _, fail), !.   % a function's own name: the lowering's words of a step (1.6.196, ir_arr_target/2)
cpp_ptr_step(A) :- ( cpp_cxx_strict, cpp_sure_operand(A), catch(cpp_ptr_kind(A, ptr(PK), _), _, fail), cpp_ptr_arith_word(PK, W) -> cpp_refuse_stmt(W) ; cpp_inc_use(arithmetic, A, pointee) ).
%% ... AND A POINTER LESS A POINTER ASSIGNED TO IT IS AN INTEGER FOR A POINTER (1.6.68; [expr.ass]/7, [expr.add]/5): `p -= q' over
%% two `int *' is clang++'s `incompatible integer to pointer conversion assigning to 'int *' from '__ptrdiff_t' (aka 'long')', and
%% over an `int *' and a `long *' the difference's `'int *' and 'long *' are not pointers to compatible types'; it built
cpp_ptr_minus_assign(A, B) :-
    (   cpp_cxx_strict, cpp_sure_operand(A), cpp_sure_operand(B), catch(ccl_type_of(A, T0), _, fail), T0 \== unknown, ccl_unref(T0, T),
        catch(ccl_resolve_type(T, ptr(_, _)), _, fail), cpp_ptr_kind(A, ptr(obj(RA)), TA), cpp_ptr_kind(B, ptr(obj(RB)), TB)
    ->  (   cpp_ptr_targets_differ(RA, RB) -> W = incompatible_pointers(TA, TB)
        ;   ir_type_aka(T, SA), char_code(K, 1), atomic_list_concat(['__ptrdiff_t', ''' (aka ''', long, K], SB), W = int_conversion(int_ptr, assigning, SB, SA) ),
        cpp_refuse_stmt(W)
    ;   true ).
cpp_class_ptr_of(E, C) :- catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(ccl_resolve_type(T, ptr(_, PT)), _, fail), catch(cpp_class_of_type(PT, C), _, fail).

%% ---- expressions, bottom up ----------------------------------------------------------
cpp_exprs(_, [], []).
cpp_exprs(Ctx, [E|Es], [E1|Fs]) :- cpp_expr(Ctx, E, E1), cpp_exprs(Ctx, Es, Fs).
cpp_udl_args(Lit, [cast(base([], [unsigned, long, long]), Lit)]) :- ( Lit = int(_) ; Lit = uint(_) ; Lit = long(_) ; Lit = ulong(_) ), !.
cpp_udl_args(float(F), [cast(base([], [long, double]), float(F))]) :- !.
cpp_udl_args(ldbl(A), [cast(base([], [long, double]), ldbl(A))]) :- !.   % the literal's text as a long double, rounded once (0.160)
cpp_udl_args(str(Cs), [str(Cs), cast(base([], [unsigned, long]), int(N))]) :- !, length(Cs, N).
cpp_udl_args(u8str(Cs), [u8str(Cs), cast(base([], [unsigned, long]), int(N))]) :- !, length(Cs, N).   % char8_t's: a unit a byte (0.196)
cpp_udl_args(wstr(Cs), [wstr(Cs), cast(base([], [unsigned, long]), int(N))]) :- !, ccl_utf8_count(Cs, N).
cpp_udl_args(u32str(Cs), [u32str(Cs), cast(base([], [unsigned, long]), int(N))]) :- !, ccl_utf8_count(Cs, N).
cpp_udl_args(u16str(Cs), [u16str(Cs), cast(base([], [unsigned, long]), int(N))]) :- !, ccl_utf16_count(Cs, N).
cpp_udl_args(Lit, [Lit]).
%% ... A LITERAL THAT NO LITERAL OPERATOR TAKES (1.6.85; [lex.ext]/3-/8, [over.literal]): in the program's code, a literal whose
%% suffix, `_' and a name (the library's own suffixes are left to the call), names no operator of the program or of a namespace, nor a literal operator template, and a floating literal whose
%% suffix's operators all take an integer, is refused in clang++'s words by its kind (dr_value_text/2) -- `1_km' with no
%% `operator""_km' was `not lowered yet: auto(x)' or `undeclared('op.literal__km.1')', and `1.5_km' over an operator of an
%% `unsigned long long' built, its value cut
%% ... and a library's with no using-directive in the program's text nor a using-declaration of it ([lex.ext]/3, [basic.lookup.unqual]; 1.6.294): `"one"sv' over <string_view> alone called std's, with no word
cpp_udl_check(Sfx, Lit) :- nb_getval('$cpp_in_lib', no), \+ sub_atom(Sfx, 0, 1, _, '_'), \+ nb_current('$ccl_prog_using', yes), functor(Lit, F, 1), cpp_udl_kind(F, K), \+ cpp_udl_declared(Sfx), !, cpp_refuse_stmt(udl_none(Sfx, K)).
cpp_udl_check(Sfx, Lit) :- nb_getval('$cpp_in_lib', no), sub_atom(Sfx, 0, 1, _, '_'), functor(Lit, F, 1), cpp_udl_kind(F, K), \+ cpp_udl_taken(Sfx, K), !, cpp_refuse_stmt(udl_none(Sfx, K)).
cpp_udl_check(_, _).
cpp_udl_declared(Sfx) :- ( nb_current('$cpp_ns_at', At), is_list(At), ck_sub_term(Nx, At), Nx == std -> true ; catch(pp_header_files(Hs), _, fail), member(H, Hs), catch(ccl_own_header(H), _, fail) -> true ; nb_current('$ccl_src_file', F), catch(dr_en_toks(F, Ts), _, fail), append(_, [tok(kw, operator, _), T1, T2|_], Ts), ( T2 = tok(id, Sfx, _) ; T1 = tok(_, V, _), nonvar(V), ck_sub_term(X, V), X == Sfx ; T1 = tok(K, _, _), compound(K), ck_sub_term(X, K), X == Sfx ) ), !.   % (a program's own header may hold the using)
cpp_udl_taken(Sfx, _) :- catch('$cpp_tmpl'(_, _, Item), _, fail), ck_sub_term(X, Item), X == literal(Sfx), !.
cpp_udl_taken(Sfx, K) :- cpp_udl_fn(Sfx, Ps), ( K == str -> Ps = [_, _|_] ; Ps = [_] ),   % (a number's operator has one parameter, a string's two, 1.6.295)
    \+ ( memberchk(K-Ks, [float-[double, long], int-[long, long, unsigned]]), Ps = [P|_], ( P = param(PT, _) ; P = param(PT, _, _) ), catch(ccl_resolve_type(PT, base(_, S)), _, fail), ( ccl_is_integer(PT) ; ccl_is_float(PT) ), msort(S, Ks1), Ks1 \== Ks, Ks1 \== [int|Ks] ), !.   % an integer's parameter, which `long double' is not (1.6.85, mended after chain87: udlfloat.cpp)
cpp_udl_kind(F, int) :- memberchk(F, [int, uint, long, ulong]), !.
cpp_udl_kind(F, float) :- memberchk(F, [float, ldbl]), !.
cpp_udl_kind(str, str).
cpp_udl_kind(chr, chr).
%% ... the suffix's operators, the program's and the headers' (`op.literal_<suffix>.<arity>' under any namespace's key)
cpp_udl_fn(Sfx, Ps) :- atomic_list_concat(['op.literal_', Sfx, '.'], W), catch('$cpp_fn'(N, _, Ps, _, _), _, fail), atom(N), sub_atom(N, B, _, _, W), ( B == 0 -> true ; B1 is B - 1, sub_atom(N, B1, 1, _, '.') ).
%% ... a numeric literal of no cooked operator: the raw one's call over its text, or the template's over its characters
%% ... A STRING LITERAL'S BY A TEMPLATE OF ONE VALUE PARAMETER OF CLASS TYPE ([lex.ext]/5, [over.literal]/5; 1.6.214): `"hello"_n' over `template <Fixed F> constexpr auto
%% operator""_n()' is `operator""_n<"hello">()', before a cooked operator; it was `undeclared('op.literal__n.2')'
cpp_udl_raw(Sfx, Lit, call(tmpl(TN, [Lit]), [])) :- compound(Lit), functor(Lit, F, 1), memberchk(F, [str, u8str, wstr, u16str, u32str]), nb_getval('$cpp_in_lib', no), cpp_free_operator(literal(Sfx), [], TN), catch('$cpp_tmpl'(TN, TPs, _), _, fail),
    TPs = [tparam(K, _, _)|_], \+ memberchk(K, [type, template, pack]), K \= vpack(_), !.
cpp_udl_raw(Sfx, Lit, G) :- cpp_udl_text(Lit, Cs), cpp_udl_raw(Sfx, Lit, Cs, G).
cpp_udl_raw(Sfx, Lit, Cs, G) :- functor(Lit, F, 1), cpp_udl_kind(F, K), memberchk(K, [int, float]), \+ ( cpp_udl_fn(Sfx, Ps), cpp_udl_param(Ps, K) ),
    (   cpp_udl_fn(Sfx, Ps1), cpp_udl_param(Ps1, raw) -> cpp_free_operator(literal(Sfx), [_], Name), G = call(id(Name), [str(Cs)])
    ;   cpp_free_operator(literal(Sfx), [], TN), catch('$cpp_tmpl'(TN, _, _), _, fail) -> findall(chr(C), member(C, Cs), Ts), G = call(tmpl(TN, Ts), []) ), !.   % the template keyed as a free operator of no parameter (cpp_template_name/2)
cpp_udl_param([P], K) :- ( P = param(PT, _) ; P = param(PT, _, _) ), catch(ccl_resolve_type(PT, RT), _, fail),
    (   RT = ptr(_, CT) -> K = raw, catch(ccl_resolve_type(CT, base(_, [char])), _, fail)
    ;   RT = base(_, Ws), ( memberchk(double, Ws) ; memberchk(float, Ws) ) -> K = float
    ;   RT = base(_, [W|_]), memberchk(W, [unsigned, int, long, short, char, signed, bool]) -> K = int ), !.
cpp_udl_text(ldbl(A), Cs) :- !, atom(A), atom_codes(A, Cs).
cpp_udl_text(Lit, Cs) :- arg(1, Lit, N), integer(N), number_codes(N, Cs).
cpp_fn_twin_value(N, Name) :- catch('$cpp_fn'(N, _, _, _, own(_)), _, fail), \+ catch('$cpp_own_ns'(N, [std|_]), _, fail), cpp_fn_ready(N), findall(f(K, Ps, D), ( '$cpp_fn'(N, K, Ps, D, O), O \= own(_) ), Fs), Fs = [f(K0, Ps0, D0)|_], \+ ( member(f(K1, _, _), Fs), K1 \== K0 ), '$cpp_fn'(N, K0, _, _, own(_)),
    ( D0 == yes -> cpp_fn_name(N, Ps0, twin, Name), cpp_use_fn(N, Ps0, Name) ; cpp_fn_name(N, Ps0, no, Name), cpp_use_mangled(N, Ps0, Name) ), !.
cpp_lazy_fn_value(N, Name) :- \+ cpp_local(N), findall(Ps, '$cpp_fn'(N, _, Ps, yes, lazy(_)), [Ps]), cpp_fn_name(N, Ps, yes, Name), cpp_use_fn(N, Ps, Name).   % one definition: the value has one type; an overload set needs its target (not done)
cpp_lazy_fn_value(N, Name) :- \+ cpp_local(N), \+ '$cpp_fn'(N, _, _, yes, _), findall(Ps, '$cpp_fn'(N, _, Ps, no, decl(_, _)), [Ps]), cpp_fn_name(N, Ps, no, Name), Name \== N, cpp_use_mangled(N, Ps, Name).   % ... and one a header only DECLARES, the shipped library's (0.201): its Itanium symbol, declared -- <barrier> hands `&__destroy_barrier_algorithm_base' to a unique_ptr as its deleter, and the plain name was an undefined symbol at the link
%% A STATIC MEMBER FUNCTION NAMED BARE AS A VALUE IS ITS THUNK (0.126): `fn = prep;' in a member's body, or `Buf{16, prep}' in a base's initializer,
%% with `prep' a static function of the class, its base or its enclosing class ([expr.prim.id]/2, [class.nest]/1). The scoped name `C::prep' had
%% the thunk since 0.100 (cpp_static_thunk: a static method takes a null `this', so its address is no `void (*)(size_t)'); the bare name was
%% left as it stood, `undeclared(prep)'. libc++ 21's `__allocating_buffer' constructor hands its static `__prepare_write' to the output buffer
%% it derives from, and `std::print' and `std::format' to a string went through it. Only a STATIC function is a candidate for a name used as a
%% value ([over.over]: a non-static member needs `&C::f'), so the member `__prepare_write(size_t)' beside the static `__prepare_write(
%% __output_buffer &, size_t)' is no overload set; several static ones are, and the value waits for its target ('$staticfn'(C, N), cpp_conv_to).
%% The class is the one being walked, the hidden friend's, or the one a lambda that captured `this' was made in.
cpp_static_fn_value(Ctx, N, E) :- atom(N), cpp_static_fn_class(Ctx, C),
    cpp_encl_chain(C, Cs), member(K, Cs), cpp_static_fn_owner(K, N, O), !,
    cpp_static_fn_names(O, N, Names),
    (   cpp_static_set(O, N) -> E = '$staticfn'(O, N)
    ;   Names = [Name], cpp_static_thunk(O, N, Name, Thunk), E = id(Thunk) ).
cpp_static_fn_value(Ctx, N, '$staticfn'(O, N)) :- atom(N), cpp_static_fn_class(Ctx, C), cpp_encl_chain(C, Cs), member(K, Cs), cpp_static_mt_of(K, N, O), !.
cpp_static_fn_names(C, N, Names) :- cpp_class(C, cls(_, _, Ms, _, _, _)),
    findall(Name, ( member(method(_, Qs, _, N, Ps, _, _), Ms), memberchk(static, Qs), cpp_mangle_q(C, N, Qs, Ps, Name) ), Names).
%% SEVERAL STATIC MEMBER FUNCTIONS OF ONE NAME NAMED WITH THEIR CLASS AS A VALUE WAIT FOR THEIR TARGET, as the bare name does
%% (1.6.38; [over.over]): `int (*pd)(double) = T::s' and `&T::s' beside `static int s(int)' took the first of the name, the
%% wrong function, with no word -- clang++'s 71 was 31
cpp_static_set(C, N) :- ( cpp_static_member_template(C, N) -> true ; cpp_static_fn_names(C, N, [_, _|_]) ).
%% ... A STATIC MEMBER FUNCTION TEMPLATE TOO, WHOSE ARGUMENTS THE TARGET GIVES ([over.over]/2, [temp.deduct.funcaddr]; 1.6.214): `FP p = J::h;' over `template <class T>
%% static int h(T)' was refused, `not lowered yet: undeclared('J.h')', and `int (J::*m)(int) = &J::mem;' of a member function template `no member named 'mem' in 'J''
%% ... with its arguments written, `sz<int>' (1.6.214): the instance's thunk
cpp_bare_mt_value(Ctx, M, TArgs0, id(Thunk)) :- atom(M), cpp_static_fn_class(Ctx, C), cpp_encl_chain(C, Cs), member(K, Cs), cpp_static_mt_of(K, M, O), !, cpp_targ_values(TArgs0, TArgs), cpp_member_explicit_instance(O, M, TArgs, Name), cpp_instance_thunk(O, Name, Thunk).
cpp_static_mt_of(C, N, C) :- atom(C), catch(cpp_static_member_template(C, N), _, fail), !.
cpp_static_mt_of(C, N, O) :- cpp_base_scope(C, B), cpp_static_mt_of(B, N, O), !.
cpp_static_fn_class(Ctx, C) :- atom(Ctx), Ctx \== none, !, C = Ctx.
cpp_static_fn_class(none, C) :- cpp_class_ctx(C), C \== none, !.
cpp_static_fn_class(Ctx, C) :- cpp_closure_this(Ctx, C).
cpp_static_fn_owner(C, N, C) :- '$cpp_sfn'(C, N), !.
cpp_static_fn_owner(C, N, O) :- cpp_base_scope(C, B), cpp_static_fn_owner(B, N, O), !.
cpp_static_fn_called(C, N) :- cpp_encl_chain(C, Cs), member(K, Cs), cpp_static_fn_owner(K, N, _), !.   % N a static member function of C, its bases or its enclosing classes (0.201; cpp_targ_value/2)
cpp_overload_marker('$staticfn'(_, _)).
cpp_overload_marker('$memaddr'(_, _)).
cpp_overload_marker(B) :- ( cpp_fn_set_src(B) -> true ; ( B = addr(B1) -> true ; B1 = B ), compound(B1), ( B1 = id(_) ; B1 = scoped(_, _) ), cpp_fn_template_ref(B1, _) ).   % a set's or a function template's bare name (1.6.214): `p = g;' and `return g;' over two overloads were `use of undeclared identifier 'g''
%% A FILE-SCOPE `const' OBJECT OF INTEGRAL TYPE WITH A CONSTANT INITIALIZER IS A CONSTANT EXPRESSION
%% ([expr.const]; the rule 0.63 gave a `const' LOCAL, C23's `constexpr' object the C side): libc++ writes
%% `inline const size_t __aligned_storage_max_align = alignof(__max_align_impl<...>);' and EVERY aligned_storage
%% asks for that name inside a variable template's initializer, where only a constant will do -- read as a global
%% it refused `variable_template_not_constant'. The initializer is DESUGARED before it is folded (it names a
%% class template's instance), under a guard per name as a static const's is (cpp_fold_static), and the answer is
%% remembered: folding it instantiates a class, and a program names such a constant everywhere.
cpp_global_const(N, V) :- atom(N), \+ cpp_local(N), ( nb_current('$cpp_run_gen', G) -> true ; G = 0 ), atomic_list_concat(['$cpp_gconst:', G, ':', N], K),   % the run's own (1.6.165, cpp_register_units/1): a command's next file may give the name another value
    (   nb_current(K, V0) -> V = V0                                      % only a SUCCESS is remembered: the fold instantiates a class, and asked once from inside a candidate whose walk is abandoned it would fail for good
    ;   cpp_fold_global(N, V), nb_setval(K, V) ).
cpp_fold_global(N, V) :-
    cpp_hdr_item(N, declaration(_, Sto, base(Q, S), [var(N, _, Init)|_])), Init \== none, Sto \== extern, memberchk(const, Q),
    atom_concat('$cpp_gfolding:', N, G), \+ nb_current(G, yes), nb_setval(G, yes),
    ( catch(cpp_expr(none, Init, E1), error(not_lowered(_), _), fail) -> true ; E1 = '$none' ),
    nb_setval(G, no), E1 \== '$none', S \== [auto],
    ( E1 = bool(_) -> V = E1 ; cpp_const_value(E1, K2) -> V = int(K2) ; fail ).
cpp_member_address(C, N, E) :- findall(m(Qs, R0, Ps0, V0), cpp_class_method(C, N, Qs, R0, Ps0, V0), [M|Rest]), !,
    ( Rest == [], \+ cpp_member_mt(C, N) -> cpp_unavailable_address(M), cpp_method_address(C, N, M, E) ; E = '$memaddr'(C, N) ).   % SEVERAL OVERLOADS: the target chooses ([over.over]; 0.112, refused as overloaded_member_address since 0.88), cpp_conv_to
cpp_member_address(C, N, '$memaddr'(C, N)) :- cpp_member_mt(C, N), !.   % a member function template's, whose arguments the target gives (1.6.214)
cpp_member_address(C, N, E) :- cpp_data_base(C, N, D), !, cpp_member_address(D, N, E).   % A BASE'S DATA MEMBER, `&C::b', IS A POINTER TO MEMBER OF THAT BASE, as a function's is (1.6.214): it was C's, and a second base's failed with no word
cpp_member_address(C, N, cast(memptr(C, [], MT), long(Off))) :- cpp_data_member(C, N, Hops), !,   % A POINTER TO A DATA MEMBER IS ITS BYTE OFFSET (the Itanium ABI's representation; 0.99), read through by `x.*pm' and `p->*pm' (cpp_memptr_read)
    cpp_data_member_type(C, N, MT), append(Hops, [N], Path), ccl_resolve_type(base([], [typedef(C)]), T), cpp_offsetof(T, Path, 0, Off).
cpp_member_address(C, N, cast(memptr(C, [], MT), long(Off))) :- atom(C), \+ cpp_class_l(C, _), ccl_tag(C, Ms), is_list(Ms), memberchk(member(MT0, N, _), Ms),   % A POINTER TO A DATA MEMBER OF A PLAIN STRUCT (0.126): a struct of data members alone stays C's and is no registered class, `&Pt::x' met `no_member(Pt, x)' unless the program also derived from it -- `std::invoke(&Pt::x, p)', `std::mem_fn(&Pt::x)' and a ranges projection `&Pt::x' are written over exactly such aggregates (invokedata.cpp)
    ccl_resolve_type(MT0, MT), ccl_resolve_type(base([], [typedef(C)]), T), cpp_offsetof(T, [N], 0, Off), !.
cpp_member_address(C, N, cast(memptr(C, [], MT), long(Off))) :- atom(C), \+ cpp_class_l(C, _), ccl_tag(C, Ms), is_list(Ms), cpp_anon_member_type(Ms, N, MT0), ccl_resolve_type(MT0, MT), ccl_resolve_type(base([], [typedef(C)]), T), cpp_offset_in(T, N, _, Off), !.   % ... an anonymous one's (1.6.214)
%% A MEMBER FUNCTION THAT A BASE DECLARES, named through the derived class (`&C::va', va A's), is a pointer to member OF
%% THAT BASE ([expr.unary.op]/3: `int (A::*)()'), which converts to C's where a C's is wanted, its adj grown by the base's
%% offset (ir_convert/6): it was refused, no_member(C, va) (0.161; memptr_main.cpp).
cpp_member_address(C, N, E) :- atom(C), cpp_method_base(C, N, D), !, cpp_member_address(D, N, E).
cpp_member_address(C, N, _) :- cpp_no_member_named(C, N), cpp_refuse(0, no_member(C, N)).
cpp_mt_owner(C, N, C) :- cpp_member_mt(C, N), !.
cpp_mt_owner(C, N, O) :- atom(C), cpp_base_scope(C, B), cpp_mt_owner(B, N, O), !.
cpp_mt_address(C, M, TArgs0, cast(memptr(C, [], fn(R, Ps, V)), addr(id(Name)))) :- cpp_targ_values(TArgs0, TArgs), findall(TPs1-Mem1, '$cpp_mt'(C, M, TPs1, Mem1), Cands),
    ( cpp_member_explicit_candidate(Cands, C, M, TArgs, TPs, Mem, B) -> true ; cpp_refuse(0, no_matching_template(M)) ), Mem = method(_, Qs, Ret, _, Ps0, V0, _), cpp_member_instance_of(C, M, TPs, Mem, B, Name),
    cpp_subst(fn(Ret, Ps0), B, fn(R1, Ps1)), cpp_in_class(C, cpp_plain_params(Ps1, Ps)), ( cpp_has_auto(Ret) -> catch(ccl_gdeclared(Name, fn(R, _, _)), _, fail) ; cpp_in_class(C, cpp_type_or_self(R1, R)) ), cpp_mfq_v(Qs, V0, V).
cpp_member_mt(C, N) :- atom(C), catch('$cpp_mt'(C, N, _, method(_, Qs, _, _, _, _, _)), _, fail), \+ memberchk(static, Qs), !.
%% ... AND THE ADDRESS OF A MEMBER FUNCTION MARKED UNAVAILABLE, `&S::g' (1.6.104): any use of its name is clang's refusal
cpp_unavailable_address(m(_, base(Q, _), _, _)) :- \+ nb_getval('$cpp_in_lib', yes), is_list(Q), memberchk(unavailable(L, M, B), Q), !, cpp_refuse_stmt(unavailable(B, M, L)).
cpp_unavailable_address(_).
cpp_method_address(C, N, m(Qs, R1, Ps1, V0), cast(memptr(C, [], fn(R, Ps, V)), addr(id(Name)))) :- \+ cpp_method_slot_key(C, N, Qs, V0, Ps1, _), !,
    cpp_in_class(C, ( cpp_type_or_self(R1, R), cpp_plain_params(Ps1, Ps) )),
    cpp_mangle_q(C, N, Qs, Ps1, Name), cpp_use_member(C, Name), cpp_mfq_v(Qs, V0, V).
%% A POINTER TO A VIRTUAL MEMBER IS `1 + the slot's byte offset' in the table (the Itanium ABI's representation; 0.100),
%% which the call reads back (cpp_memptr_call): the object's own table, so `&Shape::area' on a base pointer dispatches
cpp_method_address(C, N, m(Qs, R1, Ps1, V0), cast(memptr(C, [], fn(R, Ps, V)), Rep)) :-
    cpp_method_slot_key(C, N, Qs, V0, Ps1, K), cpp_slot_offset(C, N, K, Off),
    ( ccl_memptr_arm -> Rep = memfn(int(Off), int(1)) ; Bits is Off + 1, Rep = long(Bits) ),   % on arm64 ARM's form (0.161, ccl_memptr_arm): the offset itself, the mark in adj
    cpp_in_class(C, ( cpp_type_or_self(R1, R), cpp_plain_params(Ps1, Ps) )), cpp_mfq_v(Qs, V0, V).
%% A MEMBER'S ADDRESS HAS THE MEMBER'S QUALIFIERS in its type (0.181): `&A::cf' of `int cf(int) const' is `int (A::*)(int) const',
%% `const' and a ref-qualifier on the member function type (q(V, Qs), the reader's form); its `volatile' too (1.6.214): `int (D::*p)(int) volatile = &D::n;' was refused
cpp_mfq_v(Qs, V0, V) :- cpp_method_mfq(Qs, Ms), ( Ms == [] -> V = V0 ; V = q(V0, Ms) ).
cpp_method_mfq(Qs, Ms) :- findall(M, ( member(Q-M, [const-const, -(volatile, volatile), refq(lvalue)-'&', refq(rvalue)-'&&', noexcept-noexcept, noexcept(_)-noexcept]), memberchk(Q, Qs) ), Ms).   % a noexcept member's type is noexcept too (0.198)
%% a member's qualifiers fit a target's where they are the target's but for noexcept, which the function pointer conversion takes away
%% and never gives ([conv.fctptr]; 0.198): a noexcept member's address goes to `int (A::*)() const', a plain one to no noexcept target
cpp_mfq_fits(MQs, TQs) :- cpp_quals_no_nx(MQs, M1), cpp_quals_no_nx(TQs, T1), M1 == T1, ( memberchk(noexcept, TQs) -> memberchk(noexcept, MQs) ; true ).
cpp_slot_offset(C, M, K, Off) :- cpp_class_l(C, cls(_, _, _, _, Slots)), nth0(I, Slots, slot(M, K, _, _, _)), !, Off is I * 8.   % a table's slots are pointers, 8 bytes each, in the table's order (cpp_vt_struct)
cpp_data_member_type(C, N, MT) :- cpp_class_l(C, cls(_, Data, _, _, _)), ( memberchk(member(MT0, N, _), Data) ; cpp_anon_member_type(Data, N, MT0) ), !, cpp_in_class(C, cpp_type(MT0, MT)).
%% the base whose member N of C is ([expr.unary.op]/3; 1.6.214), one step up; none for C's own, an anonymous union's among them
cpp_data_base(C, N, D) :- '$cpp_data_using'(C, N, D), !.
cpp_data_base(C, N, D) :- cpp_data_member(C, N, Hops), !, Hops = [H|_], ( H == '$base' -> cpp_class_l(C, cls(D, _, _, _, _)) ; '$cpp_base_slot'(C, D, H) ), !.
cpp_anon_member_type(Ms, N, T) :- member(member(base(_, [U]), _, _), Ms), ( U = union(anon, Ns) ; U = struct(anon, Ns) ), is_list(Ns), ( memberchk(member(T0, N, _), Ns) -> T = T0 ; cpp_anon_member_type(Ns, N, T) ), !.   % an anonymous union's or struct's member (1.6.214): `&V::i' ended the desugaring with no word
cpp_method_base(C, N, D) :- cpp_dominating(C, N, D), !.   % (1.6.214)
cpp_method_base(C, N, D) :- cpp_base_scope(C, B), ( cpp_class_method(B, N, _, _, _, _) -> D = B ; cpp_method_base(B, N, D) ), !.   % the first base, then each later one, that declares a member function N ([class.member.lookup])
%% THE MEMBER OF A CONST OBJECT IS CONST, AND THE MEMBER OF AN RVALUE IS AN XVALUE ([expr.mptr.oper]/6, [expr.ref]/6; 0.126): `x.*pm' carries the
%% object's `const' and, for an object that is no lvalue, is `T &&'; `p->*pm' the pointee's `const'. libc++ 18's `__invoke' reads
%% `decltype(std::declval<_A0>().*std::declval<_Fp>())' for a data member, and `invoke_result_t<int Pt::*, const Pt &>' was `int &', `<int Pt::*,
%% Pt &&>' `int &' (cpp_invoke_result is the one rule, as `__builtin_invoke' of libc++ 21 has it). A type the inference cannot settle leaves the plain read.
cpp_memptr_qualify(Kind, X, E0, E) :-
    catch(( cpp_arg_type(X, XT0), ccl_unref(XT0, XT1),
            (   Kind == obj -> XT = XT1, ( cpp_arg_lvalue(X) -> Cat = lv ; Cat = rv )
            ;   ccl_resolve_type(XT1, ptr(_, XT)), Cat = lv ),
            ( cpp_type_const(XT) -> Const = const ; Const = none ) ), _, fail), !,
    cpp_invoke_result(Const, Cat, E0, E).
cpp_memptr_qualify(_, _, E, E).
cpp_memptr_read(P0, F, deref(cast(ptr([], MT), bin('+', cast(ptr([], base([], [char])), P), cast(base([], [long]), F))))) :-
    cpp_arg_type(F, FT), ccl_resolve_type(FT, memptr(C, _, MT)), MT \= fn(_, _, _), !, cpp_memptr_as(P0, C, P).
cpp_memptr_read(_, F, _) :- nb_getval('$cpp_in_lib', no), catch(cpp_pm_type(F, memptr(_, _, _)), _, fail), !, cpp_refuse_prog(fault(['reference to non-static member function must be called'])).   % `d.*m;' of a pointer to member function (1.6.214)
cpp_memptr_read(_, _, _) :- cpp_refuse(0, pointer_to_member_function_read).
%% ... WHAT `.*' AND `->*' TAKE ([expr.mptr.oper]/2, /3, /6; 1.6.214): the right operand a pointer to member, the left an object of its class or of one derived
%% from it, or a pointer to such, and the call the member's qualifiers, count and parameters, in clang++'s words: `e.*q' of an unrelated class, `p.*q' over a
%% pointer to the object, `d.*5' and a const object's call of a member that is not const were built, with no word, whatever stood at the offset read
cpp_pm_check(Op, X, F) :- nb_getval('$cpp_in_lib', no), catch(cpp_pm_fault(Op, X, F, W), _, fail), !, cpp_refuse_prog(W).
cpp_pm_check(_, _, _).
cpp_pm_type(E, T) :- cpp_arg_type(E, T0), T0 \== unknown, \+ cpp_auto_result(T0), ccl_unref(T0, T1), ccl_resolve_type(T1, T).
cpp_pm_fault(_, _, call(F, _), not_callable(S)) :- cpp_pm_type(F, memptr(_, _, _)), !, cpp_src_words(cpp_arg_words(F, S)).   % `d.*m(1)', the call before the operator
cpp_pm_fault(Op, X, F, W) :- cpp_pm_type(F, FT),
    (   FT = memptr(C, _, _) -> cpp_pm_type(X, XT), ( Op == '.*' -> OT = XT ; XT = ptr(_, OT) -> true ; OT = none ), \+ ( OT \== none, cpp_pm_class(OT, D), ( D == C -> true ; cpp_derives(D, C) ) ), cpp_src_words(cpp_arg_words(X, S)), W = pm_left(Op, S)
    ;   cpp_src_words(cpp_arg_words(F, S)), W = pm_right(Op, S) ).
cpp_pm_class(T, D) :- ( cpp_class_of_type(T, D) -> true ; ccl_resolve_type(T, base(_, [R])), ( R = struct(D, _) ; R = union(D, _) ) ), !.
cpp_pm_call_check(X, F, As) :- nb_getval('$cpp_in_lib', no), catch(( cpp_pm_type(F, memptr(C, _, FT0)), ccl_resolve_type(FT0, FT) ), _, fail), !, ( catch(cpp_pm_call_fault(FT, C, X, F, As, W), _, fail) -> cpp_refuse_prog(W) ; true ).
cpp_pm_call_check(_, _, _).
cpp_pm_call_fault(FT, _, _, _, _, not_callable(S)) :- FT \= fn(_, _, _), !, FT \= ptr(_, _), \+ cpp_class_of_type(FT, _), ir_type_aka(FT, S).
cpp_pm_call_fault(fn(_, _, VQ), _, X, F, _, pm_ref(S, K)) :- cpp_fn_q(VQ, _, Qs), \+ cpp_xvalue_object(X), ( memberchk('&&', Qs), cpp_arg_lvalue(X) -> K = rvalue ; memberchk('&', Qs), \+ memberchk(const, Qs), \+ cpp_arg_lvalue(X), K = lvalue ), !, cpp_src_words(cpp_arg_words(F, S)).
cpp_pm_call_fault(fn(R, Ps, VQ), _, X, _, _, pm_drops(S, Q, N)) :- cpp_fn_q(VQ, _, Qs), ( cpp_obj_const(X, const), \+ memberchk(const, Qs) -> C = [const] ; C = [] ), ( cpp_obj_vol(X, vol), \+ memberchk(volatile, Qs) -> V = [volatile] ; V = [] ), append(C, V, Ds), Ds \== [], !,
    ( Ds = [_, _] -> N = qualifiers ; N = qualifier ), atomic_list_concat(Ds, ' ', Q), ir_type_aka(fn(R, Ps, VQ), S).
cpp_pm_call_fault(fn(_, Ps, VQ), _, _, _, As, W) :- length(As, M), cpp_fn_q(VQ, V0, _), ( V0 == true -> V = true ; V = false ), ( cpp_count_words(params, Ps, V, M, W) -> true ; cpp_callee_misfit(Ps, As, W) ).
%% THE OBJECT OF `.*' AND `->*' IS THE POINTER'S CLASS'S ([expr.mptr.oper]/2; 1.6.196): `(d.*pg)()' and `d.*pb' over `int (B2::*pg)()' and
%% a `D : B1, B2' are of d's B2, whose address is not d's: the call and the read took B1's bytes, with no word
cpp_memptr_as(P0, C, P) :- catch(( cpp_arg_type(P0, PT0), ccl_unref(PT0, PT1), ccl_resolve_type(PT1, ptr(_, DT)), cpp_class_of_type(DT, D), D \== C, cpp_base_hops(D, C, Hops), Hops \== [] ), _, fail), !,
    ( P0 = addr(X0) -> true ; X0 = deref(P0) ), cpp_hops(X0, Hops, X), P = addr(X).
cpp_memptr_as(P, _, P).
cpp_class_method(C, N, Qs, R, Ps, V) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, R, N, Ps, V, _), Ms).
%% ... A NAME THAT A MEMBER FUNCTION HAS IS THE CLASS'S IN ITS MEMBERS (1.6.214; [class.member.lookup], [basic.lookup.unqual]/8): `void g() const { f(); }' over a `void f();' of the class was an undeclared name, and where the
%% file has an f too that one was called with no word. A class's own, and a base's that no template's parameter gives
cpp_bare_member(C, M) :- \+ catch(cpp_data_member(C, M, _), _, fail), cpp_method_at(C, M, D), ( D == C -> true ; \+ catch('$cpp_inst'(C, _), _, fail) ), !.
%% ... the class whose own member function of the name a lookup finds, the class's or the first of its bases', past no other member of the name
cpp_method_at(C, N, C) :- cpp_class_method(C, N, _, _, _, _), !.
cpp_method_at(C, N, D) :- \+ catch('$cpp_acc'(C, N, _), _, fail), catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), cpp_method_at(B, N, D), !.
%% A QUALIFIED DATA MEMBER IN A MEMBER FUNCTION IS THAT MEMBER OF `this' ([class.mfct.non.static]/2: `C::m' is
%% `(*this).C::m' where C is the class or a base of it): the hops from the class being walked down to C's
%% sub-object, then C's own hops to the member -- never the class's own member of that name, which `C::m' names past.
%% libc++ 18's `formatter<const _CharT *, _CharT>::format' reads `_Base::__parser_' through its base alias, and the
%% name `C.m' it had been was declared nowhere (0.112). A lambda that captured `this' reaches it through the closure.
cpp_qualified_data_member(Ctx, C, N, E) :- atom(N), atom(Ctx), Ctx \== none,
    cpp_base_hops(Ctx, C, H1), cpp_data_member(C, N, H2), !, append(H1, H2, Hops), cpp_access(id(this), N, Hops, E).
cpp_qualified_data_member(Ctx, C, N, E) :- atom(N), cpp_closure_this(Ctx, EC),
    cpp_base_hops(EC, C, H1), cpp_data_member(C, N, H2), !, append(H1, H2, Hops), cpp_closure_member(N, Hops, E).
%% A STATIC MEMBER FUNCTION NAMED AS A VALUE IS A PLAIN FUNCTION (0.100): a static method here takes a null `this'
%% as its first parameter (0.36), so its address is no `bool (*)(char, char)', and libc++ hands `_Traits::eq' to
%% `__find_first_of_ce' as the predicate of every `find_first_of' -- `cannot_deduce(_BinaryPredicate)'. The value is
%% a THUNK, `<Name>.fn', a function over the method's own parameters that calls it with the null this, emitted once
%% beside the method (linkonce, the library's where the class is), so its type is the function type C++ gives the
%% name and a template deduces from it; a call `C::f(args)' keeps its direct road.
%% THE THUNK IS IN PROGRESS WHILE ITS METHOD IS MADE (0.191; '$cpp_making', as every emission is): the method's own walk may name
%% it again -- std::any's `_SmallHandler<T>::__handle' makes `__create', which stores `&_SmallHandler::__handle' -- and the
%% thunk, noted only after, was emitted twice, a redefinition LLVM refused at every `std::any a = 5;'. It is declared first.
cpp_static_thunk(C, M, Name, Thunk) :-
    atom_concat(Name, '.fn', Thunk),
    (   cpp_instance_done(Thunk) -> true
    ;   cpp_making(Thunk) -> true
    ;   cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, R0, M, Ps0, V0, Bd), Ms), memberchk(static, Qs), cpp_mangle_q(C, M, Qs, Ps0, Name), V0 == true, cpp_static_va_own(C) -> !,   % WITH AN ELLIPSIS (1.6.57): no thunk passes the arguments past the named ones, so its value is the method's body itself with no `this', which the class's emission makes beside it (cpp_static_va_clone/5); declared here
        cpp_in_class(C, ( cpp_type_or_self(R0, R), cpp_resolved_params(Ps0, Ps1) )), cpp_thunk_params(Ps1, 1, Ps, _), ccl_gdeclare([Thunk-fn(R, Ps, true)]), cpp_instance_note(Thunk, thunk), cpp_use_member(C, Name)   % a lazy class's method made now, its value beside it
    ;   cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, R0, M, Ps0, V0, _), Ms), memberchk(static, Qs), cpp_mangle_q(C, M, Qs, Ps0, Name), !,
        ( V0 == true, nb_getval('$cpp_in_lib', no) -> cpp_refuse_prog(static_member_ellipsis_value(M)) ; true ),   % a LIBRARY class's, whose body is not the program's: its thunk passes no argument past the named ones (1.6.38; 1.6.57's Not done)
        cpp_in_class(C, ( cpp_type_or_self(R0, R), cpp_resolved_params(Ps0, Ps1) )), cpp_thunk_params(Ps1, 1, Ps, Args),
        ccl_gdeclare([Thunk-fn(R, Ps, false)]), assertz('$cpp_thunk_plain'(Thunk)),   % at file scope (1.6.287): the frame that asked first was closed where a later use asked its type, `ap(cmp)' in a member template
          % its address the member's symbol (1.6.150, cpp_member_itas/0)
        nb_getval('$cpp_making', K0), nb_setval('$cpp_making', [Thunk|K0]),
        (   catch(cpp_use_member(C, Name), E, ( nb_setval('$cpp_making', K0), throw(E) ))
        ->  nb_setval('$cpp_making', K0)
        ;   nb_setval('$cpp_making', K0), fail ),
        ( ccl_resolve_type(R, base(_, [void])) -> Body = block([expr(0, call(id(Name), [nullptr|Args]))]) ; Body = block([return(0, call(id(Name), [nullptr|Args]))]) ),
        cpp_instance_note(Thunk, thunk),
        ( cpp_lib_class(C) -> Lib = yes ; Lib = no ), cpp_as_lib(Lib, cpp_add_instance_items([function(0, none, R, Thunk, Ps, false, Body)])) ).
%% A STATIC MEMBER FUNCTION WITH AN ELLIPSIS NAMED AS A VALUE IS ITS OWN BODY WITH NO `this' (1.6.57; [expr.unary.op]/3,
%% [conv.func]): a thunk over the named parameters passes nothing past them, so `int (*p)(int, ...) = &S::sum;' was `not
%% lowered yet: static_member_ellipsis_value(sum)', where clang++ takes it. The class's emission of the program's such method
%% makes `<Name>.fn' beside it, the method's desugared body over its named parameters and its ellipsis, a local `this' null
%% before it, as the thunk's call passes one; in its class and out of it, and a library class's whose body its header has (1.6.196)
cpp_static_va_own(C) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C).
cpp_static_va_clone(C, M, Qs, F, [function(L, Sto, Ret, Thunk, Ps1, V, block([declaration(L, none, ThisT, [var(this, ThisT, nullptr)])|Ss]))]) :-
    F = function(L, Sto, Ret, Name, [param(ThisT, this)|Ps1], V, block(Ss)), V == true, atom(Name),
    ( memberchk(static, Qs) -> true ; catch('$cpp_sfn'(C, M), _, fail) ), !,
    atom_concat(Name, '.fn', Thunk), ( catch(ccl_declared(Thunk, _), _, fail) -> true ; ccl_declare(Thunk, fn(Ret, Ps1, V)) ), ( cpp_instance_done(Thunk) -> true ; cpp_instance_note(Thunk, thunk) ).
cpp_static_va_clone(_, _, _, _, []).
%% ... A CONSTEVAL CONSTRUCTOR'S CALL TOO, where a member's initializer, a temporary, an argument's conversion or a new-expression makes the object (1.6.196):
%% its value stored in the object, or the refusal; the constructor is not emitted, and `H() : c(4)' was refused, `CE(a)' built with no word
cpp_consteval_fold(E0, E) :- E0 = call(id(Name), _), atom(Name), '$cpp_consteval'(Name), !,   % a consteval METHOD (the free road folds its own, cpp_free_call)
    ( cpp_const_fold(E0, V), cpp_eval_scalar(V) -> ( cpp_immediate_typed(Name, V, E) -> true ; integer(V) -> E = int(V) ; E = V ) ; cpp_immediate_context -> E = E0 ; cpp_immediate_value(E0, E) -> true ; cpp_consteval_refuse(0, Name, Name, E0) ).
cpp_consteval_fold(E, E).
%% ... ITS VALUE OF THE PROGRAM'S FUNCTION'S OWN RESULT TYPE (1.6.285; [expr.const]/13): a class's, an array member's, a floating one, an address and a pointer to member are constants too, and a scalar is of the
%% type that the function gives: `consteval SV f() { SV v{3}; return v; } constexpr auto ps = f();' was `call to consteval function 'f' is not a constant expression'
cpp_immediate_typed(Name, V, cast(R, int(V))) :- nb_getval('$cpp_in_lib', no), integer(V), catch(ccl_declared(Name, fn(R0, _, _)), _, fail), cpp_type_or_self(R0, R1), cpp_top_unqual(R1, R), catch(ccl_resolve_type(R, RR), _, fail), \+ RR = base(_, [int]), ( ccl_is_arith(RR) -> \+ ir_fp_global(RR, _) ; RR = base(_, [S]), compound(S), functor(S, F, _), memberchk(F, [enum, enum_class]) ), !.
cpp_immediate_value(E0, E) :- nb_getval('$cpp_in_lib', no), E0 = call(id(Name), _), catch(ccl_declared(Name, fn(R0, _, _)), _, fail), cpp_type_or_self(R0, R1), \+ R1 = ref(_, _), \+ R1 = rref(_, _), cpp_top_unqual(R1, R), \+ ( cpp_class_of_type(R, C), cpp_dtor_there(C) ),
    catch(cpp_with_ce(cpp_eval_expr(E0, [], V)), _, fail), cpp_eval_init_term(V, I), ( I = init(_) -> E = compound_lit(R, I) ; E = I ), !.
cpp_consteval_ctor(call(id(Name), [This|As]), E) :- atom(Name), nb_current('$cpp_in_lib', no), '$cpp_consteval'(Name), catch('$cpp_ncew'(Name, constructor, _), _, fail), '$cpp_consteval_of'(Name, C), T = base([], [typedef(C)]),
    (   catch(cpp_eval_construct(T, Name, As, AV), _, fail), cpp_eval_init_term(AV, IV) -> ( This = addr(P) -> true ; P = deref(This) ), E = assign('=', P, compound_lit(T, IV))
    ;   cpp_immediate_context -> E = call(id(Name), [This|As]) ; cpp_consteval_refuse(0, Name, Name, '$construct'(T, As)) ).
%% A CONSTEVAL FUNCTION NAMED AS A VALUE OUTSIDE AN IMMEDIATE FUNCTION (1.6.196; [expr.const]/11): each call is folded where it stands, so what is left of
%% one in a desugared statement is its address, `int (*p)(int) = sq;', which is clang++'s error, the function's line its note; it built, and nothing emits it
cpp_consteval_values(S, S1) :- ( nb_current('$cpp_in_lib', no), S =.. [K, L|_], memberchk(K, [expr, declaration, return]), catch('$cpp_consteval'(_), _, fail), cpp_consteval_value(S1, N), \+ cpp_immediate_context
    ->  ( catch('$cpp_ncew'(N, _, W), _, fail) -> true ; W = N ), ( cpp_eval_fn_line(N, FL) -> Ns = [n(FL, ['declared here'])] ; Ns = [] ), cpp_refuse(L, with_notes(consteval_address(W), Ns)) ; true ).
cpp_consteval_value(T, _) :- \+ compound(T), !, fail.
cpp_consteval_value(id(X), N) :- !, atom(X), ( '$cpp_consteval'(X) -> N = X ; atom_concat(N, '.fn', X), '$cpp_consteval'(N) ), !.
cpp_consteval_value(call(id(_), As), N) :- !, cpp_consteval_value(As, N).
cpp_consteval_value(T, N) :- T =.. [_|As], member(A, As), cpp_consteval_value(A, N), !.
cpp_unconsteval(base(Q0, S), base(Q, S)) :- is_list(Q0), memberchk(consteval, Q0), !, findall(X, ( member(X, Q0), X \== consteval ), Q).   % the word is the function's, no part of its result's type
cpp_unconsteval(T, T).
%% AN IMMEDIATE FUNCTION CONTEXT (C++20 [expr.const]/16, C++23's P2564; 0.198): a call of a consteval function that does not fold is no
%% immediate invocation in a consteval function's own body, and in an IMMEDIATE-ESCALATING function -- here an instance of a function
%% template that is being made -- it makes that function an immediate one, whose own calls are then folded where they stand (the
%% caller's cpp_consteval_fold): `template <class T> constexpr int prop(T x) { return cev(x); }' and `prop(4)' are 5, where the call of
%% cev was refused `consteval_call_not_constant(cev)'. A non-constexpr template is escalated too (P2564 asks the constexpr specifier, which
%% the reader keeps on no function), a program that is ill-formed and that clang++ refuses.
cpp_immediate_context :- nb_current('$cpp_fsig', S0), cpp_fsig_unwrap(S0, fsig(_, _, _, R, _, _, Qs, _)), ( nonvar(R), R = base(Q, _), memberchk(consteval, Q) -> true ; is_list(Qs), memberchk(consteval, Qs) ), !.
cpp_immediate_context :- nb_current('$cpp_in_ifce', yes), !.   % `if consteval''s compile-time branch (0.234, cpp_stmt_/3)
cpp_immediate_context :- nb_current('$cpp_cur_fn', Cur), atom(Cur), nb_getval('$cpp_making', Ms), memberchk(Cur, Ms), !,
    ( '$cpp_consteval'(Cur) -> true ; assertz('$cpp_consteval'(Cur)), cpp_trace(immediate_escalated(Cur)) ).
cpp_assign_name(member(X, M), member, X, P) :- cpp_assign_named(M, P).
cpp_assign_name(arrow(X, M), arrow, X, P) :- cpp_assign_named(M, P).
cpp_assign_name(id(operator('=')), arrow, id(this), []).
cpp_assign_name(scoped(P, operator('=')), arrow, id(this), P) :- P \== [global].
cpp_assign_named(M, _) :- var(M), !, fail.
cpp_assign_named(operator('='), []).
cpp_assign_named(scoped(P, operator('=')), P).
cpp_assign_object(Ctx, K, X0, Path, O) :- cpp_expr(Ctx, X0, X1), ( K == arrow -> cpp_arrow_object(X1, P1), X = deref(P1) ; X = X1 ), ( Path == [] -> O = X ; cpp_qual_object(X, Path, operator('='), C, O0), ( catch(ccl_type_of(O0, OT), _, fail), cpp_rec_tag(OT, Tg), atom(C), atom_concat(C, '.nv', Tg) -> O = deref(cast(ptr([], base([], [typedef(C)])), addr(O0))) ; atom(C), cpp_class_of_type_of(O0, OC), OC \== C -> O = ccast(static, ref([], base([], [typedef(C)])), O0) ; O = O0 ) ).   % (an empty base has the object's place, 1.6.294)
%   % (a base over a virtual base by its own type, 1.6.283: `e.D::operator=(a)' was `no viable overloaded '=''
%% ... of a record that writes no operator=, or none that copies while the argument is one of the class
cpp_assigns_itself(O, A) :- cpp_class_of_type_of(O, C), !, ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; Ms = [] ),
    (   \+ member(method(_, _, _, operator('='), _, _, _), Ms), \+ catch('$cpp_mt'(C, operator('='), _, _), _, fail) -> true
    ;   ( \+ cpp_written_copy_assign(C) -> true ; cpp_assign_defaulted(C, A, _) ), cpp_class_of_type_of(A, D), ( D == C -> true ; cpp_derives(D, C) ) ).
cpp_assigns_itself(O, _) :- catch(ccl_type_of(O, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), cpp_record_type(T).
%% ... a base's own that a using-declaration brings (1.6.218; [namespace.udecl]/4): `f.operator=(b)' over `struct F : D { using D::operator=; F &operator=(int); }' and a `D b' was a type error
cpp_assigns_used(O, A, [D]) :- cpp_class_of_type_of(O, C), catch('$cpp_cls_use'(C, operator('=')), _, fail), cpp_class_of_type_of(A, D), D \== C, cpp_derives(C, D), \+ cpp_written_copy_assign(D), !.
cpp_qual_object(X, Path, M, C, B) :-
    ( catch(cpp_object_base_class(Path, X, C), _, fail) -> true ; cpp_scope_class(Path, C) -> true ; cpp_qual_none(X, Path, M, none), cpp_refuse(0, qualified_member_scope(Path)) ),
    ( cpp_class_of_type_of(X, D) -> true ; cpp_qual_none(X, Path, M, C), cpp_refuse(0, qualified_member_of_unknown(C)) ),
    ( cpp_base_hops(D, C, Hops) -> cpp_hops(X, Hops, B) ; cpp_qual_none(X, Path, M, C), cpp_refuse(0, qualified_member_not_a_base(C, D)) ).
%% ... ONE THAT IS NO BASE OF THE OBJECT'S CLASS (1.6.238; [class.access.base]/6, [basic.lookup.qual]): `q->D::who()' over a `B *q' is clang++'s `'D::who' is
%% not a member of class 'B'', after `no member named' of a D that has it not, and a path of one name that nothing declares its `use of undeclared identifier'
cpp_not_base_of(C, X) :- cpp_class_of_type_of(X, D), !, \+ cpp_base_hops(D, C, _).
cpp_not_base_of(C, X) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, base(_, [struct(D, _)])), _, fail), atom(D), D \== C.   % a plain struct
cpp_qual_none(_, _, M, _) :- ( M == none ; nb_getval('$cpp_in_lib', yes) ), !.
cpp_qual_none(_, [N], _, none) :- atom(N), \+ cpp_known_scope(N), !, cpp_refuse_prog(fault(['use of undeclared identifier \'', N, '\''])).
cpp_qual_none(_, _, _, none) :- !.
cpp_qual_none(X, Path, M, C) :- ( atom(M) -> cpp_no_member_named(C, M), M1 = M ; M = operator(Op), atom(Op) -> atom_concat(operator, Op, M1) ; M = dtor(N) -> atom_concat('~', N, M1) ), catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), cpp_record_type(T1), catch(ir_type_text(T1, S), _, fail), ( cpp_path_text(Path, PT) -> true ; ir_type_text(base([], [struct(C, none)]), PT0), atom_concat(PT0, '::', PT) ), !, cpp_refuse_prog(fault(['\'', PT, M1, '\' is not a member of class \'', S, '\''])).
cpp_qual_none(_, _, _, _).
%% ... THE NAME FIRST IN THE OBJECT'S CLASS (1.6.196; [basic.lookup.classref]/4, [class.pre]/2): `d.Base::b' over `struct D : Base' of a
%% namespace names D's own base by its injected-class-name, whatever the file's `struct Base' is; it was refused by name
cpp_object_base_class([N], X, C) :- atom(N), cpp_class_of_type_of(X, D), nb_getval('$cpp_in_lib', no), cpp_injected_up([D], [], N, [C0|Ks]), \+ ( member(K, Ks), K \== C0, \+ cpp_derives(C0, K) ), !, C = C0.   % the nearest one hides the others (1.6.282; [basic.lookup.classref]/4): `p.P::f()' of a q::P derived from ::P is its own
cpp_object_base_class([N], X, C) :- atom(N), cpp_class_of_type_of(X, D), cpp_injected_up([D], [], N, Ks), sort(Ks, [C0]), !, C = C0.
cpp_object_base_class([N], X, C) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(X, D), ( K = D ; cpp_conv_base(D, K) ), cpp_class_typedef(K, N, T), !, cpp_in_class(K, cpp_type(T, T1)), cpp_class_of_type(T1, C).   % ... or a member type of its class (1.6.282): `v.Base::b()'
cpp_injected_up([], _, _, []).
cpp_injected_up([K|Ks], Seen, N, Cs) :- ( memberchk(K, Seen) -> cpp_injected_up(Ks, Seen, N, Cs) ; ( catch('$cpp_inst'(K, inst(TN, _)), _, fail) -> true ; TN = K ), ( cpp_tmpl_short(TN, N) -> Cs = [K|Cs1] ; Cs = Cs1 ),   % (an instance's by its template's name, `T1<B>', whose key ends in B)
    ( catch(cpp_direct_bases(K, Bs), _, fail) -> true ; Bs = [] ), append(Ks, Bs, Ks1), cpp_injected_up(Ks1, [K|Seen], N, Cs1) ).
cpp_qual_member(B, C, N, E) :- cpp_data_member(C, N, Hops), !, cpp_hops(B, Hops, B1), E = member(B1, N).
cpp_qual_member(_, C, N, E) :- cpp_static_through_object(C, N, E), !.
cpp_qual_member(_, C, N, _) :- cpp_no_member_named(C, N), cpp_refuse(0, no_member(C, N)).
%% a member that the program's class has not, by a path: clang++'s `no member named 'zip' in 'A'' (1.6.214); `A::zip();' was `not lowered yet: no_member('A', zip, 0)'
cpp_no_path_member(E) :- ( E = scoped(Path, N), atom(N), catch(cpp_scope_class(Path, C), _, fail) -> cpp_no_member_named(C, N) ; true ).   % ... a decltype's operand
cpp_no_member_named(C, N) :- ( nb_getval('$cpp_in_lib', no), atom(C), atom(N), \+ cpp_has_member(C, N) -> cpp_refuse_prog(no_member_named(C, N)) ; true ).
cpp_qual_call(X, Path, M, As, E) :- cpp_qual_object(X, Path, M, C, B), atom(M), \+ cpp_class_method(C, M, _, _, _, _), catch(cpp_data_member(C, M, _), _, fail), !, cpp_qual_member(B, C, M, F), cpp_expr(none, call('$cpp_walked'(F), As), E).   % a member that is called through, `p->N::f(6)' (1.6.214)
cpp_qual_call(X, Path, M, As, E) :- cpp_qual_object(X, Path, M, C, B),
    ( cpp_method_on(B, C, M, As, Name, Hops) -> true ; cpp_no_member_named(C, M), ( nb_getval('$cpp_in_lib', no), atom(M), \+ cpp_lib_class(C) -> cpp_home_call(none, C, C, B, M, As, _) ; true ), length(As, K), cpp_refuse(0, no_member(C, M, K)) ),
    cpp_fill_defaults(Name, As, As1),
    ( cpp_static_method(C, M, Name) -> P = nullptr ; cpp_hops(B, Hops, B1), P = addr(B1) ),
    cpp_object_arg(Name, P, Obj), E = call(id(Name), [Obj|As1]).
cpp_qual_name(M) :- ( atom(M) ; M = operator(_) ), !.
%% `std::move(x).m' IS `std::move(x.m)' ([expr.ref]/6, 0.121): a member of an xvalue is an xvalue, and the move belongs to the member -- on the object it is a move of a
%% class that holds no owner, which the safe part refuses (libc++ 18's `std::forward<decltype(__rhs_alt)>(__rhs_alt).__value' is the same shape, a call, and needs no rewriting)
%% THE MOVE OF THE MEMBER IS WRITTEN AS ANY MOVE IS (1.6.219; cpp_move_form/2): `int &&k = std::move(s).k;' over an int or an array was the check's `move
%% of a non-owner: 's.k'', where `std::move(s.k)' was taken
cpp_xvalue_member(X, E) :- cpp_moved_base(X, Y), !, ( nb_getval('$cpp_in_lib', no), Y = member(B, M), cpp_member_is_ref(B, M) -> E = Y ; cpp_move_value(Y, E) ).   % (a reference member names its object, an lvalue, 1.6.246)
cpp_xvalue_member(E, E).
cpp_moved_base(member(move(Y), N), member(Y, N)) :- !.
%% `x->m' WITH x A CLASS OBJECT goes through its `operator->' ([over.ref]): `(x.operator->())->m', again until a pointer
%% -- how a unique_ptr's node is reached, `__h->__get_value()' in libc++'s __tree; left as an arrow on a struct it
%% typed as nothing and every call through it refused cannot_deduce
cpp_arrow_object(X, P) :- cpp_class_of_type_of(X, C), cpp_method_on(X, C, operator('->'), [], Name, Hops), !, cpp_op_access(C, operator('->')),
    cpp_hops(X, Hops, Base), cpp_object_arg(Name, addr(Base), Obj), cpp_op_dispatched(X, C, operator('->'), Hops, call(id(Name), [Obj]), P0), cpp_arrow_object(P0, P).
cpp_arrow_object(X, _) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(X, C), \+ cpp_lib_class(C), cpp_op_class(C, '->', _), \+ catch('$cpp_mt'(C, operator('->'), _, _), _, fail), !, ( cpp_op_notes('->', X, [], Ns) -> true ; Ns = [] ), cpp_noted(no_viable_arrow, Ns, W), cpp_refuse_stmt(W).   % ... of a const object or of an rvalue that its operator fits not (1.6.281): it was `member reference type 'V' is not a pointer'
cpp_arrow_object(X, X).
cpp_static_through_object(C, N, V) :- cpp_static_value(C, N, V), !.                    % a static const with a constant: the constant, as `C::value' folds
cpp_static_through_object(C, N, id(Name)) :- cpp_static_use(C, N, Name).
%% ... whose object expression is evaluated all the same ([expr.ref]/1; 1.6.219): `next().total' and `next().total++' over a static `total' never called next, with no word
cpp_static_object_kept(X, X1, E, comma(cast(base([], [void]), X1), E)) :- nb_getval('$cpp_in_lib', no), cpp_term_calls(X), !.
cpp_static_object_kept(_, _, E, E).
%% THE SCALAR THREE-WAY COMPARISON IS <compare>'S CLASS where the header is in ([expr.spaceship]/4, /5; 0.101):
%% `std::strong_ordering' for integers and pointers, `std::partial_ordering' for floating operands, each libc++'s own
%% class -- one `signed char' holding -1, 0, 1, and -127 for unordered (`_NCmpResult::__unordered') -- built as the
%% aggregate its private constructor would build, so `o < 0', `o == 0', `std::is_lt(o)' and `o == strong_ordering::
%% greater' go to the hidden friends the header writes. Without <compare> the class is not there, and the comparison is
%% ill-formed ([expr.spaceship]/1, [cmp.categories.pre]/3; 1.6.219): it was an int, taken with no word.
%% EACH OPERAND IS EVALUATED ONCE (1.6.219): the two comparisons that make the value named each operand twice, and `nx() <=> nx()'
%% called nx four times, `i++ <=> 2' stepped i twice, `*p++ <=> *q++' stepped each pointer twice, with no word, in every version since
%% 0.101. An operand that has an effect is held in a variable, and so are the two of one name, or of an integer and a floating type, whose words are said once
cpp_scalar_ordering(A, B, E) :-
    ( ( cpp_arg_type(A, AT), ccl_is_float(AT) ; cpp_arg_type(B, BT), ccl_is_float(BT) ) -> Kind = partial ; Kind = strong ),
    ( nb_getval('$cpp_in_lib', no) -> cpp_spaceship_operands(A, B) ; true ),
    ( cpp_ordering_class(Kind, C) -> true ; nb_getval('$cpp_in_lib', no) -> atomic_list_concat(['cannot use builtin operator ''<=>'' because type ''std::', Kind, '_ordering'' was not found; include <compare>'], W), cpp_refuse_stmt(fault([W])) ; fail ), !,
    ( cpp_spaceship_held(A, B, T) -> cpp_spaceship_hold(A, T, A1, D1), cpp_spaceship_hold(B, T, B1, D2) ; A1 = A, B1 = B, D1 = none ),
    ( Kind == partial -> V0 = cond(bin('<', A1, B1), int(-1), cond(bin('>', A1, B1), int(1), cond(bin('==', A1, B1), int(0), int(-127)))) ; V0 = bin('-', bin('>', A1, B1), bin('<', A1, B1)) ),
    ( D1 == none -> V = V0 ; V = stmt_expr(block([D1, D2, expr(0, V0)])) ), cpp_ordering_value(C, V, E).
cpp_scalar_ordering(A, B, bin('-', bin('>', A, B), bin('<', A, B))).
cpp_spaceship_held(A, B, T) :- ( cpp_term_calls(A) -> true ; cpp_term_calls(B) -> true ; ir_same_operand(A, B) -> true ; cpp_arg_type(A, TA), cpp_arg_type(B, TB), ( ccl_is_float(TA) -> \+ ccl_is_float(TB) ; ccl_is_float(TB) ) ), !, ( catch(cpp_spaceship_common(A, B, T0), _, fail) -> T = T0 ; T = none ).
cpp_spaceship_common(A, B, T) :- cpp_arg_type(A, TA0), cpp_arg_type(B, TB0), ccl_unref(TA0, TA1), ccl_unref(TB0, TB1), ccl_resolve_type(TA1, TA), ccl_resolve_type(TB1, TB), ( ccl_is_float(TA) ; ccl_is_float(TB) ), ccl_usual(TA, TB, T).
cpp_spaceship_hold(X, T0, id(N), declaration(0, none, T, [var(N, T, X)])) :- ccl_gensym('$cmp', N), ( T0 \== none -> T = T0 ; cpp_arg_type(X, T1), T1 \== unknown, cpp_decayed(T1, T) ), ccl_declare(N, T).
%% ... the operands that the built-in operator takes not ([expr.spaceship]/2 to /7): one bool, two enumerations, a null pointer's constant; and one whose usual conversion narrows
cpp_spaceship_operands(A, B) :- A \== nullptr, B \== nullptr, cpp_ptr_operands('<=>', A, B), fail.   % a pointer beside an integer or a pointer of another type (1.6.291)
cpp_spaceship_operands(A, B) :- cpp_arg_type(A, TA0), cpp_arg_type(B, TB0), TA0 \== unknown, TB0 \== unknown, ccl_unref(TA0, TA), ccl_unref(TB0, TB), catch(( ccl_resolve_type(TA, RA), ccl_resolve_type(TB, RB) ), _, fail), !,
    (   ( ( A == nullptr ; B == nullptr ) -> true ; ir_bool_type(RA) -> \+ ir_bool_type(RB) ; ir_bool_type(RB) -> true ; cpp_enum_named(TA, EA), cpp_enum_named(TB, EB), EA \== EB -> true ; cpp_enum_named(TA, _), ccl_is_float(RB) -> true ; cpp_enum_named(TB, _), ccl_is_float(RA) ) -> cpp_spaceship_text(A, TA, SA), cpp_spaceship_text(B, TB, SB), cpp_refuse_stmt(fault(['invalid operands to binary expression (''', SA, ''' and ''', SB, ''')']))
    ;   ccl_is_integer(RA), ccl_is_integer(RB), ccl_usual(RA, RB, T), \+ ir_signed(T), ( X = A, TX = TA, RX = RA ; X = B, TX = TB, RX = RB ), ir_signed(RX) -> ir_type_aka(TX, SX), ir_type_aka(T, S),
        ( catch(cpp_with_ce(cpp_const_value(X, V)), _, fail), integer(V) -> ( V >= 0 -> true ; cpp_refuse_stmt(fault(['argument to ''operator<=>'' evaluates to ', V, ', which cannot be narrowed to type ''', S, '''']) ) ) ; cpp_refuse_stmt(fault(['argument to ''operator<=>'' cannot be narrowed from type ''', SX, ''' to ''', S, '''']) ) )
    ;   member(RX-X, [RA-A, RB-B]), cpp_enum_named(RX, _), ccl_usual(RA, RB, T), ir_signed(T), \+ ir_signed(RX), ccl_size_of(RX, Z1), ccl_size_of(T, Z2), Z1 >= Z2, \+ ( catch(cpp_with_ce(cpp_const_value(X, V)), _, fail), integer(V), V < 1 << (Z2 * 8 - 1) ) -> ( X == A -> TX = TA ; TX = TB ), ir_type_aka(TX, SX), ir_type_aka(T, S), cpp_refuse_stmt(fault(['argument to ''operator<=>'' cannot be narrowed from type ''', SX, ''' to ''', S, '''']))   % an enumeration over an unsigned int, which int does not hold (1.6.296)
    ;   RA = ptr(_, PA), catch(ccl_resolve_type(PA, fn(_, _, _)), _, fail), RB = ptr(_, PB), catch(ccl_resolve_type(PB, fn(_, _, _)), _, fail) -> ( \+ nb_current('$cpp_uneval', yes), ir_same_operand(A, B) -> cpp_warn(self_cmp('''std::strong_ordering::equal''')) ; true ), ir_type_aka(TA, SA), ir_type_aka(TB, SB), cpp_refuse_stmt(fault(['ordered comparison of function pointers (''', SA, ''' and ''', SB, ''')']))
    ;   \+ nb_current('$cpp_uneval', yes), ir_same_operand(A, B), \+ ccl_is_float(RA), \+ catch(ccl_const_eval(A, _), _, fail) -> cpp_warn(self_cmp('''std::strong_ordering::equal'''))
    ;   true ).
cpp_spaceship_operands(_, _).
cpp_spaceship_text(X, T, S) :- ( X == nullptr -> S = 'std::nullptr_t' ; ir_type_aka(T, S) ).
cpp_ordering_class(Kind, C) :- ( Kind == partial -> C = partial_ordering ; Kind == weak -> C = weak_ordering ; C = strong_ordering ),
    ( cpp_class_l(C, _) -> true ; cpp_hdr_item(C, _), cpp_hdr_join(C), cpp_class_l(C, _) ).
cpp_ordering_value(C, V, compound_lit(base([], [typedef(C)]), init([item([], cast(base([], [signed, char]), V))]))).
%% ... AND FALSE FOR A CALL OF A FUNCTION DECLARED WITHOUT `noexcept' (0.110; [expr.unary.noexcept]/3: a
%% potentially-throwing function called): a free function of the program's own whose name no noexcept declaration
%% noted (ccl_nothrow, the reader's), or a method of the program's own class none of whose overloads of that name is
%% declared noexcept; AND A LIBRARY'S (0.193, libc++'s exceptions configuration): a free function or function template
%% that a header declares and whose name no noexcept declaration of the header noted (ccl_lib_nothrow/1, the library's
%% set, which a summary carries), called by its name or a qualified one (`std::stoi(s)', `std::max(a, b)'), and a member
%% function of a library class -- its own, a member template's, else the first base's that declares the name -- none of
%% whose declarations of the name is noexcept (`v.at(0)', `s.c_str()' noexcept). Until 0.193 a library function stayed
%% true, as libc++ ran its no-exceptions configuration (0.50). A destructor is implicitly noexcept ([except.spec]/9).
cpp_nx_throws(_, E) :- cpp_term_mentions_functor(E, throw), !.
cpp_nx_throws(Ctx, E) :- cpp_nx_call(E, C), cpp_nx_throwing(Ctx, C), !.
%% ... AND BY THE OPERATOR FUNCTIONS THAT IT NAMES (1.6.214; [expr.unary.noexcept]/3, [except.spec]/7): `noexcept(a + b)' over a member or a free `operator+' that is not noexcept, `a[1]', `(int)a', `++a' and the
%% rest were true, WITH NO WORD, and a function whose noexcept asks one as well. The operand is walked, and each operator's or conversion's function that the walk calls is held to its own declaration
cpp_nx_throws(Ctx, E) :- nb_getval('$cpp_in_lib', no), cpp_nx_operates(E), catch(cpp_unevaluated(cpp_expr(Ctx, E, D)), _, fail), ck_sub_term(X, D), compound(X), X = call(id(F), _), atom(F), cpp_nx_op_throws(F), !.
%% ... AND BY A NEW-EXPRESSION, A `dynamic_cast' TO A REFERENCE, A `typeid' OF WHAT A POINTER NAMES, A TEMPORARY'S DESTRUCTOR AND A `delete' (1.6.214; [expr.unary.noexcept]/3, clang's canThrow): `noexcept(new int)'
%% was true. A placement at an address, and one of `std::nothrow', throw as their constructor does
cpp_nx_throws(Ctx, E) :- nb_getval('$cpp_in_lib', no), cpp_nx_part(E, X), cpp_nx_part_throws(Ctx, X), !.
cpp_nx_part(T, _) :- ( \+ compound(T) ; T = noexcept_expr(_) ; T = lambda(_, _, _, _) ; functor(T, F, _), memberchk(F, [sizeof, sizeof_type, alignof_type, alignof_expr, decltype, base, ptr, ref, rref, arr, fn]) ), !, fail.
cpp_nx_part(new_at(As, N), X) :- !, ( X = new_at(As, N) ; member(A, As), cpp_nx_part(A, X) ; N =.. [_, _|Es], member(E, Es), cpp_nx_part(E, X) ).
cpp_nx_part([Y|Ys], X) :- !, member(A, [Y|Ys]), cpp_nx_part(A, X).
cpp_nx_part(T, T).
cpp_nx_part(T, X) :- T =.. [_|As], member(A, As), cpp_nx_part(A, X).
cpp_nx_part_throws(Ctx, new_at(As, N)) :- !, As = [A], cpp_nx_new_of(N, T, Is), ( A = scoped([std], nothrow) ; A = id(nothrow) ; cpp_quiet_type(Ctx, A, _, AT), AT \== unknown, ccl_unref(AT, AT1), catch(ccl_resolve_type(AT1, AT2), _, fail), ( AT2 = ptr(_, _) ; AT2 = arr(_, _) ) ), !, cpp_nx_make_throws(T, Is).
cpp_nx_part_throws(_, N) :- cpp_nx_new_of(N, T, Is), !, ( catch(cpp_type(T, T1), _, fail), cpp_class_of_type(T1, C), cpp_nx_method_quals(C, operator(new), [_|_]) -> ( cpp_nx_method_throws(C, operator(new)) -> true ; cpp_nx_make_throws(T, Is) ) ; true ).
cpp_nx_part_throws(_, ccast(dynamic, T, _)) :- ( T = ref(_, _) ; T = rref(_, _) ).
cpp_nx_part_throws(Ctx, typeid(E)) :- ( E = deref(_) ; E = index(_, _) ), cpp_quiet_type(Ctx, E, _, T), T \== unknown, ccl_unref(T, T1), cpp_class_of_type(T1, C), cpp_polymorphic(C).
cpp_nx_part_throws(_, call(F, _)) :- ( F = id(N) ; F = scoped(_, _), N = F ), ( cpp_nx_scoped_type(N, T) -> true ; atom(N), \+ cpp_local(N), catch('$cpp_clsl'(N, _), _, fail), T = base([], [typedef(N)]) ), cpp_class_of_type(T, C), \+ cpp_dtor_nothrow(C).
cpp_nx_part_throws(Ctx, D) :- ( D = delete(E) ; D = delete_array(E) ), cpp_quiet_type(Ctx, E, _, T0), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, ptr(_, T)), _, fail), cpp_class_of_type(T, C), \+ cpp_dtor_nothrow(C).
cpp_nx_new_of(global(N), T, Is) :- cpp_nx_new_of(N, T, Is).
cpp_nx_new_of(new_default(T), T, []).
cpp_nx_new_of(new(T, Is), T, Is).
cpp_nx_new_of(new_array(T, _), T, []).
cpp_nx_new_of(new_brace(T, Is), T, Is).
cpp_nx_new_of(new_array_init(T, _, _), T, []).
%% ... an object of the type made of the arguments, by a constructor that may throw
cpp_nx_make_throws(T0, Is) :- catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), ( Is == [] -> true ; \+ cpp_aggregate_class(C) ), cpp_nx_arg_values(Is, ATs), \+ cpp_nothrow_q(cpp_nothrow_ctor(T, ATs)).
cpp_nx_operates(E) :- compound(E), E \= lambda(_, _, _, _), E \= noexcept_expr(_), ( functor(E, F, _), memberchk(F, [bin, assign, neg, pos, not, bitnot, deref, index, preinc, predec, postinc, postdec, arrow, cast, ccast]) -> true ; E =.. [_|As], member(A, As), cpp_nx_operates(A) ), !.
cpp_nx_op_throws(F) :- sub_atom(F, B, _, _, '.op.'), !, sub_atom(F, 0, B, _, C), catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(M, Ms), M = method(_, Qs, _, operator(_), Ps, _, _), catch(cpp_member_mangled(C, M, F0), _, fail), F0 == F, !, \+ cpp_qs_nothrow(C, Qs, Ps).
cpp_nx_op_throws(F) :- '$cpp_fn'(N, _, Ps, D, _), atom(N), sub_atom(N, 0, _, _, 'op.'), catch(cpp_fn_name(N, Ps, D, F0), _, fail), F0 == F, !, \+ ccl_set_has('$cpp_nxfns', F), \+ cpp_nx_named_value(F, true), 
    \+ ( nb_current('$ccl_nxkeys', Ks), member(k(operator(Op), Ts, _), Ks), findall(T, ( member(P, Ps), cpp_param_type_of(P, T) ), Ts1), Ts1 == Ts, catch(cpp_free_operator(Op, Ps, N1), _, fail), N1 == N ).
%% NOEXCEPT ENFORCED (0.110; [except.spec]/5): an exception that leaves a noexcept function calls std::terminate. Where
%% the PROGRAM throws (only its own throws exist: libc++ runs without exceptions, 0.50), the body of each of its noexcept
%% functions and methods is `try { body } catch (...) { std::terminate(); }' -- the handler found in the search phase,
%% as clang's terminate landing pad is; its kind `terminate' runs NO destructor of the scopes the exception leaves on the
%% way (clang's pad calls terminate first, and a local's destructor does not print), ir_unwind_to.
cpp_nx_wrap(L, block(Is), block([try(L, block(Is), [catch(terminate, block([expr(L, eh_terminate)]))])])) :-
    nb_current('$cpp_throws', yes), nb_getval('$cpp_in_lib', no), cpp_nx_may_throw(Is), !.
cpp_nx_wrap(_, B, B).
%% a body that can throw: one that calls, or one that throws itself (0.199: `void d(int v) noexcept { if (v > 0) throw v; }'
%% was no guard's, and its exception left it where clang++ calls std::terminate)
cpp_nx_may_throw(Is) :- ( cpp_term_mentions_functor(Is, call) ; cpp_term_mentions_functor(Is, throw) ), !.
cpp_nx_call(T, T) :- compound(T), T = call(_, _).
cpp_nx_call(T, C) :- compound(T), T \= noexcept_expr(_), T \= lambda(_, _, _, _), T =.. [_|As], member(A, As), cpp_nx_call(A, C).
%% A CALL OF A FUNCTION WITH A CONDITIONAL NOEXCEPT (0.199; [except.spec]/2, /13): the callee the call resolves to -- a
%% function template's instance, an overload -- desugared unevaluated, and its condition evaluated under its bindings
%% (cpp_nx_named_value/2): `noexcept(f(1))' of `template <class T> void f(T) noexcept(sizeof(T) > 4)' is false and
%% `noexcept(f(1.0))' true, and libc++ 18's `std::__invoke' answers `is_nothrow_invocable' by its callee's type. Every
%% condition but `false' was taken as holding until 0.199. A call it cannot resolve takes the rules below.
%% ... BUT FIRST THE CONSTRUCTORS THE CALL RUNS (0.200; [except.spec]/6: an implicit call of a constructor for a function
%% argument): a by-value parameter of a class is initialized by the constructor that takes the argument, and a reference to a
%% class bound to a value that is no object of it by the temporary's -- for a function template whose arguments the call
%% gives, its parameters substituted, and for a plain function of one overload of the call's arity; a temporary `T(args)' or
%% `T{args}' of a class by its constructor. A prvalue of the parameter's class initializes it with no constructor (C++17's
%% elision). libc++ 18's `is_nothrow_convertible' is `noexcept(__test_noexcept<_To>(declval<_Fm>()))' over `template <class
%% _Tp> void __test_noexcept(_Tp) noexcept;', and each such call was nothrow whatever constructor ran: `noexcept(g(1))' over
%% `void g(TH) noexcept' and `TH(int)' that may throw was 1, as was `noexcept(h(TH(1)))'
%% ... and A MEMBER FUNCTION THAT ITS CLASS'S WORDS NAME BARE, a static one or not, an enclosing class's static one too (1.6.214): `noexcept(f())' in a body, a constant or a noexcept specification of the class was true for a
%% declaration that says nothing, WITH NO WORD. Where some overloads of the name are noexcept and some are not, the one that the call takes says
cpp_nx_throwing(Ctx, call(F, As)) :- ( F = id(M) ; F = tmpl(M, _) ), cpp_nx_own_method(Ctx, M, C), !, cpp_nx_own_throws(Ctx, C, M, F, As).
cpp_nx_throwing(_, call(F0, As)) :- As \== [], cpp_nx_given_targs(F0, F, TAs), length(As, N), cpp_nx_tmpl_params(F, N, TPs, Ps0),
    catch(cpp_bind_targs(TPs, TAs, B), _, fail), cpp_subst(Ps0, B, Ps), cpp_nx_args_init_throw(Ps, As), !.
cpp_nx_throwing(_, call(id(F), As)) :- As \== [], atom(F), \+ cpp_local(F), \+ '$cpp_tmplh'(F, _, _, _), \+ ccl_fn_template(F), length(As, N),
    findall(K-Ps, ( '$cpp_fn'(F, K, Ps, _, _), length(Ps, N) ), [K0-Ps0|KPs]), \+ ( member(K1-_, KPs), K1 \== K0 ),
    cpp_nx_args_init_throw(Ps0, As), !.
cpp_nx_throwing(Ctx, call(id(F), As)) :- As \== [], atom(F), \+ cpp_local(F), \+ '$cpp_tmplh'(F, _, _, _), \+ ccl_fn_template(F), length(As, N),   % ... AND OF THE OVERLOAD THE CALL RESOLVES TO where several take as many (0.205): `noexcept(ov3(1))' over `void ov3(TH) noexcept;' and `void ov3(const char *) noexcept;' was 1
    findall(K, ( '$cpp_fn'(F, K, Ps, _, _), length(Ps, N) ), Ks), sort(Ks, [_, _|_]),
    cpp_nx_instance_params(Ctx, call(id(F), As), Ps0), cpp_nx_args_init_throw(Ps0, As), !.
%% ... OF THE OVERLOAD THAT THE CALL TAKES, where the declarations of a constructor's count and of a member function's name differ (1.6.238; [expr.unary.noexcept]/3):
%% `noexcept(v.a(1))' over `void a() noexcept; void a(int);' was true, and `noexcept(A(1))' over `A(int) noexcept; A(double);' false
cpp_nx_throwing(Ctx, call(F, As)) :- As \== [], nb_getval('$cpp_in_lib', no), cpp_nx_class_called(F, C), cpp_nx_ctor_mixed(C, As), cpp_nx_taken(Ctx, call(F, As), V), !, V == throws.
%% ... a constructor template's by the instance that the call takes (1.6.244): `noexcept(P(1))' over `template <class U> P(U) noexcept(sizeof(U) == 1)' was true
cpp_nx_throwing(Ctx, call(F, As)) :- As \== [], nb_getval('$cpp_in_lib', no), cpp_nx_class_called(F, C), '$cpp_mt'(C, ctor, _, ctor(_, Qs, _, _, _)), memberchk(noexcept(_), Qs), !,
    catch(cpp_unevaluated(cpp_expr(Ctx, call(F, As), D)), _, fail), cpp_nx_call(D, call(id(I), _)), atom(I), cpp_nx_member_symbol(I, C), '$cpp_nxdef'(I, _, _, _), !, cpp_nx_named_value(I, false).
cpp_nx_throwing(_, call(F, As)) :- F = tmpl(_, _), nb_getval('$cpp_in_lib', no), cpp_nx_class_called(F, C), \+ ( As \== [], cpp_aggregate_class(C) ), cpp_nx_arg_values(As, ATs), !, \+ cpp_nothrow_q(cpp_nothrow_ctor(base([], [typedef(C)]), ATs)).   % (a template-id's, `noexcept(P<S>(1))')
cpp_nx_throwing(Ctx, call(F, As)) :- nb_getval('$cpp_in_lib', no), cpp_nx_callee_class(Ctx, F, C, M),
    cpp_nx_method_quals(C, M, QL), cpp_nx_mixed(QL), cpp_nx_taken(Ctx, call(F, As), V), !, V == throws.
cpp_nx_throwing(_, call(id(C), As)) :- cpp_nx_class_named(C, T), cpp_nx_arg_values(As, ATs), \+ cpp_nothrow_q(cpp_nothrow_ctor(T, ATs)), !.
cpp_nx_throwing(_, call(id(C), [])) :- atom(C), nb_getval('$cpp_in_lib', no), \+ cpp_local(C), catch('$cpp_clsl'(C, _), _, fail), \+ '$cpp_fn'(C, _, _, _, _), cpp_aggregate_class(C), \+ cpp_nothrow_q(cpp_nothrow_ctor(base([], [typedef(C)]), [])), !.   % ... an aggregate's temporary by its members' constructors (1.6.218): `noexcept(T())' over `struct T { M m; }' was true where M() may throw
cpp_nx_throwing(_, call(F, As)) :- ( F = scoped(_, _) -> N = F ; F = id(N) ), cpp_nx_scoped_type(N, T), cpp_class_of_type(T, C), ( As == [] ; \+ cpp_aggregate_class(C) ), cpp_nx_arg_values(As, ATs), \+ cpp_nothrow_q(cpp_nothrow_ctor(T, ATs)), !.
cpp_nx_throwing(Ctx, call(F0, As)) :- cpp_nx_fn_named(F0, F), cpp_nx_maybe_cond(F), cpp_nx_callee_value(Ctx, call(F0, As), V), V == false, !.   % a condition that holds says the callee does not throw, and the clauses below still ask its arguments' initialization (0.232: the program's plain noexcept is a condition too, `noexcept(dt(1, 2))' over `void dt(T, TH) noexcept' false)
%% ... and `__builtin_invoke(f, args...)' (0.199; libc++ 21's `is_nothrow_invocable' asks `noexcept(__builtin_invoke(...))'): the
%% callable's own type says -- a pointer or a reference to a function its noexcept mark, a pointer to member function its
%% member function type's, a pointer to data member never throws, a class its call operator's declarations
cpp_nx_throwing(_, call(id('__builtin_invoke'), [F|_])) :- !, cpp_nx_invoke_throws(F).
%% ... a callee in parentheses, `noexcept((g)())', an overload of a name of which another is noexcept, `noexcept(g(1))' beside `void g() noexcept', and a function declared by a typedef of its type (1.6.218): each was true
cpp_nx_throwing(Ctx, call(member(X, M), As)) :- atom(M), nb_getval('$cpp_in_lib', no), cpp_nx_object_class(X, C), catch('$cpp_mt'(C, _, _, method(_, Qs, _, M, _, _, _)), _, fail), memberchk(noexcept(_), Qs), cpp_nx_callee_value(Ctx, call(member(X, M), As), V), !, V == false.   % ... a member template's by the instance that the call takes (1.6.221): `noexcept(l.m(1))' over `noexcept(sizeof(T) > 4)' was true
cpp_nx_throwing(Ctx, call(paren_callee(F), As)) :- !, cpp_nx_throwing(Ctx, call(F, As)).
cpp_nx_throwing(Ctx, call(id(F), As)) :- atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), ccl_nothrow(F), cpp_bare_name(F, B), ccl_nm_get('$ccl_nothrows', B, Ks), once(( member(k(B, _, _)-e(_, _, S0), Ks), \+ memberchk(S0, [none, false]) )), length(As, N), findall(Ps, ( '$cpp_fn'(F, _, Ps, _, _), length(Ps, N) ), Pss0), Pss0 \== [], ( Pss0 = [_, _|_], cpp_nx_instance_params(Ctx, call(id(F), As), Ps0) -> Pss = [Ps0] ; Pss = Pss0 ),
    \+ ( member(Ps1, Pss), findall(T, ( member(P, Ps1), cpp_param_type_of(P, T) ), Ts), member(k(B, Ts1+_, _)-e(_, _, S1), Ks), \+ memberchk(S1, [none, false]), Ts1 == Ts ), !.   % (by each declaration's own word, GNU's attribute and a noexcept of a condition too, and no member function's, 1.6.219: `__attribute__((nothrow)) int k(int)' was one that throws)
cpp_nx_throwing(_, call(id(F), _)) :- atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), \+ ccl_nothrow(F), \+ '$cpp_fn'(F, _, _, _, _), catch(ccl_gdeclared(F, T0), _, fail), T0 = base(_, [typedef(_)]), catch(ccl_resolve_type(T0, FT), _, fail), FT = fn(_, _, _), \+ cpp_fn_type_nx(FT), !.
cpp_nx_throwing(_, call(id(F), _)) :- atom(F), \+ ccl_nothrow(F), '$cpp_fn'(F, _, _, yes, own(_)), \+ ccl_declared(F, ptr(_, _)).
cpp_nx_throwing(_, call(id(F), _)) :- atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), \+ ccl_nothrow(F), \+ ccl_lib_nothrow(F), '$cpp_fn'(F, K, _, no, decl(_, _)), \+ '$cpp_fn'(F, _, _, yes, _), \+ catch('$cpp_hdr_decl'(F, K), _, fail), \+ catch('$cpp_lib'(F), _, fail).   % one of the program that is declared alone (1.6.214): `int g();' and `noexcept(g())' was true, with no word
cpp_nx_throwing(_, call(id(F), _)) :- atom(F), \+ '$cpp_fn'(F, _, _, yes, own(_)), \+ cpp_local(F), \+ ccl_lib_nothrow(F), \+ ccl_nothrow(F), cpp_nx_lib_fn(F).
cpp_nx_throwing(Ctx, call(scoped(_, F), As)) :- atom(F), cpp_nx_throwing(Ctx, call(id(F), As)).   % `std::stoi(s)': the name as the flattening has it
cpp_nx_throwing(Ctx, call(tmpl(F, TAs), As)) :- atom(F), \+ ( nb_getval('$cpp_in_lib', no), cpp_nx_maybe_cond(F), cpp_nx_callee_value(Ctx, call(tmpl(F, TAs), As), true) ), cpp_nx_throwing(Ctx, call(id(F), As)).   % A FUNCTION TEMPLATE'S CALL WITH ITS ARGUMENTS GIVEN (0.199): `dv<T>()', `std::declval<T>()', by the template's name
cpp_nx_throwing(Ctx, call(scoped(_, tmpl(F, _)), As)) :- atom(F), cpp_nx_throwing(Ctx, call(id(F), As)).
cpp_nx_throwing(_, call(id(F), _)) :- atom(F), \+ cpp_local(F), \+ ccl_nothrow(F), cpp_nx_prog_fn_template(F).   % ... and a function template of the program declared without `noexcept' (0.199): it was no call that throws
cpp_nx_throwing(_, call(member(O, M), As)) :- atom(M), ( cpp_class_of_type_of(O, C) -> true ; cpp_nx_value_class(O, C) ), cpp_nx_method_call_throws(C, M, As).   % the object a temporary too (0.205): `noexcept(P().h())' of `void h() noexcept(false)' was 1, the inference typing no class's name called
cpp_nx_throwing(_, call(arrow(P, M), As)) :- atom(M), ccl_type_of(P, T), ccl_unref(T, ptr(_, PT)), cpp_class_of_type(PT, C), cpp_nx_method_call_throws(C, M, As).
cpp_nx_throwing(Ctx, call(F, As)) :- nb_getval('$cpp_in_lib', no), ( F = arrow(O, M) ; F = member(O, M) ), atom(M), catch(cpp_class_ctx(_), _, fail), cpp_quiet_type(Ctx, O, _, T0), ( F = arrow(_, _) -> ccl_unref(T0, T1), catch(ccl_resolve_type(T1, ptr(_, T)), _, fail) ; ccl_unref(T0, T) ), cpp_class_of_type(T, C), cpp_nx_method_call_throws(C, M, As).   % ... through `this' and a data member named bare (1.6.214): `noexcept(this->h())' was true, with no word
cpp_nx_throwing(Ctx, call(F, _)) :- nb_getval('$cpp_in_lib', no), ( F = id(N) ; F = deref(id(N)) ; F = arrow(_, N) ; F = member(_, N) ), atom(N), \+ cpp_local(N), cpp_nx_class_now(Ctx, C0), atom(C0), catch(cpp_data_member(C0, N, _), _, fail), cpp_quiet_type(Ctx, F, _, T0), T0 \== unknown, cpp_nx_fn_of(T0, FT), \+ cpp_fn_type_nx(FT).   % ... and a data member that points to a function, `fp()', `(*fp)()'
cpp_nx_throwing(_, call(scoped(Path, M), As)) :- atom(M), Path \== [], catch(cpp_scope_class(Path, C), _, fail), atom(C), cpp_nx_method_call_throws(C, M, As).   % A STATIC MEMBER CALLED THROUGH ITS CLASS (0.205): `noexcept(O::s(1))'
cpp_nx_throwing(Ctx, call(F0, As)) :- As \== [], \+ cpp_nx_given_targs(F0, _, _), cpp_nx_fn_named(F0, F), \+ cpp_local(F), ( '$cpp_tmplh'(F, _, _, _) -> true ; ccl_fn_template(F) ),   % A FUNCTION TEMPLATE'S CALL WITH ITS ARGUMENTS DEDUCED (0.205): the parameters of the instance the call resolves to, initialized from its arguments -- `noexcept(dt(1, 2))' over `template <class T> void dt(T, TH) noexcept' and a `TH(int)' that may throw was 1
    cpp_nx_instance_params(Ctx, call(F0, As), Ps), cpp_nx_args_init_throw(Ps, As), !.
cpp_nx_throwing(_, call(F, _)) :- cpp_nx_pointer_callee(F, FT), \+ cpp_fn_type_nx(FT).   % A CALL THROUGH A POINTER OR A REFERENCE TO A FUNCTION (0.198; [except.spec]/3): its type says, `void (*q)() noexcept' does not throw and `void (*p)()' may -- every such call was taken as noexcept
cpp_nx_throwing(_, call(F, _)) :- ( F = memptr_get(_, PM) ; F = memptr_arrow(_, PM) ), cpp_nx_memptr_fn(PM, FT), \+ cpp_fn_type_nx(FT).   % ... and THROUGH A POINTER TO MEMBER FUNCTION, `(o.*pm)(args)' (0.198): the member function type's own noexcept
cpp_nx_throwing(Ctx, call(X, As)) :- cpp_nx_object_class(X, C),   % ... and A CALL OF AN OBJECT OF CLASS TYPE ([over.call]; 0.205): its operator()'s, a closure's among them -- the instance a member template's call resolves to, else the declarations'
    ( cpp_nx_callee_value(Ctx, call(X, As), V) -> V == false ; cpp_nx_method_throws(C, operator('()')) ).
cpp_nx_own_method(Ctx0, M, C) :- atom(M), nb_getval('$cpp_in_lib', no), \+ cpp_local(M), cpp_nx_class_now(Ctx0, Ctx), cpp_encl_chain(Ctx, Cs), member(C, Cs), cpp_nx_method_quals(C, M, [_|_]), !.
%% ... the class whose words they are, a lambda's the one of the `this' that it captured
cpp_nx_class_now(Ctx0, Ctx) :- ( atom(Ctx0), Ctx0 \== none -> Ctx1 = Ctx0 ; cpp_class_ctx(Ctx1) ), ( catch('$cpp_closure_made'(Ctx1, _), _, fail) -> cpp_closure_this(Ctx1, Ctx) ; Ctx = Ctx1 ).
cpp_nx_own_throws(Ctx, C, M, F, As) :- cpp_nx_method_quals(C, M, QL), ( member(q(K, Qs, Ps), QL), cpp_qs_nothrow(K, Qs, Ps) -> ( member(q(K1, Qs1, Ps1), QL), \+ cpp_qs_nothrow(K1, Qs1, Ps1) -> cpp_nx_taken_throws(Ctx, call(F, As)) ; cpp_nx_method_call_throws(C, M, As) ) ; true ), !.
%% ... the member function that a call resolves to, found by its symbol among its class's
cpp_nx_taken_throws(Ctx, Call) :- cpp_nx_taken(Ctx, Call, throws).
%% ... whether the member function or the constructor that the call takes may throw, or an initialization of its parameters
cpp_nx_taken(Ctx, Call, V) :- ( catch(cpp_unevaluated(cpp_expr(Ctx, Call, D)), _, fail), cpp_nx_call(D, call(id(F), _)), cpp_nx_member_symbol(F, C) -> true
    ; Call = call(G, As0), ( G = id(M0) -> cpp_nx_own_method(Ctx, M0, C1) ; cpp_nx_callee_class(Ctx, G, C1, M0) ), catch(cpp_unevaluated(cpp_method(C1, M0, As0, F, _)), _, fail), cpp_nx_member_symbol(F, C) ),   % (a virtual one's call names its slot)
    cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), ( M = method(_, Qs, _, _, Ps, _, _) ; M = ctor(_, Qs, Ps, _, _) ), catch(cpp_member_mangled(C, M, F0), _, fail), F0 == F, !,
    Call = call(_, As), ( cpp_qs_nothrow(C, Qs, Ps), \+ ( As \== [], catch(cpp_in_class(C, cpp_nx_params_typed(Ps, Ps1)), _, fail), cpp_nx_args_init_throw(Ps1, As) ) -> V = nothrow ; V = throws ).
cpp_nx_member_symbol(F, C) :- atom(F), atomic_list_concat(Ns, '.', F), append(Cs, [_|_], Ns), Cs \== [], atomic_list_concat(Cs, '.', C), catch('$cpp_clsl'(C, _), _, fail), !.
%% the class and the name of a member function's callee, `o.f' and `p->f'
cpp_nx_callee_class(_, member(O, M), C, M) :- atom(M), ( cpp_class_of_type_of(O, C) -> true ; cpp_nx_value_class(O, C) ).
cpp_nx_callee_class(Ctx, arrow(O, M), C, M) :- atom(M), ( ( O == this ; O == id(this) ) -> cpp_nx_class_now(Ctx, C), atom(C) ; ccl_type_of(O, T), ccl_unref(T, ptr(_, PT)), cpp_class_of_type(PT, C) ).
cpp_nx_class_called(F, C) :- ( F = scoped(_, _) -> cpp_nx_scoped_type(F, T) ; F = tmpl(N0, _) -> atom(N0), \+ ccl_fn_template(N0), once(catch(cpp_class_template(N0, _, declare(_, base(_, [class(_, _, _, _)]))), _, fail)), catch(cpp_type(base([], [typedef(F)]), T), _, fail) ; F = id(N), cpp_nx_class_named(N, T) ), cpp_class_of_type(T, C), !.
cpp_nx_mixed(QL) :- member(q(K, Qs, Ps), QL), cpp_qs_nothrow(K, Qs, Ps), !, member(q(K1, Qs1, Ps1), QL), \+ cpp_qs_nothrow(K1, Qs1, Ps1), !.
cpp_nx_ctor_mixed(C, As) :- length(As, N), cpp_class(C, cls(_, _, Ms, _, _, _)),
    findall(q(C, Qs, Ps), ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_arity(Ps, Min, Max), N >= Min, ( Max == any -> true ; N =< Max ) ), QL), cpp_nx_mixed(QL).
%% the class of an object a call is made on: a local's, a data member's (`o.f' with no member function f), a cast's or a call's
%% value -- `static_cast<_Fp &&>(__f)(...)' of libc++'s `__invoke', `std::declval<F>()(...)' -- never a name the clauses above take
cpp_nx_object_class(id(F), C) :- !, atom(F), cpp_local(F), cpp_nx_value_class(id(F), C).
cpp_nx_object_class(X, _) :- ( X = scoped(_, _) ; X = tmpl(_, _) ; X = arrow(_, _) ; X = memptr_get(_, _) ; X = memptr_arrow(_, _) ), !, fail.
cpp_nx_object_class(member(O, M), C) :- !, atom(M), cpp_class_of_type_of(O, OC), cpp_nx_method_quals(OC, M, []), cpp_nx_value_class(member(O, M), C).
cpp_nx_object_class(X, C) :- cpp_nx_value_class(X, C).
cpp_nx_value_class(X, C) :- catch(cpp_arg_type(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, T2), _, fail), cpp_class_of_type(T2, C), !.
%% a member function's call: its declarations' noexcept (cpp_nx_method_throws/2), and ITS PARAMETERS INITIALIZED FROM THE ARGUMENTS
%% (0.205, [except.spec]/6, as a plain function's since 0.200) where one declaration of the name takes as many: `noexcept(o.m(1))'
%% over `void m(TH) noexcept' and a `TH(int)' that may throw was 1. The parameters' types are resolved in the class
cpp_nx_method_call_throws(C, M, _) :- cpp_nx_method_throws(C, M), !.
cpp_nx_method_call_throws(C, M, As) :- As \== [], length(As, N), cpp_nx_method_quals(C, M, QL), findall(D-Ps, ( member(q(D, _, Ps), QL), length(Ps, N) ), [D0-Ps0]),
    catch(cpp_in_class(D0, cpp_nx_params_typed(Ps0, Ps1)), _, fail), cpp_nx_args_init_throw(Ps1, As), !.
cpp_nx_params_typed([], []).
cpp_nx_params_typed([P|Ps], [param(T, N)|Qs]) :- ( P = param(T0, N) -> true ; P = param(T0, N, _) ), ( T0 \= pack(_), catch(cpp_type(T0, T1), _, fail) -> T = T1 ; T = T0 ), cpp_nx_params_typed(Ps, Qs).
%% the parameters of the instance a function template's call resolves to: the call desugared unevaluated, its callee's declared type
cpp_nx_instance_params(Ctx, Call, Ps) :- catch(cpp_unevaluated(cpp_expr(Ctx, Call, D)), _, fail), cpp_nx_call(D, call(id(I), _)), atom(I),
    catch(ccl_declared(I, T0), _, fail), catch(ccl_resolve_type(T0, fn(_, Ps, _)), _, fail), !.
cpp_nx_given_targs(tmpl(F, TAs), F, TAs) :- atom(F).
cpp_nx_given_targs(scoped(_, tmpl(F, TAs)), F, TAs) :- atom(F).
cpp_nx_tmpl_params(F, N, TPs, Ps) :- ( '$cpp_tmpl'(F, TPs, I) ; catch(cpp_hdr_item(F, template(_, TPs, I)), _, fail) ), cpp_nx_item_params(I, Ps), length(Ps, N), !.
cpp_nx_item_params(template(_, _, I), Ps) :- !, cpp_nx_item_params(I, Ps).
cpp_nx_item_params(function(_, _, _, _, Ps, _, _), Ps) :- !.
cpp_nx_item_params(declaration(_, _, _, Vs), Ps) :- member(var(_, fn(_, Ps, _), _), Vs), !.
cpp_nx_param_type(param(T, _), T) :- !.
cpp_nx_param_type(param(T, _, _), T).
%% a call's parameters initialized from its arguments: one by a constructor that may throw (above)
cpp_nx_args_init_throw(Ps, As) :- nth1(I, Ps, P), nth1(I, As, A), cpp_nx_param_type(P, PT0), PT0 \= pack(_),
    ( catch(cpp_type(PT0, PT), _, fail) -> true ; PT = PT0 ), cpp_nx_arg_value(A, AV), cpp_nx_param_init_throws(PT, A, AV), !.
cpp_nx_param_init_throws(PT, A, AV) :- cpp_class_of_type(PT, C), !, \+ ( cpp_nx_prvalue(A), cpp_class_of_type(AV, C) ), \+ cpp_nothrow_q(cpp_nothrow_ctor(PT, [AV])).
cpp_nx_param_init_throws(PT, _, AV) :- cpp_ref_target(PT, _, R), cpp_class_of_type(R, C), ccl_unref(AV, X), \+ ( cpp_class_of_type(X, D), cpp_class_fits(D, C) ),
    \+ cpp_nothrow_q(cpp_nothrow_ctor(R, [AV])).
%% an argument's type with its value category, as the nothrow traits take it: an lvalue's `T &', an xvalue's `T &&'
cpp_nx_arg_value(A, AV) :- catch(cpp_arg_type(A, AT), _, fail), AT \== unknown, \+ cpp_untyped_arg(AT),
    ( ( AT = ref(_, _) ; AT = rref(_, _) ) -> AV = AT ; cpp_arg_lvalue(A) -> AV = ref([], AT) ; cpp_xvalue_object(A) -> AV = rref([], AT) ; AV = AT ).
cpp_nx_arg_values([], []).
cpp_nx_arg_values([A|As], [V|Vs]) :- cpp_nx_arg_value(A, V), cpp_nx_arg_values(As, Vs).
cpp_nx_prvalue(A) :- \+ cpp_arg_lvalue(A), \+ cpp_xvalue_object(A).
%% a class the program or a loaded header registered, named as a temporary's type: no function's name, no aggregate's
cpp_nx_class_named(C, base([], [typedef(C)])) :- atom(C), \+ cpp_local(C), catch('$cpp_clsl'(C, _), _, fail), \+ '$cpp_fn'(C, _, _, _, _), \+ ccl_fn_template(C),
    \+ cpp_aggregate_class(C), !.
cpp_nx_class_named(N, T) :- atom(N), \+ cpp_local(N), \+ '$cpp_fn'(N, _, _, _, _), \+ ccl_fn_template(N), ccl_typedef_of(N, _),   % ... a class named by a TYPEDEF (0.205): `noexcept(std::string("x"))', whose constructor from a `const char *' may throw, was 1
    catch(cpp_type(base([], [typedef(N)]), T), _, fail), cpp_class_of_type(T, C), \+ cpp_aggregate_class(C), !.
%% ... A CLASS THAT ANOTHER NESTS, named in its class's words or through its scope (1.6.214): `noexcept(N())' over `struct A { struct N { N() { } }; ... };' was true, WITH NO WORD, in a member's body, in its noexcept
%% specification and in a constant, for the constructor of no class of the file's own scope was asked
cpp_nx_scoped_type(N, T) :- nb_getval('$cpp_in_lib', no), ( atom(N) -> cpp_class_ctx(_), \+ cpp_local(N) ; N = scoped(P, M), is_list(P), atom(M) ), \+ catch(cpp_class_l(N, _), _, fail), catch(cpp_type(base([], [typedef(N)]), T), _, fail), T = base(_, [typedef(C)]), C \== N, atom(C), catch('$cpp_clsl'(C, _), _, fail), !.
%% a function template of the program, declared or defined without a noexcept-specifier, a condition aside
cpp_nx_prog_fn_template(F) :- '$cpp_tmpl'(F, _, I), \+ '$cpp_lib'(F), cpp_nx_fn_item(I), \+ cpp_nx_item_cond(I), !.
cpp_nx_pointer_callee(id(N), FT) :- atom(N), !, ( cpp_local(N) -> true ; ccl_declared(N, T0), ( T0 = ref(_, T1), catch(ccl_resolve_type(T1, R1), _, fail), ( R1 = fn(_, _, _) ; R1 = ptr(_, _) ) -> true ; ccl_resolve_type(T0, ptr(_, _)) ) ), ccl_declared(N, T), cpp_nx_fn_of(T, FT).
cpp_nx_pointer_callee(F, FT) :- \+ F = scoped(_, _), \+ F = member(_, _), \+ F = arrow(_, _), \+ F = tmpl(_, _), catch(ccl_type_of(F, T), _, fail), T \== unknown, cpp_nx_fn_of(T, FT).
cpp_nx_fn_of(T, FT) :- ccl_resolve_type(T, T0), cpp_unref_all(T0, T1), ( ccl_resolve_type(T1, ptr(_, F0)) -> true ; F0 = T1 ), ccl_resolve_type(F0, FT), FT = fn(_, _, _).   % a reference to a pointer too: libc++'s `static_cast<_Fp &&>(__f)(...)'; every reference layer, `_Fp &&' over a function reference before it collapses (0.199)
cpp_fn_type_nx(fn(_, _, V)) :- nonvar(V), V = q(_, Qs), ( memberchk(noexcept, Qs) -> true ; memberchk(nxif(E), Qs), \+ cpp_fn_nx_cond(q(false, [nxif(E)]), false) ).   % a condition left to the desugaring too (0.205): false where it folds so, else it holds (0.199's rule)
%% the member function type of a pointer to member: its type as decltype has it, the expression desugared where it is written
cpp_nx_memptr_fn(PM, FT) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(( cpp_unevaluated(cpp_expr(Cx, PM, PM1)), cpp_decltype_of(PM1, T0) ), _, fail),
    ccl_resolve_type(T0, T1), ccl_unref(T1, T2), ccl_resolve_type(T2, memptr(_, _, F0)), ccl_resolve_type(F0, FT), FT = fn(_, _, _), !.
cpp_nx_method_throws(C, M) :- cpp_nx_method_quals(C, M, QL), QL \== [], \+ ( member(q(K, Qs, Ps), QL), cpp_qs_nothrow(K, Qs, Ps) ).
%% the qualifiers of each declaration of the member function M of C, with its class and its parameters (0.199: a
%% conditional noexcept is evaluated in them), a member template's among them, else of the first base that declares the
%% name ([class.member.lookup]), [] where none does
cpp_nx_method_quals(C, M, QL) :- catch(cpp_class(C, cls(_, _, Ms, _, _, _)), error(not_lowered(_), _), fail), !,
    findall(q(C, Qs, Ps), ( member(method(_, Qs, _, M, Ps, _, _), Ms) ; '$cpp_mt'(C, _, _, method(_, Qs, _, M, Ps, _, _)) ), QL0),
    (   QL0 \== [] -> QL = QL0
    ;   cpp_base_scope(C, B), atom(B), cpp_nx_method_quals(B, M, QL1), QL1 \== [] -> QL = QL1
    ;   QL = [] ).
cpp_nx_method_quals(_, _, []).
%% the noexcept operator's road over a conditional callee (0.199): a name that a call takes, one of whose definitions --
%% the program's or a header's, a template's -- has a condition
cpp_nx_fn_named(id(F), F) :- atom(F).
cpp_nx_fn_named(scoped(_, F), F) :- atom(F).
cpp_nx_fn_named(tmpl(F, _), F) :- atom(F).
cpp_nx_fn_named(scoped(_, tmpl(F, _)), F) :- atom(F).
cpp_nx_maybe_cond(F) :- '$cpp_nxsrc'(F, _, _), !.
cpp_nx_maybe_cond(F) :- cpp_nx_decl_cond(F, _), !.
cpp_nx_maybe_cond(F) :- '$cpp_tmpl'(F, _, I), cpp_nx_item_cond(I), !.
cpp_nx_maybe_cond(F) :- catch(cpp_hdr_item(F, I), _, fail), cpp_nx_item_cond(I), !.
%% ... the condition of the one template of the name, declared alone
cpp_nx_decl_cond(F, E) :- atom(F), nb_getval('$cpp_in_lib', no), nb_current('$ccl_nxdecls', Ds), findall(I, catch('$cpp_tmpl'(F, _, I), _, fail), [declaration(_, _, _, _)]), findall(E0, member(F-E0, Ds), [E]).
cpp_nx_item_cond(template(_, _, I)) :- !, cpp_nx_item_cond(I).
cpp_nx_item_cond(function(_, nxif(_, _), _, _, _, _, _)).
%% the callee a call resolves to, desugared where it stands and unevaluated, and its condition's value: false where the
%% callee is declared with a condition that does not hold
cpp_nx_callee_value(Ctx, Call, V) :- catch(cpp_unevaluated(cpp_expr(Ctx, Call, D)), _, fail), cpp_nx_call(D, call(id(C), _)), atom(C), cpp_nx_named_value(C, V), !.
%% an emitted function's condition ('$cpp_nxdef', the emission's), else a definition's not emitted yet ('$cpp_nxsrc', noted
%% before any body is walked), evaluated once ('$cpp_nxval')
cpp_nx_named_value(C, V) :- '$cpp_nxval'(C, V0), !, V = V0.
cpp_nx_named_value(C, V) :- '$cpp_nxdef'(C, Cx, E, Ps), !, cpp_nx_cond_value(Cx, E, Ps, V), assertz('$cpp_nxval'(C, V)).
cpp_nx_named_value(C, V) :- '$cpp_nxsrc'(N, Ps, E), cpp_nx_src_name(N, Ps, C1), C1 == C, !, cpp_nx_cond_value(none, E, Ps, V), assertz('$cpp_nxval'(C, V)).
cpp_nx_named_value(C, V) :- catch('$cpp_fninst'(C, F, _, B, _, Ps, _), _, fail), cpp_nx_decl_cond(F, E0), !,   % an instance of a template that is declared alone (1.6.253): `noexcept(tf('a'))' of `template <class T> T tf(T) noexcept(sizeof(T) == 4);' was true, with no word
    cpp_subst(E0, B, E), cpp_nx_cond_value(none, E, Ps, V), assertz('$cpp_nxval'(C, V)).
cpp_nx_named_value(C, false) :- '$cpp_fn'(N, _, Ps, yes, own(_)), cpp_nx_src_name(N, Ps, C1), C1 == C, !.   % THE PROGRAM'S DEFINITION THAT SAYS NOTHING (0.232): each carries its own noexcept (ccl_nx_sto/3), so `noexcept(f(1.5))' over `void f(double)' beside `void f(int) noexcept' is false, where the name's set answered true
cpp_nx_src_name(operator(Op), Ps, C) :- !, cpp_free_operator(Op, Ps, N0), catch(cpp_fn_name(N0, Ps, yes, C), _, fail).
cpp_nx_src_name(N, Ps, C) :- atom(N), catch(cpp_fn_name(N, Ps, yes, C), _, fail).
cpp_nx_note_src(N, Ps, nxif(E, _)) :- !, assertz('$cpp_nxsrc'(N, Ps, E)).
cpp_nx_note_src(_, _, _).
%% THE VALUE OF A NOEXCEPT-SPECIFIER'S CONDITION E (0.199; [except.spec]/2): in class Cx's words (none: a free function's)
%% with the function's parameters Ps declared, its walk unevaluated and isolated from the asker's scopes, folded as a
%% constant condition (cpp_const_bool/2) -- true or false where it folds, true where it does not, as every condition was
%% until 0.199 (trace `nx_cond_unknown'), and true where it asks itself again
cpp_nx_cond_value(_, E, _, true) :- nb_current('$cpp_nx_evaluating', Ev), member(E0, Ev), E0 == E, !.
cpp_nx_cond_value(Cx, E, _, true) :- cpp_nx_open(Cx, E), !.   % a member template's declaration's, whose parameters no binding gives: it is not settled, and nothing is made for it (1.6.221)
cpp_nx_cond_value(Cx, E, Ps, V) :- ccl_global('$cpp_nx_evaluating', Ev, []), nb_setval('$cpp_nx_evaluating', [E|Ev]),
    (   catch(cpp_isolated(cpp_nx_in(Cx, cpp_in_frame(( ( catch(cpp_plain_params(Ps, Ps1), _, fail) -> true ; Ps1 = [] ),
                                                        ( catch(ccl_declare_params(Ps1), _, true) -> true ; true ),
                                                        cpp_unevaluated(cpp_expr(Cx, E, E1)), cpp_ce_bool(E1, V0) )))), _, fail)
    ->  V1 = V0
    ;   cpp_trace(nx_cond_unknown(E)), V1 = true ),
    nb_setval('$cpp_nx_evaluating', Ev), V = V1.   % the mark taken off BEFORE the answer meets a bound V: the terminate guard asks with `true', and a false condition left its mark on and read true at every later ask
cpp_nx_in(none, G) :- !, call(G).
cpp_nx_in(C, G) :- cpp_in_class(C, G).
%% a member's qualifiers say it does not throw: `noexcept', or `noexcept(E)' whose condition holds in its class with its
%% parameters (0.199), evaluated once a class and condition ('$cpp_nxmval')
cpp_qs_nothrow(_, Qs, _) :- memberchk(noexcept, Qs), !.
cpp_qs_nothrow(C, Qs, Ps) :- memberchk(noexcept(E), Qs), !, cpp_nx_member_value(C, E, Ps, true).
cpp_nx_member_value(C, E, Ps, V) :- '$cpp_nxmval'(C, K, V0), K == E-Ps, !, V = V0.
cpp_nx_member_value(C, E, Ps, V) :- cpp_nx_cond_value(C, E, Ps, V0), assertz('$cpp_nxmval'(C, E-Ps, V0)), V = V0.
%% THE FUNCTIONS EMITTED NOEXCEPT (0.232), whose calls the lowering makes plain (ir_nothrow_callee/1, '$cpp_nxfns') and
%% whose bodies it guards where the desugaring has not (ir_nx_guard/4): a member, a constructor among them, by its own
%% qualifiers (cpp_qs_nothrow/3); a destructor by cpp_dtor_nothrow/1; a free function by the condition its emission was
%% handed -- the plain noexcept among them, its definition's own (ccl_nx_sto/3) --, else a library function's by its
%% name's noexcept where the name is of one declaration -- its own emitted name, an overload's keyed name aside, since a
%% summary notes a noexcept by the name. A CONDITION IS EVALUATED FOR THE PROGRAM'S FUNCTION ALONE, as its guard evaluates
%% it: a library member's, evaluated where it was emitted, met calls no binding settles -- libc++'s ranges closures,
%% `__bind_back_op::operator()''s `noexcept(noexcept(std::invoke(std::forward<_Fn>(__f), ...)))' under a trait's
%% unevaluated `__invoke', made `std::forward<_Fn>' with `_Fn' bound to nothing, and the build failed --, so a library
%% function is noted by a plain noexcept, or its definition's own `bool(true)'. Only where exceptions are on: elsewhere
%% no call is an invoke
cpp_nx_note_member(C, Qs, Ps, Fs) :- nb_current('$cpp_throws', yes), cpp_nx_said_nothrow(C, Qs, Ps), !, cpp_nx_note_items(Fs).
%% ... A LIBRARY FUNCTION'S CONDITION IS KEPT FOR THE SAFE PART (1.6.214; '$cpp_nx_lazy', cpp_nx_lazy_holds/1): `out = std::move(t->v);' of a std::string in a
%% member function that holds an owner was `owner live where a call may throw', where basic_string's move assignment is `noexcept(__noexcept_move_assign_container<A, Traits>::value)'. The
%% check asks it where an owner is live at the call, and a condition that is not settled may throw
cpp_nx_note_member(C, Qs, Ps, Fs) :- nb_current('$cpp_throws', yes), nb_current('$cpp_in_lib', yes), memberchk(noexcept(E), Qs), !,
    forall(( member(F, Fs), cpp_nx_item_name(F, N) ), assertz('$cpp_nx_lazy'(N, C, E, Ps))).
cpp_nx_note_member(_, _, _, _).
cpp_nx_note_dtor(C, Fs) :- nb_current('$cpp_throws', yes), cpp_dtor_nothrow(C), !, cpp_nx_note_items(Fs).
cpp_nx_note_dtor(_, _).
cpp_nx_note_fn(NxD, N, Name, Ps) :- nb_current('$cpp_throws', yes), cpp_fn_nothrow_def(NxD, N, Name, Ps), !, ccl_set_add('$cpp_nxfns', Name).
cpp_nx_note_fn(def(Cx, E), _, Name, Ps) :- nb_current('$cpp_throws', yes), nb_current('$cpp_in_lib', yes), !, assertz('$cpp_nx_lazy'(Name, Cx, E, Ps)).   % (1.6.214, cpp_nx_lazy_holds/1)
cpp_nx_note_fn(_, _, _, _).
cpp_fn_nothrow_def(def(_, E), _, _, _) :- E == bool(true), !.
cpp_fn_nothrow_def(def(Cx, E), _, _, Ps) :- nb_getval('$cpp_in_lib', no), !, cpp_nx_cond_value(Cx, E, Ps, true).
cpp_fn_nothrow_def(def(Cx, E), _, _, Ps) :- cpp_nx_traits_only(E), !, catch(cpp_nx_cond_value(Cx, E, Ps, V), _, fail), V == true.
cpp_fn_nothrow_def(none, N, N, _) :- nb_current('$cpp_in_lib', yes), ccl_lib_nothrow(N), \+ '$cpp_nxsrc'(N, _, _), !.   % a library function by its summary's set; the program's definition carries its own (ccl_nx_sto/3)
cpp_nx_said_nothrow(_, Qs, _) :- memberchk(noexcept, Qs), !.
cpp_nx_said_nothrow(C, Qs, Ps) :- nb_getval('$cpp_in_lib', no), !, cpp_qs_nothrow(C, Qs, Ps).
cpp_nx_said_nothrow(C, Qs, Ps) :- memberchk(noexcept(E), Qs), cpp_nx_traits_only(E), cpp_nx_member_value(C, E, Ps, true).
%% ... a member template's instance keeps the condition as the template writes it, whose names no binding gives here: it is not settled, and nothing is made for it (1.6.221).
%% `std::invoke(std::ranges::less{}, a, b)' made `std::forward<_Tp>' with `_Tp' bound to nothing, and five programs over the ranges were refused
cpp_nx_open(C, E) :- ck_sub_term(X, E), nonvar(X), X = typedef(N), atom(N), \+ catch(cpp_known_type_name(N), _, fail), \+ catch(ccl_typedef_of(N, _), _, fail), \+ ( C \== none, catch(cpp_class_typedef(C, N, _, _), _, fail) ), !.
cpp_nx_lazy_holds(N) :- '$cpp_nx_lazy'(N, C, E, Ps), !, \+ cpp_nx_open(C, E), catch(cpp_isolated(cpp_nx_in(C, cpp_in_frame(( ( catch(cpp_plain_params(Ps, Ps1), _, fail) -> true ; Ps1 = [] ), ( catch(ccl_declare_params(Ps1), _, true) -> true ; true ), cpp_unevaluated(cpp_expr(C, E, E1)), cpp_ce_bool(E1, V) )))), _, fail), V == true.
%% ... A LIBRARY FUNCTION'S CONDITION OF TYPE TRAITS ALONE IS EVALUATED (1.6.196): `noexcept(is_nothrow_move_constructible<_Tp>::value &&
%% ...)' of std::swap asks no call, which a library's binding may not settle; one with a call in it stays an invoke
cpp_nx_traits_only(E) :- var(E), !, fail.
cpp_nx_traits_only(bool(_)) :- !.
cpp_nx_traits_only(paren(E)) :- !, cpp_nx_traits_only(E).
cpp_nx_traits_only(bin(Op, A, B)) :- !, memberchk(Op, ['&&', '||']), cpp_nx_traits_only(A), cpp_nx_traits_only(B).
cpp_nx_traits_only(not(A)) :- !, cpp_nx_traits_only(A).
cpp_nx_traits_only(un('!', A)) :- !, cpp_nx_traits_only(A).
cpp_nx_traits_only(scoped(_, value)) :- !.
cpp_nx_traits_only(noexcept_expr(call(member(id(A), swap), [id(B)]))) :- !, atom(A), atom(B).   % a container's swap, by its member's
cpp_nx_traits_only(tmpl(N, _)) :- atom(N), sub_atom(N, _, 2, 0, '_v').
cpp_nx_traits_only(tmpl_id(N, _)) :- atom(N), sub_atom(N, _, 2, 0, '_v').
%% ... A LIBRARY FUNCTION THAT THE SHIPPED LIBRARY DEFINES (1.6.196), `std::current_exception()', by its symbol: declared noexcept, of one
%% declaration, its call plain as clang++'s is; it was an invoke with a landing pad
cpp_nx_note_shipped(F, Name) :- nb_current('$cpp_throws', yes), ccl_lib_nothrow(F), \+ ccl_set_has('$cpp_nxfns', Name), findall(K, '$cpp_fn'(F, K, _, _, _), Ks0), sort(Ks0, [_]), !, ccl_set_add('$cpp_nxfns', Name).
cpp_nx_note_shipped(_, _).
%% ... A VIRTUAL FUNCTION'S CALL THROUGH THE TABLE (1.6.196): the class's own final function of the slot says whether it throws
%% ([except.spec]/3), the nearest class of the object's static type that declares it; asked once a table's slot
cpp_nx_slot(C, VT, Slot) :- nb_current('$cpp_throws', yes), \+ '$cpp_nx_slot'(VT, Slot, _), !, ( catch(cpp_nx_slot_nothrow(C, Slot), _, fail) -> V = yes ; V = no ), assertz('$cpp_nx_slot'(VT, Slot, V)).
cpp_nx_slot(_, _, _).
cpp_nx_slot_nothrow(C, Slot) :- cpp_class_l(C, cls(_, _, _, _, Slots)), member(slot(M, K, _, Ps, _), Slots), cpp_slot_name(M, K, Slot), !, ( memberchk(M, ['$dtor', '$dtor_del']) -> cpp_dtor_nothrow(C) ; length(Ps, N), cpp_nx_overrider(C, M, N, Ps, 0) ).
cpp_nx_overrider(C, M, N, Ps, D) :- D < 24, cpp_class(C, cls(B, _, Ms, _, _, _)), findall(Qs-Ps1, ( member(method(_, Qs, _, M, Ps1, _, _), Ms), length(Ps1, N) ), Os),
    (   Os = [Qs1-P1] -> cpp_qs_nothrow(C, Qs1, P1)
    ;   Os = [_, _|_] -> \+ ( member(Qs2-P2, Os), \+ cpp_qs_nothrow(C, Qs2, P2) )
    ;   atom(B), B \== none, D1 is D + 1, cpp_nx_overrider(B, M, N, Ps, D1) ).
cpp_nx_note_items([]).
cpp_nx_note_items([F|Fs]) :- ( cpp_nx_item_name(F, N) -> ccl_set_add('$cpp_nxfns', N) ; true ), cpp_nx_note_items(Fs).
cpp_nx_item_name(function(_, _, _, N, _, _, _), N) :- atom(N).
cpp_nx_item_name(declaration(_, _, _, [var(N, fn(_, _, _), _)]), N) :- atom(N).
%% A DESTRUCTOR THAT DOES NOT THROW (0.232; [except.spec]/8, /9): its `noexcept', or a condition that holds -- the reader
%% keeps `noexcept(false)' as the condition `false' --; else, the implicit destructor's and a written one's that says
%% nothing, each potentially constructed subobject's destructor: a base's and a member's of a class with one, an array's
%% element's, a variant member none. Asked once a class ('$cpp_dtor_nx')
cpp_dtor_nothrow(C) :- cpp_dtor_nothrow(C, 0).
cpp_dtor_nothrow(C, _) :- '$cpp_dtor_nx'(C, V), !, V == yes.
cpp_dtor_nothrow(C, K) :- ( K < 24, cpp_dtor_nothrow_(C, K) -> V = yes ; V = no ), assertz('$cpp_dtor_nx'(C, V)), V == yes.
cpp_dtor_nothrow_(C, K) :- catch(cpp_class(C, cls(B, Data, Ms, _, _, _)), _, fail),
    (   memberchk(dtor(_, Qs, _), Ms), memberchk(noexcept, Qs) -> true
    ;   memberchk(dtor(_, Qs, _), Ms), memberchk(noexcept(E), Qs) -> ( E = bool(B) -> B == true ; \+ cpp_lib_class(C), cpp_nx_member_value(C, E, [], true) )   % a library class's condition unevaluated, as a member's (cpp_nx_note_member/4)
    ;   cpp_parts_dtor_nothrow(C, B, Data, K) ).
cpp_parts_dtor_nothrow(C, B, Data, K) :- K1 is K + 1,
    \+ ( cpp_dtor_base(C, B, D), \+ cpp_dtor_nothrow(D, K1) ),
    \+ ( member(member(MT, _, _), Data), cpp_elem_class(MT, MC), catch(cpp_dtor(MC, _), _, fail), \+ cpp_dtor_nothrow(MC, K1) ).
cpp_dtor_base(_, B, B) :- atom(B), B \== none, catch(cpp_dtor(B, _), _, fail).
cpp_dtor_base(C, _, E) :- '$cpp_base_slot'(C, E, _), catch(cpp_dtor(E, _), _, fail).
cpp_dtor_base(C, _, V) :- '$cpp_vb_holder'(C, V), catch(cpp_dtor(V, _), _, fail).
%% a method's body guarded by terminate (cpp_nx_wrap/3): `noexcept', or a condition that holds, asked only where a guard
%% can stand (the program's code where it throws, a body that calls)
cpp_qs_guarded(_, Qs, _, _) :- memberchk(noexcept, Qs), !.
cpp_qs_guarded(C, Qs, Params, block(Is)) :- memberchk(noexcept(E), Qs), nb_current('$cpp_throws', yes), nb_getval('$cpp_in_lib', no), cpp_nx_may_throw(Is), !,
    cpp_nx_member_value(C, E, Params, true).
%% ... and a free function's: the condition its emission was handed, the program's plain noexcept `bool(true)' since 0.232
%% (ccl_nx_sto/3); a definition that says nothing is no guard's, whatever another overload of its name says
cpp_fn_nx_guarded(def(Cx, E), _, Ps, block(Is)) :- nb_current('$cpp_throws', yes), nb_getval('$cpp_in_lib', no), cpp_nx_may_throw(Is), cpp_nx_cond_value(Cx, E, Ps, true).
cpp_nx_def_take(D) :- ( nb_current('$cpp_nx_def', D0), D0 \== none -> nb_setval('$cpp_nx_def', none), D = D0 ; D = none ).
%% `__builtin_invoke(f, ...)' throws as calling f does, by f's type
cpp_nx_invoke_throws(F) :- catch(cpp_arg_type(F, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, T2), _, fail), !,
    (   T2 = memptr(_, _, F0) -> catch(ccl_resolve_type(F0, FT), _, fail), FT = fn(_, _, _), \+ cpp_fn_type_nx(FT)
    ;   cpp_nx_fn_of(T2, FT) -> \+ cpp_fn_type_nx(FT)
    ;   cpp_class_of_type(T2, C) -> cpp_nx_method_throws(C, operator('()'))
    ;   fail ).
%% a free function or a function template that a LIBRARY header declares: its items in the header index
cpp_nx_lib_fn(F) :- cpp_hdr_item(F, I), cpp_nx_fn_item(I), !.
cpp_nx_fn_item(function(_, _, _, _, _, _, _)).
cpp_nx_fn_item(declaration(_, _, _, Vs)) :- member(var(_, fn(_, _, _), _), Vs), !.
cpp_nx_fn_item(template(_, _, I)) :- cpp_nx_fn_item(I).
cpp_term_mentions_functor(T, F) :- compound(T), ( functor(T, F, _) -> true ; T =.. [_|As], member(A, As), cpp_term_mentions_functor(A, F) ), !.
%% THE AWAITER ([expr.await]/3.3; 0.110): the awaitable's `operator co_await', a member or a free one, where it has one
cpp_coro_awaiter(_, Op0, call(member(Op0, operator(co_await)), [])) :- cpp_coro_class(Op0, C), cpp_has_member(C, operator(co_await)), !.
cpp_coro_awaiter(Ctx, Op0, Op) :- cpp_free_operator(co_await, [_], FN), ( '$cpp_fn'(FN, _, _, _, _) -> true ; '$cpp_tmplh'(FN, _, _, _) ), catch(cpp_expr(Ctx, Op0, A), _, fail), catch(cpp_free_operator_call(co_await, A, [], Op1), _, fail), !, Op = Op1.
cpp_coro_awaiter(_, Op, Op).
%% AN AWAITER THAT IS A VALUE LIVES TO THE END OF ITS FULL EXPRESSION (1.6.287; [expr.await]/3.4, [class.temporary]/4): `printf("[%d]", co_await A{1})' destroyed the A right after the await, before the
%% call that takes its answer. One of a class with a destructor is a temporary of the statement
cpp_coro_held(Ctx, Op, deref('$cpp_walked'(addr(O2))), T) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), cpp_expr(Ctx, Op, O1), cpp_class_of_type_of(O1, C), cpp_dtor(C, _), !, T = base([], [typedef(C)]), cpp_dropped(O1, O2).
cpp_coro_class(E, C) :- catch(cpp_arg_type(E, T), _, fail), T \== unknown, ccl_unref(T, T1), cpp_class_of_type(T1, C), !.
%% `*e' OF AN ARITHMETIC VALUE IS ILL-FORMED, and a detection reads it (0.126): libc++ 18's `__invoke' for a pointer to a data member given an
%% `int' has the return type `decltype((*std::declval<_A0>()).*std::declval<_Fp>())', a substitution failure for `_A0 = int'; the dereference
%% stayed in the tree, the candidate held and its body was lowered, `not_a_pointer(rref(int))' (`is_invocable<int Pt::*, int>', invokedata.cpp).
%% Only an operand whose type is KNOWN and arithmetic (an enumeration included) is refused; a type the inference could not settle is let through.
cpp_alias_record(K, K1) :- atom(K), catch(cpp_alias_end(K, 8, base([], [typedef(K1)])), _, fail), T = base([], [typedef(K1)]), ( cpp_plain_record(T) -> true ; catch(cpp_class_of_type(T, _), _, fail) ), !.   % the type that it names, a file's typedef's too: `TP(P{6})' over `typedef P TP;'
%% the program's own unary `operator*' over an enumeration ([over.match.oper]/1; 1.6.214): `(*op).name' over `const Info &operator*(Op o)' was `indirection requires pointer operand'
cpp_enum_deref(A, E) :- nb_getval('$cpp_in_lib', no), catch(cpp_enum_operand_any([A]), _, fail), cpp_operator('*', A, [], none, E), E \== none, !.
cpp_deref_operand(A) :-
    (   catch(( ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T), ccl_is_arith(T) ), _, fail)
    ->  ( \+ nb_current('$cpp_in_lib', yes), catch(ir_ind_text(A, T, TT), _, fail) -> cpp_refuse_stmt(pointer_operand(indirection, TT)) ; cpp_refuse(0, deref_of_arithmetic(T)) )   % in the program's own code, clang++'s words (1.6.22)
    ;   true ).
%% `new T[n]' OF A CLASS THAT CONSTRUCTS OR DESTROYS (0.108; refused by name since 0.86): the Itanium C++ ABI's ARRAY
%% COOKIE -- where the class has a destructor, or the array deallocation function delete[] takes is a sized one, the count
%% is written before the first element, in a cookie of max(sizeof(size_t), alignof(T)) bytes, so `delete[]' knows how many
%% to destroy (cpp_array_cookie/2) -- then each element made in place by the placement new's road (the default
%% constructor, or the item of a braced list, the rest value-initialized). The block is the array allocation function's
%% (cpp_alloc_call/7, 0.202), its size the cookie and the elements; a non-throwing one's null result skips the elements.
cpp_new_objects(Ctx, Spec, T, C, N1, Items, E) :-
    SizeT = base([], [unsigned, long]), CharT = base([], [char]), CharP = ptr([], CharT), PT = ptr([], T),
    cpp_array_cookie(T, Ck),
    ccl_gensym('$an', Nv), ccl_gensym('$araw', Raw), ccl_gensym('$ap', P), ccl_gensym('$ai', I),
    ( Ck > 0 -> CkOff is Ck - 8, Cookie = [expr(0, assign('=', deref(cast(ptr([], SizeT), bin('+', id(Raw), int(CkOff)))), id(Nv)))] ; Cookie = [] ),
    ccl_gensym('$abuilt', Bt), cpp_new_items(Items, T, P, Bt, Placed0, K), ( length(Made, K) -> cpp_bound_excess(arr(N1, T), Made) ; true ),
    ( cpp_dtor(C, _) -> cpp_member_dtor(T, index(id(P), id(Bt)), 0, Ds) ; Ds = [] ),   % AN ELEMENT'S CONSTRUCTOR THAT THROWS (0.201; [expr.new]/26, [except.ctor]/3): the elements built destroyed, the last first, and the block given back, by a cleanup the unwinding alone runs (eh_cleanup) -- `new T[5]' left them built and its memory taken
    Size = bin('+', int(Ck), bin('*', id(Nv), sizeof_type(T))), cpp_alloc_call(Spec, T, Size, Raw, Call, Undo0, NT), cpp_new_held(NT, Placed0, Placed), ( catch(ck_has_own_array(T), _, fail) -> ( NT == yes -> Mz = nzeroed(Size) ; Mz = zeroed(Size) ) ; Mz = garbage ),
    ( Undo0 == none -> Free = [] ; Free = [expr(0, Undo0)] ),
    Undo = eh_cleanup(0, block([while(0, bin('>', id(Bt), int(0)), block([expr(0, predec(id(Bt)))|Ds]))|Free])),
    Head = [declaration(0, none, SizeT, [var(Nv, SizeT, '$cpp_walked'(N1))]), declaration(0, none, CharT, [var(Raw, CharP, alloc(Mz, CharT, Call))])],
    (   cpp_items_cover(N1, K) -> Loop = []   % a constant bound the items cover asks no default constructor ([dcl.init.aggr]/5: no element is left)
    ;   Loop = [for(0, decl(SizeT, [var(I, SizeT, int(K))]), bin('<', id(I), id(Nv)), postinc(id(I)),
                    block([expr(0, new_at([addr(index(id(P), id(I)))], new(T, []))), expr(0, preinc(id(Bt)))]))] ),
    (   NT == yes   % `new (std::nothrow) T[n]': a null block is a null result, no element made ([expr.new]/20)
    ->  append([Cookie, [expr(0, assign('=', id(P), cast(PT, bin('+', id(Raw), int(Ck))))), declaration(0, none, SizeT, [var(Bt, SizeT, int(0))]), Undo], Placed, Loop], Built),
        append(Head, [declaration(0, none, PT, [var(P, PT, cast(PT, nullptr))]), if(0, id(Raw), block(Built), none), expr(0, id(P))], Stmts)
    ;   append([Head, Cookie, [declaration(0, none, PT, [var(P, PT, cast(PT, bin('+', id(Raw), int(Ck))))]), declaration(0, none, SizeT, [var(Bt, SizeT, int(0))]), Undo], Placed, Loop, [expr(0, id(P))]], Stmts) ),
    cpp_expr(Ctx, stmt_expr(block(Stmts)), E).
%% THE ITEMS OF AN ARRAY NEW'S LIST ARE PARTS OF THE NEW-EXPRESSION ([class.temporary]/4, [expr.new]/23; 1.6.274): in `new T[3]{g(T(1)), g(T(5))}' each item's temporaries ended after the item, not with
%% the whole expression. A statement '$held'(L, E) leaves them to the statement that holds the new; a non-throwing new's stay in its `if'
cpp_new_held(NT, Ss, Hs) :- NT \== yes, nb_getval('$cpp_in_lib', no), nb_current('$cpp_temps', Ts), is_list(Ts), !, maplist(cpp_new_held_, Ss, Hs).
cpp_new_held(_, Ss, Ss).
cpp_new_held_(S, H) :- ( S = expr(L, E), \+ E = preinc(_) -> H = '$held'(L, E) ; H = S ).
%% ... the elements the items do not cover default-constructed by a loop, unless the bound is a constant they cover (0.202): `new A[2]{A(1),
%% A(2)}' of a class with no default constructor is well-formed, and the loop that never ran named one
cpp_has_dmi(C) :- cpp_class_l(C, cls(_, _, _, [_|_], _)).   % a class with a default member initializer, whose element an array new makes (1.6.196): `new A[2]{{5}}' zeroed `int b = a + 1;'
cpp_items_cover(N, K) :- K > 0, catch(ccl_const_eval(N, V), _, fail), integer(V), V =< K.
cpp_new_items(Items, T, P, Placed, K) :- cpp_new_items(Items, T, P, none, Placed, K).   % a placement array new's: no count of the elements built
cpp_new_items(Items0, T, P, Bt, Placed, K) :- findall(V, ( member(I, Items0), ( I = item(_, V0) -> V = V0 ; V = I ) ), Vs), cpp_elems_braced(T, Vs, Items), cpp_new_items_(Items, T, P, Bt, 0, Placed, K).   % the elided braces of `new W[2]{1, 2, 3, 4}' (1.6.196)
cpp_new_items_([], _, _, _, K, [], K).
cpp_new_items_([V0|Is], T, P, Bt, K0, [expr(0, '$cpp_make'(index(id(P), int(K0)), T, V))|Ss0], K) :- ( V0 = item(_, V) -> true ; V = V0 ), V \= init(_), cpp_class_of_type(T, C), cpp_has_ctors(C),   % an item that is a prvalue of the element's class is the element (1.6.196)
    ( nb_current('$cpp_class_ctx', Cx) -> true ; Cx = none ), cpp_raw_made(Cx, V, C), !, K1 is K0 + 1, ( Bt == none -> Ss0 = Ss ; Ss0 = [expr(0, preinc(id(Bt)))|Ss] ), cpp_new_items_(Is, T, P, Bt, K1, Ss, K).
cpp_new_items_([V0|Is], T, P, Bt, K0, [expr(0, '$cpp_make'(index(id(P), int(K0)), T, braced_temp(call(id(C), As))))|Ss0], K) :- ( V0 = item(_, V) -> true ; V = V0 ), V = init(Sub), nb_getval('$cpp_in_lib', no), \+ member(item([_|_], _), Sub), cpp_class_of_type(T, C), atom(C), \+ cpp_lib_class(C), cpp_il_ctor(C, _), !,   % a list for a class with an initializer_list constructor (1.6.283): `new L[2]{{1}, {2, 3}}' was `no matching constructor'
    findall(X, member(item(_, X), Sub), As), K1 is K0 + 1, ( Bt == none -> Ss0 = Ss ; Ss0 = [expr(0, preinc(id(Bt)))|Ss] ), cpp_new_items_(Is, T, P, Bt, K1, Ss, K).
cpp_new_items_([V0|Is], T, P, Bt, K0, [expr(0, new_at([addr(index(id(P), int(K0)))], N1))|Ss0], K) :- ( V0 = item(_, V) -> true ; V = V0 ),
    ( V = init(Sub) -> ( member(item([_|_], _), Sub) -> N1 = new_brace(T, [compound_lit(T, V)]) ; findall(X, member(item(_, X), Sub), As), N1 = new(T, As) ) ; N1 = new(T, [V]) ),% (a designated list whole, 1.6.214: `new T[2]{{.b = 4}, {5}}' put the 4 in the first member)
    ( Bt == none -> Ss0 = Ss ; Ss0 = [expr(0, preinc(id(Bt)))|Ss] ), K1 is K0 + 1, cpp_new_items_(Is, T, P, Bt, K1, Ss, K).
%% `new T[n]' OF A SCALAR OR OF A CLASS WITH NOTHING TO RUN (0.202): the array allocation function's block over n elements; `new T[n]()'
%% and `new T[n]{a, b}' value-initialize, its bytes zero, the items stored over them ([expr.new]/24) -- calloc's before
cpp_new_scalars(Ctx, Spec, T, N1, Items, E) :-
    PT = ptr([], T), SizeT = base([], [unsigned, long]), ccl_gensym('$an', Nv), ccl_gensym('$ap', P),
    Size = bin('*', id(Nv), sizeof_type(T)), cpp_alloc_call(Spec, T, Size, P, Call, Undo, NT),
    ( Items == none -> M = garbage, Items1 = [] ; NT == yes -> M = nzeroed(Size), Items1 = Items ; M = zeroed(Size), Items1 = Items ),
    findall(V, ( member(V0, Items1), ( V0 = item(_, V) -> true ; V = V0 ) ), Vs), ( maplist(cpp_new_plain, Vs) -> cpp_exprs(Ctx, Vs, VsN) ; VsN = Vs ), cpp_new_narrow_elems(T, VsN), cpp_new_fill_all(Vs, T, P, 0, Sets0), cpp_new_held(NT, Sets0, Sets),
    ( Sets \== [], Undo \== none -> Sets1 = [eh_cleanup(0, block([expr(0, Undo)]))|Sets] ; Sets1 = Sets ),   % an item that throws gives the block back
    ( NT == yes, Sets1 \== [] -> Body = [if(0, id(P), block(Sets1), none)] ; Body = Sets1 ),
    append([declaration(0, none, SizeT, [var(Nv, SizeT, '$cpp_walked'(N1))]), declaration(0, none, T, [var(P, PT, alloc(M, T, Call))])|Body], [expr(0, id(P))], Stmts),
    cpp_expr(Ctx, stmt_expr(block(Stmts)), E).
%% A BRACED NEW'S ITEMS THAT NARROW (1.6.196; [dcl.init.list]/7, [expr.new]/23): `new P{1.5, 2}' over `struct P { int a; int b; };' and
%% `new int[2]{1, 2.5}' built with a warning alone, the braces read as parentheses, where clang++ says `type 'double' cannot be
%% narrowed to 'int' in initializer list'; an aggregate's items are judged as a braced declaration's are (cpp_init_convs/3), an
%% array's each against the element
cpp_new_narrow(T, As) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(T, C), cpp_has_ctors(C), \+ cpp_aggregate_class(C), !, cpp_list_ctor(init(As), C).
cpp_new_narrow(T, As) :- nb_getval('$cpp_in_lib', no), !, nb_setval('$cpp_list_ctor', none), findall(item([], V), member(V, As), Items), nb_setval('$cpp_raw_items', none), cpp_list_sans_empty(drop, T, init(Items), I1), cpp_init_convs(T, I1, _).
cpp_new_narrow(_, _).
%% AN ARRAY OF OBJECTS THAT HAVE A DROP, `new vector<int>[3]' (1.6.214; [expr.new]/15, [expr.delete]/7): the elements are zero, the empty objects,
%% the items of a braced list stored in them, and their count stands in a cookie before the first, as a class's with a destructor does;
%% `delete[]' drops each, the last first (cpp_delete_array/3). It was refused by name, the reader's `is no new-expression's'
cpp_new_dropped(Ctx, Spec, T, N1, Items, E) :-
    PT = ptr([], T), SizeT = base([], [unsigned, long]), CharT = base([], [char]), cpp_array_cookie(T, Ck), CkOff is Ck - 8,
    ccl_gensym('$an', Nv), ccl_gensym('$araw', Raw), ccl_gensym('$ap', P), Size = bin('+', int(Ck), bin('*', id(Nv), sizeof_type(T))), cpp_alloc_call(Spec, T, Size, Raw, Call, _, NT),
    findall(V, ( member(V0, Items), ( V0 = item(_, V) -> true ; V = V0 ) ), Vs), cpp_new_fill_all(Vs, T, P, 0, Sets), ( NT == yes -> M = nzeroed(Size) ; M = zeroed(Size) ),
    Built = [expr(0, assign('=', deref(cast(ptr([], SizeT), bin('+', id(Raw), int(CkOff)))), id(Nv)))|Sets], ( NT == yes -> Body = [if(0, id(Raw), block(Built), none)] ; Body = Built ),
    append([declaration(0, none, SizeT, [var(Nv, SizeT, '$cpp_walked'(N1))]), declaration(0, none, CharT, [var(Raw, ptr([], CharT), alloc(M, CharT, Call))]), declaration(0, none, PT, [var(P, PT, cast(PT, bin('+', id(Raw), int(Ck))))])|Body],
           [expr(0, id(P))], Stmts), cpp_expr(Ctx, stmt_expr(block(Stmts)), E).
cpp_dropped_elem(T) :- nb_getval('$cpp_in_lib', no), ccl_inst_any, \+ ( cpp_new_elem_type(T, ET), cpp_class_of_type(ET, C), cpp_dtor(C, _) ), catch(ccl_drop_elems(T, id(x), 0, 1, _), _, fail), !.   % an instance's object, a struct's that holds one or an array of such
cpp_new_elem_type(T, ET) :- ( catch(ccl_resolve_type(T, arr(_, E)), _, fail) -> cpp_new_elem_type(E, ET) ; ET = T ).
%% ... an item that the walk may read twice: names, literals and operators, the desugared one naming its constant's value
cpp_new_plain(V) :- compound(V), functor(V, F, _), memberchk(F, [id, int, uint, long, ulong, llong, ullong, chr, float, floatf, neg, not, compl, bin, cast, ccast, enum_const, bool]), V =.. [_|As], forall(( member(A, As), compound(A), \+ functor(A, base, _), \+ functor(A, ptr, _), \+ is_list(A) ), cpp_new_plain(A)).
cpp_new_narrow_elems(T, Vs) :- nb_getval('$cpp_in_lib', no), !, forall(member(V, Vs), ( nonvar(V), V = init(Sub) -> findall(X, ( member(X0, Sub), ( X0 = item(_, X) -> true ; X = X0 ) ), Xs), cpp_new_narrow(T, Xs) ; cpp_item_at(V, cpp_narrow_item(T, V)) )).
cpp_new_narrow_elems(_, _).
%% ... THE ITEMS OF `new T[n]{...}', stored over the zero bytes, an element after an element (1.6.132). AN ELEMENT'S OWN BRACED LIST
%% is the compound literal of its values: `new P[2]{ { 16, 17 }, { 18, 19 } }' over a plain struct was `not lowered yet:
%% expr(init(...))', the list stored as a value. AN ELEMENT THAT IS AN ARRAY, `new int[n][2]{ { 20, 21 }, { 22, 23 } }', takes its
%% list an element at a time, or, with its braces elided ([dcl.init.aggr]/15), as many of the items as it has elements
cpp_new_fill_all([], _, _, _, []) :- !.
cpp_new_fill_all([V], T, P, 0, [expr(0, call(id(memcpy), [id(P), cast(ptr([], base([const], [void])), V), int(N)]))]) :- nonvar(V), ccl_string_item(V), catch(ir_char_array_lit(arr(none, T), V), _, fail), ccl_literal_count(V, C, W), !, N is C * W.   % the whole array by its literal (1.6.280): `new char[4]{"abc"}'
cpp_new_fill_all(Vs, T, P, J, Sets) :- cpp_new_fill(T, index(id(P), int(J)), Vs, Rest, S1), J1 is J + 1, cpp_new_fill_all(Rest, T, P, J1, S2), append(S1, S2, Sets).
cpp_new_fill(T, Place, [V0|Vs], Vs, [expr(0, call(id(memcpy), [Place, cast(ptr([], base([const], [void])), V0), int(N)]))]) :- nonvar(V0), ccl_string_item(V0), catch(ir_char_array_lit(T, V0), _, fail), catch(ccl_resolve_type(T, arr(BL, _)), _, fail), catch(ccl_const_eval(BL, B0), _, fail), integer(B0), ccl_literal_count(V0, C, W), !, N is min(B0, C) * W.   % a row of characters by its literal (1.6.280): `new char[2][4]{"abc", "de"}'
cpp_new_fill(T, Place, Vs0, Vs, Sets) :- catch(ccl_resolve_type(T, arr(BE, ET)), _, fail), catch(ccl_const_eval(BE, B), _, fail), integer(B), !,
    (   Vs0 = [V|Vs], nonvar(V), V = init(Sub0) -> cpp_items_seated(Sub0, Sub), findall(X, ( member(X0, Sub), ( X0 = item(_, X) -> true ; X = X0 ) ), Xs), cpp_new_fill_elems(ET, Place, 0, B, Xs, _, Sets)
    ;   cpp_new_fill_elems(ET, Place, 0, B, Vs0, Vs, Sets) ).
cpp_new_fill(T, Place, [V|Vs], Vs, [S]) :- ( nonvar(V), V = init(_) -> cpp_list_sans_empty(drop, T, V, V2), V1 = compound_lit(T, V2) ; V1 = V ), cpp_init_set(T, Place, V1, 0, S).
cpp_new_fill_elems(_, _, K, B, Vs, Vs, []) :- ( K >= B ; Vs == [] ), !.
cpp_new_fill_elems(ET, Place, K, B, Vs0, Vs, Sets) :- cpp_new_fill(ET, index(Place, int(K)), Vs0, Vs1, S1), K1 is K + 1, cpp_new_fill_elems(ET, Place, K1, B, Vs1, Vs, S2), append(S1, S2, Sets).
%% PLACEMENT `new T[n]' (0.117; refused by name before): n objects made in the storage the placement argument names,
%% with NO cookie -- the Itanium ABI asks for none when the allocation function is the global placement
%% `operator new[](size_t, void *)' -- each by the default constructor, or from its braced item, the rest
%% value-initialized (`new (p) T[n]()' and `{}'). A scalar or a class with nothing to run is left alone by plain
%% `new (p) int[4]' ([dcl.init]/7, indeterminate) and zeroed by `()', the items stored first. The result is the pointer.
cpp_new_at_array(Ctx, P1, T0, N, Items0, E) :-
    cpp_type(T0, T), PT = ptr([], T), SizeT = base([], [unsigned, long]), cpp_expr(Ctx, N, N1),
    ccl_gensym('$an', Nv), ccl_gensym('$at', P), ccl_gensym('$ai', I),                          % `$at...': the check reads the result as a borrow of the address it was given (ck_borrows_from)
    Head = [declaration(0, none, SizeT, [var(Nv, SizeT, '$cpp_walked'(N1))]), declaration(0, none, PT, [var(P, PT, cast(PT, P1))])],
    (   cpp_class_of_type(T, C), \+ cpp_trivial_class(C)
    ->  ( Items0 == none -> Items = [] ; Items = Items0 ),
        cpp_new_items(Items, T, P, Placed, K),
        append(Head, Placed, Stmts0),
        (   cpp_items_cover(N1, K) -> Rest = []
        ;   Rest = [for(0, decl(SizeT, [var(I, SizeT, int(K))]), bin('<', id(I), id(Nv)), postinc(id(I)),
                        block([expr(0, new_at([addr(index(id(P), id(I)))], new(T, [])))]))] ),
        append(Stmts0, Rest, Stmts1), append(Stmts1, [expr(0, id(P))], Stmts)
    ;   Items0 == none
    ->  append(Head, [expr(0, id(P))], Stmts)
    ;   findall(expr(0, assign('=', index(id(P), int(J)), V)), ( nth0(J, Items0, V0), ( V0 = item(_, V) -> true ; V = V0 ) ), Sets),
        Zero = expr(0, call(id(memset), [id(P), int(0), bin('*', id(Nv), sizeof_type(T))])),
        append([Head, [Zero], Sets, [expr(0, id(P))]], Stmts) ),
    cpp_expr(Ctx, stmt_expr(block(Stmts)), E).
%% ... a literal that its array or its row does not hold, clang++'s error of a declaration
cpp_new_lit_long(T, N, [V], string_too_long(K, C)) :- nonvar(V), ccl_string_item(V), catch(ir_char_array_lit(arr(none, T), V), _, fail), !, catch(ccl_const_eval(N, K), _, fail), integer(K), ccl_literal_count(V, C, _), C > K.
cpp_new_lit_long(T, _, Vs, string_too_long(K, C)) :- member(V, Vs), nonvar(V), ccl_string_item(V), catch(ir_char_array_lit(T, V), _, fail), catch(ccl_resolve_type(T, arr(B, _)), _, fail), catch(ccl_const_eval(B, K), _, fail), integer(K), ccl_literal_count(V, C, _), C > K, !.
%% ... of no bound the list's own count, a literal's characters and its zero ([expr.new]/9; 1.6.280), the elided braces' elements among them
cpp_new_counted(new_at(Ps, N0), new_at(Ps, N)) :- !, cpp_new_counted(N0, N).
cpp_new_counted(new_array_init(T0, B, Items), new_array_init(T0, int(K), Items)) :- B == none, cpp_type(T0, T), findall(V, ( member(I, Items), ( I = item(_, V0) -> V = V0 ; V = I ) ), Vs),
    ( Vs = [S], ccl_string_item(S), catch(ccl_sized_by_init(arr(none, T), S, arr(int(K), _)), _, fail) -> true ; cpp_elems_braced(T, Vs, Es), length(Es, K) ).
cpp_new_named_array(N0, N) :- ( N0 = new_default(T0) -> As = none ; N0 = new(T0, []) -> As = [] ; N0 = new_brace(T0, As) ), nonvar(T0), ( T0 = base(_, [X]), nonvar(X), functor(X, F, _), memberchk(F, [typedef, decltype, scoped, tmpl]) -> true ; T0 = arr(_, _) ),
    ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), catch(ccl_resolve_type(T, arr(B, ET0)), _, fail), nonvar(B), B \== none, !, ( nonvar(ET0), ET0 = base(Q, [Cd]), nonvar(Cd), Cd = class(_, Cn, _, Ms), is_list(Ms), atom(Cn), Cn \== anon -> ET = base(Q, [typedef(Cn)]) ; ET = ET0 ),   % (a class that the typedef defines, by its name, 1.6.274)
    ( As == none -> N = new_array(ET, B) ; N = new_array_init(ET, B, As) ).
cpp_new_nested(N0, T, N) :- ( N0 = new_array(T0, Nb) -> As0 = none ; N0 = new_array_init(T0, Nb, As0) ), nonvar(T0), ( T0 = arr(_, _) -> true ; T0 = base(_, [X]), nonvar(X), X = typedef(_) ), catch(( cpp_type(T0, T), ccl_resolve_type(T, arr(B, ET)) ), _, fail), nonvar(B), B \== none, cpp_elem_class(ET, C),
    ( \+ cpp_trivial_class(C) ; cpp_has_dmi(C) ; cpp_agg_member_constructs(C) ; cpp_array_cookie(base([], [typedef(C)]), Ck), Ck > 0 ), !, Nb1 = bin('*', Nb, B),
    ( As0 == none -> N = new_array(ET, Nb1) ; As0 == [] -> N = new_array_init(ET, Nb1, []) ; catch(ccl_const_eval(B, K), _, fail), cpp_new_flat(As0, K, As) -> N = new_array_init(ET, Nb1, As) ; catch(ccl_const_eval(B, K1), _, fail), member(init(Is1), As0), length(Is1, N2), N2 > K1 -> cpp_refuse_prog(excess_elements(array)) ; cpp_refuse(0, new_array_of_arrays) ).
cpp_new_flat([], _, []).
cpp_new_flat([init(Is)|As], K, Vs) :- !, length(Is, N), N =< K, findall(V, member(item([], V), Is), Vs1), length(Vs1, N), cpp_new_row(Vs1, N, K, Vs2), cpp_new_flat(As, K, Vs3), append(Vs2, Vs3, Vs).
%% ... a row that its items do not fill, the rest of it made of empty braces, and one whose braces are elided ([dcl.init.aggr]/5, /16; 1.6.274): `new T[2][2]{{1, 2}, {3}}' and `new T[3][2]{1, 2, 3}'
%% over a class were `not lowered yet: new_array_of_arrays'
cpp_new_flat(As, K, Vs) :- length(As, N), ( N > K -> length(Vs1, K), append(Vs1, As1, As), M = K ; Vs1 = As, As1 = [], M = N ), cpp_new_row(Vs1, M, K, Vs2), cpp_new_flat(As1, K, Vs3), append(Vs2, Vs3, Vs).
cpp_new_row(Vs, N, K, Vs) :- N >= K, !.
cpp_new_row(Vs0, N, K, Vs) :- P is K - N, length(Ps, P), maplist(=(init([])), Ps), append(Vs0, Ps, Vs).
%% ... and a delete-expression of a pointer to an array gives the array's back (1.6.219; [expr.delete]/6), `delete' as `delete[]' with clang's word
cpp_delete_rows(X, X1) :- catch(cpp_delete_pointee(X, T), _, fail), catch(ccl_resolve_type(T, arr(_, ET)), _, fail), \+ cpp_dropped_elem(T), !, ( X = cast(ptr(_, arr(_, _)), Y) -> true ; Y = X ), cpp_delete_rows(cast(ptr([], ET), Y), X1).
cpp_delete_rows(X, X).
cpp_delete_rows_warn(X) :- ( nb_getval('$cpp_in_lib', no), catch(ccl_type_of(X, PT), _, fail), PT \== unknown -> ir_type_aka(PT, A), atomic_list_concat(['''delete'' applied to a pointer-to-array type ''', A, ''' treated as ''delete[]'''], W), cpp_warn(say(W, '', [])) ; true ).
cpp_incomplete_class(C) :- '$cpp_inst'(C, _), \+ '$cpp_cls'(C, _), \+ cpp_nested_pending(C).   % an instance made of a declared-only primary with no specialization matching
cpp_nested_pending(C) :- nb_current('$cpp_nested', L), memberchk(C-_, L).
%% `delete[] p' (0.108; its deallocation function's since 0.202): of a class with a cookie, the count read from it before the first
%% element, each element destroyed in the reverse order of its construction, then the block given back from the cookie's start --
%% to the class's own array deallocation function unless `::delete[]', else the global one, a sized one told the block's size
%% ([expr.delete]/10); of any other, its deallocation function over p. Nothing where p is null (dealloc/3).
cpp_delete_array(G, X, E) :- ( cpp_delete_pointee(X, T), cpp_dropped_elem(T) -> C = '$inst' ; cpp_pointee_class_of(X, C), T = base([], [typedef(C)]) ), cpp_array_cookie(T, Ck), Ck > 0, !,
    SizeT = base([], [unsigned, long]), CharP = ptr([], base([], [char])),
    ccl_gensym('$dn', Nv), ccl_gensym('$dn0', N0), cpp_delete_operand(X, Pre, Q),
    (   C == '$inst' -> ccl_drop_elems(T, index(Q, id(Nv)), 0, 1, DSs), Loop = [while(0, id(Nv), block([expr(0, predec(id(Nv)))|DSs]))]
    ;   cpp_dtor(C, DName) -> cpp_destroy(addr(index(Q, id(Nv))), C, DName, D), Loop = [while(0, id(Nv), block([expr(0, predec(id(Nv))), expr(0, D)]))] ; Loop = [] ),
    Raw = bin('-', cast(CharP, Q), int(Ck)), Size = bin('+', int(Ck), bin('*', id(N0), sizeof_type(T))),
    cpp_usual_delete(G, 'delete[]', T, Raw, Size, Free, _),
    append(Pre, [declaration(0, none, SizeT, [var(N0, SizeT, int(0))]),
                 if(0, Q, block([declaration(0, none, SizeT, [var(Nv, SizeT, deref(cast(ptr([], SizeT), bin('-', cast(CharP, Q), int(8)))))]), expr(0, assign('=', id(N0), id(Nv)))|Loop]), none),
                 expr(0, dealloc(El, Free, Q))], Ss), ( Loop == [] -> El = none ; El = '$elems' ),
    E = stmt_expr(block(Ss)).
cpp_delete_array(G, X, E) :- cpp_delete_pointee(X, T), cpp_delete_operand(X, Pre, Q), cpp_usual_delete(G, 'delete[]', T, Q, int(0), Free, _), cpp_delete_expr(Pre, dealloc(none, Free, Q), E).
%% THE ARRAY COOKIE ([expr.new]/15, the Itanium ABI 2.7): a class with a destructor, or whose array deallocation function is a sized one, keeps
%% the count of its elements before the first, in max(8, alignof(T)) bytes
cpp_array_cookie(T, Ck) :- ( cpp_dropped_elem(T) -> true ; cpp_class_of_type(T, C) ), ( var(C) -> true ; cpp_dtor(C, _) -> true ; cpp_usual_delete(no, 'delete[]', T, nullptr, int(0), _, cls(Sh)), memberchk(size, Sh) ), !,
    ( ccl_resolve_type(T, RT), ccl_size_align(RT, _, Al) -> true ; Al = 8 ), Ck is max(8, Al).
cpp_array_cookie(_, 0).
%% ... of a std's name that hides the file's own functions ([basic.scope.block]/2, [namespace.udecl]; 1.6.257): `using std::max; max(5, 6)' beside the program's `max(int, int)' called the program's. An argument of the
%% program's own type leaves the call as it is, since its lookup finds them again
cpp_block_std(F, As) :- atom(F), nb_getval('$cpp_in_lib', no), nb_getval('$ccl_scope', S), S \== [], ccl_fr_find('$ccl_scope', '$usestd'(F), _), \+ cpp_local(F), once(( catch('$cpp_fn'(F, _, _, _, own(_)), _, fail) ; catch('$cpp_tmpl'(F, _, _), _, fail), \+ cpp_lib_origin(F, yes) ; catch(cpp_lib_origin(F, yes), _, fail) )),
    \+ ( member(A, As), \+ ( nonvar(A), A \= init(_), catch(cpp_arg_type(A, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), cpp_far_type(T1) ) ).
cpp_far_type(T) :- catch(ccl_resolve_type(T, R), _, fail), ( ccl_is_arith(R), \+ R = base(_, [enum(_, _)]), \+ R = base(_, [enum_class(_, _)]) -> true ; ( R = ptr(_, P) ; R = arr(_, P) ) -> cpp_far_type(P) ; cpp_class_of_type(T, C), atom(C), cpp_lib_class(C), \+ sub_atom(C, _, _, _, '.') ).
cpp_block_used(Ctx, N) :- Ctx \== none, atom(N), nb_getval('$ccl_scope', S), S \== [], ccl_fr_find('$ccl_scope', '$use'(N), _), \+ cpp_local(N).
cpp_local(N) :- ccl_fr_find('$ccl_scope', N, _), \+ cpp_qualified_hides(N), !.
%% A QUALIFIED NAME FINDS NO LOCAL ([basic.lookup.qual]; 1.6.27): `n::g(2)' beside `double g' is flattened to a call of the
%% bare name, whose roads asked the local -- a template's took none of them, and the call was `call(id(g))'. The name is
%% hidden from cpp_local/1 while its call resolves, in the scope that it was called in: an instance's body is walked in
%% a scope of its own (cpp_isolated/1), whose locals the mark does not touch
cpp_qualified_name(F, G) :- ( nb_current('$cpp_qname', Q0) -> true ; Q0 = none ), nb_getval('$ccl_scope', Sc), nb_setval('$cpp_qname', q(F, Sc)),
    ( catch(G, X, ( nb_setval('$cpp_qname', Q0), throw(X) )) -> nb_setval('$cpp_qname', Q0) ; nb_setval('$cpp_qname', Q0), fail ).
%% ... and the class whose scope a body walked with no class is in, a friend's that the class defines and a closure's in it (1.6.214); a name that the program qualifies is none of
%% it: `std::iter_swap(a, b)' in _IterOps's own iter_swap is walked with no class too
cpp_friend_scope(M, C) :- cpp_class_ctx(C), atom(C), C \== none, \+ cpp_qualified_hides(M).
cpp_qualified_hides(N) :- nb_current('$cpp_qname', q(N0, Sc)), N0 == N, nb_getval('$ccl_scope', Sc1), Sc1 == Sc.
%% ... BUT THE CALL'S OWN ARGUMENTS NAME THE LOCAL (1.6.288; [basic.lookup.unqual]): `int max = 0; for (int x : a) max = std::max(max, x);', one of C++'s commonest lines, was `no matching
%% function for call to 'max'' from 1.6.27 on, since the mark hid the local in the arguments too. The local stands in them as `*&max' while the call resolves
cpp_args_apart(F, As, As1) :- ( atom(F), cpp_local_object(F), ck_sub_term(X, As), X == id(F) -> cpp_ids_put(As, id(F), deref(addr(id(F))), As1) ; As1 = As ).
cpp_args_back(F, As, As1, E0, E) :- ( As1 == As -> E = E0 ; cpp_ids_put(E0, deref(addr(id(F))), id(F), E) ).
cpp_ids_put(X, A, B, Y) :- X == A, !, Y = B.
cpp_ids_put(X, _, _, X) :- ( \+ compound(X) ; X = str(_) ; X = lambda(_, _, _, _) ), !.
cpp_ids_put(X, A, B, Y) :- X =.. [F|As], cpp_ids_put_all(As, A, B, Bs), Y =.. [F|Bs].
cpp_ids_put_all([], _, _, []).
cpp_ids_put_all([X|Xs], A, B, [Y|Ys]) :- cpp_ids_put(X, A, B, Y), cpp_ids_put_all(Xs, A, B, Ys).
%% ... AND ITS CALL NAMES THE FILE'S FUNCTION WHERE A LOCAL OF ITS NAME STANDS (1.6.34; [basic.lookup.qual]): the
%% desugared call `call(id(k), ...)' was the local's to the lowering, which takes a local that is a function or a pointer to
%% one as the callee -- `::k(6)' and `n::k(6)' of a function emitted as `k' beside `int (*k)(int) = dbl;' called dbl, where
%% clang++ calls the file's `k'. It is `call(global_fn(k), ...)', which the inference types by the file's declaration and
%% the lowering calls by its symbol (ir_global_call/5)
cpp_global_callee(call(id(N), As), E) :- atom(N), cpp_local_object(N), catch(ccl_gdeclared(N, T), _, fail), catch(ccl_resolve_type(T, fn(RT, Ps, V)), _, fail), !, ( cpp_global_thunk(N, RT, Ps, V, K) -> E = call(id(K), As) ; E = call(global_fn(N), As) ).
cpp_global_callee(E, E).
%% ... one of the program that gives a pointer or a plain struct through a function of a name apart (1.6.283), so that the safe part follows what its result borrows: `int g = 4; int *p = ::g(&k);' was `plain pointer not consumed', and a
%% range-for's `begin' beside a local begin
cpp_global_thunk(N, RT, Ps, false, K) :- nb_getval('$cpp_in_lib', no), is_list(Ps), cpp_fn_of_program(N), catch(ccl_resolve_type(RT, RR), _, fail), ( RR = ptr(_, _) -> true ; RR = base(_, [struct(_, _)]) ), \+ ( member(P, Ps), cpp_param_type_of(P, PT), \+ cpp_thunk_simple(PT) ),
    atom_concat(N, '.$g', K), ( cpp_instance_done(K) -> true ; cpp_instance_note(K, N), findall(PT1, ( member(P1, Ps), cpp_param_type_of(P1, PT1) ), PTs), findall(param(T1, X), ( nth1(I, PTs, T1), atomic_list_concat(['$a', I], X) ), Qs),
        findall(A, ( member(param(T2, X2), Qs), ( T2 = rref(_, _) -> A = move(id(X2)) ; A = id(X2) ) ), Bs), ccl_gdeclare([K-fn(RT, Qs, false)]), cpp_isolated(cpp_add_instance_items([function(0, static, RT, K, Qs, false, block([return(0, call(id(N), Bs))]))])) ).
cpp_thunk_simple(T) :- catch(ccl_resolve_type(T, R), _, fail), ( memberchk(R, [ref(_, _), rref(_, _), ptr(_, _), base(_, [struct(_, _)])]) -> true ; ccl_is_arith(R) ).
%% A LOCAL OBJECT OF THE NAME, NEVER A FUNCTION THAT A FRAME HOLDS (1.6.38): ccl_declare/2 puts a declaration into the innermost
%% open frame, and a header's function declared while a body is walked stands there as `fn(...)' -- `floor', where `std::floor(2.7)'
%% stood beside <chrono>: the call went to the file's `floor', chrono's template, and `stdabs.cpp', `fmtchrono.cpp' and
%% `fmtchrono2.cpp' were `template_argument_free('_Rep')' and a failed static assertion from 1.6.34 on. A block's declaration
%% of a function names the file's function itself
cpp_local_object(N) :- ccl_fr_find('$ccl_scope', N, LT), !, \+ catch(ccl_resolve_type(LT, fn(_, _, _)), _, fail).
cpp_local_fn_pointer(F) :- cpp_local(F), ccl_fr_find('$ccl_scope', F, T), !, catch(ccl_resolve_type(T, R), _, fail),
    ( R = ptr(_, X) ; R = ref(_, X) ; R = rref(_, X) ), catch(ccl_resolve_type(X, fn(_, _, _)), _, fail), !.
%% the way to a member: o.$base...n by value, p->n or p->$base...n through a pointer
cpp_hops(X, [], X) :- !.
%% AN XVALUE'S BASE IS AN XVALUE (1.6.21): over `std::move(x)' a base's member is reached through x's base, the move kept
%% outside, `move(member(x, '$base'))', which cpp_object_arg/3 takes off as it takes it off x itself -- libc++ 23 defines
%% optional's `operator*() &&' in its base `__optional_storage_base', and `*std::move(r)' asked the place of
%% `member(move(r), '$base')' (`not lowered yet: lvalue(move(id(r)))', <format>'s vformat and the parallel algorithms)
cpp_hops(move(X), Hs, move(B)) :- !, cpp_hops(X, Hs, B).
cpp_hops(X, [H|Hs], B) :- cpp_hops(member(X, H), Hs, B).
cpp_access(P, N, [], arrow(P, N)) :- !.
cpp_access(P, N, Hops, member(B, N)) :- cpp_hops(deref(P), Hops, B).
%% AN ALLOCATION FUNCTION CALLED BY ITS BARE NAME (1.6.214; [over.oper.general]/5, [basic.stc.dynamic.allocation]): `operator new(64)' and `operator
%% delete(p)' are the class's own where the class of the body has one, else the global one, as `::operator new(64)' is; each was an internal
%% error, `type_error(atomic, operator(new))'
cpp_call(Ctx, id(operator(O)), As, E) :- atom(O), memberchk(O, [new, 'new[]', delete, 'delete[]']), !, ( nb_current('$cpp_class_ctx', C), atom(C), catch(cpp_alloc_owner(C, O, _), _, fail) -> P = [C] ; P = [global] ), cpp_call(Ctx, scoped(P, operator(O)), As, E).
%% ... and `B({1, 2})', the copy of an aggregate that the list makes (1.6.214; [over.match.copy], [dcl.init.list]/3.4), was `excess elements in scalar initializer'
cpp_call(Ctx, id(N), [init([])], E) :- nb_getval('$cpp_in_lib', no), atom(N), \+ cpp_local(N), cpp_class_l(N, _), \+ cpp_lib_class(N), \+ cpp_aggregate_class(N), cpp_class(N, cls(_, _, Ms, _, _, _)), once(( member(ctor(_, _, Ps0, _, _), Ms), cpp_arity_fits(Ps0, 0) )),
    \+ ( member(ctor(_, _, Ps1, _, _), Ms), cpp_arity_fits(Ps1, 1) ), \+ catch('$cpp_mt'(N, ctor, _, _), _, fail), !, cpp_expr(Ctx, call(id(N), []), E).   % `C({})' of a class whose default constructor alone takes it (1.6.214)
cpp_call(Ctx, id(N), [init(Is)], E) :- nb_getval('$cpp_in_lib', no), atom(N), \+ nb_current('$cpp_braced_agg', N), \+ cpp_local(N), \+ catch(ccl_declared(N, _), _, fail), ( cpp_class_l(N, _) -> catch(cpp_aggregate_class(N), _, fail) ; catch(ccl_tag(N, Ms), _, fail), is_list(Ms), \+ ccl_is_enum_tag(Ms) ), !,
    cpp_walked_temps(init(Is), init(Is1)),   % its temporaries walked already (1.6.214): `Y({Z{}})' was `no matching constructor for initialization of 'Z''
    ( cpp_class_l(N, _), findall(V, member(item([], V), Is1), Vs), length(Is1, K), length(Vs, K) -> cpp_expr(Ctx, braced_temp(call(id(N), Vs)), E) ; cpp_expr(Ctx, compound_lit(base([], [typedef(N)]), init(Is1)), E) ).
cpp_call(Ctx, id(N), [init(Is)], E) :- nb_getval('$cpp_in_lib', no), atom(N), \+ cpp_local(N), cpp_class_l(N, _), \+ cpp_lib_class(N), Is = [_, _|_], findall(V, member(item([], V), Is), Vs), length(Is, K), length(Vs, K), \+ catch('$cpp_mt'(N, ctor, _, _), _, fail), cpp_class(N, cls(_, _, Ms, _, _, _)),
    \+ ( member(ctor(_, _, Ps, _, _), Ms), cpp_arity_fits(Ps, 1), \+ ( Ps = [P|_], cpp_rc_copies(P, N, _) ) ), member(ctor(_, _, Ps2, _, _), Ms), cpp_arity_fits(Ps2, K), !,   % ... a class's, by the constructor that the list chooses
    cpp_expr(Ctx, braced_temp(call(id(N), Vs)), E).
cpp_call(Ctx, id(N), [init(Is)], E) :- nb_getval('$cpp_in_lib', no), atom(N), \+ cpp_local(N), cpp_class_l(N, _), cpp_list_copy_args(N, [init(Is)], Vs), !, cpp_listed_temp(Ctx, N, N, Vs, E).   % ... beside other constructors (1.6.250)
cpp_call(Ctx, id(N), [init(Is)], E) :- nb_getval('$cpp_in_lib', no), atom(N), \+ cpp_local(N), \+ cpp_class_l(N, _), catch(ccl_typedef_of(N, _), _, fail), catch(cpp_class_of_type(base([], [typedef(N)]), C), _, fail), atom(C), C \== N, \+ cpp_lib_class(C),   % ... by a typedef's name, a template's own parameter's too (1.6.295): `using LG = G; LG({1, 2})' was `no matching constructor for initialization of 'G''
    ( catch(cpp_aggregate_class(C), _, fail) -> cpp_call(Ctx, id(C), [init(Is)], E) ; cpp_list_copy_args(C, [init(Is)], Vs), cpp_listed_temp(Ctx, N, C, Vs, E) ), !.
%% calls: a method through its object, a method of this, a constructor as a temporary, a free function with its defaults
%% `abs(u)' OF AN UNSIGNED OVER libc++'S <stdlib.h> IS AMBIGUOUS ([over.best.ics], five conversions of one rank; 1.6.196): the C library's
%% `int abs(int)' was called, a negative of a value past INT_MAX, where clang++ refuses the program
cpp_call(_, F, [A], _) :- ( F = id(abs) ; F = scoped(P, abs), memberchk(P, [[std], [global], [global, std]]) ), nb_getval('$cpp_in_lib', no), \+ cpp_local(abs), cpp_abs_ambiguous(A), !, nb_setval('$ir_fail_note', absover), cpp_refuse_prog(ambiguous_call(abs)).
cpp_call(Ctx, scoped(Path, N), As, E) :- atom(N), As \== [], \+ cpp_scope_class(Path, _), \+ cpp_class_l(N, _), cpp_ctad_args(N, As, Args), !, cpp_call(Ctx, tmpl(N, Args), As, E).   % `std::pair{a, b}': the namespace-qualified name deduces as the bare one does (0.108; libc++'s ranges __unwrap_range)
%% THE IMPLICIT ASSIGNMENT CALLED BY ITS NAME IS THE ASSIGNMENT (1.6.214; [class.copy.assign]/8, [over.ass]): `W::operator=(o);' in a derived class's own operator= over a base that writes
%% none, `w.operator=(v)', `q->operator=(W(9))' and `z.W::operator=(w)' ended in a type error, a valid program refused; a class with none of its own hides its base's
cpp_call(Ctx, F, [A], E) :- cpp_assign_name(F, K, X0, Path0), nb_getval('$cpp_in_lib', no), catch(cpp_unevaluated(cpp_assign_object(Ctx, K, X0, Path0, O1)), _, fail), ( cpp_assigns_itself(O1, A) -> Path = Path0 ; Path0 == [], cpp_assigns_used(O1, A, Path) ), !,
    cpp_assign_object(Ctx, K, X0, Path, O), ( A = init(_) -> A1 = A ; A1 = '$cpp_walked'(A) ), cpp_expr(Ctx, assign('=', '$cpp_walked'(O), A1), E).
cpp_call(Ctx, member(X0, scoped(Path, M)), As, E) :- cpp_qual_name(M), !, cpp_expr(Ctx, X0, X), cpp_qual_call(X, Path, M, As, E).   % `b.A::f()': A's f over b's A sub-object, never virtual (0.112); an operator too, `p->A::operator()(x)' (0.121)
cpp_call(Ctx, arrow(X0, scoped(Path, M)), As, E) :- cpp_qual_name(M), !, cpp_expr(Ctx, X0, P0), cpp_arrow_object(P0, P), cpp_qual_call(deref(P), Path, M, As, E).
cpp_call(Ctx, member(X0, scoped(Path, tmpl(M, TAs))), As, E) :- !, cpp_expr(Ctx, X0, X), cpp_qual_object(X, Path, M, _, B), cpp_call(Ctx, member('$cpp_walked'(B), tmpl(M, TAs)), As, E).   % a base's member template by its path (1.6.214)
cpp_call(Ctx, arrow(X0, scoped(Path, tmpl(M, TAs))), As, E) :- !, cpp_expr(Ctx, X0, P0), cpp_arrow_object(P0, P), cpp_qual_object(deref(P), Path, M, _, B), cpp_call(Ctx, member('$cpp_walked'(B), tmpl(M, TAs)), As, E).
cpp_call(Ctx, member(X0, dtor(N)), [], E) :- !, cpp_expr(Ctx, X0, X), cpp_dtor_call(Ctx, N, X, E).   % x.~T(): the destructor called, nothing for a trivial one
cpp_call(Ctx, arrow(X0, dtor(N)), [], E) :- !, cpp_expr(Ctx, X0, P0), cpp_arrow_object(P0, P), cpp_dtor_call(Ctx, N, deref(P), E).
cpp_call(Ctx, member(X0, scoped(Path, dtor(N))), [], E) :- !, cpp_expr(Ctx, X0, X), cpp_dtor_call(Ctx, q(Path, N), X, E).
cpp_call(Ctx, arrow(X0, scoped(Path, dtor(N))), [], E) :- !, cpp_expr(Ctx, X0, P0), cpp_arrow_object(P0, P), cpp_dtor_call(Ctx, q(Path, N), deref(P), E).
cpp_call(Ctx, member(X0, tmpl(M, TArgs0)), As, E) :- !,                                       % o.f<T>(args): a member template, its arguments given
    cpp_expr(Ctx, X0, X), cpp_targ_values(TArgs0, TArgs),
    (   cpp_class_of_type_of(X, C), cpp_member_tmpl_via(C, X, addr(X), M, TArgs, As, E) -> true
    ;   ( cpp_class_of_type_of(X, C1) -> true ; C1 = none ), cpp_no_member_template(C1, M) ).
%% `p->f<T>(args)' (0.121): the same member template, through a pointer -- the class's own or a base's, `this' adjusted through the base sub-objects, null where the template
%% is static. It had no clause: the arrow's general road took the template-id for a method NAME and left a raw call, refused `no_member' at the lowering. libc++ 18's
%% `__assignment::__assign_alt' calls `__this->__emplace<_Ip>(std::forward<_Arg>(__arg))' from the call operator of a local class.
cpp_call(Ctx, arrow(X0, tmpl(M, TArgs0)), As, E) :- !,
    cpp_expr(Ctx, X0, X00), cpp_arrow_object(X00, X), cpp_targ_values(TArgs0, TArgs),
    (   cpp_pointee_class_of(X, C), cpp_member_tmpl_via(C, deref(X), X, M, TArgs, As, E) -> true
    ;   ( cpp_pointee_class_of(X, C1) -> true ; C1 = none ), cpp_no_member_template(C1, M) ).
cpp_call(_, tmpl(N, TArgs), As, E) :- atom(N), \+ cpp_local(N), cpp_nested_alias(N, _, _, _), !, cpp_type(base([], [typedef(tmpl(N, TArgs))]), T), cpp_type_call(T, As, E).   % the class's own member ALIAS template, its type called (1.6.214): `P<int>()' of `template <class U> using P = U *;' in a member function was `not lowered yet'
cpp_call(Ctx, tmpl(M, TArgs), As, E) :- Ctx \== none, \+ cpp_local(M), cpp_call_targs(TArgs, TArgs1),   % `__test<_Tp>(nullptr, nullptr)' inside its own class: a member template, its this null where it is STATIC and the object's own where it is not (libc++'s `__lower_upper_bound_unique_impl<true>(__v)' inside __tree read the tree through a null this)
    cpp_member_template_of(Ctx, M, TArgs1, As, Name, C), !, cpp_fill_defaults(Name, As, As1),
    (   cpp_static_member_template(C, M) -> P = nullptr
    ;   cpp_base_hops(Ctx, C, Hops), Hops \== [] -> cpp_hops(deref(id(this)), Hops, B), P = addr(B)   % a BASE's member template: this through the base sub-objects, as a qualified call has it (0.73)
    ;   P = id(this) ),
    cpp_object_arg(Name, P, Obj), E = call(id(Name), [Obj|As1]).
%% ... AND A NESTED CLASS CALLS A STATIC MEMBER TEMPLATE OF ITS HOLDER BARE, its arguments given (0.121; [class.nest]/1, as a static member function's call is, 0.117): libc++ 18's
%% `__value_visitor' inside `__visitation::__variant' opens its call operator with `__std_visit_exhaustive_visitor_check<_Visitor, ...>();', a private static member
%% template of the holder -- read as a class template-id it refused template_without_body, and std::visit with it. `varvisit.cpp'.
cpp_call(Ctx, tmpl(M, TArgs), As, E) :- atom(Ctx), Ctx \== none, \+ cpp_local(M), cpp_encl_chain(Ctx, [_|Encs]), member(Enc0, Encs), cpp_static_mt_of(Enc0, M, Enc),   % ... or a base's of it (1.6.214)
    cpp_call_targs(TArgs, TArgs1), cpp_member_template_call(Enc, M, TArgs1, As, Name), !,
    cpp_check_access(Ctx, Enc, M), cpp_fill_defaults(Name, As, As1), cpp_object_arg(Name, nullptr, Obj), E = call(id(Name), [Obj|As1]).
cpp_call(Ctx, tmpl(M, _), _, _) :- atom(Ctx), Ctx \== none, nb_getval('$cpp_in_lib', no), atom(M), \+ cpp_lib_class(Ctx), \+ cpp_local(M), cpp_mt_home(Ctx, M, C), \+ cpp_lib_class(C), catch('$cpp_mt'(C, M, _, _), _, fail), !, cpp_mt_unfit(C, M).   % ... and one that no candidate takes, in clang++'s words (1.6.280): it was `not lowered yet: template_without_body(f)'
cpp_call(_, scoped(Path, tmpl(N, TArgs)), As, E) :- atom(N), catch(cpp_scope_class(Path, C), error(not_lowered(_), _), fail), cpp_member_alias_of(C, N, _, _, _), !, cpp_type(base([], [typedef(scoped(Path, tmpl(N, TArgs)))]), T), cpp_type_call(T, As, E).   % ... of a member ALIAS template, the type that it names (1.6.214): `O<short>::Al<int>()' was `no member template'
cpp_call(_, scoped(Path, tmpl(N, TArgs)), As, E) :- atom(N), catch(cpp_scope_class(Path, C), error(not_lowered(_), _), fail), \+ '$cpp_mt'(C, N, _, _),   % `O<int>::I<double>()': a temporary of a MEMBER CLASS TEMPLATE's instance named through its holder, by the type road a declaration of it takes (0.166); the method road took the template-id for a member's name and raised type_error(atomic, tmpl(...))
    catch(cpp_type(base([], [typedef(scoped(Path, tmpl(N, TArgs)))]), T), error(not_lowered(_), _), fail), cpp_class_of_type(T, _), !, cpp_type_call(T, As, E).
cpp_call(Ctx, F, As, E) :- ( F = tmpl(operator(Op), Ts), Ctx == none ; F = scoped(P, tmpl(operator(Op), Ts)), ( P == [global] -> true ; is_list(P), catch(cpp_ns_only(P), _, fail) ) ), nonvar(Op), Op \= literal(_), cpp_free_operator(Op, As, N), catch('$cpp_tmpl'(N, _, _), _, fail), !, cpp_call(Ctx, tmpl(N, Ts), As, E).   % `n::operator+<int>(a, b)' (1.6.295)
cpp_call(_, scoped(Path, tmpl(M, TArgs0)), As, E) :- ( atom(M) -> true ; M = operator(_) ), cpp_scope_class(Path, C), '$cpp_mt'(C, M, _, _), !,   % `X::template f<U>()', `X<T>::f<U>(args)': a static member TEMPLATE with its arguments given, its this null -- read as a class template-id it refused template_without_body, which is how libc++'s pair lost every two-argument constructor
    ( nb_getval('$cpp_in_lib', no), findall(TPs1, '$cpp_mt'(C, M, TPs1, _), [TP1]), catch(cpp_explicit_misfits(TP1, TArgs0, kind(_), _), _, fail) -> cpp_refuse_prog(no_matching_call(M)) ; true ),   % `M::s<1.5>()' (1.6.214)
    cpp_targ_values(TArgs0, TArgs),
    ( cpp_member_template_call(C, M, TArgs, As, Name) -> cpp_fill_defaults(Name, As, As1),
        ( \+ cpp_static_member_template(C, M), nb_getval('$cpp_class_ctx', Ctx), Ctx \== none, cpp_base_hops(Ctx, C, Hops) -> cpp_hops(deref(id(this)), Hops, B), P = addr(B) ; P = nullptr ),   % `Base::f<U>(args)' inside the class: this through the base sub-objects (0.73's rule for a plain method), null for a static
        cpp_object_arg(Name, P, Obj), E = call(id(Name), [Obj|As1]) ; nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C) -> cpp_mt_unfit(C, M) ; cpp_refuse(0, no_member_template(M)) ).
cpp_call(Ctx, scoped(Path, M), As, E) :- cpp_scope_class(Path, C), cpp_qual_method(Ctx, C, M, As, Name), !, cpp_qual_const_check(Ctx, C, M, As), cpp_check_access(Ctx, C, M),   % X<T>::f(args), C::f(args): a static method (its this null) ...
    cpp_fill_defaults(Name, As, As1), ( Ctx \== none, catch(cpp_base_hops(Ctx, C, _), _, fail), \+ cpp_static_body_now(Ctx) -> QO = yes ; QO = no ), cpp_member_lref_check(C, M, Name, As1, QO), cpp_member_ptr_check(C, M, Name, As1, QO),
    (   Ctx \== none, \+ cpp_static_held(C, M, Name), cpp_static_body_now(Ctx), cpp_base_hops(Ctx, C, _) -> cpp_refuse_prog(nonstatic_no_object)   % ... and `S::m(1)', `B::m(1)' so (1.6.28)
    ;   Ctx \== none, \+ cpp_static_method(C, M, Name), cpp_base_hops(Ctx, C, Hops)              % ... or, INSIDE A CLASS, a qualified call of its own or a base's method: `this', through the base sub-objects, and never virtual -- libc++'s basic_ios forwards `good()' as `return ios_base::good();', which went out with a null this
    ->  ( Hops == [] -> P = id(this) ; cpp_hops(deref(id(this)), Hops, B), P = addr(B) ), cpp_object_arg(Name, P, Obj)
    ;   \+ cpp_static_held(C, M, Name), cpp_closure_uncaptured(Ctx, EC, K), cpp_base_hops(EC, C, _) -> cpp_unthis_refuse(Ctx, K, call)   % ... and in one that captured no `this' (1.6.29)
    ;   Ctx \== none, \+ cpp_static_method(C, M, Name), cpp_closure_this(Ctx, EC), cpp_base_hops(EC, C, Hops)   % ... AND IN A CLOSURE THAT CAPTURED THIS (1.6.26): the object that it keeps, where the call went out with a null this
    ->  cpp_closure_object(Hops, P), cpp_object_arg(Name, P, Obj)
    ;   \+ cpp_static_held(C, M, Name), M \= operator(_), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, M, _, _), _, fail), nb_getval('$cpp_in_lib', no) -> cpp_refuse_prog(nonstatic_no_object)   % ... and a member function with no object in the program's code, outside its class, clang++'s words (1.6.26): it was called over a null this
    ;   cpp_object_arg(Name, nullptr, Obj) ),
    cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]).
cpp_call(Ctx, scoped(Path, M), As, _) :- catch(cpp_scope_class(Path, C0), _, fail), ( atom(M), nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C0), cpp_method_at(C0, M, C), \+ cpp_lib_class(C) -> true ; C = C0 ), cpp_member_misfit(Ctx, C, M, As, W), !, cpp_refuse_prog(W).   % ... and none of them fits (1.6.26)
cpp_call(_, id(N), Args, V) :- ccl_builtin_trait(N), !, cpp_trait(N, Args, V).                 % __is_same(T, U): the compiler's trait, decided here
cpp_call(_, operator(Op), As, E) :- cpp_operator_new(Op, As, E), !.                           % `::operator new(n)' written out: the allocation the lowering already has
cpp_call(_, scoped(_, operator(Op)), As, E) :- cpp_operator_new(Op, As, E), !.
cpp_call(Ctx, scoped(P, operator(Op)), As, E) :- nb_getval('$cpp_in_lib', no), ( P == [global] -> true ; is_list(P), catch(cpp_ns_only(P), _, fail) ), \+ cpp_alloc_op(Op), cpp_free_operator(Op, As, N), !, cpp_call(Ctx, id(N), As, E).   % `n::operator+(a, b)', `::operator+(a, b)' (1.6.196; [over.match.oper]/2's function form): it was `undeclared(operator(+))'
cpp_call(_, id(N), As, _) :- cpp_builtin_plain(N, As), fail.
cpp_call(_, id(N), [_, _|_], _) :- atom(N), nb_getval('$cpp_in_lib', no), \+ cpp_local(N), catch(ccl_typedef_of(N, T0), _, fail), catch(ccl_resolve_type(T0, T), _, fail), ( ccl_is_arith(T) ; T = ptr(_, _) ), !, cpp_refuse_stmt(fault(['excess elements in scalar initializer'])).   % `I(1, 2)' of a typedef (1.6.291)
cpp_call(_, id(N), As, E) :- cpp_builtin_named(N), cpp_builtin_call(N, As, E), !.                                   % the compiler's own builtins libc++ calls, answered as this compiler can
cpp_call(Ctx, memptr_get(X0, F0), As, E) :- !, cpp_expr(Ctx, X0, X00), cpp_prvalue_temp(X00, X, Init, E1, E), ( var(Init) -> E1 = E, E10 = E1 ; true ), cpp_expr(Ctx, F0, F), cpp_pm_check('.*', X, F), cpp_pm_call_check(X, F, As),      % `(x.*pm)(args)' ([expr.mptr.oper]), written out by a program
    ( cpp_memptr_call(F, X, As, E10) -> ( var(Init) -> true ; cpp_copies(E10, E1) ) ; cpp_refuse(0, pointer_to_member_call) ).
cpp_call(Ctx, memptr_arrow(X0, F0), As, E) :- nb_getval('$cpp_in_lib', no), catch(cpp_unevaluated(cpp_expr(Ctx, X0, X9)), _, fail), catch(cpp_class_of_type_of(X9, _), _, fail),   % A CLASS'S OWN `operator->*' WHOSE VALUE IS CALLED (1.6.214; [over.binary], [over.match.oper]): `(p->*&P::get)(7)' of a smart pointer was `indirection requires pointer operand'
    catch(cpp_expr(Ctx, memptr_arrow(X0, F0), F9), error(not_lowered(_), _), fail), F9 \= memptr_arrow(_, _), !, cpp_expr(Ctx, call('$cpp_walked'(F9), As), E).
cpp_call(Ctx, memptr_arrow(X0, F0), As, E) :- !, cpp_expr(Ctx, X0, X), cpp_expr(Ctx, F0, F), cpp_pm_check('->*', X, F), cpp_pm_call_check(deref(X), F, As),
    ( cpp_memptr_call(F, deref(X), As, E) -> true ; cpp_refuse(0, pointer_to_member_call) ).
%% A MEMBER FUNCTION CALLED ON A CAST TO THE CLASS THAT THE OPERAND IS RUNS ON A COPY (1.6.214; [expr.type.conv]/2, [basic.lval]/1): `S(s).inc()' stepped s, with no word,
%% and `((S)s).get()' was `not lowered yet: lvalue(cast(...))'
cpp_call(Ctx, member(X0, M), As, E) :- nb_getval('$cpp_in_lib', no), catch(cpp_cast_own(X0, T, Y), _, fail), !, ccl_gensym('$tmp', N), cpp_call(Ctx, member(stmt_expr(block([declaration(0, none, T, [var(N, T, cast(T, Y))]), expr(0, id(N))])), M), As, E).
cpp_call(Ctx, member(X0, M), As, E) :- !,
    cpp_expr(Ctx, X0, X00), cpp_inc_use(access, X00, value), cpp_prvalue_temp(X00, X, Init, E1, E2),   % ... and a member called on one (1.6.149)
    ( var(Init) -> E1 = E2, cpp_call_member_(Ctx, X, M, As, E1) ; cpp_call_member_(Ctx, X, M, As, E10), cpp_copies(E10, E1) ), E = E2.   % THE ARGUMENTS' PASS UNDER THE TEMPORARY'S COMMA TOO (1.6.287): `mk().w("w")' of a `const S &' over a class with a destructor handed the literal's address for the S, a wrong value with no word
cpp_call(Ctx, arrow(X0, M), As, E) :- !,
    cpp_expr(Ctx, X0, X00), cpp_arrow_object(X00, X), cpp_inc_use(access, X, pointee),
    (   cpp_pointee_class_of(X, C), length(As, N), cpp_method_on_ptr(X, C, M, As, Name, Hops)
    ->  cpp_check_access_call(Ctx, C, M, Name), cpp_overload_access(Ctx, C, M, Name), cpp_fill_defaults(Name, As, As1), cpp_member_lref_check(C, M, Name, As1), cpp_member_ptr_check(C, M, Name, As1, yes),
        (   cpp_slot_call(C, M, N, Name, Slot) -> cpp_dispatch(Name, X, C, Slot, As1, E)
        ;   cpp_hops_class(C, Hops, HC), cpp_vbase_slot_call(HC, M, N, Name, V, Slot) -> ( Hops == [] -> P0 = X ; cpp_hops(deref(X), Hops, B0), P0 = addr(B0) ), cpp_dispatch(Name, cast(ptr([], base([], [typedef(V)])), P0), V, Slot, As1, E)   % an override of a VIRTUAL base's slot (0.139)
        ;   Hops \== [], cpp_hops_class(C, Hops, HC), cpp_slot_call(HC, M, N, Name, Slot) -> cpp_hops(deref(X), Hops, B), cpp_dispatch(Name, addr(B), HC, Slot, As1, E)   % a virtual method of a BASE the class does not name: that base's table (a virtual base's, the diamond's final overrider behind it)
        ;   ( Hops == [] -> P = X ; cpp_hops(deref(X), Hops, B), P = addr(B) ), cpp_object_arg(Name, P, Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]) )
    ;   atom(M), ( cpp_pointee_class_of(X, C) -> cpp_data_member(C, M, DH), cpp_hops(deref(X), DH, B), XM = member(B, M) ; XM = arrow(X, M) ),   % ... AND THROUGH A POINTER, `p->f(x)' (1.6.21): `this->m_(a, b)' was `call(arrow(id(this), m_))'; a plain struct's member too (1.6.72)
        cpp_class_of_type_of(XM, FC), cpp_op_call_method(XM, FC, As, Name, FH)
    ->  cpp_op_call(XM, FC, Name, FH, As, E)
    ;   atom(M), nb_getval('$cpp_in_lib', no), ( cpp_pointee_class_of(X, C) -> cpp_data_member(C, M, DH1), cpp_hops(deref(X), DH1, B1), XM1 = member(B1, M) ; XM1 = arrow(X, M) ), ( cpp_surrogate_call(XM1, As, E1) -> true ; cpp_object_call_words(XM1, As, W) -> cpp_refuse_prog(W) ) -> E = E1   % (1.6.214)
    ;   atom(M), cpp_pointee_class_of(X, C), \+ cpp_data_member(C, M, _), \+ cpp_class_method(C, M, _, _, _, _), cpp_static_through_object(C, M, F0)   % ... and through a pointer, `p->pick(5)' (1.6.57)
    ->  ( cpp_callee_count_wrong(F0, As, W) -> cpp_refuse_prog(W) ; cpp_static_object_kept(X, X, call(F0, As), E) )
    ;   atom(M), nb_getval('$cpp_in_lib', no), cpp_pointee_class_of(X, C), cpp_method_at(C, M, D), D \== C, \+ cpp_lib_class(D) -> ( cpp_this_alone(deref(X), D, M, W) -> nb_setval('$cpp_rc_cls', c(M, D)), cpp_refuse_prog(W) ; cpp_home_call(Ctx, C, D, deref(X), M, As, E) )
    ;   atom(M), cpp_pointee_class_of(X, C), cpp_this_alone(deref(X), C, M, W) -> nb_setval('$cpp_rc_cls', c(M, C)), cpp_refuse_prog(W)
    ;   atom(M), cpp_pointee_class_of(X, C), cpp_const_alone(deref(X), C, M) -> cpp_const_this_refuse(M, C)
    ;   atom(M), cpp_pointee_class_of(X, C), cpp_const_no_mt(deref(X), C, M) -> cpp_refuse_prog(no_matching_member(M))
    ;   atom(M), cpp_pointee_class_of(X, C), ( cpp_obj_state(deref(X), cpp_member_type_misfit(C, M, As, yes, W)) -> true ; cpp_member_tmpl_misfit(C, M, W) ) -> cpp_refuse_prog(W)   % ... and one that an argument misfits by its type (1.6.64), a member template's too (1.6.196)
    ;   atom(M), cpp_pointee_class_of(X, C), cpp_method_at(C, M, _), catch(ccl_type_of(X, PT0), _, fail), nonvar(PT0), ccl_unref(PT0, PT1), catch(ccl_resolve_type(PT1, ptr(_, base(PQ, _))), _, fail), memberchk(const, PQ) -> cpp_const_this_refuse(M, C)   % ... and a non-const member through a pointer to a const object (1.6.76)
    ;   atom(M), nb_getval('$cpp_in_lib', no), cpp_pointee_class_of(X, C), cpp_class_method(C, M, _, _, _, _), cpp_ptr_vol(X, vol) -> cpp_vol_this_refuse(M, C)   % ... and one that is not volatile through a pointer to a volatile object (1.6.152)
    ;   atom(M), cpp_scalar_arrow(X, XT) -> cpp_no_arrow(M, X, XT)   % `p->f()' over a pointer to a scalar, or over no pointer at all (0.127)
    ;   ( atom(M), cpp_pointee_class_of(X, C), cpp_data_member(C, M, DH2), DH2 \== [] -> cpp_hops(deref(X), DH2, B2), XM2 = member(B2, M) ; XM2 = arrow(X, M) ),   % a base's (1.6.214)
        ( cpp_callee_count_wrong(XM2, As, W) -> cpp_refuse_prog(W)   % a pointer member called with another count of arguments than its type's (0.302)
        ; E = call(XM2, As) ) ).
cpp_call(Ctx, id(M), As, E) :- cpp_block_used(Ctx, M), !, cpp_call(none, id(M), As, E).   % ... of a name that the block's using-declaration brings (1.6.204)
cpp_call(Ctx, id(M), As, E) :- Ctx \== none, \+ cpp_local(M), length(As, N), cpp_method_on_ptr(id(this), Ctx, M, As, Name, Hops), !,
    cpp_check_access(Ctx, Ctx, M), ( cpp_static_body_now(Ctx), \+ cpp_static_held(Ctx, M, Name) -> ( cpp_xobj_named(Name) -> cpp_refuse_prog(fault(['call to explicit member function without an object argument'])) ; cpp_refuse_prog(nonstatic_no_object) ) ; true ), cpp_fill_defaults(Name, As, As1), ( cpp_static_body_now(Ctx) -> BO = no ; BO = yes ), cpp_member_lref_check(Ctx, M, Name, As1, BO), cpp_member_ptr_check(Ctx, M, Name, As1, BO),   % a member function that is not static, called in a static one (1.6.28), below
    (   cpp_slot_call(Ctx, M, N, Name, Slot) -> cpp_dispatch(Name, id(this), Ctx, Slot, As1, E)
    ;   Hops \== [], cpp_hops_class(Ctx, Hops, HC), cpp_slot_call(HC, M, N, Name, Slot), \+ cpp_static_bare(Ctx, M, Name) -> cpp_hops(deref(id(this)), Hops, B), cpp_dispatch(Name, addr(B), HC, Slot, As1, E)
    ;   cpp_hops_class(Ctx, Hops, HC), cpp_vbase_slot_call(HC, M, N, Name, V, Slot), \+ cpp_static_bare(Ctx, M, Name) -> ( Hops == [] -> P0 = id(this) ; cpp_hops(deref(id(this)), Hops, B0), P0 = addr(B0) ), cpp_dispatch(Name, cast(ptr([], base([], [typedef(V)])), P0), V, Slot, As1, E)   % an override of a VIRTUAL base's slot (0.139)
    ;   cpp_static_bare(Ctx, M, Name) -> cpp_object_arg(Name, nullptr, Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2])   % a STATIC method: no object, as a static member template already had it (0.47) -- libc++'s detections call one from a class-scope decltype, where there is no `this' at all
    ;   ( Hops == [] -> P = id(this) ; cpp_hops(deref(id(this)), Hops, B), P = addr(B) ), cpp_object_arg(Name, P, Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]) ).
cpp_call(Ctx, id(M), As, E) :- nb_getval('$cpp_in_lib', no), atom(Ctx), Ctx \== none, atom(M), \+ cpp_local(M), \+ cpp_static_body_now(Ctx), cpp_bare_member(Ctx, M), !, cpp_call(Ctx, arrow(id(this), M), As, E).   % a member function's name hides the file's (1.6.214)
%% ... AND A MEMBER'S OWN CALL OF ITS CLASS'S MEMBER THAT AN ARGUMENT MISFITS BY ITS TYPE (1.6.64, cpp_member_type_misfit/5): no
%% object at hand in a static member function; it was `use of undeclared identifier 'g''
cpp_call(Ctx, id(F), _, _) :- \+ nb_current('$cpp_uneval', yes), atom(F), \+ cpp_local(F), cpp_nested_use(Ctx, F, call, W), !, cpp_refuse_prog(W).   % ... an enclosing class's (1.6.214, below)
cpp_call(Ctx, id(M), As, _) :- atom(Ctx), Ctx \== none, atom(M), \+ cpp_local(M), ( cpp_static_body_now(Ctx) -> Obj = no ; Obj = yes ), ( cpp_member_type_misfit(Ctx, M, As, Obj, W) -> true ; cpp_member_tmpl_misfit(Ctx, M, W) -> true ; cpp_misfit_base(Ctx, M, C), cpp_member_type_misfit(C, M, As, Obj, W) ), !, cpp_refuse_prog(W).
%% A NESTED CLASS CALLS A STATIC MEMBER FUNCTION OF ITS ENCLOSING CLASS BY NAME ([class.nest]/1, [expr.prim.id]/2; 0.117): the
%% nested class's scope is inside the holder's, so `compute()' in `A::N::get' is `A::compute()' -- with no object, since it is static
%% (a non-static one needs an object of the holder, which a nested class has none of). The data statics were found so since 0.112
%% (cpp_static_member); the function was `undeclared(compute)'. `accessctl2.cpp'. A BASE'S STATIC MEMBER FUNCTION of the
%% enclosing class too (1.6.33; cpp_static_held/3): `bs()' in a lambda that a member function of `D : B' makes, over `static
%% int B::bs()', was `use of undeclared identifier 'bs'', where clang++ calls it
cpp_call(Ctx, id(M), As, E) :- atom(Ctx), Ctx \== none, \+ cpp_local(M), cpp_encl_chain(Ctx, [_|Encs]), member(Enc, Encs), cpp_static_held(Enc, M, _),
    cpp_method(Enc, M, As, Name, _), cpp_static_held(Enc, M, Name), !,
    cpp_check_access(Ctx, Enc, M), cpp_fill_defaults(Name, As, As1), cpp_object_arg(Name, nullptr, Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]).
%% ... AND A FRIEND DEFINED IN ITS CLASS, whose body is in the class's scope with no object ([class.friend]/7; 1.6.214): `friend Fx operator+(Fx a, Fx b) { return from(a.r + b.r); }' over a static
%% `from' was `use of undeclared identifier 'from'', a valid program refused
cpp_call(none, id(M), As, E) :- atom(M), \+ cpp_local(M), cpp_friend_scope(M, Cx), cpp_encl_chain(Cx, Cs), member(K, Cs), ( catch(cpp_static_held(K, M, _), _, fail) -> true ; cpp_static_mt_of(K, M, _) ), !, cpp_call(none, scoped([K], M), As, E).
cpp_call(none, tmpl(M, TA), As, E) :- atom(M), \+ cpp_local(M), cpp_friend_scope(M, Cx), cpp_encl_chain(Cx, Cs), member(K, Cs), cpp_static_mt_of(K, M, O), !, cpp_call(none, scoped([O], tmpl(M, TA)), As, E).
cpp_call(Ctx, id(M), As, _) :- atom(M), cpp_closure_uncaptured(Ctx, EC, K), \+ cpp_local(M), cpp_method(EC, M, As, _, _), !, cpp_unthis_refuse(Ctx, K, call).
cpp_call(Ctx, id(M), _, _) :- atom(M), \+ cpp_local(M), cpp_outer_member(Ctx, M, fn, W), !, cpp_refuse_prog(W).   % (1.6.214)
cpp_call(Ctx, id(M), As, E) :- nb_current('$cpp_uneval', yes), atom(M), cpp_closure_unthis(Ctx, EC, member), \+ cpp_local(M), cpp_method(EC, M, As, _, _), !, cpp_null_object(EC, P), cpp_expr(Ctx, call(arrow(P, M), As), E).   % ... unevaluated, typed through a null object, as a member is (1.6.69): a generic lambda's result was `not lowered yet: auto_result(...)'   % ... no `this' captured (1.6.29), below; a static member function, the class's or a base's, is the road above's (1.6.33: its test here held nothing)
cpp_call(Ctx, id(M), As, _) :- nb_getval('$cpp_in_lib', no), Ctx \== none, atom(M), \+ cpp_local(M), atom(Ctx), cpp_method_declared(Ctx, M, MQs), \+ memberchk(const, MQs), \+ memberchk(static, MQs), cpp_obj_const(deref(id(this)), const), \+ cpp_method_on(deref(id(this)), Ctx, M, As, _, _), !,
    ccl_type_of(deref(id(this)), CT), cpp_const_this_refuse(M, Ctx, CT).   % ... a member that is not const called bare in a const one (1.6.214): it was `use of undeclared identifier 'h''
cpp_call(Ctx, id(M), As, _) :- nb_getval('$cpp_in_lib', no), Ctx \== none, atom(M), \+ cpp_local(M), atom(Ctx), cpp_const_no_mt(deref(id(this)), Ctx, M), \+ cpp_method_on(deref(id(this)), Ctx, M, As, _, _), !, cpp_refuse_prog(no_matching_member(M)).   % ... nor a member template that is not const (1.6.280)
cpp_call(Ctx, id(M), As, _) :- nb_getval('$cpp_in_lib', no), cpp_closure_this(Ctx, EC), atom(M), \+ cpp_local(M), cpp_this_of_closure(O), cpp_obj_const(O, const), cpp_method(EC, M, As, _, _), \+ cpp_method_on(O, EC, M, As, _, _), !, cpp_const_this_refuse(M, EC).   % a member function that is not const, called in a lambda of a const one, or by `[*this]' (1.6.214, cpp_this_quals/2)
cpp_call(Ctx, id(M), As, E) :- cpp_closure_this(Ctx, EC), \+ cpp_local(M), length(As, N), ( cpp_this_of_closure(O), cpp_method_on(O, EC, M, As, Name, Hops) -> true ; cpp_method(EC, M, As, Name, Hops) ), !,   % a lambda's captured this: the enclosing class's method, by the object's const (1.6.214)
    cpp_fill_defaults(Name, As, As1), cpp_closure_object(Hops, P),
    (   cpp_slot_call(EC, M, N, Name, Slot) -> cpp_dispatch(Name, P, EC, Slot, As1, E)
    ;   cpp_object_arg(Name, P, Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]) ).
%% ... AND THE ENCLOSING CLASS'S CALLABLE DATA MEMBER (1.6.21), as its member function calls one (below): through its own class's
%% operator(), or through the pointer where it is a pointer to function. libc++ 23's mdspan::operator[] is a lambda over `[&]'
%% that writes `__map_(...)', the mapping's operator(), and the name was undeclared (`undeclared('__map_')')
cpp_call(Ctx, id(F), As, E) :- cpp_closure_this(Ctx, EC), \+ cpp_local(F), cpp_data_member(EC, F, Hops),
    cpp_closure_member(F, Hops, X), cpp_class_of_type_of(X, C), cpp_op_call_method(X, C, As, Name, FH), !, cpp_op_call(X, C, Name, FH, As, E).
cpp_call(Ctx, id(F), As, call(X, As)) :- cpp_closure_this(Ctx, EC), \+ cpp_local(F), cpp_data_member(EC, F, Hops),
    cpp_closure_member(F, Hops, X), cpp_callee_params(X, _), !, ( cpp_callee_count_wrong(X, As, W) -> cpp_refuse_prog(W) ; true ).   % ... a reference to one too, its arguments asked (1.6.214)
cpp_call(Ctx, scoped([std], move), [X0], E) :- \+ ( nb_getval('$cpp_in_lib', no), catch(ccl_ns_seen(std), _, fail), cpp_declared_nowhere([std], move) ), !, ( X0 = stmt_expr(block([D|_])), ( D = declaration(0, _, _, _) ; D = '$splice'(_) ) -> X = '$cpp_walked'(X0) ; X = X0 ), cpp_expr(Ctx, move(X), E).   % (a temporary that the arguments' walk made is walked once: its declaration was made twice, 1.6.214)                     % std::move is Cicili's move: the fields go, the source is emptied; of an int, the int
%% A QUALIFIED NAME THAT NOTHING DECLARES (1.6.27; [namespace.qual]/2): `n::nowhere()' in the program's code is clang++'s
%% `no member named 'nowhere' in namespace 'n'', and `in the global namespace' for `::nowhere()' -- `std::ref(c)' with no
%% `<functional>' among them --; it was the lowering's `not lowered yet: undeclared(nowhere)', or what met the call's value
%% ... AND ONE THAT NAMES A DELETED FUNCTION, the one declaration of its name (1.6.55; [dcl.fct.def.delete]/2): `::h()' and `n::h()' over
%% `void h() = delete;' are clang++'s `attempt to use a deleted function', no overload resolved -- the deleted declaration is none of
%% the table's, and the call was the words above
cpp_call(_, F, _, _) :- ( F = tmpl(_, TAs) ; F = scoped(_, tmpl(_, TAs)) ), is_list(TAs), nb_getval('$cpp_in_lib', no), member(TA, TAs), cpp_targ_unknown(TA, [], N), !, cpp_refuse_prog(undeclared_use(N)).   % `tf<nosuch>(1)' (1.6.214)
cpp_call(Ctx, scoped(Path, '$lkno'(F, Sg)), As, E) :- !, cpp_lk_none(Ctx, Path, F, Sg, As, E).   % a name that the path's namespace has not, or that the place does not find (1.6.299, cpp_lk_callee/3)
cpp_call(Ctx, '$lkno'(F, Sg), As, E) :- !, cpp_lk_none(Ctx, none, F, Sg, As, E).
cpp_call(_, scoped(Path, F), _, _) :- memberchk(nonclass(A), Path), cpp_no_prior(A), !, cpp_refuse(0, no_member(A, F)).   % `T::f()' over an int (1.6.285)
cpp_call(_, scoped(Path, F), _, _) :- ( atom(F) ; F = tmpl(_, _) ), nb_getval('$cpp_in_lib', no), cpp_qual_fault(Path, W), !, cpp_refuse_prog(W).   % ... whose path names nothing (1.6.214)
cpp_call(_, scoped(Path, F), _, _) :- atom(F), nb_getval('$cpp_in_lib', no), \+ catch(cpp_scope_class(Path, _), _, fail), cpp_qualified_deleted_alone(Path, F), !,
    ( ( catch(cpp_ns_key(Path, F, K), _, fail) -> true ; K = F ), cpp_fn_cand(K, L, _, _) -> cpp_del_note(use, F, [n(fn(F, L), ['''', F, ''' has been explicitly marked deleted here'])]) ; true ), cpp_refuse_prog(deleted_use).
cpp_call(_, scoped(Path, F), _, _) :- atom(F), nb_getval('$cpp_in_lib', no), \+ catch(cpp_scope_class(Path, _), _, fail), cpp_declared_nowhere(Path, F), !,
    cpp_ns_words(Path, NS), cpp_refuse_prog(no_member_in(F, NS)).
%% A QUALIFIED CALL OF ONE FUNCTION WITH ANOTHER COUNT OF ARGUMENTS (1.6.26; [expr.call]/7, as clang++ words it): where a
%% namespace's qualified name -- `n::f()', `std::puts()', `::f()' -- names one function, no overload and no template, the
%% call is clang++'s `too few arguments to function call, expected 1, have 0' by its count, its defaults and its ellipsis
%% (cpp_count_words/5); it was the overloads' `no matching function for call to 'f'', which clang++ says of a bare name
cpp_call(_, scoped(Path, F), As, _) :- atom(F), nb_getval('$cpp_in_lib', no), \+ catch(cpp_scope_class(Path, _), _, fail), \+ catch(cpp_class_l(F, _), _, fail),
    ( catch(cpp_ns_key(Path, F, K), _, fail) -> true ; K = F ), cpp_one_function(K, Ps, V), length(As, M), cpp_count_words(callee(K), Ps, V, M, W0), !, ( cpp_fn_cand(K, L, _, _) -> cpp_noted(W0, [n(fn(F, L), ['''', F, ''' declared here'])], W) ; W = W0 ), cpp_refuse_prog(W).
cpp_call(Ctx, scoped(Path, F), As, E) :- atom(F), is_list(Path), ( Path = [global|P1] -> true ; P1 = Path ), catch('$cpp_using_had'(P1, F, Ks), _, fail), Ks = [_, _|_], !, cpp_uj_name(Ks, F, SN), cpp_call_adl(Ctx, id(SN), As, E).   % `c::f(1)' of two using-declarations of c (1.6.214)
cpp_call(_, scoped(Path, tmpl(F, TArgs)), As, E) :- \+ cpp_scope_class(Path, _), !, ( atom(F), cpp_ns_key(Path, F, K) -> F1 = K ; F1 = F ), cpp_args_apart(F1, As, As1), cpp_without_using(F1, cpp_qualified_name(F1, cpp_call(none, tmpl(F1, TArgs), As1, E0))), cpp_args_back(F1, As, As1, E0, E).        % std::swap<int>(a, b): the namespace flattens -- to a deeper namespace's KEY where the name collided (0.112): `__elements::__fn<0>{}', views::keys, is no bare `__fn'
cpp_call(Ctx, scoped(Path, F), As, E) :- atom(F), Path \== [], cpp_ns_key(Path, F, K), \+ ( catch(cpp_scope_class(Path, SC), _, fail), cpp_has_member(SC, F) ), !,   % A NAMESPACE'S KEY BEFORE A CLASS OF THE SAME NAME (0.109): namespaces flatten here, and libc++ has both `ranges::views::__all', the namespace of `__all::__fn', and a class template `__all' -- taken as that class's member, `views::all' was built as the wrong `__fn'; the key the header indexed is the namespace's own, unless the class truly has such a member
    ( cpp_callable_global(K, Name, C) -> cpp_object_call(Name, C, As, E)
    ;   K \== F, \+ cpp_own_key(Path, K), cpp_bare_fn(F)                                     % THE OUTER NAMESPACE'S OVERLOADS TOO (0.117): `std::abs(x)' with <complex> included is the key `std.abs', complex's template, and `using ::abs' brings the plain overloads into std
    ->  (   catch(cpp_call(Ctx, id(K), As, E0), error(not_lowered(W), _), ( W \= instance_refused(_, _), fail )) -> E = E0
        ;   cpp_without_using(F, cpp_call(Ctx, id(F), As, E)) )   % a QUALIFIED name: no using redirects it (0.160)
    ;   cpp_own_key(Path, K) -> cpp_qualified_name(K, cpp_call(Ctx, id(K), As, E))
    ;   cpp_call(Ctx, id(K), As, E) ).
cpp_call(_, scoped(Path, F), As, E) :- atom(F), \+ cpp_scope_class(Path, _), ( cpp_ns_key(Path, F, K) -> true ; K = F ), \+ ( K == F, cpp_object_elsewhere(Path, F) ), cpp_callable_global(K, Name, C), !, cpp_object_call(Name, C, As, E).   % A NAMESPACE-SCOPE OBJECT CALLED goes to its class's operator() (0.100): `ranges::iter_move(x)' is libc++'s customization point object, `inline constexpr auto iter_move = __iter_move::__fn{}', where the bare name also names the hidden friends
cpp_call(_, scoped(Path, F), As, E) :- atom(F), \+ cpp_scope_class(Path, _), cpp_ns_key(Path, F, K), !, cpp_qualified_name(K, cpp_call(none, id(K), As, E)).   % a deeper namespace's colliding name, qualified: its key
cpp_call(_, scoped(Path, F), As, E) :- atom(F), \+ cpp_scope_class(Path, _), cpp_cross_fn_key(Path, F, K), !, cpp_without_using(K, cpp_call(none, id(K), As, E)).   % ... and a name two reads define in two namespaces, qualified by one of them that is not std: that namespace's functions (0.227, cpp_cross_fn_key/3)
cpp_call(_, scoped(Path, F), As, E) :- atom(F), \+ cpp_scope_class(Path, _), \+ ( cpp_class_l(F, _), cpp_class_takes(F, As), \+ cpp_fn_hides_class(F) ), !, cpp_args_apart(F, As, As1), cpp_lib_qualified(Path, F, cpp_without_using(F, cpp_qualified_name(F, cpp_call(none, id(F), As1, E00)))), cpp_args_back(F, As, As1, E00, E0), cpp_global_callee(E0, E).   % std::swap(a, b): as the bare name would, never a member (a qualified name finds no method); a class of that name which cannot take the arguments is another namespace's
%% THE ARGUMENT PASS ON A CALL THROUGH AN OBJECT'S operator() (0.221; cpp_ref_args_of), as the other member roads have it: a local
%% object, a namespace-scope object, a callable data member and a qualified method call took their arguments as written, so a class
%% value went to a by-value parameter of another class without its conversion function -- `h(s)' over `int operator()(V) const',
%% with `S::operator V()', stored the S as a V, and libc++ 18's `__invoke', whose `static_cast<_Fp &&>(__f)(static_cast<_Args &&>(
%% __args)...)' calls the parameter `__f', cast a std::string to the std::string_view of a transparent hash (`std::invoke(h, s)',
%% `std::is_invocable_r_v'; the unordered containers' static assertion `__check_hash_requirements' makes that instance)
cpp_call(_, id(F), As, E) :- cpp_local(F), cpp_class_of_type_of(id(F), C), cpp_method_on(id(F), C, operator('()'), As, Name, FH), !, cpp_op_access(C, operator('()')), cpp_op_call(id(F), C, Name, FH, As, E).   % a lambda, or any object with operator()
%% A NAMESPACE-SCOPE OBJECT IS NOT SEEN BY ITS OWN CLASS'S MEMBERS (0.219; [basic.scope.pdecl]/1, [temp.res.general]/1,
%% [basic.lookup.argdep]/4): its initializer makes its class complete first, so a member's unqualified call of its name finds
%% what was declared before the class, and argument-dependent lookup finds functions alone. libc++ 18's `__strong_order::__fn'
%% calls `strong_order(...)' unqualified, with no poison pill beside it (libc++ 21 declares `void strong_order() = delete;'),
%% and the call went to the object `std::strong_order', whose noexcept and result asked the call again without end:
%% `std::strong_order(1, 2)', `std::weak_order' and `std::partial_order' ran past the memory cap. A function of the name the
%% call finds is called; none is a refusal, which takes the candidate out where its type is asked (SFINAE)
cpp_call(Ctx, id(F), As, E) :- atom(Ctx), Ctx \== none, \+ cpp_local(F), cpp_callable_global(F, _, C), C == Ctx, !,
    ( cpp_fn_best(F, As, Ps, D) -> cpp_free_call(F, Ps, D, As, E) ; cpp_refuse(0, object_unseen_by_its_class(F, C)) ).
cpp_call(_, id(F), As, E) :- \+ cpp_local(F), \+ cpp_libq_elsewhere(F), cpp_callable_global(F, Name, C), !, cpp_object_call(Name, C, As, E).   % a namespace-scope object with operator(), named bare (0.100)
cpp_call(_, scoped(Path, F), As, E) :- atom(F), catch(cpp_scope_class(Path, C0), _, fail), cpp_static_member(C0, F, SN), cpp_callable_global(SN, Name, C), !, cpp_static_use(C0, F, _), cpp_object_call(Name, C, As, E).   % A STATIC DATA MEMBER OF CLASS TYPE CALLED goes to its class's operator(): `_Ops::__iter_move(__start)' with `_Ops' the range policy's `_IterOps', whose `__iter_move' is `static constexpr auto __iter_move = ranges::iter_move;'
cpp_call(Ctx, id(F), As, E) :- atom(F), Ctx \== none, \+ cpp_local(F), atom(Ctx), catch(cpp_static_member(Ctx, F, SN), _, fail), cpp_callable_global(SN, Name, C), !, cpp_static_use(Ctx, F, _), cpp_object_call(Name, C, As, E).   % ... named bare inside its class
%% ... AND ONE THAT IS A POINTER OR A REFERENCE TO A FUNCTION (1.6.214; [class.static]/3): `sb(p)' in a member function, in a static one, in a derived class's
%% and in a nested class's was `use of undeclared identifier 'sb'', where `A::sb(p)' was called
cpp_call(Ctx, id(F), As, E) :- atom(F), Ctx \== none, \+ cpp_local(F), atom(Ctx), catch(cpp_static_member(Ctx, F, SN), _, fail), cpp_callee_params(id(SN), _), !, cpp_static_use(Ctx, F, _),
    ( cpp_callee_count_wrong(id(SN), As, W) -> cpp_refuse_prog(W) ; true ), cpp_ref_args(SN, As, As1), E = call(id(SN), As1).
%% A DATA MEMBER THAT IS CALLABLE, named bare inside its class, is called through its own class's operator(), as a
%% local of such a class already was: libc++'s scope guard holds the closure it was made with and its destructor
%% writes `__func_()', which is the whole of how `basic_string' unwinds an append. The member is reached the way
%% every bare member name is (this->f_, a base's hops with it), and the closure's call takes its address.
cpp_call(Ctx, id(F), As, E) :- Ctx \== none, \+ cpp_local(F), cpp_data_member(Ctx, F, Hops), ( cpp_static_body_now(Ctx) -> cpp_static_use_refuse(F) ; true ),
    cpp_access(id(this), F, Hops, X), cpp_class_of_type_of(X, C), cpp_op_call_method(X, C, As, Name, FH), !, cpp_op_call(X, C, Name, FH, As, E).
%% A DATA MEMBER OF POINTER-TO-FUNCTION TYPE named bare and called is a call through the pointer, as C calls one (0.112):
%% libc++ 18's `__output_buffer::__flush()' writes `__flush_(__ptr_, __size_, __obj_)', and read as a free function the
%% name was undeclared (`fnptrmember.cpp')
cpp_call(Ctx, id(F), As, call(X, As)) :- Ctx \== none, atom(Ctx), \+ cpp_local(F), cpp_data_member(Ctx, F, Hops), ( cpp_static_body_now(Ctx) -> cpp_static_use_refuse(F) ; true ),
    cpp_access(id(this), F, Hops, X), cpp_callee_params(X, _), !, ( cpp_callee_count_wrong(X, As, W) -> cpp_refuse_prog(W) ; true ).   % ... a reference to one too (1.6.214)
%% ... AND ONE OF ANOTHER TYPE, NO FUNCTION, NO POINTER TO ONE AND NO CLASS, IS CLANG++'S WORDS (1.6.74; [expr.call]/1, ir_uncallable/2):
%% `m(1)' of `int m' in a member, its own or a base's, was `use of undeclared identifier 'm'', read as a free function
cpp_call(Ctx, id(F), _, _) :- Ctx \== none, atom(Ctx), atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), \+ cpp_static_body_now(Ctx), cpp_data_member(Ctx, F, Hops),
    cpp_access(id(this), F, Hops, X), catch(ccl_type_of(X, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, R), _, fail),
    \+ ir_callable_type(R), \+ R = base(_, [struct(_, _)]), \+ R = base(_, [union(_, _)]), \+ cpp_class_of_type(T, _), catch(ir_val_text(X, T, B), _, fail), !, cpp_refuse_prog(not_callable(B)).
cpp_call(Ctx, id(F), As0, E) :- Ctx \== none, atom(Ctx), atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), \+ cpp_static_body_now(Ctx), cpp_data_member(Ctx, F, Hops),   % ... and of a class whose operator() takes it not, or that has none (1.6.214)
    cpp_access(id(this), F, Hops, X), \+ ( cpp_class_of_type_of(X, FC), catch(cpp_method_on(X, FC, operator('()'), As0, _, _), _, fail) ), ( cpp_surrogate_call(X, As0, E) -> true ; cpp_object_call_words(X, As0, W) -> cpp_refuse_prog(W) ), !.
%% A NAME A USING OF A HEADER NAMESPACE BROUGHT (0.160; cpp_hdr_using): the key first, then the bare name's own road where the key's
%% candidates refuse -- a refusal of a body that held is the call's (`instance_refused'), as a keyed qualified call has it
cpp_call(Ctx, id(F), As, E) :- atom(F), \+ cpp_local(F), cpp_using_key(F, K), !,
    (   catch(cpp_call(Ctx, id(K), As, E0), error(not_lowered(W), Wh), ( W = instance_refused(_, _) -> throw(error(not_lowered(W), Wh)) ; fail )) -> E = E0
    ;   cpp_without_using(F, cpp_call(Ctx, id(F), As, E)) ).
cpp_call(Ctx, tmpl(F, TArgs), As, E) :- atom(F), \+ cpp_local(F), cpp_using_key(F, K), !,
    (   catch(cpp_call(Ctx, tmpl(K, TArgs), As, E0), error(not_lowered(W), Wh), ( W = instance_refused(_, _) -> throw(error(not_lowered(W), Wh)) ; fail )) -> E = E0
    ;   cpp_without_using(F, cpp_call(Ctx, tmpl(F, TArgs), As, E)) ).
cpp_call(_, tmpl(N, TArgs0), As, E) :- cpp_variable_template(N), \+ ( cpp_template(N, _, I), cpp_fn_item(I, _) ), !, cpp_targ_values(TArgs0, TArgs), cpp_instantiate_variable(N, TArgs, V),   % A VARIABLE TEMPLATE'S INSTANCE CALLED is its object's operator() (0.113): `views::elements<1>(r)'
    ( cpp_temp_call(V, As, E0) -> E = E0 ; E = call(V, As) ).
cpp_call(Ctx, tmpl(F, TArgs), As, E) :- cpp_uj_keys(F, Ks), !, cpp_call_targs(TArgs, TArgs1), ( cpp_tmpls_ranked(F, Ks, TArgs1, As, K) -> true ; member(K, Ks), cpp_fn_template(K) -> true ), cpp_call(Ctx, tmpl(K, TArgs), As, E).   % `f<int>(1)' over two using-declarations' templates (1.6.214)
cpp_call(_, tmpl(F, TArgs), As, call(id(Name), As1)) :- cpp_template(F, _, Item), cpp_fn_item(Item, _), !, cpp_call_targs(TArgs, TArgs1), cpp_instantiate_prog(F, TArgs1, As, Name), cpp_fill_defaults(Name, As, As0), cpp_ref_args(Name, As0, As1).   % THE INSTANCE'S DEFAULTS ARE FILLED AT THE CALL (0.93): `g(1)' of `template <class T> T g(T a, int b = 5)' went out with ONE argument to a function of two, garbage where C++ has 6 -- the plain road filled them, the template road never did   % a DECLARED-only one too: declval
cpp_call(_, tmpl(N, TArgs), As, E) :- cpp_template(N, _, typedef(_, _)), !,                      % an ALIAS template called by its template-id: the type it names, cast or constructed
    cpp_targ_values(TArgs, TArgs1), cpp_instantiate_type(N, TArgs1, T), cpp_type_call(T, As, E).
%% CLASS TEMPLATE ARGUMENT DEDUCTION ([over.match.class.deduct]): a class template's name written with arguments and
%% no template arguments -- `__allocation_result{__res.ptr, __res.count}', `pair{a, b}' -- deduces them from the
%% IMPLICIT GUIDES: each constructor taken as a function template over the class's own parameters, else, for an
%% aggregate, its data members in order (C++20's aggregate deduction). libc++'s C++23 `__allocate_at_least' returns
%% one, and with the bare name deduced for `auto __buffer' its `.ptr' had no type -- `std::addressof' then refused
%% `cannot_deduce', which is where `s + "!"' stopped at that level.
cpp_call(Ctx, id(N), As, E) :- \+ cpp_local(N), \+ cpp_class_l(N, _), \+ cpp_fn_hides_class(N), cpp_ctad_name(N, N), cpp_ctad_args(N, As, Args), !, cpp_ctad_ext(N), cpp_call(Ctx, tmpl(N, Args), As, E).   % no argument too: the template's defaults (0.201, cpp_ctad_args_/3)
cpp_call(Ctx, tname(N), As, E) :- atom(N), !, cpp_call(Ctx, id(N), As, E).   % A TEMPLATE TEMPLATE PARAMETER CALLED, `_Container(std::declval<_Range>())' (0.132): its template's name, the arguments deduced from the call ([over.match.class.deduct]) -- libc++'s `ranges::to<std::vector>(r)' finds its container so, and the call reached the decltype untyped
cpp_call(_, tmpl(C, TArgs), As, E) :- cpp_targs_faulty(C, TArgs), cpp_targ_values(TArgs, TArgs1), cpp_targs_settled(TArgs1),   % `Guard<A, I>(a, i, j)': a temporary of a class TEMPLATE's instance, as a plain class's already was
    cpp_instantiate_type(C, TArgs1, T), cpp_class_of_type(T, C1), !, cpp_temporary(T, C1, As, E).
cpp_call(Ctx, id(F), As, E) :- cpp_block_std(F, As), \+ ( nb_current('$cpp_blkstd', K), K == F/As ), !, ( nb_current('$cpp_blkstd', K0) -> true ; K0 = none ), b_setval('$cpp_blkstd', F/As), cpp_call(Ctx, scoped([std], F), As, E), b_setval('$cpp_blkstd', K0).
cpp_call(_, id(F), As, E) :- atom(F), cpp_ics_free(F, As, V), !, cpp_ics_go(V, F, As, E).   % by the implicit conversion sequences, each type told (1.6.295, ccl_cpp_ics.pl)
cpp_call(_, id(F), As, E) :- atom(F), once(( cpp_listed_arg(As) ; cpp_ell_set(F, As) )), \+ cpp_local(F), catch(cpp_lists_ranked(F, As, V), _, fail), \+ ( V == none, \+ cpp_listed_arg(As), catch(cpp_template(F, _, _), _, fail) ), !, cpp_lists_call(V, F, As, E).   % (1.6.248, cpp_lists_ranked/3)
cpp_call(_, id(F), As, _) :- member(A, As), nonvar(A), A = init(_), nb_getval('$cpp_in_lib', no), \+ cpp_local(F), cpp_list_misfits(F, As), !, ( member(init([item([], X)]), As), '$cpp_fn'(F, _, Ps, _, _), member(P, Ps), cpp_param_type_of(P, PT), ( cpp_braced_lvalue(PT, X) ; cpp_braced_scalar_arg(P, init([item([], X)]), _) ) -> cpp_refuse_nofn(F, As) ; true ), cpp_refuse_prog(no_matching_call(F)).   % a list that no parameter takes (1.6.196)
cpp_call(_, id(F), As, E) :- atom(F), \+ cpp_local(F), cpp_set_ranked([F], As, V), !, cpp_set_call(V, As, E).   % the program's plain functions and its templates of the name (1.6.219)
cpp_call(_, id(F), As, E) :- \+ cpp_local(F), cpp_fn_exact(F, As, Ps, D), \+ cpp_no_overload_fits(F, As), !, cpp_free_call(F, Ps, D, As, E).   % an overload whose parameters take the arguments EXACTLY -- a function with no noexcept for a pointer to one is none (1.6.66): C++ prefers such a non-template to any template
cpp_call(_, id(F), As, E) :- \+ cpp_local(F), cpp_template(F, _, Item), cpp_fn_item(Item, _), cpp_fn_twin(F, As, Ps, D), !, cpp_free_call(F, Ps, D, As, E).   % a function before a template of the same parameters
cpp_call(_, id(F), As, E) :- atom(F), \+ cpp_local(F), cpp_std_unseen(F, As), cpp_fn_best(F, As, Ps, D), \+ cpp_no_overload_fits(F, As), !, cpp_free_call(F, Ps, D, As, E).   % the program's own function beside std's template of its name, which no using and no argument brings (1.6.214)
cpp_call(_, id(F), As, E) :- \+ cpp_local(F), cpp_template(F, _, Item), cpp_fn_item(Item, _), !, cpp_tmpl_call(F, As, E).
cpp_call(_, id(C), _, _) :- nb_current('$cpp_dtor_closed', yes), atom(C), nb_getval('$cpp_in_lib', no), \+ cpp_local(C), '$cpp_acc'(C, '$dtor', _), cpp_temp_access(base([], [typedef(C)])), fail.   % `return A();' over a private destructor (1.6.291)
cpp_call(Ctx, id(N), As, E) :- Ctx \== none, \+ cpp_local(N), cpp_class_typedef(Ctx, N, T0, Def),   % a class-scope TYPE named bare inside its class: `__destroy_vector(*this)' a nested class, `size_type(~0)' a cast; in the words of the class that declares it (1.6.290)
    catch(cpp_ctype_resolve(Def, T0, T), error(not_lowered(_), _), fail), !, cpp_type_call(T, As, E).
cpp_call(none, id(N), As, E) :- \+ cpp_local(N), cpp_class_ctx(Cx), cpp_class_typedef(Cx, N, T0, Def),   % ... AND IN A HIDDEN FRIEND's body, walked with no `this' in its class's words ([class.friend]/7; 0.132): iota_view's iterator writes `return difference_type(difference_type(__x.__value_) - difference_type(__y.__value_));' in its friend `operator-', and the calls reached the lowering raw, `undeclared(difference_type)' (views::common over views::iota, `cv.end() - cv.begin()')
    catch(cpp_ctype_resolve(Def, T0, T), error(not_lowered(_), _), fail), !, cpp_type_call(T, As, E).
%% the same for a typedef at FILE scope, which libc++ calls by its own name: `__destruct_at_end(p, false_type())'
%% makes a temporary of integral_constant<bool, false> by its alias, and `size_t(n)' is the cast it looks like
cpp_call(_, decltype_expr(X), As, E) :- !, cpp_type(base([], [decltype(X)]), T), cpp_decltype_void_cast(X, T, As), cpp_type_call(T, As, E).   % A FUNCTIONAL CAST TO A decltype TYPE, `decltype(mm)(5)' (1.6.22; [expr.type.conv]): the type's call, as a name's; it was `expr(decltype_expr(...))'
cpp_call(_, id(N), As, E) :- \+ cpp_local(N), \+ ccl_declared(N, fn(_, _, _)), ccl_typedef_of(N, T0),
    catch(cpp_type(T0, T), error(not_lowered(_), _), fail), !, ( As = [X0], cpp_cxx_strict, \+ cpp_braced_agg_is(T), catch(cpp_named_cast_word(functional, base([], [typedef(N)]), X0, NW), _, fail), NW = with_notes(_, _) -> cpp_refuse_stmt(NW) ; true ), ( As = [X1] -> cpp_fp_ptr_cast_check(functional, base([], [typedef(N)]), X1) ; true ), cpp_type_call_as(base([], [typedef(N)]), T, As, E).   % the cast's words name the typedef as written (1.6.26); the braces of an aggregate are no cast (1.6.214)
cpp_call(_, id(K), As, E) :- atom(K), \+ cpp_local(K), cpp_hdr_keyed_typedef(K, T0),   % ... AND A HEADER'S KEYED ONE (0.201, cpp_ns_typedef_quals/4), its bare uses in its namespace gone to the key: a cast, a temporary or the type's zero
    catch(cpp_type(T0, T), error(not_lowered(_), _), fail), !, cpp_type_call(T, As, E).
cpp_call(_, id(C), [X], E) :- atom(C), \+ cpp_local(C), ( catch(cpp_class_l(C, _), _, fail) ; catch(ccl_tag(C, _), _, fail) ), \+ catch(cpp_ret_constructs(C), _, fail), cpp_class_of_type_of(X, D),   % A FUNCTIONAL CAST OF AN LVALUE TO A BASE THAT
    (   D == C -> catch(cpp_trivial_copy_init(C, [X]), _, fail), cpp_own_copy(X, base([], [typedef(C)]), E)                                                                                    % CONSTRUCTS NOTHING IS ITS SUB-OBJECT, AND OF THE CLASS'S OWN VALUE
    ;   cpp_base_copy(D, C, X, E) ), !.                                           % THAT COPIES AS C DOES ITS COPY (1.6.66), as a static_cast's are; `M(m)' was M's aggregate where a class derives from M
cpp_call(_, id(C), As, E) :- cpp_class_l(C, _), cpp_class_takes(C, As), !, cpp_functional_misfit_check(C, As), cpp_ambig_cast(functional, cpp_temporary(base([], [typedef(C)]), C, As, E)).
cpp_call(_, id(T), [A], _) :- atom(T), \+ cpp_local(T), nb_getval('$cpp_in_lib', no), \+ ccl_std_at_least(20), \+ catch(cpp_fn_cand(T, _, _, _), _, fail), catch(ccl_tag(T, _), _, fail), cpp_cxx_strict, catch(cpp_named_cast_word(functional, base([], [typedef(T)]), A, W), _, fail), !, cpp_refuse_stmt(W).   % (1.6.214)
cpp_call(_, id(T), [A], E) :- atom(T), \+ cpp_local(T), nb_getval('$cpp_in_lib', no), catch(ccl_tag(T, _), _, fail), cpp_agg_value(A, base([], [typedef(T)])), !, cpp_cast_to(A, base([], [typedef(T)]), E).   % ... of a class that converts to it (1.6.214, cpp_agg_converts/2)
cpp_call(_, id(T), As, E) :- ccl_tag(T, Ms), cpp_tag_takes(Ms, As), !,
    (   ( Ms == [] ; ccl_is_enum_tag(Ms) ), As = [X] -> E = cast(base([], [typedef(T)]), X)   % an ENUM's name: `__element_count(n)', `Color(2)' -- a cast, never a literal of members
    ;   ccl_is_enum_tag(Ms), As == [] -> E = cast(base([], [typedef(T)]), int(0))   % `E()' and `E{}' VALUE-INITIALIZE an enum ([dcl.init]/8, 0.117): the zero, `r.ec == std::errc()' of <charconv>
    ;   As = [X], cpp_record_own_value(X, base([], [typedef(T)])) -> cpp_own_copy(X, base([], [typedef(T)]), E)   % ONE VALUE OF THE STRUCT'S OWN TYPE IS ITS COPY ([expr.type.conv]/1, [dcl.init]/17.6.1; 0.205), as the typedef's road has it (0.161): `R(grab(3))' was the aggregate of one item, the struct stored into its first member, which LLVM refused
    ;   findall(item([], A), member(A, As), Items), cpp_set_items(init(Items), base([], [typedef(T)]), IS), E = compound_lit(base([], [typedef(T)]), IS) ).   % P{3, 4} of a plain struct: C's compound literal
cpp_call(_, scoped(Path, N), As, E) :- atom(N), cpp_scope_class(Path, Enc), cpp_class_typedef(Enc, N, T0, Def),   % `Plain::Nested(7)': a temporary of a NESTED class; `ios_base::fmtflags(0)': a class-scope typedef's cast, as the bare name's road has it; `Q<6>::type{}' of `typedef Q<num> type;' by Q<6>'s own constant (1.6.290: it was a class `Q.num-')
    catch(cpp_ctype_resolve(Def, T0, T), error(not_lowered(_), _), fail), !, cpp_type_call(T, As, E).
cpp_call(_, scoped(_, C), As, E) :- atom(C), cpp_class_l(C, _), \+ cpp_fn_hides_class(C), cpp_class_takes(C, As), !, ( nb_getval('$cpp_in_lib', no), As = [X9], catch(cpp_del_cast_word(functional, C, X9, W9), _, fail) -> cpp_refuse_stmt(W9) ; true ), cpp_ambig_cast(functional, cpp_temporary(base([], [typedef(C)]), C, As, E)).   % std::string("x"): a temporary of the class
%% `X::f(args)' ON A CLASS WITHOUT SUCH A MEMBER REFUSES, as `o.f()' has since 0.51 -- the rejection a detection
%% needs: libc++ chooses `__to_address' by `decltype((void) pointer_traits<_Pointer>::to_address(declval<const
%% _Pointer &>()))', and flattened to a call of the global name `to_address' it was void either way, so every
%% pointer had one and the wrong overload held. A nested class or a class-scope typedef called by that name is a
%% temporary or a cast (above), a static data member a value: only a name the class has NOTHING of refuses.
cpp_call(_, scoped(Path, M), As, _) :- atom(M), cpp_scope_class(Path, C), \+ cpp_has_member(C, M), \+ cpp_class_typedef(C, M, _), !, ( cpp_scoped_none(C, M, W) -> cpp_refuse_prog(fault(W)) ; true ),
    cpp_no_member_named(C, M), length(As, K), cpp_refuse(0, no_member(C, M, K)).
%% A LOCAL THAT IS A POINTER OR A REFERENCE TO A FUNCTION HIDES THE FILE'S FUNCTIONS OF ITS NAME (1.6.34; [basic.lookup.unqual]/1,
%% [over.call.func]/3): its call is the general road's, through its value; the overloads of the name were chosen first,
%% and `ov(3)' beside `int (*ov)(int) = dbl;' called the file's `ov(int)', where a name of one function only went to the
%% local by the lowering's choice alone (cpp_local_fn_pointer/1)
cpp_call(Ctx, id(F), As, E) :- atom(F), cpp_local_fn_pointer(F), !, cpp_call_value(Ctx, id(F), As, E).
cpp_call(Ctx, id(F), As, E) :- atom(F), cpp_blk_defaults(F, As, As1), !, cpp_call(Ctx, id(F), As1, E).   % ... and a block's declaration of a function gives its own defaults (1.6.196, cpp_blk_defaults/3)
%% THE DROP OF A STRUCT OF NO TAG AND NO TYPEDEF (1.6.147, library(ccl_syntax)'s ccl_sdrop_key/4) is the read's own call over the
%% object's address: each `struct { ... }' is a type of its own in C++, the drop's parameter's another than the object's, and no
%% overload fitted it
cpp_call(Ctx, id(F), As, call(id(F), As1)) :- atom(F), sub_atom(F, 0, _, _, '__ccl_drop_'), !, cpp_exprs(Ctx, As, As1).   % ... and any struct's, over a const object too (1.6.214): `const bag u = mk(7);' was `not lowered yet: autodrop_of(u)'
cpp_call(_, id(F), As, E) :- !, ( cpp_fn_best(F, As, Ps, D) -> ( cpp_no_overload_fits(F, As) -> cpp_refuse_nofn(F, As) ; cpp_free_call(F, Ps, D, As, E) )   % the overload the arguments fit best; a name with one definition keeps it, as C does -- and none where every candidate misfits by its types (1.6.28: the choice took one, `f(c)' of `int f(int *)' over a char array)
    ;   cpp_enif_left(F) -> cpp_refuse_prog(no_matching_call(F))   % ... AND A FUNCTION THAT clang's `enable_if' DISABLES (1.6.196, cpp_enif_cands/3)
    ;   cpp_seen_left(F) -> cpp_refuse_nofn(F, As)   % ... AND A CALL THAT ONLY A LATER OVERLOAD TAKES (1.6.72, cpp_seen_cands/3)
    ;   cpp_deleted_hdr_fn(F) -> cpp_refuse(0, deleted_function(F))   % A HEADER'S DELETED FUNCTION, a poison pill (0.219, cpp_deleted_hdr_fn/1)
    ;   cpp_libq_elsewhere(F) -> cpp_refuse(0, no_member_of_std(F))   % ... AND A NAME THAT std DECLARES NOTHING OF HERE (0.221, cpp_object_elsewhere/2)
    ;   cpp_no_overload_fits(F, As) -> cpp_refuse_nofn(F, As)   % ... AND A FUNCTION THAT NO OVERLOAD OF FITS BY THE COUNT, OR BY AN INTEGER AND A POINTER (0.302, cpp_no_overload_fits/2)
    ;   cpp_callee_count_wrong(id(F), As, W) -> cpp_refuse_prog(W)   % ... and a local pointer to a function, or a C function, called with another count (0.302)
    ;   cpp_surrogate_call(id(F), As, E0) -> E = E0   % ... AN OBJECT CALLED THROUGH ITS CONVERSION TO A POINTER TO A FUNCTION (1.6.68)
    ;   cpp_object_call_words(id(F), As, W) -> cpp_refuse_prog(W)   % ... AND A LOCAL OBJECT THAT NO operator() OF ITS CLASS TAKES THE ARGUMENTS OF, OR WHOSE CLASS HAS NONE (1.6.67)
    ;   cpp_ptr_lref_misfit(id(F), As, W) -> cpp_refuse_prog(W)
    ;   cpp_use_cdecl(F), cpp_fill_defaults(F, As, As1), cpp_ref_args(F, As1, As2), E = call(id(F), As2) ).   % a C function a header declares in C++'s words, its types resolved (0.227, cpp_use_cdecl/1)
cpp_call(Ctx, ccast(_, R, X0), As, E) :- ( R = ref(_, T) ; R = rref(_, T) ), \+ ( nb_getval('$cpp_in_lib', no), catch(cpp_class_of_type(T, C9), _, fail), atom(C9), \+ cpp_lib_class(C9), \+ cpp_ics_closure(C9) ), cpp_this_form(X0, X),   % (an object of the program's class is called as what the cast names, its const and its category, 1.6.296)
      % A CALL THROUGH A CAST TO A REFERENCE CALLS THE OPERAND ([expr.static.cast]: the cast names the object, an lvalue or an xvalue; 0.93): libc++ 18's `__invoke' writes `static_cast<_Fp &&>(__f)(static_cast<_Args &&>(__args)...)', and the callee reached the lowering as the cast itself
    (   cpp_class_of_type(T, C)
    ->  cpp_operand_class(Ctx, X, D),                                                    % ... AND A CAST TO A BASE'S REFERENCE CALLS THE BASE'S operator() OVER THE BASE SUB-OBJECT (0.94): libc++ 18's `__map_value_compare' writes `static_cast<const _Compare &>(*this)(x.first, y.first)' over its empty base `less<K>', and `*this' -- the reader's `deref(this)', the bare atom -- was untyped, so the guard below took the operand's road and the comparator called ITSELF until the stack was gone (every map of strings segfaulted before its first line). The operand `*this' is the class being walked; a class the cast does not change takes the operand's road, a base of it its own operator() -- dispatched when virtual, as `(*p)(a)' is
        ( D == C -> cpp_call(Ctx, X, As, E) ; cpp_base_hops(D, C, Hops0), cpp_base_operator_call(X, C, Hops0, As, E) )
    ;   cpp_call(Ctx, X, As, E) ), !.
cpp_call(Ctx, F, As, E) :- ( F = move(X0) -> true ; cpp_std_move_call(F, X0) ), !,
    ( nb_getval('$cpp_in_lib', no), catch(( cpp_quiet_type(Ctx, X0, _, T0), T0 \== unknown, ccl_unref(T0, T), cpp_class_of_type(T, C) ), _, fail), atom(C), \+ cpp_lib_class(C), \+ cpp_ics_closure(C) -> cpp_call(Ctx, ccast(static, rref([], T), X0), As, E) ; cpp_call(Ctx, X0, As, E) ).   % ... AND THROUGH `std::move' THE OBJECT IT NAMES (0.206): libc++'s `basic_string::resize_and_overwrite' calls `std::move(__op)(data(), __n)', and the call of a `move' reached the lowering
cpp_call(Ctx, F, As, E) :- cpp_call_value(Ctx, F, As, E).
%% A MEMBER OF A CALL'S CLASS VALUE WITH A DESTRUCTOR (1.6.149; [class.temporary]/4): `lit(9).v' and `lit(9).get()' read the call's
%% value and never destroyed it, where `Q(9).v' did; the value initializes a temporary of the statement, destroyed at its end, and the
%% member is the temporary's, the initialization before it in a comma. Outside a statement walk the value is the call's, as it was
%% ... a place whose type is told, and whose class has no operator& of its own
cpp_addr_arm(A0) :- ( A0 = paren(A) -> true ; A = A0 ), A \= init(_), \+ cpp_xvalue_object(A), cpp_arg_lvalue(A), catch(cpp_deduce_type(A, T), _, fail), T \== unknown,
    \+ ( cpp_class_of_type(T, C), ( catch(cpp_method(C, operator('&'), [], _, _), _, fail) -> true ; cpp_op_word('&', W), atomic_list_concat(['op.', W, '.1'], N), catch('$cpp_fn'(N, _, _, _, _), _, fail) ) ), !.
cpp_prvalue_temp(X, id(Tmp), init, E0, comma(assign('=', id(Tmp), X), E0)) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), cpp_member_prvalue(X, T, Dtor), !,
    ccl_gensym('$tmp', Tmp), cpp_tmp_declare(Tmp, X, T), nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts1]).
cpp_prvalue_temp(comma(I, X0), X, Init, E0, comma(I, E)) :- nb_getval('$cpp_in_lib', no), cpp_prvalue_temp(X0, X, Init, E0, E), Init == init, !.   % ... of a call on such a one, `x.np().np().k' (1.6.214): the second value was never destroyed
cpp_prvalue_temp(cond(C, A, B), X, _, _, _) :- nb_getval('$cpp_in_lib', no), cpp_object_held(cond(C, A, B), X), !.   % ... of a conditional of one such arm (1.6.242): `(c ? T(37) : mk(8)).v'
cpp_prvalue_temp(X, X, _, _, _).
%% A CLASS'S VALUE THROWN AWAY IS DESTROYED (1.6.196; [class.temporary]/2, /4, [expr.context]/2, a discarded-value expression's
%% temporary materialization): a call's value of a class with a destructor at a statement, cast to void, left of a comma, in a for's
%% first and last expression, a conditional's of two such calls, initializes a temporary of its full expression. `lock(m);' over a
%% function that returns a guard ran no destructor, and each such call left its object's memory
cpp_dropped(comma(A, B0), comma(A, B)) :- !, cpp_dropped(B0, B).
cpp_dropped(E, E1) :- ( E = cast(T, X) ; E = ccast(_, T, X) ), cpp_class_of_type(T, _), !, cpp_dropped(X, E1).
cpp_dropped(X, stmt_expr(block([expr(0, assign('=', id(Tmp), X)), expr(0, id(Tmp))]))) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), catch(cpp_member_prvalue(X, T, Dtor), error(not_lowered(_), _), fail), !,   % a value whose type is not told here, `std::swap(a, b)' of two exception_ptr whose name's table entry is the template's, is no object of the statement's (it was `template_argument_free')
   
    ccl_gensym('$tmpv', Tmp), ccl_declare(Tmp, T), nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts1]).
cpp_dropped(cond(C, A, B), cond(C, A1, B1)) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), cpp_dropped_arm(A, A1), cpp_dropped_arm(B, B1), \+ ( A1 == A, B1 == B ), !.   % ... one such call beside an object made there, `c ? get(1) : R(2);', or a throw: under a flag, set where the arm is taken
cpp_dropped(X, X).
%% ... AND A CALL'S VALUE THAT A REFERENCE MEMBER OF A TEMPORARY AGGREGATE BINDS (1.6.283; [class.temporary]/6.9): `h({f(), 3})' over `struct R { const A &e; int s; }' never destroyed what f gave
cpp_ref_items_held(T, init(Items), init(Items1)) :- nb_getval('$cpp_in_lib', no), ccl_global('$cpp_temps', Ts, none), is_list(Ts), member(item([], V), Items), nonvar(V), V = call(_, _), \+ ( member(item(D, _), Items), D \== [] ), catch(cpp_agg_ref_members(T, Ms), _, fail),
    member(member(MT0, _, _), Ms), nonvar(MT0), ( MT0 = ref(_, _) ; MT0 = rref(_, _) ), !, cpp_ref_items_held_(Ms, Items, Items1).
cpp_ref_items_held(_, I, I).
cpp_ref_items_held_([member(MT, _, _)|Ms], [item([], V)|Is], [item([], V1)|Js]) :- !, ( nonvar(MT), ( MT = ref(_, _) ; MT = rref(_, _) ), nonvar(V), V = call(_, _) -> cpp_dropped(V, V1) ; V1 = V ), cpp_ref_items_held_(Ms, Is, Js).
cpp_ref_items_held_(_, Is, Is).
cpp_dropped_arm(cond(C, A0, B0), cond(C, A, B)) :- !, cpp_dropped_arm(A0, A), cpp_dropped_arm(B0, B).   % `c ? mk(1) : c ? D(2) : mk(3);' (1.6.214)
cpp_dropped_arm(A, stmt_expr(block([expr(0, assign('=', id(Tmp), A)), expr(0, assign('=', id(F), int(1))), expr(0, id(Tmp))]))) :- catch(cpp_member_prvalue(A, T, Dtor), error(not_lowered(_), _), fail), !,
    ccl_gensym('$tmpv', Tmp), ccl_declare(Tmp, T), ccl_gensym('$tf', F), ccl_declare(F, base([], [int])), nb_getval('$cpp_temps', Ts), nb_setval('$cpp_temps', [tmp(Tmp, T, flag(F, Dtor))|Ts]).
cpp_dropped_arm(A, A).
%% ... A CONDITIONAL OF TWO SUCH CALLS TOO (1.6.152; [expr.cond]/7, a prvalue of the class): `(c ? lit(5) : lit(6)).v' never destroyed the
%% value that the taken arm gave
%% ... its type is the call's, a const one too (1.6.247): `cmk(1).q()' of `const S cmk(int)' chose the member that is not const
cpp_tmp_declare(Tmp, X, T) :- ( nb_getval('$cpp_in_lib', no), T = base(Q, Ss), \+ memberchk(const, Q), catch(ccl_type_of(X, XT), _, fail), XT \== unknown, cpp_type_const(XT) -> ccl_declare(Tmp, base([const|Q], Ss)) ; ccl_declare(Tmp, T) ).
cpp_member_prvalue(X, T, Dtor) :- cpp_dtor_prvalue(X, T, Dtor), !.
cpp_member_prvalue(cond(_, A, B), T, Dtor) :- cpp_member_prvalue(A, T, Dtor), cpp_member_prvalue(B, T, Dtor).   % (a nested one too, 1.6.214)
cpp_call_member_(Ctx, X, M, As, E) :-
    (   cpp_class_of_type_of(X, C), length(As, N), cpp_method_on(X, C, M, As, Name, Hops)
    ->  cpp_check_access_call(Ctx, C, M, Name), cpp_overload_access(Ctx, C, M, Name), cpp_fill_defaults(Name, As, As1), cpp_member_lref_check(C, M, Name, As1), cpp_member_ptr_check(C, M, Name, As1, yes),
        (   cpp_slot_call(C, M, N, Name, Slot), ( \+ cpp_static_object(X) -> true ; cpp_dominated(C, M, Name) ) -> cpp_dispatch(Name, addr(X), C, Slot, As1, E)   % a reference, *p: the dynamic type's -- and a named object whose class finds the method on one path where another path overrides it (0.174): the final overrider, through the table
        ;   Hops \== [], \+ cpp_static_object(X), cpp_hops_class(C, Hops, HC), cpp_slot_call(HC, M, N, Name, Slot) -> cpp_hops(X, Hops, B), cpp_dispatch(Name, addr(B), HC, Slot, As1, E)
        ;   \+ cpp_static_object(X), cpp_hops_class(C, Hops, HC), cpp_vbase_slot_call(HC, M, N, Name, V, Slot) -> cpp_hops(X, Hops, B), cpp_dispatch(Name, cast(ptr([], base([], [typedef(V)])), addr(B)), V, Slot, As1, E)   % an override of a VIRTUAL base's slot: through that base's table (0.139)
        ;   cpp_hops(X, Hops, B), cpp_object_arg(Name, addr(B), Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]) )
    ;   atom(M), ( cpp_class_of_type_of(X, C) -> cpp_data_member(C, M, DH), cpp_hops(X, DH, B), XM = member(B, M) ; XM = member(X, M) ),   % A DATA MEMBER OF CLASS TYPE CALLED THROUGH AN OBJECT, `c.f(x)': its class's operator() -- the closure a range adaptor holds (0.66's rule named bare, one object further out); a plain struct's member too (1.6.72), `s.f(1)' over `struct S { decltype(lam) f; }', which was `not lowered yet: call(member(id(s),f))'
        cpp_class_of_type_of(XM, FC), cpp_op_call_method(XM, FC, As, Name, FH)
    ->  cpp_op_call(XM, FC, Name, FH, As, E)
    ;   atom(M), nb_getval('$cpp_in_lib', no), ( cpp_class_of_type_of(X, C) -> cpp_data_member(C, M, DH1), cpp_hops(X, DH1, B1), XM1 = member(B1, M) ; XM1 = member(X, M) ), ( cpp_surrogate_call(XM1, As, E1) -> true ; cpp_object_call_words(XM1, As, W) -> cpp_refuse_prog(W) ) -> E = E1   % ... and one whose class's operator() takes it not, or that has none (1.6.214)
    ;   atom(M), cpp_class_of_type_of(X, C), \+ cpp_data_member(C, M, _), \+ cpp_class_method(C, M, _, _, _, _), cpp_static_through_object(C, M, F0)   % A STATIC POINTER TO A FUNCTION CALLED THROUGH AN OBJECT, `m.pick(5)' (1.6.57; [expr.ref]/6.1): the static's own value, as `M::pick(5)'; it was no_member(pick, M)
    ->  ( cpp_callee_count_wrong(F0, As, W) -> cpp_refuse_prog(W) ; cpp_static_object_kept(X, X, call(F0, As), E) )
    ;   atom(M), nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(X, C), cpp_method_at(C, M, D), D \== C, \+ cpp_lib_class(D) -> ( cpp_this_alone(X, D, M, W) -> nb_setval('$cpp_rc_cls', c(M, D)), cpp_refuse_prog(W) ; cpp_home_call(Ctx, C, D, X, M, As, E) )
    ;   atom(M), cpp_class_of_type_of(X, C), cpp_this_alone(X, C, M, W) -> nb_setval('$cpp_rc_cls', c(M, C)), cpp_refuse_prog(W)   % ... one whose object is of another value category, or that an explicit object parameter does not bind (1.6.281)
    ;   atom(M), cpp_class_of_type_of(X, C), cpp_const_alone(X, C, M) -> ( catch(ccl_type_of(X, XT9), _, fail), ccl_unref(XT9, XT8) -> true ; XT8 = none ), cpp_const_this_refuse(M, C, XT8)
    ;   atom(M), cpp_class_of_type_of(X, C), cpp_obj_state(X, cpp_member_type_misfit(C, M, As, yes, W)) -> cpp_refuse_prog(W)   % ... AND A MEMBER THAT AN ARGUMENT MISFITS BY ITS TYPE (1.6.64): it was `no_member(g, O)'
    ;   atom(M), cpp_class_of_type_of(X, C), cpp_member_tmpl_misfit(C, M, W) -> cpp_refuse_prog(W)   % ... AND A MEMBER TEMPLATE THAT AN ARGUMENT MISFITS (1.6.66): it was `no_member(g, A)'
    ;   atom(M), ( ccl_type_of(X, XT0) -> ccl_unref(XT0, XT) ; XT = unknown ),
        ( XT \== unknown, cpp_class_of_type(XT, XC0), cpp_obj_const(X, const), cpp_method_at(XC0, M, XD0), cpp_class_method(XD0, M, MQs, _, _, _), \+ memberchk(const, MQs), \+ memberchk(explicit_this(_, _), MQs) -> cpp_const_this_refuse(M, XC0, XT)   % a NON-CONST member of a const object is no candidate ([over.match.funcs]/5; 0.127): `c.bump()' over a by-value capture in a lambda that is not mutable
        ; XT \== unknown, nb_getval('$cpp_in_lib', no), cpp_class_of_type(XT, XC0), cpp_obj_vol(X, vol), cpp_class_method(XC0, M, _, _, _, _) -> cpp_vol_this_refuse(M, XC0)   % ... and a member that is not volatile of a volatile object (1.6.152)
        ; XT \== unknown, nb_getval('$cpp_in_lib', no), cpp_class_of_type(XT, XC0), ( cpp_method_declared(XC0, M, _) -> true ; catch('$cpp_mt'(XC0, M, _, _), _, fail) ) -> cpp_refuse_prog(no_matching_member(M))   % ... AND A MEMBER THAT NO OVERLOAD OF TAKES THE ARGUMENTS (1.6.196): `s.m(2.5, 1)' beside `m(int)' and `m(const char *, int)' was `no member named 'm' in 'S''
        ; XT \== unknown, ccl_members_of(XT, XMs), \+ memberchk(member(_, M, _), XMs), \+ ccl_anon_route(XT, M, _, _), \+ ( cpp_class_of_type(XT, XC), cpp_data_member(XC, M, _) ) -> cpp_no_member(M, XT)   % (a PLAIN struct's own member is one, 0.168: `h.fp(k)' over `struct H { void (*fp)(int &); }' was refused no_member(fp, H)) a KNOWN type with no such member: a decltype asking for it must refuse, which is the SFINAE that rejects a detection
        ; cpp_scalar_object(XT) -> cpp_no_member(M, X, XT)                    % ... and a SCALAR has no member at all (0.127): `decltype(c.size(), 0)' over an int held, and the lowering refused the body
        ; ( XT \== unknown, cpp_class_of_type(XT, XC2), cpp_data_member(XC2, M, DH2), DH2 \== [] -> cpp_hops(X, DH2, B2) ; B2 = X ),   % a base's (1.6.214): `g.f(3)' over `struct G : N' was `no member named 'f' in 'G''
        ( cpp_ptr_lref_misfit(member(B2, M), As, W) -> cpp_refuse_prog(W)
        ; cpp_callee_count_wrong(member(B2, M), As, W) -> cpp_refuse_prog(W)               % ... and one called with another count of arguments than its type's (0.302)
        ; E = call(member(B2, M), As) ) )                                                % ... but a DATA member of function-pointer type is called through, as C calls one
    ;   atom(M), ccl_type_of(X, XT0), ccl_unref(XT0, XT), cpp_scalar_object(XT) -> cpp_no_member(M, X, XT)
    ;   E = call(member(X, M), As) ).
%% ... A DEDUCED INSTANCE'S REFUSAL OF A SITE'S WORDS IS SAID AT ITS LINE (1.6.67): `return a;' in `template <class T> T *g(T a)'
%% called `g(1)' was `cannot initialize return object ...' at no line, where an instance named by its arguments, `g<int>(1)',
%% had the line of its body's statement; a site's words come from the program's code alone (dr_site_word/1)
cpp_site_refused(instance_refused(_, W), L) :- ( W = instance_refused(_, _) -> cpp_site_refused(W, L) ; ( dr_site_word(W) ; W = with_notes(_, _) ; nb_current('$cpp_fn_refusal_of', F), atom(F), \+ catch(cpp_library_function(F), _, fail) ), nb_current('$cpp_fn_refusal_at', where(_, line(L))), integer(L), L > 0 ).
%% A LOCAL OBJECT'S CALL THAT NO operator() OF ITS CLASS TAKES (1.6.67; [over.call.object]/1, [over.match.viable]/4): `f(2.5)'
%% of a closure over `[](int *p)' reached the lowering as a call of the object, `not lowered yet: call(id(f))'; clang++'s
%% `no matching function for call to object of type '(lambda at FILE:LINE:COLUMN)'' (cpp_closure_spelled/2). A class whose
%% operator() is a template, a generic closure's, is asked by its instance; the program's code alone
cpp_object_call_words(X, As, W) :- catch(cpp_object_class_of(X, C), _, fail), atom(C), \+ cpp_lib_class(C),
    (   cpp_op_class(C, '()', D) -> cpp_src_words(cpp_arg_words(X, S)), ( catch(cpp_object_call_notes(D, X, As, Ns), _, fail) -> true ; Ns = [] ), cpp_noted(no_matching_object_call(S), Ns, W)
    ;   cpp_surrogate_of(X, _, RCT), RCT = ptr(_, P), catch(ccl_resolve_type(P, fn(_, _, _)), _, fail) -> cpp_src_words(cpp_arg_words(X, S)), catch(ccl_resolve_type(RCT, RCT1), _, fail), ir_type_aka(RCT1, TS), W = with_notes(no_matching_object_call(S), [n(LC, ['conversion candidate of type ''', TS, ''''])]),
        cpp_class(C, cls(_, _, Ms1, _, _, _)), member(method(LC0, _, _, operator(conv(_)), _, _, _), Ms1), !, LC = in(C, LC0)
    ;   ( catch(cpp_class(C, _), _, fail) -> \+ cpp_object_callable(C) ; catch(ccl_tag(C, Ms), _, fail), Ms \== none ) -> cpp_src_words(cpp_arg_words(X, S)), W = no_call_operator(S) ), !.
%% ... an operator() template's by the recovery's words of a template, `candidate template ignored: could not match 'T *' against 'int''
cpp_object_tmpl_notes(C, P, As, Ns) :- length(As, N), findall(S-n(P, [T]), ( catch('$cpp_mt'(C, operator('()'), TPs, method(_, _, _, _, Ps, V, _)), _, fail), once(cpp_rc_tmpl_why(TPs, Ps, V, As, N, S, T)) ), Ks), keysort(Ks, Ks1), findall(X, member(_-X, Ks1), Ns).
%% ... each operator() of the class a note, a closure's at the lambda with its conversion to a pointer to a function (1.6.214)
cpp_object_call_notes(C, X, As, Ns) :- cpp_closure_class(C), !, cpp_closure_place(C, _, L, _), integer(L),
    ( catch('$cpp_mt'(C, operator('()'), _, _), _, fail) -> cpp_object_tmpl_notes(C, L, As, Ns0), ( Ns0 == [], cpp_closure_this_note(C, X, As, 'candidate function template', L, Ns1) -> Ns = Ns1 ; Ns = Ns0 )
    ; cpp_closure_this_note(C, X, As, 'candidate function', L, Ns1) -> Ns = Ns1 ; cpp_object_closure_notes(C, L, As, Ns) ).
cpp_object_call_notes(_, X, As, Ns) :- cpp_op_notes('()', X, As, Ns).
%% ... a mutable one's of a const object (1.6.291), whose count the call fits
cpp_closure_this_note(C, X, As, K, L, [n(L, [K, ' not viable: \'this\' argument has type \'', S, '\', but method is not marked const'])]) :- cpp_obj_const(X, const), cpp_class(C, cls(_, _, Ms, _, _, _)),
    ( member(method(_, Qs, _, operator('()'), Ps, V, _), Ms) ; member(template(_, _, method(_, Qs, _, operator('()'), Ps, V, _)), Ms) ), !, memberchk(mutcap, Qs), length(As, N), cpp_count_takes(Ps, V, N), cpp_src_words(cpp_arg_words(X, S0)), ( sub_atom(S0, 0, _, _, 'const ') -> S = S0 ; atom_concat('const ', S0, S) ).
cpp_object_closure_notes(C, L, As, Ns) :-
    cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, _, R, operator('()'), Ps1, V, _), Ms), !, ( V == true -> V1 = true ; V1 = false ),
    cpp_cand_notes(call, C, [cand(L, 'candidate function', Ps1, V1, fn)], As, Ns1),
    ( member(method(_, _, _, operator(conv(_)), _, _, _), Ms), findall(param(PT, anon), ( member(P, Ps1), cpp_param_type_of(P, PT) ), Ps2), catch(ir_type_aka(ptr([], fn(R, Ps2, V)), TS), _, fail) -> Ns2 = [n(L, ['conversion candidate of type ''', TS, ''''])] ; Ns2 = [] ), append(Ns1, Ns2, Ns).
%% ... AND A CLASS THAT HAS NO operator() IS CALLED BY NONE ([over.call.object]/1-2; 1.6.67): `s(2)' over `struct S { int v; }'
%% is clang++'s `type 'S' does not provide a call operator', where it reached the lowering as a call of the object. A class
%% that converts to a pointer to a function (a surrogate call), a member template's and a base's operator() are callable; a
%% plain struct, a tag that is no class, has none
cpp_object_callable(C) :- once(cpp_class_method(C, operator('()'), _, _, _, _)), !.
cpp_object_callable(C) :- catch(cpp_ptr_conv_result(C, ptr(_, P)), _, fail), catch(ccl_resolve_type(P, fn(_, _, _)), _, fail), !.   % a conversion to a pointer to a FUNCTION, the surrogate call's (1.6.68): `operator int *()' calls nothing, `type 'P' does not provide a call operator'
cpp_object_callable(C) :- catch('$cpp_mt'(C, _, _, _), _, fail), !.
cpp_object_callable(C) :- cpp_base_scope(C, B), cpp_object_callable(B), !.
cpp_object_class_of(X, C) :- catch(cpp_class_of_type_of(X, C), _, fail), !.
cpp_object_class_of(X, C) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, R), _, fail), R = base(_, [struct(C, Ms)]), atom(C), Ms \== none.
%% A CALL OF AN OBJECT THROUGH ITS CONVERSION TO A POINTER TO A FUNCTION, A SURROGATE CALL ([over.call.object]/2; 1.6.68): `p(3)'
%% over `struct P { operator FP() const { return tw; } };' and `using FP = int (*)(int);' calls tw through what the conversion
%% gives, where it reached the lowering as a call of the object, `not lowered yet: call(id(p))'. A class with an operator() of
%% its own takes the call by it (the roads before)
cpp_surrogate_call(X, As, call(E1, As)) :- cpp_surrogate_of(X, _, RCT), RCT = ptr(_, P), catch(ccl_resolve_type(P, fn(_, _, _)), _, fail),
    ( nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(P, fn(_, Ps, V)), _, fail), length(As, N), ( \+ cpp_count_takes(Ps, V, N) ; cpp_arg_misfit_words(Ps, As, _) ) -> fail ; true ), catch(cpp_conv_to(X, RCT, E1), _, fail), !.
cpp_surrogate_of(X, C, RCT) :- catch(cpp_class_of_type_of(X, C), _, fail), atom(C), \+ once(cpp_class_method(C, operator('()'), _, _, _, _)), catch(cpp_ptr_conv_result(C, RCT), _, fail).
%% A TEMPLATE CALLED WITH ITS ARGUMENTS GIVEN, `f<long>(a, a)', whose instance's parameter takes not its argument, is
%% clang++'s `no matching function for call to 'f'' in the program's code (1.6.56), as the deduced road's (cpp_call/4): it was
%% `not lowered yet: argument_mismatch'
cpp_instantiate_prog(F, TArgs, As, Name) :- nb_getval('$cpp_in_lib', no), !,
    catch(cpp_instantiate_function(F, TArgs, As, Name), error(not_lowered(W), H), ( ( W == argument_mismatch ; cpp_prog_unmatched(F, W) ; cpp_prog_undeduced(F, W) ) -> cpp_refuse_nofn(F, As) ; throw(error(not_lowered(W), H)) )).
cpp_instantiate_prog(F, TArgs, As, Name) :- cpp_instantiate_function(F, TArgs, As, Name).
%% EVERY FUNCTION OF THE PROGRAM'S NAME HAS A SCALAR WHERE THE CALL GIVES A LIST THAT INITIALIZES NONE (1.6.196; [over.ics.list]/10): two items, or a
%% list in the list -- `h({{2}})' over `void h(int)', `not lowered yet: expr(init(...))'
cpp_braced_lvalue(PT0, X) :- nonvar(X), X \= init(_), nb_getval('$cpp_in_lib', no), catch(cpp_type(PT0, PT), _, fail), PT = rref(_, T), cpp_class_of_type(T, C), catch(cpp_class_of_type_of(X, C1), _, fail), ( C1 == C -> true ; cpp_derives(C1, C) ), cpp_arg_lvalue(X), !.
%% A BRACED ARGUMENT AMONG THE PROGRAM'S PLAIN FUNCTIONS OF A NAME ([over.ics.list]; 1.6.248): empty braces are the identity to a scalar, one item is the item's own conversion, and a list for
%% a class is a user's conversion, so `f({})' over `f(C)' and `f(long)' is the second's and over `f(bool)' and `f(int (*)(int))' ambiguous; each took the first that its count
%% fitted, with no word, and a list that no parameter takes was taken. cpp_lists_ranked(+F, +As, -V): best(Ps), tie(Pss) or none; it fails where a parameter's rank is not told -- a library's
%% class, an array, a nested list -- or a template of the name holds, and the older roads stand
cpp_lists_ranked(F, As, V) :- nb_getval('$cpp_in_lib', no), ( once(catch('$cpp_fn'(F, _, _, _, _), _, fail)) -> cpp_fn_ready(F), cpp_fn_of_program(F) ; cpp_tmpls_several(F) ), length(As, N),
    ( ( \+ catch(cpp_template(F, _, _), _, fail) ; cpp_std_unseen(F, As) ) -> Ts = [] ; cpp_lib_origin(F, yes) -> throw(cpp_list_unranked) ; cpp_held_quietly(F, [], As, Hs), cpp_list_held(Hs, Ts) ),
    findall(C, ( '$cpp_fn'(F, _, C, _, O), \+ cpp_fn_hidden(F, O, As), \+ cpp_blk_hidden(F, C), cpp_fn_arity_fits(C, O, N), \+ cpp_raw_params(C) ), Cs0), cpp_seen_cands(F, As, Cs0, Cs1), \+ ( member(Pe, Cs1), ccl_enif_of(Pe, _) ), cpp_lists_once(Cs1, [], Cs),
    findall(c(plain, P), member(P, Cs), Ps), append(Ps, Ts, Cands), cpp_lists_pick(Cands, As, V).
%% (a set that the library's templates are in, `std::cout << " "' beside a program's `operator<<(std::ostream &, const P &)', goes by the older roads, 1.6.257)
%% ... a braced list for an ellipsis, which the choice takes and the call not (1.6.252; [expr.call]/12)
cpp_ell_list_check(Ps, As, K) :- length(Ps, N), ( nth0(I, As, A), I >= N, nonvar(A), A = init(_) -> cpp_refuse_prog(fault(['cannot pass initializer list to variadic ', K])) ; true ).
%% ... and a set of which a function's ellipsis takes an argument (1.6.250): `p(sh, l)' over `p(char, unsigned char)' and `p(int, ...)', each better at an argument, was one of them with no word
cpp_listed_arg(As) :- member(A, As), nonvar(A), A = init(_), !.
cpp_ell_set(F, As) :- nb_getval('$cpp_in_lib', no), As = [_|_], catch('$cpp_fn'(F, _, Ps, _, _), _, fail), !, once(( catch('$cpp_fn'(F, _, Qs, _, _), _, fail), Qs \== Ps ; catch(cpp_template(F, _, _), _, fail) )).
%% ... and a set of the program's templates alone (1.6.271): `f(i, i)' over `f(T &, C1)' and `f(T &&, Vt<int>)', which nothing orders, called the first with no word
cpp_ell_set(F, As) :- nb_getval('$cpp_in_lib', no), As = [_|_], cpp_tmpls_several(F).
cpp_tmpls_several(F) :- \+ catch('$cpp_fn'(F, _, _, _, _), _, fail), \+ cpp_lib_origin(F, yes), findall(I, ( catch(cpp_template(F, _, I), _, fail), cpp_fn_item(I, _) ), Is), Is = [_, _|_], \+ ( member(I1, Is), cpp_tie_ps(I1, Ps), ccl_enif_of(Ps, _) ).
%% ... the templates that hold, each with its instance's parameters (1.6.250): `f({1}, true)' over `f(const S &, U &&)' and `f(int, int &&)', each better at an argument, was the second's with no word
cpp_list_held(Hs, Ts) :- cpp_defined_first(Hs, Hs2), maplist(cpp_list_inst, Hs2, Ts).   % (a template declared and then defined is one, 1.6.253)
cpp_list_inst(H, c(H, Ps)) :- cpp_tie_fn(H, h(_, _, F, B, _)), cpp_tie_ps(F, Ps0), cpp_subst(Ps0, B, Ps).
%% the best of the candidates c(Who, Ps), Who `plain' or a template's: none, best(C), or tie(Cs) of those that no other beats
cpp_lists_pick(Cands, As, V) :- maplist(cpp_list_cand(As), Cands, Rs), findall(C-R, ( member(C-R, Rs), \+ memberchk(r(_, _, bad), R) ), Vs),
    ( Vs == [] -> V = none ; member(C1-R1, Vs), \+ ( member(C2-R2, Vs), C2 \== C1, \+ cpp_list_wins(C1-R1, C2-R2) ) -> V = best(C1) ; findall(C3, ( member(C3-R3, Vs), \+ ( member(C4-R4, Vs), C4 \== C3, cpp_list_wins(C4-R4, C3-R3) ) ), Ts0), cpp_lists_tied(Vs, Ts0, Ts), V = tie(Ts) ).
%% ... and with them, as clang's notes have it, each that one of them does not beat (1.6.274): `t(car)' over `t(T *)', `t(const T *)' and `t(T (&)[N])' had no note of the first
cpp_lists_tied(Vs, Ts0, Ts) :- findall(C, ( member(C-R, Vs), ( memberchk(C, Ts0) -> true ; member(C1, Ts0), memberchk(C1-R1, Vs), \+ cpp_list_wins(C1-R1, C-R) -> true ) ), Ts1), ( length(Ts1, N), length(Ts0, N) -> Ts = Ts0 ; cpp_lists_tied(Vs, Ts1, Ts) ).
cpp_list_cand(As, c(W, Ps), c(W, Ps)-R) :- cpp_list_vector(As, Ps, R).
%% ... better at one argument and worse at none, else of two alike the plain one, or the more special of two templates; where a pair is not told, the whole question fails
cpp_list_wins(_-R1, _-R2) :- nth0(I, R1, r(T1, A, plain)), cpp_string_literal(A, _), nth0(I, R2, r(T2, _, _)), ( cpp_lit_unconst(T1) -> B1 = yes ; B1 = no ), ( cpp_lit_unconst(T2) -> B2 = yes ; B2 = no ), B1 \== B2, !, B2 == yes.   % ... a literal for a pointer to what is not const loses, whatever the other arguments (clang's IsIllFormedConversion; 1.6.256)
cpp_list_wins(c(W1, _)-R1, c(W2, _)-R2) :- cpp_list_cmps(R1, R2, Cs), \+ memberchk(worse, Cs), ( memberchk(better, Cs) -> true ; atom(W1) -> compound(W2) ; compound(W2), cpp_tie_fn(W1, H10), cpp_tie_fn(W2, H20), length(R1, N), cpp_tie_cut(N, H10, H1), cpp_tie_cut(N, H20, H2), cpp_fn_beats(H1, H2) ).
%% ... by the parameters that the call has arguments for ([temp.func.order]/5; 1.6.272): `f(a)' over `f(T (&)[N])' and `f(T, int = 0)'
cpp_tie_cut(N, h(A, TPs, F, B, C), h(A, TPs, F1, B, C)) :- F = function(L, S, R, M, Ps, V, Bd), length(P1, N), append(P1, [_|_], Ps), !, F1 = function(L, S, R, M, P1, V, Bd).
cpp_tie_cut(_, H, H).
cpp_lit_unconst(T0) :- T0 \== none, cpp_type_or_self(T0, T1), ccl_unref(T1, T2), catch(ccl_resolve_type(T2, ptr(_, P)), _, fail), \+ cpp_type_const(P).
%% ... each candidate's parameters written once (1.6.283): every pair asked both again, and 64 overloads called 64 times asked them 258,048 times, more than half of the build
cpp_lists_once([], _, []) :- !.
cpp_lists_once([C], [], [C]) :- !.
cpp_lists_once([C|Cs], Seen, Ds) :- findall(K, ( member(P, C), arg(1, P, T), cpp_param_core(T, K) ), Ks), cpp_params_key(C, K1), ( \+ \+ memberchk(s(Ks), Seen) -> Ds = Ds1 ; \+ \+ memberchk(k(K1), Seen) -> Ds = Ds1 ; Ds = [C|Ds1] ), cpp_lists_once(Cs, [s(Ks), k(K1)|Seen], Ds1).
cpp_listed_temp(Ctx, N, C, Vs, E) :- ( Vs = [init(_)] -> cpp_no_own_copy(C, cpp_expr(Ctx, braced_temp(call(id(N), Vs)), E)) ; cpp_expr(Ctx, braced_temp(call(id(N), Vs)), E) ).
cpp_lists_call(none, F, As, _) :- cpp_refuse_nofn(F, As).
cpp_lists_call(tie(Ts), F, As, E) :- ( Ts = [c(plain, Ps), c(H, _)], H \== plain -> cpp_set_call(tie(F-Ps, F-H), As, E) ; member(c(H0, _), Ts), compound(H0) -> cpp_lists_tie_notes(F, Ts, As, Ns), cpp_tied_word(fn([F]), As, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W) ; findall(P, member(c(_, P), Ts), Pss), cpp_refuse_tied(fn([F]), these(Pss), As) ).
cpp_lists_call(best(c(W, Ps)), F, As, E) :- cpp_ell_list_check(Ps, As, function), ( W == plain -> cpp_fn_defined(F, As, Ps, D), cpp_free_call(F, Ps, D, As, E) ; cpp_tmpl_call(F, As, E) ).
%% ... an lvalue in braces of the type that an rvalue reference names, which binds not ([dcl.init.list]/3.9; 1.6.250): `f({i})' over `f(int &&)' and `f(S)' is the second's
cpp_list_lvalue_of(I, X) :- nonvar(I), I \= init(_), cpp_arg_lvalue(I), cpp_arg_type(I, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, R1), ccl_resolve_type(X, R2), cpp_strip_quals(R1, _, B1), cpp_strip_quals(R2, _, B2), ( cpp_same_type(B1, B2) -> true ; cpp_class_of_type(B1, C1), cpp_class_of_type(B2, C2), cpp_derives(C1, C2) ), !.
%% ... the notes of a tie of several templates, each with what it deduced, in clang's order (1.6.252)
cpp_lists_tie_notes(F, Ts, As, Ns) :- findall((R-L)-N, ( member(c(H, Ps), Ts), ( H == plain -> once(( cpp_params_key(Ps, K), cpp_fn_cand(F, L, X, _), cpp_params_key(X, K) )), N = n(fn(F, L), ['candidate function']) ; H = h(_, _, function(L, _, _, _, _, _, _), _, _), cpp_tmpl_with(H, BS), N = n(fn(F, L), ['candidate function [with ', BS, ']']) ), cpp_tied_ranks(Ps, As, R) ), Ks0),
    keysort(Ks0, Ks), findall(N, member(_-N, Ks), Ns).
cpp_list_vector([], _, []) :- !.
cpp_list_vector([A|As], [], [r(none, A, ell)|Rs]) :- !, cpp_list_vector(As, [], Rs).   % ... an ellipsis's
cpp_list_vector([A|As], [P0|Ps], [r(T1, A, K)|Rs]) :- cpp_list_param(P0, P, T), ( nonvar(A), A = init(Is) -> once(cpp_list_rank(T, Is, K0)), ( K0 = elem(T1, K) -> true ; T1 = T, K = K0 ) ; T1 = T, ( ( cpp_cand_misfits([A], [P]) ; cpp_list_const_arg(T, A) ) -> K = bad ; K = plain ) ), cpp_list_vector(As, Ps, Rs).
%% ... a member's parameter in its own class's words (1.6.257): `f(b)' over `int f(List<char>)' and `int f(List<value_type>)' found no member since 1.6.252
cpp_list_param(P, param(T, none), T) :- ccl_global('$cpp_caller', caller(_), none), cpp_param_type_of(P, T0), catch(cpp_type(T0, T), _, fail), !.
cpp_list_param(P, P, T) :- cpp_param_type_of(P, T).
%% ... a const object, or its xvalue, for a reference to what is not const ([dcl.init.ref]/4; 1.6.256): `f(std::move(x))' of a const x over `f(M &&)' and `f(const M &)' moved from it
cpp_list_const_arg(T0, A) :- cpp_type_or_self(T0, T), ( T = ref(_, X) ; T = rref(_, X) ), \+ cpp_list_const(X), \+ cpp_set_unrelated(X, A), ( catch(cpp_const_xvalue(A, _), _, fail) -> true ; ( A = ccast(_, T3, _) ; A = cast(T3, _) ), catch(ccl_resolve_type(T3, rref(_, arr(_, E3))), _, fail), cpp_list_const(E3) -> true ; cpp_arg_lvalue(A), catch(cpp_arg_type(A, T1), _, fail), T1 \== unknown, ccl_unref(T1, T2), cpp_top_const(T2) ), !.
%% ... of a class that the argument's type is not: a value is made of the constant (1.6.271), `b(ci)' over `b(const S &)' and `b(S &&)'
cpp_set_unrelated(X, A) :- cpp_set_class(X, _), catch(cpp_arg_type(A, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), \+ cpp_set_class(T, _).
cpp_list_cmps([], [], []).
cpp_list_cmps([R|Rs], [Q|Qs], [C|Cs]) :- ( cpp_list_cmp(R, Q, C) -> true ; throw(cpp_list_unranked) ), cpp_list_cmps(Rs, Qs, Cs).
cpp_list_cmp(r(_, _, K), r(_, _, K1), C) :- ( K == ell ; K1 == ell ), !, ( K == K1 -> C = same ; K == ell -> C = worse ; C = better ).
cpp_list_cmp(r(P, A, plain), r(Q, _, _), C) :- !, cpp_set_cmp(P, Q, A, C).
cpp_list_cmp(r(P, _, 4), r(Q, _, 4), C) :- !, cpp_list_refs(P, Q, C).
cpp_list_cmp(r(_, _, 4), _, worse) :- !.
cpp_list_cmp(_, r(_, _, 4), better) :- !.
cpp_list_cmp(r(P, _, item(X)), r(Q, _, item(_)), C) :- !, cpp_set_cmp(P, Q, X, C).
cpp_list_cmp(r(P, _, _), r(Q, _, _), C) :- cpp_list_refs(P, Q, C).
cpp_list_refs(P, Q, C) :- ( cpp_core_kind(P, WP, KP), cpp_core_kind(Q, WQ, KQ), KP == KQ -> ( WP == rv, WQ == cr -> C = better ; WP == cr, WQ == rv -> C = worse ; C = same ) ; C = same ).
%% what a reference to const names, an array of const elements and a const pointer among them (1.6.252): `from({".#", "#."})' over `const char *const (&rows)[N]' was refused, a valid program
cpp_list_const(X) :- cpp_type_const(X), !.
cpp_list_const(X) :- catch(ccl_resolve_type(X, R), _, fail), ( R = arr(_, E) -> cpp_list_const(E) ; R = ptr(Q, _), memberchk(const, Q) ), !.
%% a list's rank for a parameter: 1 the identity, item(X) its one item's, 4 a user's conversion, bad none
cpp_list_rank(PT, Is, bad) :- is_list(Is), Is = [item([field(_)|_], _)|_], ccl_unref(PT, T), catch(cpp_class_of_type(T, C), _, fail), atom(C), \+ cpp_lib_class(C), cpp_not_aggregate(C), !.   % a designated list makes an aggregate alone (1.6.284)
cpp_list_rank(T0, Is, K) :- cpp_type_or_self(T0, T1), catch(once(ccl_resolve_type(T1, R1)), _, fail), ( R1 = ref(_, X), \+ cpp_list_const(X) -> K = bad ; R1 = rref(_, X), Is = [item(_, I)], cpp_list_lvalue_of(I, X) -> K = bad ; ccl_unref(T1, T), catch(once(ccl_resolve_type(T, R)), _, fail), cpp_list_rank_(R, T, Is, K) ).
cpp_list_rank_(_, T, [item(D, X)], K) :- ( D == [] ; D == none ), X \= init(_), cpp_rec_tag(T, C), !, ( catch(( cpp_arg_type(X, XT), ccl_unref(XT, XT1), cpp_rec_tag(XT1, E) ), _, fail), ( E == C -> true ; cpp_derives(E, C) ) -> K = item(X) ; cpp_list_class(T, [X], K) ).
cpp_list_rank_(_, T, Is, K) :- cpp_rec_tag(T, _), !, \+ ( member(item(D, X), Is), ( D \== [], D \== none ; X = init(_) ) ), findall(X, member(item(_, X), Is), Xs), cpp_list_class(T, Xs, K).
cpp_list_rank_(arr(N, E), _, Is, K) :- !, length(Is, M), ( catch(ccl_const_eval(N, NV), _, fail), integer(NV), M > NV -> K = bad ; Is == [] -> K = 1 ; maplist(cpp_list_elem(E), Is, Ks), ( memberchk(bad, Ks) -> K = bad ; Ks = [K1|_], \+ ( member(K2, Ks), \+ cpp_list_elem_like(K1, K2) ), K = elem(E, K1) ) ).   % an array's, by its items' (/6), of one type
cpp_list_rank_(fn(R, Ps, V), T, Is, K) :- !, cpp_list_rank_(ptr([], fn(R, Ps, V)), ptr([], T), Is, K).   % (a parameter of a function's type is its pointer, 1.6.271)
cpp_list_rank_(R, T, Is, K) :- ( ccl_is_arith(R) ; R = ptr(_, _) ; cpp_enum_place(R, _) ; ccl_nullptr_type(R) ), ( Is == [] -> K = 1 ; Is = [item(D, X)] -> ( D == [] ; D == none ), ( X = init(_) -> X = init([_|_]), K = bad ; cpp_cand_misfits([X], [param(T, none)]) -> K = bad ; K = item(X) ) ; K = bad ).
cpp_list_elem(E, I, K) :- once(cpp_list_rank(E, [I], K)).
cpp_list_elem_like(K1, K2) :- ( K1 == K2 -> true ; K1 = item(X), K2 = item(Y), cpp_arg_type(X, T), cpp_arg_type(Y, U), cpp_same_type(T, U) ), !.
%% ... a class's or a plain struct's: an aggregate's members, else its constructors, each item one that its parameter takes
cpp_list_class(T, [], bad) :- catch(cpp_default_ctor_fault(T, init([]), _), _, fail), !.   % (1.6.256)
cpp_list_class(T, Xs, 4) :- Xs = [_|_], cpp_class_of_type(T, C), atom(C), \+ cpp_lib_class(C), cpp_il_ctor(C, _), findall(item([], X), member(X, Xs), Is), catch(cpp_il_braced(C, Is, _), _, fail), !.   % one that the class's initializer_list constructor takes (1.6.283; [over.ics.list]/7): `f({2})' of an `L(std::initializer_list<int>)' was `cannot convert initializer list argument to 'L''
cpp_list_class(T, Xs, K) :- cpp_class_of_type(T, C), !, atom(C), \+ cpp_lib_class(C),
    (   cpp_aggregate_class(C) -> cpp_class(C, cls(Base, Data, _, _, _, _)), ( Xs == [] -> K = 4 ; ccl_initialized_members(Data, Data1), ( Base == none -> Ds = Data1 ; Ds = [member(base([], [typedef(Base)]), '$base', none)|Data1] ), cpp_list_members(Ds, Xs, K) )
    ;   Xs == [] -> ( cpp_ctor_none(copy, C, []) -> K = bad ; K = 4 )
    ;   findall(item([], X), member(X, Xs), Is), ( cpp_ctor_none(call, C, Xs) -> K = bad ; cpp_list_ctors_gone(C, Xs) -> K = bad ; catch(cpp_explicit_ctor_of(none, C, Is, _, _), _, fail) -> K = bad ; K = 4 ) ).
cpp_list_class(T, Xs, K) :- cpp_plain_aggregate(T), ccl_members_of(T, Ms0), ccl_initialized_members(Ms0, Ms), cpp_list_members(Ms, Xs, K).   % (an unnamed bit-field is no element)
%% ... one with constructor templates, of which none holds and no constructor fits (1.6.250): `K({1, 2})' over `template <class T> K(T *)' and `K(unsigned)' was made of K's own move
cpp_list_ctors_gone(C, Xs) :- findall(X, ( catch('$cpp_mt'(C, ctor, TPs, Mem), _, fail), X = TPs-Mem ), Mts), Mts \== [], length(Xs, N), \+ cpp_ctor_arg_own(C, Xs), cpp_class(C, cls(_, _, Ms, _, _, _)),
    \+ ( member(ctor(_, Qs, Ps, _, _), Ms), cpp_ctor_takes(Qs, Ps, N), \+ cpp_as_callee(C, cpp_cand_misfits(Xs, Ps)) ), cpp_ctor_holding(Mts, C, Xs, []).
cpp_list_members(_, [], 4) :- !.
cpp_list_members([], _, bad) :- !.
cpp_list_members([M|Ms], [X|Xs], K) :- M = member(T, _, _), \+ catch(ccl_resolve_type(T, arr(_, _)), _, fail), \+ ( cpp_rec_tag(T, C), \+ ( catch(cpp_class_of_type_of(X, D), _, fail), D == C ; catch(cpp_uc_by(C, X, _), _, fail) ) ), ( cpp_cand_misfits([X], [param(T, none)]) -> K = bad ; cpp_list_members(Ms, Xs, K) ).
cpp_list_misfits(F, As) :- atom(F), \+ catch('$cpp_lib'(F), _, fail), \+ catch('$cpp_tmpl'(F, _, _), _, fail), findall(Ps, catch('$cpp_fn'(F, _, Ps, _, _), _, fail), Pss), Pss = [_|_], \+ ( member(Ps, Pss), \+ cpp_list_misfit(Ps, As, _, _) ).
%% ... an lvalue of the class in braces for an rvalue reference to it ([dcl.init.list]/3.9; 1.6.214): `k({a})' over `k(A &&)' bound a, with no word
cpp_list_misfit([P|_], [A|_], PT, A) :- nonvar(A), A = init([item([], X)]), cpp_param_type_of(P, PT), cpp_braced_lvalue(PT, X), !.
cpp_list_misfit([P|Ps], [A|As], T, A1) :- ( nonvar(A), A = init(Is), ( Is = [_, _|_] ; Is = [item([], X)], nonvar(X), X = init([_|_]) ), cpp_param_type_of(P, PT0), catch(cpp_type(PT0, PT), _, fail), catch(cpp_braced_scalar_type(PT), _, fail), \+ PT = ref(_, _), \+ PT = rref(_, _) -> T = PT, A1 = A ; cpp_list_misfit(Ps, As, T, A1) ).
%% ... and of the program's template that its arguments deduce not (1.6.196; [temp.deduct.call]): `t(3)' over `template <class T> void t(T *)' was
%% `not lowered yet: cannot_deduce('T')' at no line
%% ... and a member template of the program's class (1.6.214)
%% ... a call of the class's member templates that none of them takes: a member function's where one asks for an object, else a function's
cpp_mt_unfit(C, M) :- ( ( catch('$cpp_mt'(C, M, _, method(_, Qs, _, _, _, _, _)), _, fail) ; catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), member(method(_, Qs, _, M, _, _, _), Ms) ), \+ memberchk(static, Qs) -> cpp_refuse_prog(no_matching_member(M)) ; cpp_refuse_prog(no_matching_call(M)) ).
cpp_no_member_template(C, M) :- ( nb_getval('$cpp_in_lib', no), atom(C), catch('$cpp_mt'(C, M, _, _), _, fail), \+ cpp_lib_class(C) -> cpp_refuse_prog(no_matching_member(M)) ; cpp_refuse(0, no_member_template(M)) ).
cpp_prog_unmatched(F, no_matching_template(_)) :- nb_getval('$cpp_in_lib', no), atom(F), cpp_lib_origin(F, no).   % a template of the program that the written arguments fit not (1.6.214)
cpp_prog_undeduced(F, W) :- ( W = cannot_deduce(_) ; W = deduction_failed(_) ; W = no_matching_template(_) ), atom(F), \+ catch('$cpp_lib'(F), _, fail).
%% ... and one whose own declaration names a member type that the argument's type has not (1.6.214; [temp.deduct.general]/8): the candidate is none, `no matching
%% function for call to 'f'', where `typename T::type f(T)' over a class with no type was `not lowered yet: no_member_type('N',type)'
cpp_prog_undeduced(F, W) :- ( W = no_member_type(_, M) ; W = no_type_in_class(M, _) ; W = no_members_in(_, M) ; W = no_member(_, M) ), atom(M), atom(F), \+ catch('$cpp_lib'(F), _, fail), findall(I, catch('$cpp_tmpl'(F, _, I), _, fail), [I0]), cpp_fn_item(I0, function(_, _, R, _, Ps, _, _)), catch('$cpp_tmpl'(F, TPs, _), _, fail),
    once(( ck_sub_term(X, s(R, Ps, TPs)), nonvar(X), X = scoped(_, M1), M1 == M )), nb_setval('$cpp_sfail', sf(TPs, W)).
%% A CALL WHOSE RESULT IS AN OBJECT OF A CLASS WHOSE DESTRUCTOR IS NOT THERE (1.6.56; [class.dtor]/15, [class.temporary]/1):
%% clang++ binds a call's class prvalue to a temporary that its destructor ends, wherever the result goes -- thrown away,
%% an argument, a member's object, a return of it --, and says `attempt to use a deleted function' at the call. `f();' of
%% `X f();' with `~X() = delete' built. Asked where a statement is walked ('$cpp_temps' a list): an unevaluated operand,
%% `decltype(f())', makes no temporary ([dcl.type.decltype]/2). The program's code alone, as 1.6.55's objects
cpp_result_dtor_check(E) :-
    (   nb_getval('$cpp_in_lib', no), ccl_global('$cpp_temps', Ts, none), is_list(Ts), E = call(id(Fn), _), atom(Fn),
        catch(ccl_declared(Fn, fn(R, _, _)), _, fail), nonvar(R), R \= ref(_, _), R \= rref(_, _), cpp_object_class(R, _, object, Cls), cpp_object_dtor_gone(Cls)
    ->  cpp_refuse_prog(deleted_use)
    ;   true ).
%% ... and one whose result's class is not complete (1.6.214; [expr.call]/7), by the callee's name as the program writes it
cpp_result_inc_check(F, E) :- ( nb_getval('$cpp_in_lib', no), ccl_global('$cpp_temps', Ts, none), is_list(Ts), E = call(_, _), ( F = id(N) ; F = member(_, N) ; F = arrow(_, N) ; F = scoped(_, N) ), atom(N), \+ cpp_result_is_ref(E) -> cpp_inc_use(result(N), E, value) ; true ).
%% ... no reference, whose type wants not to be complete
cpp_result_is_ref(call(F, _)) :- catch(ccl_type_of(F, FT0), _, fail), ( FT0 = fn(R, _, _) ; catch(ccl_resolve_type(FT0, ptr(_, fn(R, _, _))), _, fail) ), catch(ccl_resolve_type(R, R1), _, fail), ( R1 = ref(_, _) ; R1 = rref(_, _) ), !.
%% a call of a callee's value: its type's parameters, its count, its temporaries -- the general road, and a callable local's (below)
cpp_call_value(Ctx, F, As, E) :- cpp_expr(Ctx, F, F1), ( nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), catch(cpp_callee_params(F1, PsW), _, fail), cpp_args_way_bad(PsW, As) -> cpp_refuse_stmt(base_way) ; true ), ( cpp_temp_call(F1, As, E0) -> E = E0 ; cpp_surrogate_call(F1, As, E0) -> E = E0 ; cpp_object_call_words(F1, As, W) -> cpp_refuse_prog(W) ; ( cpp_object_unfit(F1, As, C) -> true ; F1 = compound_lit(_, _), catch(cpp_class_of_type_of(F1, C), _, fail), cpp_closure_spelled(C, _) ) -> cpp_object_unfit_refuse(C) ; cpp_callee_count_wrong(F1, As, W) -> cpp_refuse_prog(W) ; cpp_ptr_lref_misfit(F1, As, W1) -> cpp_refuse_prog(W1) ; cpp_callee_list_bad(F1, As) -> cpp_refuse_stmt(fault(['no matching constructor for initialization'])) ; cpp_callee_params(F1, Ps), cpp_callee_mismatch(Ps, As) -> cpp_refuse(0, argument_mismatch) ; cpp_callee_params(F1, Ps), cpp_ref_args_(Ps, As, As1) -> E = call(F1, As1) ; E = call(F1, As) ).   % ... and A PLAIN STRUCT HANDED TO A SCALAR PARAMETER through a function pointer or reference is refused (0.127), the detection's answer; AN OBJECT WHOSE operator() NOTHING FITS too (0.221, cpp_object_unfit/3)
%% A CALL THAT NO OVERLOAD OF THE NAME FITS BY THE COUNT OF ITS ARGUMENTS, OR BY AN INTEGER AND A POINTER, IS REFUSED in the
%% program's code (0.302; [over.match.viable]/2-3, [conv.ptr]/1, clang++'s "no matching function for call to"): the name has
%% functions noted, no local object of the name stands in for them (cpp_fn_best/4 found none that fit), and each candidate
%% that is not hidden takes another count, or has a parameter that is a pointer for an integer argument that is no null
%% pointer constant, or an integer (no bool) for a pointer, an array or a function (cpp_int_ptr_misfit/2). `f(1, 2, 3)' of `int
%% f(int, int)' went on as C takes a call, its third argument a variadic tail, and `g(5)' of `int g(char *)' passed the pointer
%% 5 -- the C beside it refuses both (ir_arg_count/4, ir_int_ptr_check/4). ANOTHER MISFIT GOES ON TO THE ROAD AFTER IT, which
%% converts a generic lambda to a function pointer (`genericfp.cpp') and refuses a struct for a scalar in its own words, `no
%% conversion from'; a library body's call goes on as it went. THE DESUGARING'S OWN CALL OF AN ALLOCATION OR A DEALLOCATION
%% FUNCTION BY ITS SYMBOL is no program's call (1.6.31; cpp_alloc_sym/3): a delete-expression of a type of new-extended
%% alignment hands its alignment as the integer that it is, and since 1.6.28 asked its test after the best overload's
%% choice, `delete[] w' over the program's `operator delete[](void *, std::size_t, std::align_val_t)' was `no matching
%% function for call to '_ZdaPvmSt11align_val_t'' (`alignnew.cpp', found by 1.6.28's nets). That the name has a function is asked
%% once (1.6.196): the rule was asked again for each overload of the name where one of them fits, 20 overloads each called
%% once 4,200 pairs of a parameter and an argument, the cube of their number
cpp_no_overload_fits(F, As) :- nb_getval('$cpp_in_lib', no), atom(F), \+ cpp_local(F), \+ cpp_alloc_sym(_, _, F), once(catch('$cpp_fn'(F, _, _, _, _), _, fail)), length(As, N),
    cpp_callee_rule(F, \+ ( catch('$cpp_fn'(F, _, Ps, _, O), _, fail), \+ cpp_fn_hidden(F, O, As), cpp_fn_arity_fits(Ps, O, N), \+ cpp_int_ptr_misfit(Ps, As), \+ cpp_two_conv_misfit(Ps, As), \+ ( \+ cpp_ctext_name(F), catch(cpp_cand_bad(Ps, As, 1, call, none, fn, _, _), _, fail) ) )), !.   % ... or one that the candidates' test tells (1.6.196): `rr(i)' of `rr(int &&)', `cref("x")' of a const class that no string makes, `rd(cd)' of a const object
%% ... OR A CLASS PARAMETER THAT ITS ARGUMENT FITS ONLY THROUGH TWO USER CONVERSIONS ([over.best.ics]/4; 1.6.114): `h(Tag{6})' over
%% `void h(Plain)' or `void h(const Plain &)', `Plain(int)' and `Tag::operator int()', is `no matching function for call to 'h'',
%% as clang++ refuses it (cpp_copy_init_misfit/2); it built through both conversions
%% ... a macro file's C text's function takes its arguments by C's rule, a void pointer for another and one that drops a
%% qualifier (1.6.64): `visit<show>(*v)' over a const variant hands the variant's address to the text's function, as C does
cpp_callee_rule(F, G) :- cpp_ctext_name(F), !, ( nb_current('$cpp_c_callee', C0) -> true ; C0 = no ), nb_setval('$cpp_c_callee', yes),
    ( catch(G, E, ( nb_setval('$cpp_c_callee', C0), throw(E) )) -> nb_setval('$cpp_c_callee', C0) ; nb_setval('$cpp_c_callee', C0), fail ).
cpp_callee_rule(_, G) :- call(G).
cpp_two_conv_misfit([P|Ps], [A|As]) :- ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), catch(( cpp_param_takes_class(PT0, C), cpp_copy_init_misfit(C, A) ), _, fail) -> true ; cpp_two_conv_misfit(Ps, As) ).
cpp_ctext_name(F) :- nb_current('$ccl_ctext_fns', Fs), memberchk(F, Fs), !.
%% A VOID ARGUMENT FITS NO PARAMETER (1.6.14; [expr.call]/7, [over.match.viable]/3): a call of a function by its name, an
%% overload or a template, whose argument is a void value is `no matching function for call to 'g'', clang++'s words, and a
%% call of a class's name `no matching conversion for functional-style cast from 'void' to 'M''; an overloaded member function
%% called so is `no matching member function for call to 'o''. A void value that an ellipsis takes is the lowering's (`cannot
%% pass expression of type 'void' to variadic function', ir_void_vararg/1), and so is one for a member that has no overload,
%% for a qualified name of one function and for a pointer to a function: `cannot initialize a parameter of type 'int' with an
%% rvalue of type 'void''
%% (ir_void_check/3). The void value is the desugared argument's, a call of a function whose declared result is void, a cast
%% to void, a comma or a conditional over one (ccl_type_of/2 over the desugaring's own names). Through 1.6.13 the call went
%% on, a template instantiated over void (`tk.void'), and LLVM's parser refused `void none'. A library body's call is a
%% substitution's, which the refusal takes out as any refusal does: the guard that kept the rule to the program's code was
%% taken out (1.6.14), since no build of the C++ pool, the library's 379 fixtures, told the rule from its absence
cpp_void_args(F, As) :- ( nth1(K, As, A), cpp_void_value(A), cpp_void_call_refusal(F, As, K, W) -> cpp_refuse_prog(W) ; true ).
%% ... a void value the desugaring trusts, raw or desugared: a call of a function of one declaration whose result is void (an
%% overloaded name's raw call is no such call: its type is its chosen overload's), a cast to void, a comma or a conditional
%% over one
cpp_void_value(call(id(F), _)) :- atom(F), \+ cpp_local(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), ccl_void_typed(R),
    \+ findall(x, catch('$cpp_fn'(F, _, _, _, _), _, fail), [_, _|_]), !.
cpp_void_value(call(F, _)) :- ( F = id(N) -> atom(N), cpp_local(N) ; F = member(_, _) ; F = arrow(_, _) ), catch(ccl_type_of(F, T0), _, fail), T0 \== unknown,   % ... A CALL THROUGH A LOCAL'S OR A MEMBER'S POINTER OR REFERENCE TO A FUNCTION (1.6.27): its type's result, where the lowering worded `g(fp())' as a parameter's initialization and clang++'s overloading takes no candidate
    ccl_unref(T0, T1), catch(ccl_resolve_type(T1, T2), _, fail), ( T2 = ptr(_, FT) -> true ; FT = T2 ), catch(ccl_resolve_type(FT, fn(R, _, _)), _, fail), ccl_void_typed(R), !.
cpp_void_value(cast(T, _)) :- ccl_void_typed(T), !.
cpp_void_value(ccast(_, T, _)) :- ccl_void_typed(T), !.
cpp_void_value(comma(_, X)) :- cpp_void_value(X), !.
cpp_void_value(cond(_, A, B)) :- cpp_void_value(A), cpp_void_value(B).
cpp_void_call_refusal(F, _, _, no_matching_call(N)) :- catch(cpp_fn_template_id(F, N, _), _, fail), !.   % `tk<int>(f())', `ns::t<int>(f())'
cpp_void_call_refusal(id(N), _, K, no_matching_call(N)) :- atom(N), \+ cpp_local(N), \+ catch(cpp_class_l(N, _), _, fail), cpp_names_function(N), \+ cpp_void_to_ellipsis(N, K), !.
cpp_void_call_refusal(scoped(P, N), _, K, no_matching_call(N)) :- atom(N), \+ catch(cpp_scope_class(P, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail),
    ( catch(cpp_ns_key(P, N, Key), _, fail) -> true ; Key = N ), cpp_names_overloads(Key), \+ cpp_void_to_ellipsis(Key, K), !.
cpp_void_call_refusal(scoped(P, N), As, K, W) :- nb_getval('$cpp_in_lib', no), atom(N), \+ catch(cpp_scope_class(P, _), _, fail),   % ... a namespace's object by its qualified name (1.6.72), as a file's
    ( catch(cpp_ns_key(P, N, Key), _, fail) -> true ; Key = N ), atom(Key), \+ cpp_names_function(Key), catch(ccl_declared(Key, _), _, fail), cpp_void_call_refusal(id(Key), As, K, W), !.
cpp_void_call_refusal(F, _, K, W) :- nb_getval('$cpp_in_lib', no), cpp_void_obj_callee(F),   % a local's or a file's object (1.6.71), a member of class type (1.6.72; cpp_void_obj_callee/1)   % ... AN OBJECT'S CALL, a closure's and a class's with operator(), a generic lambda's too (1.6.58): clang++'s `no matching function for call to object of type '(lambda at FILE:LINE:COLUMN)'', and at an ellipsis its `variadic method', where it was the parameter's words
    catch(ccl_type_of(F, T), _, fail), T \== unknown, catch(ccl_unref(T, TU), _, fail), catch(cpp_class_of_type(TU, C), _, fail), atom(C), \+ cpp_lib_class(C), cpp_has_member(C, operator('()')), !,
    (   cpp_class_method(C, operator('()'), _, _, Ps, V), ( V == true ; nonvar(V), V = q(WV, _), WV == true ), length(Ps, NP), NP < K -> W = void_vararg_method
    ;   ( cpp_closure_spelled(C, S) -> true ; dr_class_spelled(C, S0), ( TU = base(_, [X]), compound(X), ( X =.. [Tag, _, none] ; X = class(Tag, _, _, _) ), memberchk(Tag, [struct, class, union]) -> atomic_list_concat(Segs, '::', S0), ccl_last(Segs, S1), atomic_list_concat([Tag, ' ', S1], S) ; S = S0 ) ), W = no_matching_object_call(S) ).   % an elaborated type's tag before the name as the declaration wrote it, its scope not named (1.6.71, 1.6.72)
cpp_void_call_refusal(F, [_], _, W) :- cpp_void_called_type(F, T), !, ir_void_cast_word(functional, T, W).
cpp_void_call_refusal(F, _, K, void_vararg_method) :- ( F = member(X, M) -> T1 = T0 ; F = arrow(X, M), T1 = ptr(_, T0) ), atom(M),   % ... A MEMBER FUNCTION'S ELLIPSIS, of one that is not static (1.6.58): clang++'s `variadic method'; a static one's is the lowering's `variadic function'
    catch(ccl_type_of(X, T), _, fail), T \== unknown, catch(ccl_unref(T, TU), _, fail), catch(once(ccl_resolve_type(TU, T1)), _, fail), catch(cpp_class_of_type(T0, C), _, fail),
    findall(Q-Ps-V, cpp_class_method(C, M, Q, _, Ps, V), [Q1-Ps1-V1]), \+ memberchk(static, Q1), ( V1 == true ; nonvar(V1), V1 = q(WV, _), WV == true ), length(Ps1, NP), NP < K, !.
cpp_void_call_refusal(F, _, _, no_matching_member(M)) :- ( F = member(X, M) -> T1 = T0 ; F = arrow(X, M), T1 = ptr(_, T0) ), atom(M),
    catch(ccl_type_of(X, T), _, fail), T \== unknown, catch(ccl_unref(T, TU), _, fail), catch(once(ccl_resolve_type(TU, T1)), _, fail),
    catch(cpp_class_of_type(T0, C), _, fail), findall(Q, cpp_class_method(C, M, Q, _, _, _), Qs), Qs = [_, _|_], !.
%% the callee of an object's call: a local's or a file's object, and since 1.6.72 a member of class type through an object or a
%% pointer, `q.fo(g())' and `p->fo(g())' over a member `F fo' whose class has operator(), which took the parameter's words
cpp_void_obj_callee(id(N)) :- atom(N), ( cpp_local(N) -> true ; catch(ccl_declared(N, _), _, fail) ).
cpp_void_obj_callee(member(_, M)) :- atom(M).
cpp_void_obj_callee(arrow(_, M)) :- atom(M).
%% ... AND A VOID VALUE THAT INITIALIZES (1.6.14, [dcl.init.general]/16): a new value, `new int(f())', and a member by its
%% initializer, `T() : m(f())', in clang++'s words, `cannot initialize a new value of type 'int' with an rvalue of type
%% 'void'' and `a member subobject'; the desugaring makes each an assignment, whose words the lowering would give
cpp_void_init_check(K, T, A) :- ( nb_current('$cpp_line', L) -> true ; L = 0 ), cpp_void_init_check(K, T, A, L).
cpp_void_init_check(K, T, A, L) :- ( cpp_void_value(A) -> catch(ir_type_aka(T, B), _, B = T), cpp_refuse(L, void_value(K, B)) ; true ).   % a member's at its constructor's line
%% ... AND A CLASS OBJECT COPY-INITIALIZED FROM ONE ([dcl.init.general]/16.6.3, [over.match.copy]; 1.6.14): `M m = f();', a
%% default member initializer so written, an element or an aggregate's member from a braced item -- `no viable conversion
%% from 'void' to 'M'', clang++'s words, where the constructor road gave direct-initialization's, `no matching constructor
%% for initialization of 'M''. An initializer by parentheses, `ctor(As)', or by braces, `init(Items)', is no copy's
cpp_copy_init_void(I, T, Args, L) :- ( I \= ctor(_), I \= init(_), I \== none, Args = [A] -> cpp_void_init_check(conversion, T, A, L), cpp_copy_init_users(initializing, T, A, L) ; true ).
%% ... AND ONE THAT TAKES TWO USER CONVERSIONS ([over.best.ics]/4, [dcl.init.general]/16.6.3, [over.match.copy]; 1.6.113): a class
%% copy-initialized from a value of another class takes a converting constructor whose parameter the value fits by a standard
%% conversion, or the value's conversion function to the class, never a constructor that the value fits only through its own
%% conversion function: `Box<int> u = Tag{7};' over `Box(int)' and `Tag::operator int()', and `return Tag{3};' from a function
%% whose result is a Box, are clang++'s `no viable conversion from 'Tag' to 'Box<int>'' and `no viable conversion from returned
%% value of type 'Tag' to function return type 'Box''. Each built, the value converted twice. A class with a constructor
%% template, whose deduction takes the value as it is, is never asked
%% ... AND ONE THAT NO CONSTRUCTOR TAKES (1.6.214, cpp_class_arg_none/2): `K k = 1;' over `K(int, int)' was direct-initialization's `no matching
%% constructor for initialization of 'K''
cpp_copy_init_users(_, T, A, _) :- cpp_via_derived(T, A, _), !.
cpp_copy_init_users(K, T, A, L) :- nb_getval('$cpp_in_lib', no), memberchk(K, [initializing, returning]), cpp_class_of_type(T, C), cpp_del_conv(T, A, W, Ns), !, C = C, cpp_refuse(L, with_notes(W, Ns)).   % a deleted constructor's conversion, `S h = 3;', and a return's value (1.6.214)
cpp_copy_init_users(K, T, A, L) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(T, C), cpp_copy_init_none(T, C, A), !,
    ( cpp_arg_words(A, AS) -> true ; ( cpp_string_literal(A, AT) -> true ; cpp_arg_type(A, AT0), ccl_unref(AT0, AT) ), ir_type_aka(AT, AS) ), ir_type_aka(T, CS), cpp_ctor_notes(copy, C, [A], Ns), cpp_noted(cpp_no_conversion(K, AS, CS), Ns, W), cpp_refuse(L, W).
cpp_copy_init_users(_, _, _, _).
%% ... the constructor that a value of another type chooses, one declared deleted and not explicit ([over.best.ics]/4, [dcl.fct.def.delete]/2; 1.6.214): by value its words with the conversion's two
%% types, for a reference clang++'s `attempt to use a deleted function'. It was `no matching function for call to 'f'' at an argument and `no viable conversion from returned value' at a return
cpp_del_conv(T0, A, W, [N]) :- nb_getval('$cpp_in_lib', no), ( T0 = ref(_, T) -> cpp_type_const(T) ; T0 = rref(_, T) -> true ; T = T0 ), cpp_class_of_type(T, C), \+ cpp_lib_class(C), catch('$cpp_mem_del'(C, '$ctor', Qs, [P], _), _, fail), \+ ( is_list(Qs), memberchk(explicit, Qs) ),
    \+ A = init(_), \+ cpp_class_of_type_of(A, C), cpp_args_fit([P], [A]), cpp_copy_init_none(T, C, A), cpp_arg_words(A, AS), '$cpp_del_line'(C, '$ctor', [P1], L), P1 =@= P, !, cpp_class_bare(C, S), N = n(in(C, L), ['\'', S, '\' has been explicitly marked deleted here']),
    ( T0 == T -> ir_type_aka(T, CS), W = fault(['conversion function from \'', AS, '\' to \'', CS, '\' invokes a deleted function']) ; W = deleted_use ).
%% ... and a cast of one value that chooses it, `(N) 1.5', `N(1.5)' and `static_cast<N>(1.5)' (1.6.214): the constructor's note with a template's arguments, then the class's copy and move, which could take the value too
cpp_del_cast_word(K, C, X, with_notes(fault([KS, ' from \'', AS, '\' to \'', CS, '\' uses deleted function']), [n(in(C, L), [T])|Ns])) :- atom(C), \+ cpp_lib_class(C), nonvar(X), X \= init(_), \+ cpp_class_of_type_of(X, C),
    (   '$cpp_mem_del'(C, '$ctor', _, [_], _) -> catch(( cpp_deleted_ctor_check(C, [X]), fail ), error(not_lowered(deleted_call(ctor, _, _)), _), true), '$cpp_mem_del'(C, '$ctor', _, [P], _), cpp_args_fit([P], [X]), '$cpp_del_line'(C, '$ctor', [P1], L), P1 =@= P, T = 'candidate constructor has been explicitly deleted'
    ;   '$cpp_mt'(C, ctor, TPs, M), M = ctor(L, _, _, _, B0), nonvar(B0), B0 = '$deleted'(_), \+ ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, _, Ps, _, _), Ms), cpp_arity_fits(Ps, 1), cpp_args_fit(Ps, [X]) ), cpp_ctor_holding([TPs-M], C, [X], [h(_, _, _, B, _)|_]),
        cpp_del_binds(TPs, B, _, BS), atomic_list_concat(['candidate constructor [with ', BS, '] has been explicitly deleted'], T) ), !,
    dr_cast_spelled(K, KS), cpp_arg_words(X, AS), dr_class_spelled(C, CS), ( catch(cpp_ctor_cands(C, Cds), _, fail) -> true ; Cds = [] ), findall(n(Pl, [W]), ( member(cand(Pl, W, [P2], _, _), Cds), cpp_param_type_of(P2, T2), ccl_unref(T2, T3), T3 \== T2, cpp_class_of_type(T3, C3), C3 == C ), Ns).
%% ... of a call: the one function whose arguments fit so, its parameter's note under a value's
cpp_refuse_del_conv(Cs, As) :- nb_getval('$cpp_in_lib', no), length(As, N), findall(Pl-Ps, ( member(cand(Pl, _, Ps, _, _), Cs), cpp_arity_fits(Ps, N), cpp_del_conv_fits(Ps, As) ), [Pl1-Ps1]), nth1(I, As, A), nth1(I, Ps1, P), cpp_param_type_of(P, T0), catch(cpp_type(T0, T), _, fail), catch(cpp_del_conv(T, A, W, Ns), _, fail), !,
    ( W == deleted_use -> Ns1 = Ns ; arg(2, P, PN), cpp_param_note(PN, Ws), append(Ns, [n(Pl1, Ws)], Ns1) ), cpp_refuse_prog(with_notes(W, Ns1)).
cpp_refuse_del_conv(_, _).
cpp_del_conv_fits([], _) :- !.
cpp_del_conv_fits(_, []) :- !.
cpp_del_conv_fits([P|Ps], [A|As]) :- ( cpp_args_fit([P], [A]) -> true ; cpp_param_type_of(P, T0), catch(cpp_type(T0, T), _, fail), catch(cpp_del_conv(T, A, _, _), _, fail) ), !, cpp_del_conv_fits(Ps, As).
cpp_copy_init_none(T, C, A) :- ( cpp_copy_init_misfit(C, A) -> true ; cpp_explicit_alone(C, A) -> true ; cpp_class_arg_none(T, A) ), !.
%% ... AND ONE THAT THE VALUE'S CONVERSION FUNCTION MAKES ([over.match.copy]/1.2; 1.6.113): where no converting constructor takes the
%% value by a standard conversion, the value's conversion function to the class is the candidate, its result the object, elided:
%% `Plain v = Conv{};' over `Plain(int)' and `Conv::operator Plain()' took the constructor, and the lowering refused `no conversion
%% from 'Conv' to 'int''
%% ... A CONVERSION FUNCTION TO A CLASS DERIVED FROM THE ONE ASKED ([over.match.copy]/1.2, [over.match.ref]/1; 1.6.296): `P s = R();' over `operator D() const' of `struct D : P' was `no viable conversion', valid C++.
%% The value is converted first, and the class is made of the derived object as of any
cpp_via_derived(T0, A, A1) :- nb_getval('$cpp_in_lib', no), nonvar(A), A \= init(_), ccl_unref(T0, T), catch(cpp_class_of_type(T, C), _, fail), \+ cpp_lib_class(C), catch(cpp_class_of_type_of(A, D), _, fail), D \== C, \+ cpp_lib_class(D), \+ cpp_derives(D, C), cpp_converts_out(D), cpp_ics_arg(A, V),
    cpp_ics_value(b([], class(C)), T, V, user, val, user(cv(_, CT, _, _), std(c(3, base(_, C)), _, _))), catch(cpp_conv_to(implicit, A, CT, A1), _, fail), A1 \== A, !.
cpp_copy_init_conv(I, T, _, [A], [A1]) :- ( I = init(_) -> I = init([item([], X)]), X \= init(_) ; true ), cpp_via_derived(T, A, A1), !.
cpp_copy_init_conv(I, T, C, [A], [A1]) :- I \= ctor(_), I \= init(_), I \== none, cpp_class_of_type_of(A, D), D \== C, \+ cpp_derives(D, C),
    \+ cpp_ctor_takes_class(C, D), cpp_conv_by_any(D, T), catch(cpp_conv_to(A, T, A1), _, fail), A1 \== A, !.
cpp_copy_init_conv(I, T, C, [A], [A1]) :- ( I = ctor([_]) -> true ; I = init([item([], _)]) ), cpp_class_of_type_of(A, D), D \== C, \+ cpp_derives(D, C), \+ cpp_ctor_takes_class(C, D),   % ... and a DIRECT-initialization where no
    cpp_no_ctor_converts(C, A, D), cpp_conv_by_any_(explicit, D, T), catch(cpp_conv_to(explicit, A, T, A1), _, fail), A1 \== A, !.   % converting constructor takes the value at all, its copy constructor's argument ([dcl.init]/17.6.2): `Plain p(Conv{});', `new Plain(Conv{})'
cpp_copy_init_conv(_, _, _, As, As).
%% ... a conversion function template's too (1.6.214; [temp.deduct.conv]): `A<double> y = x;' over `template <class U> operator A<U>() const' of an A<int> with a default member
%% initializer was `no viable conversion from 'A<int>' to 'A<double>''
%% ... and an EXPLICIT one's where the object is DIRECTLY initialized ([over.match.copy]/1.2: the copy constructor's reference takes explicit conversion functions too): `W<long>
%% l(w);' and `W<long> l{w};' over `template <class U> explicit operator W<U>() const' were `no matching constructor', and `P p(c);' over `explicit operator P() const'
cpp_conv_by_any(D, T) :- cpp_conv_by_any_(implicit, D, T).
cpp_conv_by_any_(How, D, T) :- ( catch(( ccl_resolve_type(T, RT0), cpp_conv_member(How, D, RT0, _, _) ), _, fail) -> true ; nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(D), catch(ccl_resolve_type(T, RT), _, fail), cpp_conv_template(How, D, RT, _) ), !.
%% ... a scalar that only an explicit constructor of the program's class takes (1.6.196; [class.conv.ctor]/2): `A a = 5;' over `explicit A(int)' was made by it
cpp_explicit_alone(C, A) :- \+ cpp_lib_class(C), A \== nullptr, A \= init(_), \+ '$cpp_mt'(C, ctor, _, _), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), catch(ccl_resolve_type(AT, R), _, fail), ( ccl_is_arith(R) -> true ; R = ptr(_, _) ),
    cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, _, _), Ms), cpp_is_explicit(C, Qs), cpp_arity_fits(Ps, 1), Ps \== [], !, \+ catch(cpp_converting_ctor(C, A), _, fail).
%% A VALUE OF A CLASS FOR WHAT IS NO CLASS THAT CONSTRUCTS, a scalar or a plain struct (1.6.214): by its conversion function, an explicit one's too where K is direct,
%% or clang++'s `no viable conversion from 'S' to 'long'' with a note a function
cpp_value_from(K, T, X, X1) :- nb_getval('$cpp_in_lib', no), cpp_value_other(T, X, AT), !,
    ( K == direct -> How = explicit ; How = implicit ),
    (   catch(cpp_conv_to(How, X, T, X1), _, fail), X1 \== X -> true
    ;   ir_type_aka(AT, AS), ir_type_aka(T, TS), ( catch(ir_conv_notes_of(X, AT, T, Ns0), _, fail) -> true ; Ns0 = [] ), findall(N, ( member(N, Ns0), \+ ( K == direct, N = n(_, ['explicit conversion function is not a candidate']) ) ), Ns),
        cpp_noted(cpp_no_conversion(initializing, AS, TS), Ns, W), cpp_refuse_stmt(W) ).
cpp_value_from(_, _, X, X).
cpp_value_other(T, X, AT) :- cpp_arg_type(X, AT0), AT0 \== unknown, ccl_unref(AT0, AT), cpp_rec_tag(AT, D), \+ cpp_lib_class(D), \+ cpp_closure_class(D), catch(ccl_resolve_type(T, RT), _, fail),
    ( cpp_rec_tag(RT, C) -> C \== D, \+ cpp_has_ctors(C), \+ cpp_lib_class(C), \+ cpp_derives(D, C), \+ '$cpp_mt'(C, ctor, _, _) ; ( ccl_is_arith(RT) -> true ; RT = ptr(_, _) -> true ; cpp_enum_place(RT, _) -> true ; RT = memptr(_, _, _) ) ), !.
%% no constructor of the class takes the value: none by a converting constructor's test, or, in the program's classes, none whose
%% parameter the value's class converts to (1.6.196): `A a(c);', `A a{c};', `new A(c)', `A(c)' and `static_cast<A>(c)' over `A(int)'
%% and `Cv::operator A()' take the conversion's object, as `A a = c;' does -- the test by the arguments' fit took A(int), and the
%% lowering said `no conversion from 'Cv' to 'int''
cpp_no_ctor_converts(C, A, _) :- \+ cpp_converting_ctor(C, A), !.
cpp_no_ctor_converts(C, _, D) :- nb_getval('$cpp_in_lib', no), \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), \+ catch('$cpp_mt'(D, operator(conv(_)), _, _), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)),
    \+ ( member(ctor(_, _, Ps, _, _), Ms), cpp_arity_fits(Ps, 1), \+ cpp_own_class_param(C, Ps), Ps = [P|_], cpp_param_type_of(P, PT0),
         catch(cpp_in_class(C, cpp_param_ref(PT0, PT1)), _, fail), ccl_unref(PT1, PT), catch(cpp_conv_result(D, PT, _), _, fail) ).
cpp_copy_init_misfit(C, A) :- cpp_ics_ctor_makes(C, A, R), !, R == no, cpp_class_of_type_of(A, _).   % (1.6.295)
cpp_copy_init_misfit(C, A) :- cpp_class_of_type_of(A, D), D \== C, \+ cpp_derives(D, C), \+ '$cpp_mt'(C, ctor, _, _),
    \+ catch(cpp_conv_result(D, base([], [typedef(C)]), _), _, fail), \+ cpp_ctor_takes_class(C, D), cpp_converting_ctor(C, A).
cpp_ctor_takes_class(C, D) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(ctor(_, Qs, Ps, _, _), Ms), \+ cpp_is_explicit(C, Qs), cpp_arity_fits(Ps, 1),
    Ps = [P|_], ( P = param(PT0, _) ; P = param(PT0, _, _) ), catch(cpp_in_class(C, cpp_param_ref(PT0, PT1)), _, fail), ccl_unref(PT1, PT2),
    cpp_class_of_type(PT2, E), ( E == D ; cpp_derives(D, E) ), !.
%% ... A TYPE'S NAME CALLED WITH ONE VOID VALUE IS A FUNCTIONAL CAST ([expr.type.conv]/2), whatever the type: a class, a plain
%% struct or union (a tag, which the call made C's compound literal of, `cannot initialize a member subobject'), an enumeration,
%% a class template's instance (`TT<int>(f())', where the template's arguments made it an overload set's call)
cpp_void_called_type(id(N), base([], [typedef(N)])) :- atom(N), \+ cpp_local(N), cpp_void_type_name(N), !.
cpp_void_called_type(scoped(P, N), base([], [typedef(C)])) :- atom(N), ( catch(cpp_ns_key(P, N, C), _, fail) -> true ; C = N ), cpp_void_type_name(C), !.
cpp_void_called_type(F, T) :- ( F = tmpl(X, _) ; F = scoped(_, tmpl(X, _)) ), atom(X), \+ catch(cpp_fn_template_id(F, _, _), _, fail),
    catch(cpp_type(base([], [typedef(F)]), T), _, fail), catch(cpp_class_of_type(T, _), _, fail), !.
cpp_void_type_name(N) :- ( catch(cpp_class_l(N, _), _, fail) -> true ; catch(ccl_tag(N, _), _, fail) ).
cpp_names_function(N) :- ( catch('$cpp_fn'(N, _, _, _, _), _, fail) -> true ; catch(cpp_template(N, _, _), _, fail) -> true ; catch(ccl_declared(N, fn(_, _, _)), _, fail) ).
%% ... A QUALIFIED NAME IS NO UNQUALIFIED ONE ([basic.lookup.argdep]/1: no argument's namespace adds to it): clang++ resolves
%% its call by overloading only where it names two functions or a template, `ns::k(f())' `no matching function for call to
%% 'k'', and one function's call `ns::h(f())' is the initialization of its parameter, `cannot initialize a parameter of type
%% 'int' with an rvalue of type 'void'', the lowering's words; `std::puts(f())' alike, and `std::abs(f())' is an overload set's
%% A VOID VALUE CAST (1.6.14; [expr.static.cast]/1, /4, [expr.cast]/4) is refused before the desugaring takes the cast, in the
%% lowering's words by the target's kind (ir_void_cast_word/3): to a class `no matching conversion for static_cast from 'void'
%% to 'C'', where the cast was taken for a temporary's initialization, `no matching constructor', and to a reference a
%% binding's words, where it reached LLVM's parser, `alloca void'; a void value the desugaring does not trust (an overloaded
%% call's) is the lowering's (ir_void_cast/2). A type's name called with one void value is a functional cast (cpp_type_call/3)
cpp_void_cast_check(K, T, X) :- ( cpp_void_value(X), \+ ccl_void_typed(T) -> ir_void_cast_word(K, T, W), cpp_refuse_prog(W) ; true ).
%% A FLOATING VALUE CAST TO A POINTER, AND A POINTER CAST TO A FLOATING TYPE (1.6.26; [expr.cast]/4, [expr.static.cast],
%% [expr.reinterpret.cast], [expr.const.cast]: no cast converts the one to the other) are refused in the program's own code
%% in clang++'s words, by the cast's spelling: to a pointer `cannot cast from type 'double' to pointer type 'int *'' by a
%% C-style, a static and a functional cast, `reinterpret_cast from 'double' to 'int *' is not allowed' and const_cast's
%% alike; to a floating type `C-style cast from 'int *' to 'double' is not allowed' by each cast's spelling. The operand is
%% named as a value, its qualifiers dropped, and the target as written, with its (aka ...). They were the lowering's `no
%% conversion from 'double' to 'int *'', which tells no cast from an implicit conversion
cpp_fp_ptr_cast_check(K, T, X) :- ( \+ nb_current('$cpp_in_lib', yes), catch(cpp_fp_ptr_cast_word(K, T, X, W), _, fail) -> cpp_refuse_stmt(W) ; true ).
cpp_fp_ptr_cast_check(K, T0, T, X) :- ( \+ nb_current('$cpp_in_lib', yes), catch(cpp_fp_ptr_cast_word(K, T, X, W0), _, fail) -> ( catch(cpp_written_words(T0, T, B), _, fail) -> cpp_word_target(W0, B, W) ; W = W0 ), cpp_refuse_stmt(W) ; true ).   % ... the target as written (1.6.66)
cpp_word_target(fp_to_pointer(A, _), B, fp_to_pointer(A, B)).
cpp_word_target(fp_ptr_cast(K, A, _), B, fp_ptr_cast(K, A, B)).
%% A CLASS'S VALUE CAST TO WHAT NOTHING CONVERTS IT TO, NAMED AS WRITTEN (1.6.66; [expr.type.conv]/2, [expr.static.cast]/4, [expr.cast]/4):
%% to another class that has no constructor, does not derive from it and has no conversion function from it (1.6.60's
%% cpp_class_for_plain_class/2) -- `M(f())', `::M(f())', `n::M(f())', `static_cast<M>(s)', `(M)s' and `static_cast<N>(s)' over O's
%% nested N in O's member are clang++'s `no matching conversion for functional-style cast from 'S' to '::M'' and kin, the class as
%% the program names it, where they were the aggregate's `no viable conversion from 'S' to 'int'' and the lowering's `no conversion
%% from 'S' to 'O::N''; and to a scalar through a typedef, a scoped name or a decltype, `cannot convert 'S' to 'C::D' (aka 'double')
%% without a conversion operator', which named the target alone, `'double'' (1.6.59's words, ir_cpp_record_cast_word/5). Wr is the
%% callee or the type as written; a type that the words spell as the lowering does is the lowering's still
%% A STATIC_CAST OF A POINTER TO AN INTEGER (1.6.107; [expr.static.cast]: no standard conversion takes a pointer to an integer, a
%% bool aside): `static_cast<int>(p)' is clang++'s `static_cast from 'int *' to 'int' is not allowed', an array by its pointer; it was
%% cast, the address's bits the integer. A C-style cast of one to a smaller integer is the lowering's (ir_ptr_trunc_cast/3)
cpp_static_ptr_check(static, T, X) :- nb_getval('$cpp_in_lib', no), catch(( ccl_resolve_type(T, RT), ccl_is_integer(RT), \+ ir_bool_type(RT), ccl_type_of(X, XT), XT \== unknown,
      ccl_resolve_type(XT, RX), ( RX = ptr(_, _) -> PT = XT ; RX = arr(_, E), PT = ptr([], E) ) ), _, fail), !, ir_type_aka(PT, A), ir_type_aka(T, B), cpp_refuse_stmt(static_ptr_int(A, B)).
%% ... AND OF A POINTER TO A POINTER THAT NO STANDARD CONVERSION TAKES EITHER WAY (1.6.214; [expr.static.cast]/4, /7, /11, /13): `static_cast<long
%% *>(p)' of an int's was built, with no word -- a void pointer goes to a pointer to an object of no fewer qualifiers, a base's pointer to a
%% derived class's, no virtual base's, and what converts converts; an integer that is no null pointer constant to none
cpp_static_ptr_check(static, T, X) :- cpp_cxx_strict, catch(cpp_static_ptr_word(T, X, W), _, fail), !, cpp_refuse_stmt(W).
cpp_static_ptr_check(_, _, _).
cpp_ncast_own_text(T, 'std::nullptr_t') :- ccl_nullptr_type(T), !.
cpp_ncast_own_text(base(_, [typedef(E)]), A) :- atom(E), catch(ccl_scoped_enum(E), _, fail), catch(dr_class_spelled(E, A), _, fail), atom(A).
cpp_ncast_own_text(T, A) :- T = base(_, [_]), cpp_ncast_class(T, C), catch(dr_class_spelled(C, A), _, fail), atom(A).
cpp_ncast_kind(ref(_, T), ref) :- !, ccl_resolve_type(T, R), \+ R = fn(_, _, _).
cpp_ncast_kind(rref(_, _), other) :- !.
cpp_ncast_kind(ptr(_, P), K) :- !, ( catch(ccl_resolve_type(P, fn(_, _, _)), _, fail) -> K = fnptr ; K = ptr ).
cpp_ncast_kind(T, nullptr) :- ccl_nullptr_type(T), !.
cpp_ncast_kind(base(_, [typedef(E)]), enum) :- atom(E), catch(ccl_scoped_enum(E), _, fail), !.
cpp_ncast_kind(base(_, [S]), enum) :- compound(S), ( S = enum(_, _) ; S = enum_class(_, _) ), !.
cpp_ncast_kind(T, float) :- ccl_is_float(T), !.
cpp_ncast_kind(T, int) :- ccl_is_integer(T), !.
cpp_ncast_kind(T, class) :- cpp_ncast_class(T, _), !.
cpp_ncast_kind(_, other).
cpp_ncast_class(T, C) :- ( cpp_class_of_type(T, C) -> true ; ccl_unref(T, T1), T1 = base(_, [S]), ( S = typedef(C) ; S = struct(C, _) ; S = union(C, _) ), atom(C), \+ catch(ccl_typedef_of(C, _), _, fail) ), !.
cpp_ncast_same(A, B) :- ccl_strip_quals(A, A1), ccl_strip_quals(B, B1), ccl_type_canon(A1, K1), ccl_type_canon(B1, K2), cpp_ncast_bare(K1, K), cpp_ncast_bare(K2, K), !.
cpp_ncast_unqual_same(A, B) :- cpp_ncast_same(A, B).
%% ... a canonical type with no qualifier at any level
cpp_ncast_bare(base(_, S), base([], S)) :- !.
cpp_ncast_bare(ptr(T), ptr(T1)) :- !, cpp_ncast_bare(T, T1).
cpp_ncast_bare(arr(N, T), arr(N, T1)) :- !, cpp_ncast_bare(T, T1).
cpp_ncast_bare(T, T).
cpp_static_ptr_word(T, X, W) :- X \== nullptr, once(ccl_resolve_type(T, RT)), RT = ptr(_, P0), once(ccl_resolve_type(P0, P)), ccl_type_of(X, XT0), XT0 \== unknown, ccl_unref(XT0, XT), once(ccl_resolve_type(XT, RX)),
    (   ( ccl_is_integer(RX) ; cpp_enum_type(RX, _) ) -> \+ cpp_static_null(X), ir_val_text(X, XT, SA), ir_type_aka(T, SB), W = fp_to_pointer(SA, SB)
    ;   ( RX = ptr(_, A0) -> PT = XT ; RX = arr(_, A0) -> PT = ptr([], A0) ; RX = fn(_, _, _), A0 = RX, PT = ptr([], XT) ), once(ccl_resolve_type(A0, A)), \+ cpp_fn_set_src(X),
        cpp_static_pointees(P, A, K), ( PT == XT, cpp_src_type(X, PT1) -> true ; PT1 = PT ), ir_type_aka(PT1, SA), ir_type_aka(T, SB), ( K == no -> W = static_ptr_int(SA, SB) ; K == cv -> W = static_ptr_cv(SA, SB) ; K == apart -> W = static_ptr_apart(SA, SB) ; K = virtual(V), W = static_ptr_virtual(SA, SB, V) ), ( K == apart, ( cpp_inc_side(P, inc(N)) ; cpp_inc_side(A, inc(N)) ) -> nb_setval('$ir_fail_note', inc(N, none)) ; true ) ).
cpp_static_null(X) :- ( X = int(0) ; X = long(0) ; ccl_gnu_null(X) ), !.
%% A REINTERPRET_CAST AND A CONST_CAST TAKE THE PAIRS THAT THEIR CLAUSES NAME AND NO OTHER ([expr.reinterpret.cast]/1 to /11, [expr.const.cast]; 1.6.214):
%% `reinterpret_cast<double>(i)', `reinterpret_cast<int>(l)', `reinterpret_cast<char *>(pci)' and `const_cast<long *>(pci)' were built, with no word, where
%% clang++ says that each is not allowed, that it casts away qualifiers, or that a reference takes no rvalue; and `static_cast<int>(nullptr)'
cpp_named_cast_check(K, T, X) :- nb_getval('$cpp_in_lib', no), memberchk(K, [static, cstyle, functional]), cpp_class_of_type(T, C), catch(cpp_del_cast_word(K, C, X, W), _, fail), !, cpp_refuse_stmt(W).
cpp_named_cast_check(K, T, X) :- nb_getval('$cpp_in_lib', no), memberchk(K, [reinterpret, const, static, cstyle, functional]), cpp_cxx_strict, catch(cpp_named_cast_word(K, T, X, W), _, fail), !, cpp_refuse_stmt(W).
cpp_named_cast_check(_, _, _).
%% a pointer to member's own constant, a template's argument walked again (1.6.214): a data member's offset, a member function
cpp_memptr_const(long(_)) :- !.
cpp_memptr_const(X) :- ( X = addr(id(F)) ; X = id(F) ), atom(F), catch(ccl_declared(F, fn(_, [P|_], _)), _, fail), ( P = param(_, this) ; P = param(_, this, _) ), !.
%% ... A SCALAR TO A CLASS WITH NO CONSTRUCTOR BELOW C++20 (1.6.214; [expr.static.cast]/4): `(A) p', `static_cast<A>(3)' and `A(4)' over `struct A { int j; }' were built, the
%% bytes of the value the object's; from C++20 on it is a parenthesized aggregate initialization
cpp_named_cast_word(K, T, X, with_notes(class_cast_no_ctor(K, SA, B), Ns)) :- memberchk(K, [static, cstyle, functional]), \+ ccl_std_at_least(20), once(ccl_resolve_type(T, RT)), cpp_static_class(RT, C), \+ cpp_lib_class(C), \+ catch(cpp_has_ctors(C), _, fail), cpp_cast_source(X, XT, SA),
    once(ccl_resolve_type(XT, A)), cpp_cast_kind(A, KA), memberchk(KA, [int, enum, ptr, flt]), !, ir_type_aka(T, B), ( catch(cpp_ctor_notes(call, C, [X], Ns), _, fail) -> true ; Ns = [] ).
cpp_named_cast_word(K, T, X, with_notes(class_cast_no_ctor(K, SA, B), Ns)) :- memberchk(K, [static, cstyle]), once(ccl_resolve_type(T, RT)), cpp_class_of_type(RT, C), \+ cpp_lib_class(C), catch(cpp_has_ctors(C), _, fail), cpp_cast_source(X, XT, SA),   % ... and one that its constructors do not take
    once(ccl_resolve_type(XT, A)), cpp_cast_kind(A, KA), memberchk(KA, [int, enum, ptr, flt]), cpp_plain_ctors_misfit(C, [X]), !, ir_type_aka(T, B), ( catch(cpp_ctor_notes(call, C, [X], Ns), _, fail) -> true ; Ns = [] ).
cpp_named_cast_word(static, T, X, named_cast_not_allowed(static, 'std::nullptr_t', B)) :- X == nullptr, once(ccl_resolve_type(T, RT)), cpp_cast_kind(RT, K), memberchk(K, [int, enum, flt]), \+ ir_bool_type(RT), ir_type_aka(T, B).
%% ... a C-style cast to a pointer to member of what is none, and of a pointer to a scoped enumeration ([expr.cast]/4)
cpp_named_cast_word(K, T, X, W) :- memberchk(K, [cstyle, functional]), !, X \== nullptr, once(ccl_resolve_type(T, RT)), ( RT = memptr(_, _, _) -> true ; RT = base(_, Ss), member(enum_class(_, _), Ss) -> true ; cpp_enum_type(RT, ET0), ccl_scoped_enum(ET0) ), cpp_cast_source(X, XT, SA), once(ccl_resolve_type(XT, A)), cpp_cast_kind(A, KA), ir_type_aka(T, B),
    ( RT = memptr(_, MQ, _) -> \+ memberchk(mname(_), MQ), memberchk(KA, [int, enum, ptr, flt]),   % (a virtual member's pointer, `cf<&S::v>', whose value is its slot, bears the member's name)
      \+ cpp_static_null(X), \+ cpp_memptr_const(X), W = cast_to_memptr(SA, B) ; KA == ptr, W = fp_ptr_cast(K, SA, B) ).
cpp_named_cast_word(static, _, _, _) :- !, fail.
cpp_named_cast_word(const, T, X, void_cast(const_kind, B)) :- catch(ccl_type_of(X, XT), _, fail), XT \== unknown, once(ccl_resolve_type(T, RT)), \+ RT = ref(_, _), \+ RT = rref(_, _), \+ RT = memptr(_, _, _), \+ ( RT = ptr(_, P), \+ catch(ccl_resolve_type(P, fn(_, _, _)), _, fail) ), !, ( ir_unqual(T, T1) -> true ; T1 = T ), ( cpp_ncast_own_text(T1, B) -> true ; ir_type_aka(T1, B) ).   % (1.6.214; [expr.const.cast]/3)
cpp_named_cast_word(K, T, X, W) :- once(ccl_resolve_type(T, RT)), ( RT = ref(_, P0) ; RT = rref(_, P0) ), !, cpp_cast_source(X, XT0, _), ( XT0 = ptr(_, _), X \= str(_), ccl_type_of(X, XT1), ccl_unref(XT1, XT2), once(ccl_resolve_type(XT2, arr(NA, EA))) -> ( catch(cpp_obj_const(X, const), _, fail) -> ccl_add_quals([const], EA, EA1) ; EA1 = EA ), XT = arr(NA, EA1) ; XT = XT0 ),   % (a reference's operand is no pointer that its array gives: `const_cast<const int (&)[3]>(b)' was refused)
    once(ccl_resolve_type(P0, P)), once(ccl_resolve_type(XT, A)), \+ cpp_static_class(A, _),
    (   \+ cpp_arg_lvalue(X), \+ cpp_xvalue_object(X) -> ir_type_aka(T, B), W = named_cast_rvalue(K, B)
    ;   K == const, \+ cpp_cast_similar(P, A) -> ir_type_aka(XT, SA), ir_type_aka(T, B), W = named_cast_not_allowed(K, SA, B) ).
cpp_named_cast_word(K, T, X, W) :- once(ccl_resolve_type(T, RT)), ( cpp_cast_kind(RT, KT) -> true ; K == reinterpret, KT = other ), cpp_cast_source(X, XT, SA), once(ccl_resolve_type(XT, A)), cpp_cast_kind(A, KA), cpp_named_cast_fault(K, KT, KA, RT, A, F), !, ir_type_aka(T, B),
    ( F == no -> W = named_cast_not_allowed(K, SA, B) ; F == small -> W = ptr_trunc_cast(B) ; W = named_cast_quals(K, SA, B) ).
%% ... the operand's type as a value has it, an array's and a function's its pointer, with its text
cpp_cast_source(nullptr, base([], [typedef(nullptr_t)]), 'std::nullptr_t') :- !.
cpp_cast_source(X, PT, S) :- ccl_type_of(X, XT0), XT0 \== unknown, ccl_unref(XT0, XT), once(ccl_resolve_type(XT, R)), \+ cpp_fn_set_src(X),
    ( R = arr(_, E) -> ( X = str(_) -> ccl_add_quals([const], E, E1) ; E1 = E ), PT = ptr([], E1), ir_type_aka(PT, S) ; R = fn(_, _, _) -> PT = ptr([], XT), ir_type_aka(PT, S) ; PT = XT, ( R = ptr(_, _) -> ( cpp_src_type(X, PT1) -> true ; PT1 = PT ), ir_type_aka(PT1, S) ; ir_val_text(X, XT, S) ) ).
cpp_cast_kind(ptr(_, _), ptr) :- !.
cpp_cast_kind(memptr(_, _, _), memptr) :- !.
cpp_cast_kind(arr(_, _), arr) :- !.
cpp_cast_kind(R, enum) :- ( cpp_enum_type(R, _) -> true ; R = base(_, Ss), member(enum_class(_, _), Ss) ), !.
cpp_cast_kind(base(_, [typedef(nullptr_t)]), null) :- !.
cpp_cast_kind(R, void) :- R = base(_, [void]), !.
cpp_cast_kind(R, flt) :- ccl_is_float(R), !.
cpp_cast_kind(R, int) :- ( ccl_is_integer(R) -> true ; ir_bool_type(R) ).
cpp_named_cast_fault(reinterpret, ptr, KA, T, A, F) :- !, ( KA == ptr -> T = ptr(_, P0), A = ptr(_, Q0), cpp_cast_drops(P0, Q0), F = quals ; \+ memberchk(KA, [int, enum]), F = no ).
cpp_named_cast_fault(reinterpret, memptr, KA, _, _, no) :- !, KA \== memptr.
cpp_named_cast_fault(reinterpret, KT, KA, T, A, F) :- memberchk(KT, [int, enum]), !, ( KA == ptr -> ccl_size_align(T, N, _), N < 8, F = small ; KA == null -> fail ; memberchk(KA, [int, enum]), ir_unqual(T, T1), ir_unqual(A, A1), cpp_same_type(T1, A1) -> fail ; F = no ).
cpp_named_cast_fault(reinterpret, _, _, _, _, no).
cpp_named_cast_fault(const, ptr, KA, T, A, no) :- !, \+ ( KA == ptr, cpp_cast_similar(T, A) ).
%% two types of one text once the qualifiers of each level are off, and a level's qualifier that the target lacks
cpp_cast_similar(T0, A0) :- once(ccl_resolve_type(T0, T)), once(ccl_resolve_type(A0, A)), ( T = ptr(_, P) -> A = ptr(_, Q), cpp_cast_similar(P, Q) ; T = arr(M, P) -> A = arr(N, Q), \+ ( catch(( ccl_const_eval(M, VM), ccl_const_eval(N, VN) ), _, fail), VM \== VN ), cpp_cast_similar(P, Q) ; ir_unqual(T, T1), ir_unqual(A, A1), cpp_same_type(T1, A1) ).
cpp_cast_drops(P0, Q0) :- once(ccl_resolve_type(P0, P)), once(ccl_resolve_type(Q0, Q)), ( cpp_static_cv(P, Q) -> true ; P = ptr(_, P1), Q = ptr(_, Q1), cpp_cast_drops(P1, Q1) ).
%% the two pointees, resolved, the target's first: no, cv the qualifiers lost on the way down, apart two classes of no inheritance
cpp_static_pointees(P, A, no) :- ( P = fn(_, _, _) ; A = fn(_, _, _) ), !, \+ ( P = fn(RP, PsP, VP), A = fn(RA, PsA, VA), \+ cpp_fntype_detail(RP, PsP, VP, RA, PsA, VA, _), \+ ( cpp_fn_nx(VP), \+ cpp_fn_nx(VA) ) ).
cpp_static_pointees(P, A, cv) :- A = base(_, [void]), !, cpp_static_cv(P, A).
cpp_static_pointees(P, A, no) :- P = base(_, [void]), !, cpp_static_cv(P, A).
cpp_static_pointees(P, A, K) :- cpp_static_class(P, CP), cpp_static_class(A, CA), !,
    (   ( CP == CA ; catch(cpp_derives(CA, CP), _, fail) ) -> cpp_static_cv(P, A), K = apart
    ;   catch(cpp_derives(CP, CA), _, fail) -> cpp_static_cv(P, A), K = cv
    ;   K = apart ).
cpp_static_pointees(P, A, no) :- ( P = arr(_, _) ; A = arr(_, _) ), !, \+ cpp_fn_type_same(P, A).
cpp_static_pointees(P, A, no) :- ir_unqual(P, UP), ir_unqual(A, UA), cpp_plain_pointee(UP), cpp_plain_pointee(UA), ( UP \=@= UA -> \+ cpp_qual_conv(P, A) ; cpp_static_cv(P, A) ).
cpp_static_cv(P, A) :- cpp_level_cv(P, QP), cpp_level_cv(A, QA), member(X, QA), \+ memberchk(X, QP), !.
cpp_static_class(T, C) :- ( cpp_class_of_type(T, C) -> true ; T = base(_, [S]), ( S = struct(C, _) ; S = union(C, _) ; S = typedef(C), atom(C), catch(ir_cpp_incomplete_name(C), _, fail) ), atom(C) ), !.
%% ... A BASE'S LVALUE CAST TO A REFERENCE TO A CLASS DERIVED FROM IT IS A DOWNCAST ([expr.static.cast]/2, /3): `static_cast<D &>(b)' and a
%% CRTP's `static_cast<X &>(*this)' bind the object that holds the base; 1.6.214's rule of an object of another class, a call's argument's,
%% refused each. One that drops a qualifier and one through a virtual base have the pointer's words
cpp_cast_ref_words(T, X, W) :- cpp_down_ref(T, X, P, A, XT, CP, CA), !,
    ( cpp_static_cv(P, A) -> ir_type_aka(XT, SA), ir_type_aka(T, SB), W = static_ptr_cv(SA, SB) ; ir_down_way(CP, CA, XT, T, W) ).
cpp_cast_ref_words(T, X, W) :- cpp_lref_misfit([param(T, '$r')], [X], K, RT, AT), ir_type_aka(RT, RS), cpp_null_aka(AT, AS), cpp_lref_words(K, RT, RS, AS, W).
%% A CAST FROM A BASE TO A CLASS DERIVED FROM IT THROUGH A VIRTUAL BASE, OR OF A BASE THAT THE CLASS HAS TWICE (1.6.294; [expr.static.cast]/2, /11, [expr.cast]/4.6): a C-style cast's too, and a base of
%% a virtual base's -- `(B *)p' over `struct B : virtual A' was built, the base's own address with no word, and `requires { static_cast<B *>(p); }' held over a base of a virtual base. In an operand that is
%% not evaluated the way up is asked too, as an argument's (cpp_way_barred/3)
cpp_cast_way_check(K, T, X) :- memberchk(K, [static, cstyle, functional]), nb_getval('$cpp_in_lib', no), catch(cpp_cast_way_word(K, T, X, W), _, fail), !, cpp_refuse_stmt(W).
cpp_cast_way_check(_, _, _).
cpp_cast_way_word(K, T, X, W) :- once(ccl_resolve_type(T, RT)), ( RT = ptr(_, P0) ; RT = ref(_, P0) ; RT = rref(_, P0) ), once(ccl_resolve_type(P0, P)), cpp_static_class(P, CP), ccl_type_of(X, XT0), XT0 \== unknown, ccl_unref(XT0, XT), once(ccl_resolve_type(XT, RX)),
    ( RT = ptr(_, _) -> RX = ptr(_, A0), once(ccl_resolve_type(A0, A)) ; A = RX ), cpp_static_class(A, CA), CP \== CA,
    (   catch(cpp_derives(CP, CA), _, fail) -> ( ir_down_way(CP, CA, XT, T, W) -> true ; nb_current('$cpp_uneval', yes), K == static, cpp_cast_way_barred(CP, CA), W = base_way )
    ;   nb_current('$cpp_uneval', yes), catch(cpp_derives(CA, CP), _, fail), cpp_cast_way_barred(CA, CP), ( K == static -> true ; findall(R, ir_base_paths(CA, CP, R), Rs), findall(O, ( member(R, Rs), ir_path_object(R, O) ), Os), sort(Os, [_, _|_]) ), W = base_way ), !.
cpp_cast_way_barred(D, A) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_way_barred(D, A, Cx).
cpp_down_ref(T, X, P, A, XT, CP, CA) :- ccl_resolve_type(T, R0), ( R0 = ref(_, P0) ; R0 = rref(_, P0) ), !, once(ccl_resolve_type(P0, P)), cpp_static_class(P, CP), cpp_arg_type(X, XT0), XT0 \== unknown, ccl_unref(XT0, XT),
    once(ccl_resolve_type(XT, A)), cpp_static_class(A, CA), CA \== CP, catch(cpp_derives(CP, CA), _, fail), cpp_arg_lvalue(X), !.
%% ... A SCALAR'S CAST TO A CLASS THAT HAS NO CONSTRUCTOR (1.6.218; [expr.static.cast]/4, [dcl.init.general]/16.6.3; before C++20's parenthesized aggregates): `T(4)', `(T)i' and `static_cast<T>(5)'
%% of a plain struct were the lowering's `no conversion', or built with no word
cpp_cast_value_words(K, Wr, T0, A, W) :- memberchk(K, [functional, static, cstyle]), \+ ccl_std_at_least(20), nonvar(A), \+ cpp_written_fn(Wr),   % (a function's or an object's name hides the class's, a path's and a member function's too)
    A \= init(_), catch(ccl_type_of(A, AT0), _, fail), nonvar(AT0), AT0 \== unknown, ccl_unref(AT0, AT),
    catch(once(ccl_resolve_type(AT, RA)), _, fail), cpp_scalar_kind(RA), ( catch(cpp_type(T0, T1), _, fail) -> T = T1 ; T = T0 ), catch(once(ccl_resolve_type(T, RT)), _, fail), cpp_scalar_for_plain_class(RT, RA), !, cpp_arg_words(A, AS), cpp_written_class_words(Wr, RT, B), cpp_cast_none(K, AS, B, RT, A, W).
%% ... A SCALAR CAST TO A PLAIN RECORD, WHICH NO CONSTRUCTOR OF IT TAKES (1.6.214; [expr.type.conv]/2, [expr.static.cast]/4): `Al(1)' and `static_cast<Al>(1)' over `struct Al { int k; };' were its braces, taken with
%% no word, and a template's `decltype(T(1))' chose the candidate. C++20's parentheses are an aggregate's ([dcl.init.general]/16.6.2.2), a record with a member's
cpp_cast_value_words(K, Wr, T0, A, W) :- memberchk(K, [functional, static, cstyle]), \+ cpp_written_fn(Wr), catch(( cpp_type(T0, T1), ccl_resolve_type(T1, RT) ), _, fail), RT = base(_, [S]), ( S = struct(_, Ms) ; S = union(_, Ms) ), is_list(Ms), \+ cpp_class_of_type(T1, _),
    ( ccl_std_at_least(20) -> \+ member(member(_, _, _), Ms) ; true ), cpp_operand_typed(A, AT), \+ cpp_rec_tag(AT, _), \+ ccl_void_typed(AT), catch(ccl_resolve_type(AT, RA), _, fail), ( ccl_is_arith(RA) ; RA = ptr(_, _) ; RA = arr(_, _) ; RA == base([], [nullptr_t]) ), !,
    cpp_arg_words(A, AS), cpp_written_class_words(Wr, RT, B), cpp_cast_none(K, AS, B, RT, A, W).
cpp_cast_value_words(K, Wr, T0, A, W) :- catch(ccl_type_of(A, AT0), _, fail), nonvar(AT0), AT0 \== unknown, ccl_unref(AT0, AT), cpp_record_type(AT),
    ( catch(cpp_type(T0, T1), _, fail) -> T = T1 ; T = T0 ), catch(once(ccl_resolve_type(T, RT)), _, fail), catch(once(ccl_resolve_type(AT, RA)), _, fail),   % a namespace's name through the desugaring's own resolution
    (   memberchk(K, [functional, static, cstyle]), cpp_class_for_plain_class(RT, RA)
    ->  ( cpp_src_type(A, AT1) -> true ; AT1 = AT ), ir_type_aka(AT1, AS), cpp_written_class_words(Wr, RT, B), cpp_cast_none(K, AS, B, RT, A, W)
    ;   cpp_class_of_type(RT, CT), cpp_plain_ctors_misfit(CT, [A]), \+ ( catch(cpp_class_of_type(AT, CV), _, fail), cpp_conv_by_any_(explicit, CV, T) )   % ... and that no conversion function makes; one whose every constructor misfits the value (1.6.214): `(K)cs' of `K(S &)' over a `const S cs' built
    ->  ir_type_aka(AT, AS), cpp_cast_class_words(Wr, RT, CT, B), cpp_cast_none(K, AS, B, base([], [typedef(CT)]), A, W)
    ;   cpp_scalar_kind(RT), \+ ccl_void_typed(T), \+ ( cpp_class_of_type(AT, CA), ( cpp_lib_class(CA) ; cpp_converts_out(CA) ) ),
        cpp_written_words(Wr, T, B), ( cpp_src_type(A, AT2) -> ir_type_aka(AT2, A1) ; ir_cpp_type_words(AT, A1) ), ir_cpp_record_cast_word(K, T, A1, B, W) ).
%% ... and a scalar, a pointer or an array for a class none of whose constructors takes it, `(Box)s' over a `const char *s' (1.6.214)
cpp_cast_value_words(K, Wr, T0, A, W) :- ( memberchk(K, [static, cstyle]) -> true ; K == functional, Wr = scoped(_, _), \+ cpp_written_fn(Wr), A \= init(_) ),   % (`::K(1)' was `no matching constructor for initialization of 'K'', 1.6.219)
    catch(cpp_type(T0, T), _, fail), T = base(_, [typedef(_)]), catch(once(ccl_resolve_type(T, RT)), _, fail), cpp_class_of_type(RT, CT), \+ catch(cpp_del_cast_word(K, CT, A, _), _, fail), cpp_class_arg_none(T, A, cast), cpp_arg_words(A, AS), cpp_cast_class_words(Wr, RT, CT, B), cpp_cast_none(K, AS, B, base([], [typedef(CT)]), A, W).
cpp_cast_value_words(K, Wr, T, A, W) :- ( ccl_std_at_least(20) -> memberchk(K, [static, cstyle, functional]), cpp_cast_agg(T, A, _), cpp_cast_agg_unfit(T, A) ; memberchk(K, [static, cstyle]) ), cpp_paren_agg_none(K, Wr, T, [A], W).
%% ... with the class's constructors for its notes, each cast's (1.6.219): `static_cast<n::M>(s)' and `(::M)s' said none, whose class the words name by its path
cpp_cast_none(K, AS, B, T, A, W) :- ( T = base(_, [S]), compound(S), arg(1, S, Tag), atom(Tag), Tag \== anon, catch(cpp_ctor_notes(call, Tag, [A], Ns), _, fail) -> true ; Ns = [] ), cpp_noted(class_cast_no_ctor(K, AS, B), Ns, W).
cpp_cast_class_words(Wr, RT, C, B) :- ( cpp_written_class_words(Wr, RT, B0) -> B = B0 ; dr_class_spelled(C, B1) -> B = B1 ; B = C ).
%% AN ASSIGNMENT WHOSE RIGHT SIDE HAS AN ERROR IS ASKED NOTHING OF ITS PLACE (1.6.214; clang++'s ParseRHSOfBinaryExpression makes no assignment of it): `a = zz' over a const a, an
%% array, a constant said the place's word and lost the name's. The two sides are what is left, each with its own words
cpp_place_checked(G, A1, B1, E) :- ( nb_getval('$cpp_in_lib', no), ( cpp_rc_on -> true ; nb_current('$cpp_tdef_now', K), K \== none ) -> catch(G, Er, true) ; call(G) ), ( var(Er) -> true ; cpp_rhs_unsaid(B1) -> nb_setval('$ir_fail_note', none), E = comma(cast(base([], [void]), A1), B1) ; throw(Er) ).
cpp_rhs_unsaid(B) :- cpp_rc_free_names(B, Ns, []), member(N, Ns), \+ cpp_rc_known(N), !.
%% (... a member's name and a capture's, whose type the desugared operand has alone)
cpp_cast_named_check(K, T0, T, X, X1) :- ( X = id(_), X1 \== X, nb_getval('$cpp_in_lib', no), catch(cpp_cast_value_words(K, T0, T, X1, W), _, fail) -> cpp_refuse_stmt(W) ; true ).
cpp_plain_scoped(Path, N, T) :- last(Path, C0), atom(C0), catch(cpp_agg_name(base([], [typedef(C0)]), C), _, fail), \+ catch(cpp_class_l(C, _), _, fail), catch(ccl_tag(C, Ms), _, fail), is_list(Ms), member(member(T0, N, _), Ms), !, T = T0.
cpp_cast_agg(T0, X, C) :- catch(( cpp_type(T0, T), cpp_paren_aggregate(T, [X]), cpp_agg_name(T, C) ), _, fail), atom(C).
cpp_cast_agg20(T0, X, C) :- ccl_std_at_least(20), nb_getval('$cpp_in_lib', no), catch(( cpp_type(T0, T9), cpp_agg_name(T9, _), cpp_arg_type(X, AT0), AT0 \== unknown, ccl_unref(AT0, AT), once(ccl_resolve_type(AT, RA)), cpp_scalar_kind(RA) ), _, fail), cpp_cast_agg(T0, X, C), \+ cpp_cast_agg_unfit(T0, X).   % ... of a scalar
%% ... that its first member takes not (1.6.218): `(S)"a"' over an int member stored an address's bits with no word, `S(3)' over a pointer's
cpp_cast_agg_unfit(T0, X) :- catch(( cpp_type(T0, T), cpp_list_misfit(T, [X]) ), _, fail), !.
%% ... a function that hides the class of its name ([basic.scope.hiding]/2; 1.6.214): `::S(4)' of `struct S { int a, b; }; int S(int x);'
cpp_written_fn(F) :- ( F = id(N) ; F = tmpl(N, _) ), atom(N), cpp_class_fn_named(N), !.   % (a member function of the class being walked)
cpp_written_fn(F) :- ( F = base(_, [typedef(X)]) -> true ; F = id(X) -> true ; X = F ), ( X = scoped(P, N0) -> atom(N0), is_list(P), ( N = N0 ; catch(cpp_ns_key(P, N0, N), _, fail) ; catch(cpp_scope_class(P, C), _, fail), atom(C), catch(cpp_class_method(C, N0, _, _, _, _), _, fail), N = '$class' ) ; N = X ), atom(N), ( N == '$class' -> true ; catch(ccl_gdeclared(N, T), _, fail), nonvar(T) ), !.
%% ... a type as written, `C::D', `::M', `decltype(d)', and with clang's `(aka ...)' where its typedefs taken away spell it otherwise;
%% a class by its own name has none
cpp_written_words(Wr, T, B) :- cpp_written_text(Wr, Text), catch(once(ccl_resolve_type(T, RT)), _, fail), catch(ck_c_type_text(RT, Canon), _, fail), atom(Canon), Text \== Canon,
    char_code(M, 1), atomic_list_concat([Text, ''' (aka ''', Canon, M], B).
cpp_written_class_words(Wr, RT, B) :- cpp_written_text(Wr, Text), RT = base(_, [S]), compound(S), arg(1, S, Tag), atom(Tag),
    ( catch(dr_class_spelled(Tag, CS0), _, fail), atom(CS0) -> CS = CS0 ; CS = Tag ), cpp_last_name(Text, L1), cpp_last_name(CS, L2),
    ( L1 == L2 -> B = Text ; char_code(M, 1), atomic_list_concat([Text, ''' (aka ''', CS, M], B) ).
cpp_written_text(id(N), N) :- atom(N), !.
cpp_written_text(scoped(P, N), Text) :- atom(N), is_list(P), cpp_path_text(P, PT), !, atom_concat(PT, N, Text).
cpp_written_text(base([], [typedef(X)]), Text) :- !, ( atom(X), ck_blktd_name(X, X1) -> Text = X1 ; atom(X) -> Text = X ; cpp_written_text(X, Text) ).   % a block's typedef as the block wrote it (1.6.67)
cpp_written_text(base([], [decltype(E)]), Text) :- catch(ccl_spell_operand(E, ES), _, fail), atomic_list_concat(['decltype(', ES, ')'], Text).
cpp_path_text([], '').
cpp_path_text([global|P], T) :- !, cpp_path_text(P, T0), atom_concat('::', T0, T).
cpp_path_text([X|P], T) :- atom(X), cpp_path_text(P, T0), atomic_list_concat([X, '::', T0], T).
cpp_last_name(A, L) :- atomic_list_concat(Ps, '::', A), last(Ps, L0), ( sub_atom(L0, B, _, _, '.') -> sub_atom(L0, 0, B, _, L) ; L = L0 ).
cpp_fp_ptr_cast_word(K, T, X, W) :- ccl_type_of(X, XT), XT \== unknown, once(ccl_resolve_type(T, RT)),
    (   RT = ptr(_, _), ccl_is_float(XT) -> ir_val_text(X, XT, A), ir_type_aka(T, B), ( memberchk(K, [reinterpret, const]) -> W = fp_ptr_cast(K, A, B) ; W = fp_to_pointer(A, B) )
    ;   ccl_is_float(T), once(ccl_resolve_type(XT, RX)), RX = ptr(_, _) -> ir_val_text(X, XT, A), ir_type_aka(T, B), W = fp_ptr_cast(K, A, B) ).
cpp_names_overloads(N) :- ( catch(cpp_template(N, _, _), _, fail) -> true ; findall(K, catch('$cpp_fn'(N, K, _, _, _), _, fail), Ks0), sort(Ks0, [_, _|_]) ).
cpp_void_to_ellipsis(N, K) :- ( catch('$cpp_fn'(N, _, Ps, _, O), _, fail), cpp_fn_variadic(O) ; catch(ccl_declared(N, fn(_, Ps, V)), _, fail), ( V == true ; nonvar(V), V = q(W, _), W == true ) ),
    length(Ps, NP), NP < K, !.
cpp_int_ptr_misfit([P|Ps], [A|As]) :-
    (   ( P = param(PT0, _) ; P = param(PT0, _, _) ), ( catch(cpp_int_ptr_pair(PT0, A), _, fail) ; catch(cpp_type_misfit_pair(PT0, A), _, fail) ; catch(cpp_rvalue_lref_pair(PT0, A), _, fail) ; catch(cpp_lvalue_lref_pair(PT0, A), _, fail) ) -> true
    ;   cpp_int_ptr_misfit(Ps, As) ).
cpp_int_ptr_pair(PT0, A) :- cpp_param_ref(PT0, PT), \+ cpp_null_to_pointer(PT, A), ccl_resolve_type(PT, RT), cpp_arg_type(A, AT), AT \== unknown,
    ccl_unref(AT, AT1), ccl_resolve_type(AT1, RA),
    (   RT = base(_, S), ccl_is_integer(RT), \+ memberchk(bool, S), \+ memberchk('_Bool', S), ( RA = ptr(_, _) ; RA = arr(_, _) ; RA = fn(_, _, _) )
    ;   ( RT = ptr(_, _) ; RT = arr(_, _) ), ccl_is_integer(RA) ), !.
%% ... AND THE OTHER MISFITS OF AN ARGUMENT BY ITS TYPE (1.6.28; [conv], [over.best.ics]): a plain struct, or a class with no
%% conversion function, for a scalar parameter; a floating value for a pointer and a pointer for a floating value; a
%% pointer to another object type than the parameter's pointee -- no void pointee on either side, no base class of the
%% argument's, the qualifiers aside --; and an integer or another enumeration for an enumeration.
%% `f(c)' of `int f(int *)' over a char array built and read four characters as one int, `f(1)' of `int f(E)' built, and
%% a struct for an int was the lowering's `no conversion from 'S' to 'int'', where clang++ says `no matching function for
%% call to 'f''. No clause takes a null pointer constant or a type that is not known: the tests of both held nothing, and
%% are out (1.6.32, 1.6.28's broken copies). An argument of a class or of an enumeration takes its namespace's road first,
%% where this is not asked: the tests of the same enumeration, of a class's parameter, of a pointer to a function's pointee
%% and of a pointee that is no plain type are reached by no program found (RULES.md's Not done)
cpp_type_misfit_pair(PT0, A) :- cpp_set_arg_misfit(PT0, A), !.
cpp_type_misfit_pair(PT0, A) :- cpp_param_ref(PT0, PT), ccl_resolve_type(PT, RT), cpp_arg_type(A, AT),
    ccl_unref(AT, AT1), ccl_resolve_type(AT1, RA), cpp_misfit_kinds(RT, RA, AT1), !.
cpp_type_misfit_pair(PT0, A) :- cpp_cxx_strict, nonvar(A), A \== nullptr, cpp_param_ref(PT0, PT), catch(ccl_resolve_type(PT, RT), _, fail), cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), catch(ccl_resolve_type(AT1, RA), _, fail), ( RT = memptr(_, _, _) ; RA = memptr(_, _, _) ), !, cpp_memptr_misfit(RT, RA, A, _).   % ... a pointer to member (1.6.214)
cpp_type_misfit_pair(PT0, A) :- A == nullptr, cpp_param_ref(PT0, PT1), ( nb_getval('$cpp_in_lib', no) -> ccl_unref(PT1, PT) ; PT = PT1 ), catch(ccl_resolve_type(PT, RT), _, fail), cpp_nullptr_misfit(RT), !.   % ... `nullptr' FOR AN ARITHMETIC OR AN ENUMERATION'S PARAMETER (1.6.74, cpp_nullptr_misfit/1): `f(nullptr)' of `int f(int)' built
cpp_type_misfit_pair(PT0, A) :- nonvar(A), A = init(Items), is_list(Items), !, cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), cpp_default_ctor_fault(PT, init(Items), _).   % A BRACED LIST THAT ITS PARAMETER'S CLASS DOES NOT TAKE (1.6.65): `h({})' of `int h(R)' over a reference member, `no matching function for call to 'h''
cpp_type_misfit_pair(PT0, A) :- cpp_cxx_strict, cpp_string_literal(A, _), cpp_param_ref(PT0, PT), ccl_resolve_type(PT, ptr(_, P0)), ccl_resolve_type(P0, base(Q, [void])), \+ memberchk(const, Q), !.   % ... A STRING LITERAL FOR A `void *' (1.6.214): `v("a")' called v(void *) beside v(const void *)
cpp_type_misfit_pair(PT0, A) :- cpp_param_ref(PT0, PT), ccl_resolve_type(PT, ptr(_, P0)), \+ cpp_lit_own(A, P0), cpp_arg_type(A, AT), ccl_unref(AT, AT1), ccl_resolve_type(AT1, RA),   % ... A VOID POINTER, AND ONE THAT DROPS A QUALIFIER (1.6.64): `f(v)' and `f(&c)' of `int f(int *)'
    ( RA = ptr(_, A0) ; RA = arr(_, A0) ), ccl_resolve_type(P0, P), ccl_resolve_type(A0, A1), cpp_strict_misfit(P, A1, _), !.
cpp_type_misfit_pair(PT0, A) :- cpp_param_ref(PT0, PT), ccl_resolve_type(PT, ptr(_, P0)), cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1),   % ... A VOID POINTER AND A FUNCTION, AND NO noexcept (1.6.66):
    ccl_resolve_type(AT1, RA), ccl_resolve_type(P0, P), cpp_fnptr_misfit(P, RA, A, _), !.                                                  % `h(v)' of `int h(void (*)())'
cpp_type_misfit_pair(PT0, A) :- nb_getval('$cpp_in_lib', no), nonvar(A), cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), catch(( ccl_resolve_type(PT, RP), ( cpp_enum_place(RP, EA) -> true ; ccl_nullptr_type(RP) ),   % ... A NUMBER FOR AN ENUMERATION, A FLOATING
    cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), ccl_resolve_type(AT1, RA) ), _, fail), ( nonvar(EA) -> cpp_enum_misfit(A, RA, EA, AT1, _) ; \+ cpp_null_arg(A), ( ccl_is_arith(RA) ; RA = ptr(_, _) ; RA = arr(_, _) ; RA = fn(_, _, _) ; cpp_enum_place(RA, _) ) ), !.   % ONE TOO, AND WHAT IS NO NULL POINTER FOR A nullptr_t (1.6.247)
cpp_type_misfit_pair(PT0, A) :- nb_getval('$cpp_in_lib', no), cpp_param_ref(PT0, PT), cpp_scoped_unmet(PT, A), !.   % ... A SCOPED ENUMERATION FOR A NUMBER (1.6.214)
cpp_type_misfit_pair(PT0, A) :- nb_getval('$cpp_in_lib', no), cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), catch(( ccl_resolve_type(PT, RA), cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), ccl_resolve_type(AT1, RB) ), _, fail), ( RA = memptr(_, _, _) ; RB = memptr(_, _, _) ), cpp_memptr_misfit(RA, RB, A, _), !.   % ... A POINTER TO A MEMBER AND ANOTHER TYPE (1.6.214)
cpp_type_misfit_pair(PT0, A) :- nb_getval('$cpp_in_lib', no), cpp_class_arg_none(PT0, A), !.   % ... A CLASS THAT NONE OF ITS CONSTRUCTORS MAKES OF THE ARGUMENT (1.6.214, cpp_class_arg_none/2)
cpp_misfit_kinds(RT, RA, AT) :- cpp_scalar_kind(RT), cpp_record_type(AT), \+ ( cpp_class_of_type(AT, C), cpp_converts_out(C) ), !.
cpp_misfit_kinds(ptr(_, _), RA, _) :- ccl_is_float(RA), !.
cpp_misfit_kinds(RT, RA, _) :- ccl_is_float(RT), ( RA = ptr(_, _) ; RA = arr(_, _) ; RA = fn(_, _, _) ), !.
cpp_misfit_kinds(RT, fn(_, _, _), _) :- nb_getval('$cpp_in_lib', no), ccl_is_integer(RT), \+ RT = base(_, [bool]), !.   % ... A FUNCTION FOR A NUMBER, AND FOR A POINTER TO AN OBJECT (1.6.247)
cpp_misfit_kinds(ptr(_, P0), RA, _) :- nb_getval('$cpp_in_lib', no), ( RA = fn(_, _, _) ; RA = ptr(_, A0), ccl_resolve_type(A0, fn(_, _, _)) ), ccl_resolve_type(P0, P), \+ P = fn(_, _, _), \+ ( P = base(_, [void]) ), !.
cpp_misfit_kinds(ptr(_, P0), RA, _) :- ( RA = ptr(_, A0) ; RA = arr(_, A0) ), ccl_resolve_type(P0, P), ccl_resolve_type(A0, A1), cpp_pointees_misfit(P, A1), !.
cpp_misfit_kinds(RT, RA, _) :- cpp_enum_type(RT, E), ( cpp_enum_type(RA, E1) -> E1 \== E ; ccl_is_integer(RA) ), !.
cpp_misfit_kinds(RT, RA, _) :- cpp_value_for_plain_class(RT, RA), !.   % ... AND A SCALAR FOR A CLASS THAT HAS NO CONSTRUCTOR (1.6.59, cpp_scalar_for_plain_class/2), OR ANOTHER CLASS (1.6.60)
cpp_scalar_kind(R) :- ( R = ptr(_, _) -> true ; R = base(_, S), ( ccl_is_integer(R) ; ccl_is_float(R) ; memberchk(bool, S) ) ), !.
%% A SCALAR FOR A CLASS THAT HAS NO CONSTRUCTOR, by value or by reference, an aggregate's or a plain struct's parameter (1.6.59;
%% [dcl.init.general]/16.6.3, [dcl.init.ref]/5.4: no conversion makes one of the other): `h(3)' of `void h(S)' was the lowering's
%% `no conversion from 'int' to 'S'', and `hr(3)' of `void hr(const S &)' bound a temporary of 3 and garbage -- clang++'s `no
%% matching function for call to 'h'' where a candidate is asked (cpp_misfit_kinds/3), and a member's of one candidate the
%% argument's own words (cpp_member_lref_check/4). A class with a constructor is its constructors' business
%% ... and a class's name called with one such scalar is clang++'s functional cast's words, `no matching conversion for
%% functional-style cast from 'int' to 'K'' (1.6.59), where a declaration's are `no matching constructor' (cpp_plain_ctor_check/2)
cpp_functional_misfit_check(C, _) :- nb_current('$cpp_braced_agg', C), !.
cpp_functional_misfit_check(C, As) :- atom(C), nb_getval('$cpp_in_lib', no), ccl_std_at_least(20), catch(cpp_paren_aggregate(base([], [typedef(C)]), As), _, fail), !.   % C++20's (1.6.214)
cpp_functional_misfit_check(C, [A]) :- nb_getval('$cpp_in_lib', no), catch(cpp_del_cast_word(functional, C, A, W), _, fail), !, cpp_refuse_stmt(W).
cpp_functional_misfit_check(C, [A]) :- cpp_cxx_strict, catch(cpp_named_cast_word(functional, base([], [typedef(C)]), A, W), _, fail), W = with_notes(_, _), !, cpp_refuse_stmt(W).   % (1.6.214)
cpp_functional_misfit_check(C, [A]) :- nonvar(A), A = init(_), !, ( cpp_plain_ctors_misfit(C, [A]) -> cpp_ctor_notes(call, C, [A], Ns), cpp_noted(no_matching_ctor(C), Ns, W), cpp_refuse_prog(W) ; true ).   % a braced list has no type to name (1.6.250): `K({1, 2})' that no constructor takes stopped the desugaring
cpp_functional_misfit_check(C, [A]) :- ( cpp_plain_ctors_misfit(C, [A]) -> true ; nb_getval('$cpp_in_lib', no), atom(C), ( cpp_class_arg_none(base([], [typedef(C)]), A, cast) -> true ; \+ ccl_std_at_least(20), \+ cpp_lib_class(C), cpp_aggregate_class(C), cpp_operand_typed(A, AT), catch(cpp_braced_scalar_type(AT), _, fail) ) ), !, cpp_arg_words(A, AS), ( dr_class_spelled(C, B) -> true ; B = C ),
    cpp_ctor_notes(call, C, [A], Ns), cpp_noted(class_cast_no_ctor(functional, AS, B), Ns, W), cpp_refuse_prog(W).
cpp_functional_misfit_check(_, _).
%% ... a deleted constructor's cast where the object is made in its place and no temporary is (1.6.214): `throw N(1.5)', a member's `n(N(1.5))'
cpp_functional_del_check(C, [A]) :- nb_getval('$cpp_in_lib', no), catch(cpp_del_cast_word(functional, C, A, W), _, fail), !, cpp_refuse_stmt(W).
cpp_functional_del_check(_, _).
cpp_value_for_plain_class(RT, RA) :- cpp_scalar_for_plain_class(RT, RA), !.
%% ... AND A CLASS OF ANOTHER TAG FOR IT (1.6.60): one that does not derive from it, has no conversion function and is no
%% library class -- `f(t)' of `int f(S)' over a `T t', clang++'s `no matching function for call to 'f'', where it was the
%% lowering's `no conversion from 'T' to 'S''
cpp_value_for_plain_class(RT, RA) :- cpp_class_for_plain_class(RT, RA).
cpp_class_for_plain_class(RT0, RA0) :- ( ( RT0 = ref(_, X) ; RT0 = rref(_, X) ) -> catch(ccl_resolve_type(X, RT), _, fail) ; RT = RT0 ), RT = base(_, [S]), ( S = struct(T1, _) ; S = union(T1, _) ),
    ( ( RA0 = ref(_, Y) ; RA0 = rref(_, Y) ) -> catch(ccl_resolve_type(Y, RA), _, fail) ; RA = RA0 ), RA = base(_, [S2]), ( S2 = struct(T2, _) ; S2 = union(T2, _) ), T1 \== T2,
    \+ ( cpp_class_of_type(RT, C), ( cpp_has_ctors(C) ; cpp_lib_class(C) ) ),
    \+ ( cpp_class_of_type(RA, CA), ( cpp_lib_class(CA) ; cpp_converts_out(CA) ; cpp_class_of_type(RT, CT), cpp_derives(CA, CT) ) ).
cpp_scalar_for_plain_class(RT0, RA) :- ( ( RT0 = ref(_, X) ; RT0 = rref(_, X) ) -> catch(ccl_resolve_type(X, RT), _, fail) ; RT = RT0 ), RT = base(_, [S]), ( S = struct(_, _) ; S = union(_, _) ),
    cpp_scalar_kind(RA), \+ ( cpp_class_of_type(RT, C), ( cpp_has_ctors(C) ; cpp_lib_class(C) ) ).
%% ... AND A CLASS OF THE PROGRAM'S WITH CONSTRUCTORS THAT NONE MAKES OF THE ARGUMENT (1.6.214; [over.best.ics]/4, [class.conv.ctor]/1): `f(t)' of
%% `void f(S)' over `S(int)' and a T was the lowering's `no conversion from 'T' to 'S'', where clang++ says `no matching function for call to
%% 'f''. The argument is a scalar or another class, no base's and with no conversion function; a constructor takes it where its one parameter
%% does by the pairs' rules, or is the argument's class or a base of it: a second conversion of a user's is none. A constructor template and
%% one with an ellipsis are asked not
cpp_class_arg_none(PT0, A) :- cpp_class_arg_none(PT0, A, copy).
cpp_class_arg_none(PT0, A, How) :- nonvar(A), A \= init(_), cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), cpp_class_of_type(PT, C), cpp_has_ctors(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, ctor, _, _), _, fail), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT),
    ( cpp_record_type(AT) -> cpp_other_class(PT, AT) ; catch(ccl_resolve_type(AT, RA), _, fail), ( cpp_scalar_kind(RA) -> true ; RA = arr(_, _) ) ),
    cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(ctor(_, Qs, Ps, _, _), Ms), \+ ( How == copy, memberchk(explicit, Qs) ), ( cpp_ctor_va_q(Qs) -> true ; Ps = [P|_], cpp_arity_fits(Ps, 1), cpp_param_type_of(P, PT2), \+ cpp_ctor_param_none(How, PT2, P, A, AT) ) ).
%% ... A CAST'S CONSTRUCTOR TAKES A USER'S CONVERSION TOO (1.6.214; [dcl.init.general]/16.6.2: direct-initialization): `Par(s)' of `explicit Par(std::string_view)' over a
%% `const char *s' was refused, valid C++: a library class's parameter is asked not, and one of the program's as its own copy-initialization; `Wr(5)' over `Wr(Tr)' and `Tr(int)' as `(Wr)5' and `static_cast<Wr>(5)' (cpp_cast_by_arg/4)
cpp_cast_by_arg(Ctx, T0, X, C) :- \+ T0 = ref(_, _), \+ T0 = rref(_, _), cpp_type(T0, T), cpp_class_of_type(T, C), cpp_has_ctors(C), \+ cpp_lib_class(C), cpp_unevaluated(cpp_expr(Ctx, X, X1)), cpp_class_arg_none(T, X1, copy), \+ cpp_class_arg_none(T, X1, cast), !.
cpp_ctor_param_none(How, PT0, P, A, AT) :- ( cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), cpp_record_type(PT) -> \+ ( cpp_record_type(AT), \+ cpp_other_class(PT, AT) ), \+ ( How == cast, cpp_class_of_type(PT, CP), ( cpp_lib_class(CP) ; cpp_has_ctors(CP), \+ cpp_class_arg_none(PT, A) ) )
    ; cpp_int_ptr_misfit([P], [A]) ).
cpp_other_class(PT, AT) :- cpp_pointee_kind(PT, class(C)), cpp_pointee_kind(AT, class(D)), D \== C, \+ catch(cpp_derives(D, C), _, fail), \+ cpp_lib_class(D), \+ cpp_converts_out(D).
%% ... AND AN RVALUE FOR A NON-CONST LVALUE REFERENCE (1.6.49; [dcl.init.ref]/5: an lvalue reference to a type that is not const,
%% or const and volatile, binds an lvalue alone): `r(0)' and `r(g())' of `void r(int &)' over `int g()', `r(std::move(a))', `r(0)'
%% of `void r(int *&)' and of `void r(int (&)[3])' and of `void r(const volatile int &)' -- a prvalue or an xvalue of a scalar, a
%% pointer or an array type. They built, the reference bound to a temporary, and the array's met LLVM's parser, `invalid cast
%% opcode for cast from 'i32' to '[3 x i32]''. An argument of a class is not asked: a class's prvalue may give an lvalue through
%% its conversion function, `operator int &()'
cpp_rvalue_lref_pair(PT0, A) :- ccl_resolve_type(PT0, ref(_, T0)), ccl_resolve_type(T0, T), \+ cpp_binds_rvalue(T), T \= fn(_, _, _),   % a function's name is an lvalue, qualified too (1.6.135; [dcl.init.ref]/5.1): `void (&e)(int) = std::exit;', `ns::S (&m)(int) = ns::make;' and `call(ns::make, 6)' for such a parameter were refused, a qualified name no lvalue of cpp_arg_lvalue/1
    cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), \+ cpp_record_type(AT1), \+ cpp_arg_lvalue(A), !.
cpp_binds_rvalue(arr(_, E0)) :- !, ccl_resolve_type(E0, E), cpp_binds_rvalue(E).
cpp_binds_rvalue(T) :- ( T = base(Q, _) ; T = ptr(Q, _) ; T = memptr(_, Q, _) ), memberchk(const, Q), \+ memberchk(volatile, Q), !.
%% ... AND AN LVALUE OF ANOTHER TYPE OR OF MORE QUALIFIERS (1.6.51; [dcl.init.ref]/5: an lvalue reference binds an lvalue of its
%% own type with no fewer qualifiers, and a const one, not volatile, binds a temporary of an unrelated type, which an object of
%% its own type with more qualifiers is not): `r(a)' of `void r(double &)' over an `int a' bound the int's bytes as a double,
%% and so did `long long &' over a long, `int &' over a const int and over an enumeration, `const int &' over a volatile int,
%% `const int *&' over an `int *' and `char (&)[4]' over a string literal -- clang++'s `no matching function for call to 'r''.
%% A class of the argument is not asked: a derived class binds its base's reference, and a class converts by its functions.
%% A CLASS OF THE PARAMETER IS ASKED, ITS ARGUMENT NO CLASS (1.6.56): an lvalue of a scalar, a pointer or an enumeration is
%% no object of the class, and the class's constructors make a temporary, which a non-const lvalue reference binds not --
%% `f(x)' of `void f(S &)' over an `int x' built and wrote the int's bytes as an S; clang++'s `no matching function for call
%% to 'f'', and a member's `non-const lvalue reference to type 'S' cannot bind to a value of unrelated type 'int''. A const
%% class binds the temporary (cpp_binds_rvalue/1)
cpp_lvalue_lref_pair(PT0, A) :- cpp_lvalue_lref_kind(PT0, A, _).
cpp_lvalue_lref_pair(PT0, A) :- cpp_lit_lref_kind(PT0, A, _, _, _).
cpp_lvalue_lref_kind(PT0, A, K) :- \+ ( compound(A), nb_getval('$cpp_in_lib', no), cpp_fn_set_src(A), cpp_set_takes(A, PT0) ), ccl_resolve_type(PT0, ref(_, T0)), cpp_lref_target(T0, T),
    cpp_lref_src(A, AT1), ccl_resolve_type(AT1, U), \+ cpp_record_type(U), cpp_arg_lvalue(A),
    (   cpp_record_type(T) -> \+ cpp_binds_rvalue(T), K = unrelated
    ;   cpp_lref_related(T, U) -> cpp_lref_dropped(T, U, Ds), Ds \== [], ( T = arr(_, _), cpp_binds_rvalue(T) -> K = lvalue ; K = drops(Ds) )
    ;   \+ cpp_binds_rvalue(T), ( cpp_lref_similar(T, U) -> K = incompatible ; K = unrelated ) ), !.
%% ... A CLASS'S OBJECT OF MORE QUALIFIERS (1.6.214; [dcl.init.ref]/5.1): `tr(r)' of `void tr(S &)' over a `const S &r', a member of a const object, `*this' of a const
%% member function and a derived class's const object built, and the function wrote through it. The program's code alone
cpp_lvalue_lref_kind(PT0, A, drops(Ds)) :- nb_getval('$cpp_in_lib', no), ccl_resolve_type(PT0, ref(_, T0)), cpp_lref_target(T0, T), cpp_record_type(T),
    cpp_lref_src(A, AT1), ccl_resolve_type(AT1, U), cpp_record_type(U), cpp_arg_lvalue(A), cpp_static_class(T, CT), cpp_static_class(U, CU), ( CT == CU -> true ; catch(cpp_derives(CU, CT), _, fail) ),
    cpp_lref_dropped(T, U, Ds), Ds \== [], !.
%% ... A CLASS'S PRVALUE, `tr(mks());' and `tr(S(1));', AND AN OBJECT OF ANOTHER CLASS that neither derives from the parameter's nor has a conversion
%% function to an lvalue reference (1.6.214; [dcl.init.ref]/5.1): the initialization's rules of 1.6.133 and 1.6.134, which a call's argument was not asked; the
%% function wrote into the temporary, or into the other object's bytes
cpp_lvalue_lref_kind(PT0, A, K) :- nb_getval('$cpp_in_lib', no), ccl_resolve_type(PT0, ref(_, T0)), cpp_lref_target(T0, T), cpp_record_type(T), \+ cpp_binds_rvalue(T), cpp_static_class(T, CT),
    ( cpp_class_temp_arg(A) -> V = temporary ; cpp_arg_lvalue(A), V = unrelated ), cpp_lref_src(A, AT1), ccl_resolve_type(AT1, U), cpp_record_type(U), cpp_static_class(U, CU),
    ( ( CT == CU ; catch(cpp_derives(CU, CT), _, fail) ) -> V == temporary, K = V ; \+ cpp_conv_to_lref(CU), ( cpp_conv_const_lref(CU, N) -> K = noconv(N) ; K = unrelated ) ), !.
%% ... AND A CLASS'S OBJECT FOR A SCALAR'S REFERENCE, `g(s)' of `void g(int &)' and through a pointer to one, where nothing converts it to an lvalue
cpp_lvalue_lref_kind(PT0, A, unrelated) :- nb_getval('$cpp_in_lib', no), ccl_resolve_type(PT0, ref(_, T0)), cpp_lref_target(T0, T), \+ cpp_record_type(T), T \= fn(_, _, _), \+ cpp_binds_rvalue(T),
    cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), ccl_resolve_type(AT1, U), cpp_record_type(U), ( cpp_class_temp_arg(A) -> true ; cpp_arg_lvalue(A) ), cpp_static_class(U, CU), \+ cpp_conv_to_lref(CU), !.
%% ... the argument's type, a path's object by the path's scope (1.6.279, cpp_ref_scoped_type/3): `std::ostream &o = std::cout;', an argument and a default argument `std::cout' were refused, valid
%% programs, since the `ostream' of cout's declaration names no type outside std
cpp_lref_src(A, T) :- cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, T0), cpp_ref_scoped_type(A, T0, T).
%% ... the referenced type, a template-id its instance (1.6.214): `void ins(Pt<Node> &t)' over a `Pt<Node> t' was `no matching function', the unresolved name taken for
%% a scalar's
cpp_lref_target(T0, T) :- cpp_type_or_self(T0, T1), ccl_resolve_type(T1, T), \+ ( T = base(_, [S]), compound(S), S = tmpl(_, _) ).
cpp_class_temp_arg(A) :- ( A = compound_lit(_, _) ; A = stmt_expr(block(Is)), last(Is, expr(_, id(T))), atom(T), ( sub_atom(T, 0, _, _, '$tmp_') ; sub_atom(T, 0, _, _, '$tmpv') ) ; cpp_prvalue_call(A) ; catch(cpp_prvalue_class(A, _, _), _, fail) ; A = call(id(F), _), atom(F), catch(ccl_declared(F, fn(R, _, _)), _, fail), R \= ref(_, _), R \= rref(_, _), catch(ccl_resolve_type(R, RR), _, fail), cpp_record_type(RR) ), !.   % (a plain struct's value too)
cpp_lref_related(arr(N, E0), arr(M, F0)) :- !, N == M, ccl_resolve_type(E0, E), ccl_resolve_type(F0, F), cpp_lref_related(E, F).
cpp_lref_related(T, U) :- T = fn(_, _, _), U = fn(_, _, _), cpp_type_or_self(T, fn(R1, Ps1, V1)), cpp_type_or_self(U, fn(R2, Ps2, V2)), \+ cpp_fntype_detail(R1, Ps1, V1, R2, Ps2, V2, _), !.   % a function's type by what its names mean (1.6.214): `S (&r)(int) = make;' of `using T = S; T make(int);' was of an unrelated type
cpp_lref_related(T, U) :- ir_unqual(T, UT), ir_unqual(U, UU), cpp_same_type(UT, UU), !.
%% two pointers that differ only in the qualifiers of a lower level, `const int *' and `int *' ([conv.qual]/2), are clang++'s
%% `... not permitted due to incompatible qualifiers' for a member, not `unrelated'
cpp_lref_similar(T, U) :- cpp_deep_unqual(T, T1), cpp_deep_unqual(U, U1), cpp_same_type(T1, U1), !.
cpp_deep_unqual(ptr(_, P0), ptr([], P)) :- !, catch(once(ccl_resolve_type(P0, P1)), _, fail), cpp_deep_unqual(P1, P).
cpp_deep_unqual(base(_, S), base([], S)) :- !.
cpp_deep_unqual(T, T).
cpp_lref_dropped(T, U, Ds) :- cpp_cv_quals(T, QT), cpp_cv_quals(U, QU), findall(Q, ( member(Q, [const, volatile]), memberchk(Q, QU), \+ memberchk(Q, QT) ), Ds).
cpp_cv_quals(arr(_, E0), Qs) :- !, ccl_resolve_type(E0, E), cpp_cv_quals(E, Qs).
cpp_cv_quals(T, Qs) :- ( ( T = base(Q, _) ; T = ptr(Q, _) ; T = memptr(_, Q, _) ) -> findall(X, ( member(X, Q), memberchk(X, [const, volatile]) ), Qs) ; Qs = [] ).
%% ... AND A MEMBER FUNCTION'S (1.6.51): the member that the call chose takes such an rvalue for such a parameter -- clang++'s
%% `non-const lvalue reference to type 'int' cannot bind to a temporary of type 'int'' where the class has the one member of
%% the name, `no matching member function for call to 'm'' where it has more -- through `.', `->', a static's qualified call
%% and a member's own call of its class's member; an lvalue of another type is `... cannot bind to a value of unrelated type
%% 'int'', one of more qualifiers `binding reference of type 'int' to value of type 'const int' drops 'const' qualifier' (of an
%% array for a const reference, `reference to type 'const int[3]' could not bind to an lvalue of type 'volatile int[3]'').
%% A pointer of other qualifiers at a lower level is `... not permitted due to incompatible qualifiers', and a volatile
%% reference's words are `volatile lvalue reference to type ...' where the others' are `non-const lvalue reference'.
%% Each built, the reference bound to a temporary or to the bytes of the other type. The program's code alone
cpp_member_lref_check(C, M, Name, As) :- cpp_member_lref_check(C, M, Name, As, yes).
cpp_member_lref_check(C, M, Name, As, Obj) :-
    (   nb_getval('$cpp_in_lib', no), catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), cpp_lref_misfit(Ps, As, K, RT, AT)
    ->  (   findall(x, cpp_class_method(C, M, _, _, _, _), [_, _|_]) -> cpp_refuse_nomember(C, M, As, Obj)
        ;   catch(ir_type_aka(RT, RS), _, fail), catch(cpp_null_aka(AT, AS), _, fail) -> cpp_lref_words(K, RT, RS, AS, W0), cpp_passing(C, M, Ps, As, W0, W), cpp_refuse_prog(W)
        ;   cpp_refuse_nomember(C, M, As, Obj) )
    ;   nb_getval('$cpp_in_lib', no), catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), cpp_plain_class_misfit(Ps, As, PT, A)   % ... AND A SCALAR FOR A CLASS THAT HAS NO CONSTRUCTOR (1.6.59): clang++'s words of the argument, where one candidate stands
    ->  (   findall(x, cpp_class_method(C, M, _, _, _, _), [_, _|_]) -> cpp_refuse_nomember(C, M, As, Obj)
        ;   catch(cpp_plain_class_words(PT, A, W0), _, fail) -> cpp_passing(C, M, Ps, As, W0, W), cpp_refuse_prog(W)
        ;   cpp_refuse_nomember(C, M, As, Obj) )
    ;   true ).
cpp_plain_class_misfit([P|Ps], [A|As], PT, AA) :-
    (   cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT1), catch(ccl_resolve_type(PT1, RT), _, fail), cpp_arg_type(A, AT0), ccl_unref(AT0, AT), catch(ccl_resolve_type(AT, RA), _, fail), cpp_value_for_plain_class(RT, RA)
    ->  PT = RT, AA = A
    ;   cpp_plain_class_misfit(Ps, As, PT, AA) ).
cpp_plain_class_words(RT, A, W) :- cpp_arg_type(A, AT0), ccl_unref(AT0, AT), ir_type_aka(AT, AS),
    (   ( RT = ref(_, X) ; RT = rref(_, X) ) -> ir_type_aka(X, RS), ( cpp_record_type(AT) -> W = cpp_no_conversion(initializing, AS, RS) ; cpp_lvalue(A) -> W = ref_lvalue_bind(RS, AS) ; W = ref_rvalue_bind(RS, AS) )   % a class's, which a conversion could have made, clang++'s `no viable conversion' (1.6.60)
    ;   ir_type_aka(RT, RS), W = cpp_no_conversion(initializing, AS, RS) ).
%% ... A CALL THROUGH A POINTER OR A REFERENCE TO A FUNCTION (1.6.214; [dcl.init.ref]/5.1): `fp(3)' and `fp(ci)' of `void (*fp)(int &)' and `fs(cs)' of
%% `void (*fs)(S &)', a member's, a typedef's and a pointer to a member's, built and the function wrote into the temporary or the const object
cpp_ptr_lref_misfit(F, As, W) :- nb_getval('$cpp_in_lib', no), \+ ( F = id(N), catch(ccl_declared(N, fn(_, _, _)), _, fail) ), catch(cpp_callee_params(F, Ps), _, fail), cpp_params_lref_misfit(Ps, As, W), !.
cpp_params_lref_misfit(Ps, As, W) :- nb_getval('$cpp_in_lib', no), catch(cpp_lref_misfit(Ps, As, K, RT, AT), _, fail),
    ir_type_aka(RT, RS), cpp_null_aka(AT, AS), cpp_lref_words(K, RT, RS, AS, W), !.
cpp_lref_misfit([P|_], [A|_], K, RT, AT) :- cpp_param_type_of(P, PT0), cpp_lit_lref_kind(PT0, A, K, RT, AT), !.
cpp_lref_misfit([P|Ps], [A|As], K, RT, AT) :-
    (   cpp_param_type_of(P, PT0), ( catch(cpp_rvalue_lref_pair(PT0, A), _, fail) -> K = temporary ; catch(cpp_lvalue_lref_kind(PT0, A, K0), _, fail), ( K0 == unrelated, cpp_class_temp_arg(A) -> K = temporary ; K = K0 ) )   % a temporary of another class is a temporary (1.6.214)
    ->  ccl_resolve_type(PT0, ref(_, RT)), cpp_arg_type(A, AT0), ccl_unref(AT0, AT)
    ;   cpp_lref_misfit(Ps, As, K, RT, AT) ).
%% ... a string literal, an lvalue of its array (1.6.214; [expr.prim.literal]/1): `b("x")' of `void b(const char (&)[3])' built, the function reading past the
%% literal, and `m.m("x")' of `void m(char &)' named a temporary `const char *'
cpp_lit_lref_kind(PT0, A, K, RT, LT) :- nb_getval('$cpp_in_lib', no), cpp_string_literal(A, LT), catch(( ccl_resolve_type(PT0, ref(_, RT)), once(ccl_resolve_type(RT, RR)) ), _, fail), cpp_lit_ref_misfit(PT0, RT, RR, LT, '', W),
    ( W = lose(_, _, _) -> K = drops([const]) ; cpp_binds_rvalue(RR) -> K = lvalue ; K = unrelated ).
cpp_lref_words(temporary, RT, R, A, ref_temp_bind(V, R, A)) :- cpp_lref_word(RT, V).
cpp_lref_words(unrelated, RT, R, A, ref_unrelated_bind(V, R, A)) :- cpp_lref_word(RT, V).
cpp_lref_words(noconv(N), _, R, A, W) :- cpp_noted(no_viable_conversion(A, R), [N], W).
cpp_lref_words(incompatible, _, R, A, ref_quals_bind(R, A)).
cpp_lref_words(lvalue, _, R, A, ref_lvalue_bind(R, A)).
cpp_lref_words(drops(Ds), _, R, A, ref_drops_bind(R, A, Q, N)) :- atomic_list_concat(Ds, ' ', Q), ( Ds = [_] -> N = qualifier ; N = qualifiers ).
cpp_lref_word(RT, V) :- ( catch(once(ccl_resolve_type(RT, R)), _, fail), cpp_cv_quals(R, Qs), memberchk(volatile, Qs) -> V = 'volatile' ; V = 'non-const' ).   % `volatile' is an operator: quoted
cpp_null_aka(T, 'std::nullptr_t') :- ccl_nullptr_type(T), !.   % clang++ spells it `std::nullptr_t' (1.6.74)
cpp_null_aka(T, S) :- T = base(Q, [typedef(C)]), ( Q == [] ; Q == [const] ), atom(C), sub_atom(C, 0, 7, _, 'lambda.'), catch(cpp_closure_spelled(C, S0), _, fail), !, ( Q == [] -> S = S0 ; atom_concat('const ', S0, S) ).   % a closure by its place (1.6.196): a candidate's note had `lambda.1_mj13gj'
cpp_null_aka(T, S) :- ir_type_aka(T, S).
%% ... AND A CALL THROUGH AN OBJECT'S operator() (1.6.56; [over.call.object]/1, [dcl.init.ref]/5): the operator that the call
%% chose takes 1.6.49's rvalue and 1.6.51's lvalue of another type or of more qualifiers for its non-const lvalue reference
%% no more than a function does -- `l(a)' of `[](int &x)' over a long built and wrote the int's bytes into the long, and so
%% did a const int, a literal and a class `F' with `operator()(int &)'; clang++'s `no matching function for call to object
%% of type 'F'', a closure's type `(lambda at FILE:LINE:COLUMN)' (cpp_closure_spelled/2). A local, a closure called where
%% it is made, an aggregate temporary, a data member through an object, a pointer or this, an object through `*p' or `a[i]', and
%% a base's operator(); the program's code alone
cpp_object_lref_check(X, C, Name, As) :- ( cpp_object_misfit(X, C, Name, As, W) -> cpp_refuse_prog(W) ; cpp_object_lref_check(C, Name, As) ).
%% ... AND ONE THAT AN ARGUMENT MISFITS BY ITS TYPE, WHERE NO operator() OF THE CLASS TAKES THE CALL (1.6.214): `g("x")' over `operator()(int)' and
%% `operator()(int *, int = 0)' was built, the address's bits the integer
cpp_object_misfit(X, C, Name, As, W) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, operator('()'), _, _), _, fail), catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), cpp_arg_misfit_words(Ps, As, _),
    length(As, K), ( catch(cpp_obj_const(X, const), _, fail) -> Cn = yes ; Cn = no ),
    \+ ( cpp_method_params(C, operator('()'), Qs1, Ps1, V1), ( Cn == no -> true ; memberchk(const, Qs1) ), cpp_count_takes(Ps1, V1, K), \+ cpp_arg_misfit_words(Ps1, As, _) ), cpp_object_call_words(X, As, W).
cpp_object_lref_check(C, Name, As) :-
    (   nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), cpp_misfit_param(Ps, As, _, _)   % ... an rvalue reference for an lvalue too (1.6.214): `s(i)' of `operator()(int &&)' moved out of i
    ->  ( cpp_closure_spelled(C, S) -> true ; dr_class_spelled(C, S) ), cpp_refuse_prog(no_matching_object_call(S))
    ;   true ).
%% A CLOSURE'S TYPE IN clang++'S WORDS, `(lambda at FILE:LINE:COLUMN)' (1.6.56): its introducer's line and column, found in the
%% text from the line of the statement that made it -- the Kth introducer there, where the closure is the Kth that the
%% statement's line made ('$cpp_closure_at'/3); a line with no `;' goes on to the next, as a source location's place does
%% (cpp_srcloc_find/7). A `[' is an introducer where no name, number, literal, `)' or `]' stands before it and it is no
%% attribute's `[['
%% ... in the program's own header by that file's name and line, and one that a macro writes at the macro's name (1.6.196): they were `(lambda at
%% f.cpp:67108866:1)' and at the line's first column
cpp_closure_spelled(C, S) :- cpp_closure_place(C, File, L, Col), ( ccl_presumed(File, L, PF, PL) -> true ; PF = File, PL = L ), atomic_list_concat(['(lambda at ', PF, ':', PL, ':', Col, ')'], S).   % at #line's place (1.6.214)
cpp_closure_place(C, File, L, Col) :- '$cpp_closure_at'(C, File0, L0), findall(C1, '$cpp_closure_at'(C1, File0, L0), Cs),
    ( catch('$cpp_closure_seq'(C, Q), _, fail) -> findall(Q1, ( member(C1, Cs), '$cpp_closure_seq'(C1, Q1) ), Qs0), sort(Qs0, Qs), cpp_nth_of(Qs, Q, 1, K) ; cpp_nth_of(Cs, C, 1, K) ),   % the reader's own line and count of a lambda, one that two walks made too (1.6.214)
    ( ccl_line_plain(L0, File, L1) -> true ; File = File0, L1 = L0 ),
    ( cpp_lambda_place(File, L1, K, 0, L, Col) -> true ; cpp_src_line(File, L1, Text), atom_codes(Text, Cz), cpp_introducers(Cz, 0, none, Pz), length(Pz, NP), NP > 0, K1 is (K - 1) mod NP + 1, cpp_lambda_place(File, L1, K1, 0, L, Col) -> true   % (one that a second walk of its statement made, 1.6.214)
    ; L = L1, ( cpp_lambda_macro(File, L1, K, Col) -> true ; Col = 1 ) ), !.
cpp_lambda_macro(File, L, K, Col) :- catch(dr_tok_file(File, Ts), _, fail), findall(N, ( member(tok(id, N, L), Ts), atom(N), catch(pp_key(N, PK), _, fail), nb_current(PK, V), compound(V), once(( ck_sub_term(X, V), X == '[' )) ), Ns), nth1(K, Ns, M), cpp_src_line(File, L, Text), sub_atom(Text, C0, _, _, M), !, Col is C0 + 1.
cpp_nth_of([X|_], C, K, K) :- X == C, !.
cpp_nth_of([_|Xs], C, K0, K) :- K1 is K0 + 1, cpp_nth_of(Xs, C, K1, K).
cpp_lambda_place(File, L, K, N, Line, Col) :- N =< 20, cpp_src_line(File, L, Text), atom_codes(Text, Cs),
    cpp_introducers(Cs, 0, none, Ps), length(Ps, NP),
    (   K =< NP -> nth1(K, Ps, P0), Line = L, Col is P0 + 1
    ;   \+ memberchk(59, Cs), K1 is K - NP, L1 is L + 1, N1 is N + 1, cpp_lambda_place(File, L1, K1, N1, Line, Col) ).   % 59 `;'
cpp_introducers([], _, _, []).
cpp_introducers([91, 91|Cs], P, _, Ps) :- !, P1 is P + 2, cpp_introducers(Cs, P1, 91, Ps).   % 91 `[': an attribute's `[['
cpp_introducers([91|Cs], P, B, Ps) :- !, P1 is P + 1, ( cpp_subscript_before(B) -> Ps = Ps1 ; Ps = [P|Ps1] ), cpp_introducers(Cs, P1, 91, Ps1).
cpp_introducers([114, 101, 116, 117, 114, 110, X|Cs], P, _, Ps) :- memberchk(X, [32, 9, 91]), !, P1 is P + 6, cpp_introducers([X|Cs], P1, 59, Ps).   % `return [](int a) { ... }(1);', a name's end that is none (1.6.214)
cpp_introducers([X|Cs], P, B, Ps) :- P1 is P + 1, ( memberchk(X, [32, 9]) -> B1 = B ; B1 = X ), cpp_introducers(Cs, P1, B1, Ps).   % a blank keeps the character before it
cpp_subscript_before(B) :- integer(B), ( B >= 0'a, B =< 0'z ; B >= 0'A, B =< 0'Z ; B >= 0'0, B =< 0'9 ; memberchk(B, [95, 41, 93, 34, 39]) ), !.   % a name's, a number's, `_' `)' `]' `"' `''
%% ... the pointees, their qualifiers aside: a void pointer for another and a pointer that drops a qualifier are C's, which
%% ccllib's programs and texts are, built as C++ too -- `visit<show>(*v)' over a const variant handed its address to a plain
%% pointer, and a module's text gives malloc's result to a typed pointer (Not done)
%% ... A QUALIFICATION CONVERSION FITS (1.6.64; [conv.qual]/3): `const int *const *cpp = pp;' over `int **pp' was refused,
%% `cannot initialize a variable of type 'const int *const *' with an lvalue of type 'int **'', which clang++ takes
cpp_pointees_misfit(arr(K1, E1), arr(K2, E2)) :- !, ( catch(( ccl_const_eval(K1, V1), ccl_const_eval(K2, V2) ), _, fail), V1 \== V2 -> true ; nb_getval('$cpp_in_lib', no), cpp_deep_core(E1, C1), cpp_deep_core(E2, C2), C1 \== C2 -> true ; once(ccl_resolve_type(E1, R1)), once(ccl_resolve_type(E2, R2)), cpp_pointees_misfit(R1, R2) ).   % arrays (1.6.214): `f(&s)' of `char s[4]' called `f(int *)' beside `f(void *)', with no word
cpp_pointees_misfit(P, A) :- ( P = arr(_, _), X = A ; A = arr(_, _), X = P ), !, cpp_plain_pointee(X), \+ X = base(_, [void]).
%% ... a pointer to member (1.6.253): `int S::**p = &gi;', `&pd' of a `double S::*pd' and `int **q = &pm;' built, with no word. Two whose members' types are told apart by their words alone are the same one's class and type
cpp_pointees_misfit(P, A) :- ( P = memptr(_, _, X), Y = A ; A = memptr(_, _, X), Y = P ), !, \+ Y = base(_, [void]), ( Y = memptr(_, _, Z) -> ( P = memptr(C1, _, _), A = memptr(C2, _, _), cpp_memptr_tag(C1, K1), cpp_memptr_tag(C2, K2), K1 \== K2 -> true ; once(ccl_resolve_type(X, X1)), once(ccl_resolve_type(Z, Z1)), ( X1 = fn(_, _, _) -> \+ Z1 = fn(_, _, _) ; Z1 = fn(_, _, _) -> true ; ir_unqual(X1, X2), ir_unqual(Z1, Z2), cpp_plain_pointee(X2), cpp_plain_pointee(Z2), X2 \=@= Z2 ) ) ; cpp_plain_pointee(Y) ).
cpp_pointees_misfit(P, A) :- \+ P = base(_, [void]), \+ A = base(_, [void]), \+ P = fn(_, _, _), \+ A = fn(_, _, _), ir_unqual(P, UP), ir_unqual(A, UA),
    UP \=@= UA, \+ cpp_qual_conv(P, A), \+ ( cpp_class_of_type(A, CA), cpp_class_of_type(P, CP), catch(cpp_derives(CA, CP), _, fail) ), ( cpp_plain_pointee(UP), cpp_plain_pointee(UA) -> true ; cpp_inc_pointee(UP, UA) ).
%% ... TWO POINTERS UNDER THE POINTER (1.6.291; [conv.ptr]/3, [conv.qual]): `A **a = b;' over a `B **' and a `B *b[2]' of a derived class, and `const A **' of an `A **', were built with no word: a base's pointer and a const are
%% given at the first level alone. Each side's last type is a class by its key, or one of the language's own
cpp_pointees_misfit(P, A) :- nb_getval('$cpp_in_lib', no), P = ptr(_, _), A = ptr(_, _), cpp_deep_core(P, K1), cpp_deep_core(A, K2), ( K1 \== K2 -> true ; \+ cpp_qual_conv(P, A) ), !.
cpp_deep_core(T0, K) :- catch(once(ccl_resolve_type(T0, T)), _, fail), ( T = ptr(_, X) -> cpp_deep_core(X, K1), K = p(K1) ; T = base(_, S), ccl_is_arith(T) -> ccl_type_canon(base([], S), K) ; T = base(_, [S1]), ( catch(cpp_class_of_type(T, C), _, fail) -> true ; compound(S1), ( S1 = struct(C, _) ; S1 = union(C, _) ) ), atom(C), C \== anon, K = cls(C) ).
%% the class that a pointer to member's name means, a typedef's its own
cpp_memptr_tag(C, K) :- atom(C), T = base([], [typedef(C)]), ( catch(cpp_class_of_type(T, K0), _, fail) -> K = K0 ; catch(ccl_resolve_type(T, base(_, [struct(K0, _)])), _, fail) -> K = K0 ; K = C ).
cpp_plain_pointee(base(_, S)) :- is_list(S), \+ ( member(X, S), compound(X), functor(X, F, _), memberchk(F, [typedef, decltype, tmpl, scoped]) ), !.
cpp_plain_pointee(ptr(_, X)) :- ( X = fn(_, _, _) -> true ; cpp_plain_pointee(X) ).   % ... a pointer to a function among them (1.6.214): `int **q = &p;' over `int (*p)(int)' was built, no word
%% ... and a class that the program declares and defines not, beside another type (1.6.214): `struct Inc; A *a = in;' over an `Inc *in' was built, no word;
%% a class of the same last name is another spelling of it, a nested one's
cpp_inc_pointee(P, A) :- cpp_inc_side(P, KP), cpp_inc_side(A, KA), once(( KP = inc(_) ; KA = inc(_) )), arg(1, KP, NP), arg(1, KA, NA), NP \== NA.
%% ... with clang's note at the class's declaration, but under an assignment
cpp_inc_note(Site, P, A) :- ( Site \== assigning, cpp_inc_side(A, inc(N)), cpp_static_class(P, C) -> ( catch(dr_class_spelled(C, S), _, fail) -> true ; S = C ), nb_setval('$ir_fail_note', inc(N, S)) ; true ).
cpp_inc_side(base(_, [typedef(N)]), inc(N)) :- !, atom(N), catch(ir_cpp_incomplete_name(N), _, fail).
cpp_inc_side(T, of(N)) :- cpp_static_class(T, C), !, cpp_last_name(C, N0), atomic_list_concat(Ps, '.', N0), last(Ps, N).
cpp_inc_side(T, of(none)) :- T = base(_, _), ccl_is_arith(T).
%% the pointees P (the target's) and A (the source's), level 1 the pointee itself: from level 2 on the target holds each of
%% the source's qualifiers, and where a level's differ, the target is const at every level from 1 to the one before; the
%% first level's qualifiers are C's here, and the strict rule's below (cpp_strict_misfit/3)
cpp_qual_conv(P, A) :- P = ptr(_, _), A = ptr(_, _), cpp_qual_walk(P, A, 1, yes).
cpp_qual_walk(P, A, J, Consts) :- cpp_level_cv(P, Q2), cpp_level_cv(A, Q1),
    ( J > 1 -> forall(member(X, Q1), memberchk(X, Q2)), ( Q1 == Q2 -> true ; Consts == yes ) ; true ),
    ( memberchk(const, Q2) -> Consts1 = Consts ; Consts1 = no ),
    (   P = ptr(_, P1), A = ptr(_, A1) -> once(ccl_resolve_type(P1, RP)), once(ccl_resolve_type(A1, RA)), J1 is J + 1, cpp_qual_walk(RP, RA, J1, Consts1)
    ;   P = base(_, SP), A = base(_, SA), SP =@= SA ).
cpp_level_cv(arr(_, E0), Qs) :- !, once(ccl_resolve_type(E0, E)), cpp_level_cv(E, Qs).   % an array has its element's (1.6.214; [basic.type.qualifier]/5): `int (*p)[2] = &m;' over a `const int m[2]' built
cpp_level_cv(T, Qs) :- ( T = base(Q, _) ; T = ptr(Q, _) ), !, findall(X, ( member(X, Q), memberchk(X, [const, volatile]) ), Qs0), sort(Qs0, Qs).
%% C++'S OWN POINTER CONVERSIONS (1.6.64; [conv.ptr]/2, [conv.qual]/3; Not done since 1.6.28): a void pointer converts to no
%% other pointer, K other, and a pointer to one whose pointee drops a qualifier of its own, K quals -- `int *p = malloc(4);',
%% `int *p = &c;' over a `const int', built. In the program's C++ alone: a C file built as C++ (cicilang++ over NAME.c, as the
%% gates build ccllib's programs and C's fixtures) and a macro file's C text keep C's rule (cpp_cxx_strict/0)
cpp_strict_misfit(P, A, K) :- cpp_cxx_strict, \+ P = fn(_, _, _), \+ A = fn(_, _, _),
    (   A = base(_, [void]), \+ P = base(_, [void]) -> K = other
    ;   cpp_level_cv(P, QP), cpp_level_cv(A, QA), member(X, QA), \+ memberchk(X, QP) -> K = quals ).
cpp_cxx_strict :- \+ nb_current('$cpp_in_lib', yes), \+ nb_current('$cpp_c_callee', yes), \+ cpp_c_built_as_cpp, \+ cpp_ctext_fn_now.
cpp_c_built_as_cpp :- nb_current('$ccl_src_file', F), atom(F), ccl_lang_of_file(F, c), !.
cpp_ctext_fn_now :- nb_current('$cpp_cur_fn', N), atom(N), cpp_ctext_name(N).
%% C++'S CONVERSIONS OF A POINTER TO A FUNCTION (1.6.66; [conv.ptr]/2, [conv.fctptr], [expr.static.cast]/5): a void pointer converts
%% to no pointer to a function, K voidfn, nor a function or a pointer to one to a void pointer, K other, and a function that is
%% not noexcept to no pointer to a noexcept one, K nx -- `void (*f)() = v;', `v = g;' and `void (*p)() noexcept = g;' built. P is the
%% target pointer's pointee, RB the source's type, resolved, B the source; a function declared noexcept is noted by its name
%% (ccl_nothrow/1), its type the plain one. In the program's C++ alone (cpp_cxx_strict/0), a null pointer constant aside
cpp_fnptr_misfit(P, RB, B, K) :- cpp_cxx_strict, ( RB = fn(_, _, _) -> PB = RB ; ( RB = ptr(_, PB0) ; RB = arr(_, PB0) ), catch(once(ccl_resolve_type(PB0, PB)), _, fail) ),
    (   P = fn(_, _, _), PB = base(_, [void]) -> K = voidfn
    ;   P = base(_, [void]), PB = fn(_, _, _) -> K = other
    ;   ( PB = fn(_, _, _) -> \+ P = fn(_, _, _), cpp_objptr_target(P) ; P = fn(_, _, _), cpp_objptr_target(PB) ), \+ cpp_fn_set_src(B) -> ( RB = ptr(_, _) -> K = ptrptr ; K = other )   % ... A FUNCTION FOR A POINTER TO AN OBJECT, AND THE OTHER WAY (1.6.214; [conv.func]/1): `int *p = f;' was built in a block, with no word
    ;   P = fn(RP, PsP, VP), PB = fn(RS, PsS, VS), \+ cpp_fn_set_src(B), \+ ( ( B = addr(B1) -> true ; B1 = B ), cpp_fn_template_ref(B1, TF), cpp_target_deduces(TF, P) ), cpp_fntype_detail(RP, PsP, VP, RS, PsS, VS, D) -> K = fntype(D)   % ... AND A FUNCTION OF ANOTHER TYPE (1.6.73), an overload set aside: its target chooses
    ;   P = fn(_, _, VP), PB = fn(_, _, VB), cpp_fn_nx(VP), \+ cpp_fn_nx(VB), \+ cpp_nx_source(B) -> K = nx ), !.
cpp_objptr_target(P) :- P = base(_, [S]), ( atom(S), \+ memberchk(S, [void, auto, decltype_auto]) -> true ; compound(S), functor(S, F, _), memberchk(F, [struct, union, enum]) ), !.
cpp_objptr_target(P) :- ( P = base(_, [_, _|_]) ; P = ptr(_, _) ; P = arr(_, _) ), !.
cpp_fn_nx(V) :- nonvar(V), V = q(_, Ms), is_list(Ms), memberchk(noexcept, Ms).
%% ... AND A FUNCTION OF ANOTHER TYPE FOR A POINTER TO A FUNCTION (1.6.73; [conv.func]/1, [dcl.init.general]/16.9): `int (*p)(int)
%% = g;' over `void g(double)' built, and so did `take(g)' and a member's `a.take(g)'; the detail is clang++'s, in its order --
%% the count of the parameters, then the first parameter whose type differs (its top-level qualifiers aside), then the
%% result -- and none where an ellipsis alone differs. D is count(Np, Ns), param(I, Tp, Ts), ret(Tp, Ts) or none
cpp_fntype_detail(RP, PsP, VP, RS, PsS, VS, D) :- length(PsP, NP), length(PsS, NS),
    (   ( ccl_fn_convs(RP, CP) -> true ; CP = [] ), ( ccl_fn_convs(RS, CS) -> true ; CS = [] ), CP \== CS -> D = none   % another calling convention (1.6.214)
    ;   NP =\= NS -> D = count(NP, NS)
    ;   nth1(I, PsP, P1), nth1(I, PsS, P2), cpp_param_type_of(P1, T1), cpp_param_type_of(P2, T2), \+ cpp_fn_param_same(T1, T2) -> D = param(I, T1, T2)
    ;   cpp_fn_var_of(VP, XP), cpp_fn_var_of(VS, XS), XP \== XS -> D = none
    ;   \+ cpp_fn_type_same(RP, RS) -> D = ret(RP, RS) ), !.
cpp_fn_param_same(T1, T2) :- ( cpp_param_pointer(T1, U1) -> true ; U1 = T1 ), ( cpp_param_pointer(T2, U2) -> true ; U2 = T2 ), cpp_fn_type_same(U1, U2).   % a parameter of array type is a pointer (1.6.214, ccl_canon_param/2)
cpp_param_pointer(T, ptr([], E)) :- catch(ccl_resolve_type(T, arr(_, E)), _, fail).
cpp_fn_type_same(T1, T2) :- catch(ccl_type_canon(T1, K1), _, fail), catch(ccl_type_canon(T2, K2), _, fail), ( K1 == K2 -> true ; cpp_top_unqual(T1, U1), cpp_top_unqual(T2, U2), catch(ccl_type_canon(U1, L1), _, fail), catch(ccl_type_canon(U2, L2), _, fail), L1 == L2 ), !.
cpp_fn_type_same(T1, T2) :- cpp_own_pointee_strip(T1, U1), cpp_own_pointee_strip(T2, U2), U1-U2 \== T1-T2, cpp_fn_type_same(U1, U2), !.   % A DEALLOCATION FUNCTION'S OWN BLOCK IS C++'S `void *' (1.6.148): `void (*dl)(void *) = &A::operator delete;' was `type mismatch at 1st parameter ('void *' vs 'void *')', its parameter the safe part's owner (cpp_alloc_own_params/4)
%% ... AND TWO TYPES ONE OF WHICH NAMES A PATH OR A TEMPLATE'S ARGUMENTS ARE COMPARED AS WHAT THEY NAME (1.6.214): `ap(g)' over `template <class F> int ap(F fn)'
%% and `int g(const std::string &)', and over `int g(const m::P &)' and `int g(G<char>)', was `no matching function for call to 'ap'', since F's was the type itself
cpp_fn_type_same(T1, T2) :- once(( ck_sub_term(X, T1-T2), compound(X), X = typedef(N), compound(N) )), cpp_type_or_self(T1, U1), cpp_type_or_self(T2, U2), U1-U2 \== T1-T2, cpp_fn_type_same(U1, U2), !.
cpp_own_pointee_strip(ptr(Q, base(Q2, S)), ptr(Q, base(Q3, S))) :- is_list(Q2), memberchk(own, Q2), !, subtract(Q2, [own], Q3).
cpp_own_pointee_strip(T, T).
cpp_top_unqual(base(Q, S), base(Q1, S)) :- !, exclude(compound, Q, Q0), subtract(Q0, [const, volatile, static, inline, constexpr, constinit, thread_local], Q1).   % a declaration's attribute, `unavailable(L, M, N)', rides in its result's qualifiers, and a static member's storage in those of its pointee's (1.6.300): an instance's `static constexpr int (*p)(int) = sq;' was `different return type ('int' vs 'int')' in every version
cpp_top_unqual(ptr(Q, T), ptr(Q1, T)) :- !, exclude(compound, Q, Q0), subtract(Q0, [const, volatile], Q1).
cpp_top_unqual(memptr(C, Q, T), memptr(C, Q1, T)) :- !, subtract(Q, [const, volatile], Q1).   % (1.6.285)
cpp_top_unqual(ref(Q, T), ref(Q1, T)) :- !, exclude(compound, Q, Q1).   % its tie (1.6.214)
cpp_top_unqual(T, T).
%% an overload set named as the source, bare, qualified or by its address ([over.over]): the target chooses among its members,
%% and the type of its first declaration is none of the conversion's (nsvalues.cpp, overloadset.cpp, varoverload.cpp)
cpp_fn_set_src(B) :- ( compound(B), B = addr(B1) -> true ; B1 = B ), compound(B1), ( B1 = id(F) ; B1 = scoped(P0, F0), atom(F0), \+ cpp_no_ns_scope(P0), ( nb_getval('$cpp_in_lib', no), cpp_ns_key(P0, F0, F) -> true ; F = F0 ) ), atom(F), ( B1 = scoped(_, _), nb_getval('$cpp_in_lib', no) -> true ; \+ cpp_local(F) ), \+ ( B1 = id(_), cpp_member_hides(F) ),   % (a path finds no local, 1.6.300)
   
    \+ ( B1 = id(_), cpp_using_object(F) ), ( cpp_fn_valset(F) -> true ; cpp_using_key(F, KF), cpp_fn_valset(KF) ), !.
%% ... a name of an enumeration or of a class, `F::f1' of `enum class F { f1 };' beside two functions f1 of the file (1.6.280): it was `address of overloaded function 'f1' does not match'
cpp_no_ns_scope(P) :- nb_getval('$cpp_in_lib', no), ( cpp_enum_scope(P) -> true ; catch(cpp_scope_class(P, _), _, fail) ), !.
%% ... a class's member hides the file's functions of its name in the bodies of its members and their lambdas ([basic.lookup.unqual]/8; 1.6.214)
cpp_member_hides(F) :- cpp_class_ctx(C), ( cpp_has_member(C, F) -> true ; cpp_closure_this(C, EC), cpp_has_member(EC, F) ), !.
cpp_fn_var_of(V, X) :- ( V == true -> X = true ; nonvar(V), V = q(W, _), W == true -> X = true ; X = false ).
cpp_fntype_words(classes(C, D), W) :- !, dr_class_spelled(C, S1), dr_class_spelled(D, S2), atomic_list_concat(['different classes (''', S1, ''' vs ''', S2, ''')'], W).   % (1.6.214, cpp_memptr_misfit/4)
cpp_fntype_words(count(NP, NS), W) :- !, atomic_list_concat(['different number of parameters (', NP, ' vs ', NS, ')'], W).
cpp_fntype_words(param(I, T01, T02), W) :- !, cpp_ordinal(I, O), ck_c_param_type(T01, T1), ck_c_param_type(T02, T2), ir_type_aka(T1, S1), ir_type_aka(T2, S2), atomic_list_concat(['type mismatch at ', O, ' parameter (''', S1, ''' vs ''', S2, ''')'], W).
cpp_fntype_words(quals(A, B), W) :- !, atomic_list_concat(['different qualifiers (', A, ' vs ', B, ')'], W).   % a member function's (1.6.214)
cpp_fntype_words(ret(T1, T2), W) :- !, ir_type_aka(T1, S1), ir_type_aka(T2, S2), atomic_list_concat(['different return type (''', S1, ''' vs ''', S2, ''')'], W).
cpp_fntype_words(classes(C, D), W) :- !, ir_type_aka(base([], [typedef(C)]), S1), ir_type_aka(base([], [typedef(D)]), S2), atomic_list_concat(['different classes (''', S1, ''' vs ''', S2, ''')'], W).
cpp_fntype_words(_, '').
cpp_ordinal(I, O) :- ( I mod 100 >= 11, I mod 100 =< 13 -> X = th ; I mod 10 =:= 1 -> X = st ; I mod 10 =:= 2 -> X = nd ; I mod 10 =:= 3 -> X = rd ; X = th ), atom_concat(I, X, O).
cpp_nx_source(B) :- ( B = id(N) ; B = addr(id(N)) ), atom(N), ( ccl_nothrow(N) -> true ; ccl_set_has('$cpp_nxfns', N) -> true ; nb_getval('$cpp_in_lib', no), cpp_set_nx_key(N) ), !.   % ... one of several overloads too (1.6.214): `int (*q)(int) noexcept = g;' over `int g(int) noexcept; int g(int, int);' was refused
%% ... AND AN ARGUMENT THAT A POINTER PARAMETER DOES NOT TAKE (1.6.66): 1.6.28's, 1.6.64's and these rules, for a template's parameter
cpp_ptr_misfit_pair(PT0, A) :- cpp_param_ref(PT0, PT), catch(ccl_resolve_type(PT, ptr(_, _)), _, fail), cpp_type_misfit_pair(PT0, A), !.
cpp_enum_type(base(_, S), E) :- member(X, S), compound(X), X = enum(E, _), !.
%% a class's, a plain struct's or an enumeration's type, whose operators may be the program's
cpp_closure_special(inst(_, S), C) :- !, cpp_closure_special(S, C).
cpp_closure_special(S, C) :- S =.. [fsig, K, C|_], memberchk(K, [ctor, dtor]).
cpp_op_type(T) :- cpp_rec_tag(T, _), !.
cpp_op_type(T) :- catch(ccl_resolve_type(T, R), _, fail), cpp_enum_type(R, _).
cpp_converts_out(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), ( M = method(_, _, _, operator(conv(_)), _, _, _) ; M = template(_, _, method(_, _, _, operator(conv(_)), _, _, _)) ), !.
cpp_converts_out(C) :- catch('$cpp_mt'(C, operator(conv(_)), _, _), _, fail), !.   % ... one by the members' registry (1.6.214; the file's scope asks it too)
cpp_converts_out(C) :- ( cpp_base_scope(C, B) ; cpp_direct_bases(C, Bs), member(B, Bs) ), cpp_converts_out(B), !.
cpp_converts_out(C) :- cpp_generic_closure(C), !.   % A CAPTURELESS GENERIC LAMBDA'S CLOSURE converts to a pointer to function by its conversion template (1.6.31; [expr.prim.lambda.closure]/9, cpp_generic_closure/1): `apply([](auto v) { return v * 3; }, 5)' of `int apply(int (*)(int), int)' was 1.6.28's misfit, `no matching function for call to 'apply'' (`genericfp.cpp', found by 1.6.28's nets)
%% ... A CONVERSION THAT IS NOT `explicit' AND TO NO CLASS (1.6.100; [dcl.init]/17.7, [class.conv.fct]/2, [over.match.conv]/1): a
%% copy-initialization of a scalar takes no explicit one and no class's, so a class whose conversions are each explicit or to a
%% class is `no viable conversion from 'P' to 'int'' for a scalar global or item (cpp_dyn_init_fits/2), where its item's words were
%% an assignment's, `assigning to 'int' from incompatible type 'P''
cpp_converts_implicitly(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), ( M = method(_, Q, _, operator(conv(CT)), _, _, _) ; M = template(_, _, method(_, Q, _, operator(conv(CT)), _, _, _)) ),
    \+ ( is_list(Q), memberchk(explicit, Q) ), \+ cpp_conv_to_class(CT), !.
cpp_converts_implicitly(C) :- cpp_base_scope(C, B), cpp_converts_implicitly(B), !.
cpp_converts_implicitly(C) :- cpp_generic_closure(C), !.
cpp_conv_to_class(CT) :- ( compound(CT), ( CT = ref(_, X) ; CT = rref(_, X) ) -> true ; X = CT ), catch(cpp_record_type(X), _, fail).
%% A CALL THROUGH A POINTER OR A REFERENCE TO A FUNCTION OF ANOTHER COUNT OF ARGUMENTS THAN ITS TYPE'S (0.302; [expr.call]/7) is
%% refused in the program's code in clang++'s words, which are C's (ir_arg_count/4): `g(1)' of `int (*g)(int, int)' passed
%% nothing for the second, and a struct's pointer member called with one too many passed it on
cpp_callee_count_wrong(F1, As, W) :- nb_getval('$cpp_in_lib', no), catch(ccl_type_of(F1, T0), _, fail), T0 \== unknown, catch(once(ccl_resolve_type(T0, T9)), _, fail), ccl_unref(T9, T1), ccl_resolve_type(T1, T2),
    ( T2 = ptr(_, FT) -> Who = params ; FT = T2, Who = callee(F1) ), catch(ccl_resolve_type(FT, fn(_, Ps, V0)), _, fail), length(As, M),
    ( ( V0 == true ; nonvar(V0), V0 = q(V1, _), V1 == true ) -> V = true ; V = false ), cpp_count_words(Who, Ps, V, M, W).
%% ... AND OF ARGUMENTS THAT ITS PARAMETERS DO NOT TAKE (1.6.214; [expr.call]/7, [dcl.init]): `f("x")' of a `double (*f)(int)', `v(lp, "x")' of a `void (*v)(int *,
%% const char *)' over a `long *', `r(3)' of a `void (&r)(int &)' and `h.f(k)' of a pointer member were built, with no word, the value's bits the parameter's
cpp_callee_count_wrong(F1, As, W) :- nb_getval('$cpp_in_lib', no), As \== [], catch(ccl_type_of(F1, T0), _, fail), T0 \== unknown, catch(once(ccl_resolve_type(T0, T9)), _, fail), ccl_unref(T9, T1), catch(once(ccl_resolve_type(T1, T2)), _, fail),
    ( T2 = ptr(_, FT) -> true ; FT = T2, \+ cpp_callee_named(F1) ), catch(once(ccl_resolve_type(FT, fn(_, Ps, _))), _, fail), cpp_callee_misfit(Ps, As, W).
cpp_callee_named(id(N)) :- atom(N), \+ cpp_local(N), \+ ( catch(ccl_tab_member('$ccl_gscope', N, T0), _, fail), catch(once(ccl_resolve_type(T0, T)), _, fail), ( T = ref(_, _) ; T = rref(_, _) ) ).
cpp_callee_misfit([P|Ps], [A|As], W) :-
    (   catch(cpp_lref_misfit([P], [A], K, RT, AT), _, fail) -> ir_type_aka(RT, RS), cpp_null_aka(AT, AS), cpp_lref_words(K, RT, RS, AS, W)   % a non-const reference's words first (clsref11.cpp)
    ;   cpp_arg_misfit_word(P, A, W0) -> W = W0
    ;   catch(cpp_arg_plain_words([P], [A], W0), _, fail) -> W = W0
    ;   cpp_callee_misfit(Ps, As, W) ).
%% ... IN CLANG++'S WORDS (1.6.26; its Sema's ConvertArgumentsForCall): `expected at least' where defaults or an ellipsis
%% stand, `at most' where defaults do, and a function's one parameter by its name, `single argument 'a' was not specified',
%% `at least argument 'a' must be specified', `expected at most single argument 'a', have 2 arguments' -- a pointer's
%% parameters are no declaration's, and their count alone is said. A function's name called was `expected 1, have 0'
cpp_count_words(Who, Ps, V, M, W) :- length(Ps, N), cpp_required(Ps, Min),
    (   M < Min -> ( ( Min < N ; V == true ) -> K = few_at_least ; K = few ), cpp_count_word(K, Who, Ps, Min, M, W)
    ;   M > N, V \== true -> ( Min < N -> K = many_at_most ; K = many ), cpp_count_word(K, Who, Ps, N, M, W) ).
cpp_count_word(K, callee(_), [P|_], 1, M, W) :- ir_param_named(P, Nm), !, cpp_count_word_one(K, Nm, M, W).
cpp_count_word(few, _, _, N, M, too_few_args(N, M)).
cpp_count_word(few_at_least, _, _, N, M, too_few_args_at_least(N, M)).
cpp_count_word(many, _, _, N, M, too_many_args(N, M)).
cpp_count_word(many_at_most, _, _, N, M, too_many_args_at_most(N, M)).
cpp_count_word_one(few, Nm, _, too_few_args_one(Nm)).
cpp_count_word_one(few_at_least, Nm, _, too_few_args_at_least_one(Nm)).
cpp_count_word_one(many, Nm, M, too_many_args_one(Nm, M)).
cpp_count_word_one(many_at_most, Nm, M, too_many_args_at_most_one(Nm, M)).
%% ... BUT A CLASS'S OPERATOR AND A LIBRARY CLASS'S MEMBER (1.6.27): an allocation function is static whether or not it is
%% declared so ([class.free]/1), and a new-expression that the class's refused falls to the global one -- `new B' over A's
%% `operator new' printed nothing of A's (classnew.cpp, vdelete.cpp) --, and a library class's static members are not all
%% marked static to the static road, `std::ios::sync_with_stdio(false)' (stdstreammisc.cpp, gnusource.cpp); 1.6.26's net
%% found the four
%% A CLASS'S MEMBER FUNCTIONS NAMED WITH THE CLASS THAT NONE TAKES (1.6.26), in clang++'s words in the program's code: one
%% function is called with the count words by its parameters as its class declares them, their defaults and its ellipsis
%% with them -- it was the lowering's `expected 2, have 0', which knew neither --; an overload set is `no matching function
%% for call to 'g'', and `no matching member function' where an object is at hand -- the
%% class's own or a base's member, or a closure's that captured this --; a member that is not static with no object at
%% hand is `call to non-static member function without an object argument', and in a closure that did not capture this
%% `'this' cannot be implicitly captured in this context'. They were `not lowered yet: undeclared('S.g')'. A set with a member
%% template is the set's words, its template's qualifiers its method's (1.6.27, cpp_mt_quals/2)
cpp_member_misfit(Ctx, C, M, As, W) :- nb_getval('$cpp_in_lib', no), atom(M), \+ cpp_lib_class(C), findall(Qs-Ps0-V0, cpp_class_method(C, M, Qs, _, Ps0, V0), L),
    findall(Qs, ( catch('$cpp_mt'(C, M, _, I), _, fail), cpp_mt_quals(I, Qs) ), TQs), ( L \== [] ; TQs \== [] ),
    ( forall(member(Qs-_-_, L), memberchk(static, Qs)), forall(member(Qs, TQs), memberchk(static, Qs)) -> St = static ; St = member ),
    ( Ctx \== none, ( catch(cpp_base_hops(Ctx, C, _), _, fail) -> true ; cpp_closure_this(Ctx, EC), catch(cpp_base_hops(EC, C, _), _, fail) ) -> Obj = yes ; Obj = no ),
    length(As, K),
    (   St == member, Obj == no -> ( Ctx \== none, cpp_closure_class(Ctx) -> W = this_not_captured, cpp_unthis_note(Ctx) ; W = nonstatic_no_object )
    ;   TQs == [], L = [_-Ps9-V0] -> cpp_out_shown(C, M, 0, Ps9, _, Ps0), ( V0 == true -> V = true ; V = false ), ( cpp_count_words(callee(id(M)), Ps0, V, K, W1) -> ( cpp_member_line(C, M, Ls) -> cpp_noted(W1, [n(in(C, Ls), ['''', M, ''' declared here'])], W) ; W = W1 ) ; cpp_arg_misfit_words(Ps0, As, W0) -> cpp_passing(C, M, Ps0, As, W0, W) ; cpp_arg_plain_words(Ps0, As, W) )   % ... and by an argument's type (1.6.64), with its parameter's note, twice of a value in braces (1.6.214)
    ;   ( TQs \== [] -> true ; \+ ( member(_-Ps1-V1, L), cpp_count_takes(Ps1, V1, K), \+ cpp_arg_misfit_words(Ps1, As, _) ) ), ( Obj == yes -> W = no_matching_member(M) ; W = no_matching_call(M) ) ).
%% a member template's qualifiers, its method's: the static road refused the call before this rule, so a set with one has no
%% candidate that takes it (1.6.27: `S::g()' over a static member template was `not lowered yet: undeclared('S.g')', and a
%% set of a plain member and a template had the plain one's count words)
cpp_mt_quals(method(_, Qs, _, _, _, _, _), Qs) :- !.
cpp_mt_quals(template(_, _, X), Qs) :- !, cpp_mt_quals(X, Qs).
cpp_mt_quals(_, []).
cpp_count_takes(Ps, V, K) :- ( V == true -> cpp_required(Ps, Min), K >= Min ; cpp_arity_fits(Ps, K) ).
%% A MEMBER FUNCTION'S ARGUMENT THAT ITS PARAMETER DOES NOT TAKE BY ITS TYPE (1.6.64; [over.match.viable]/4,
%% [dcl.init.general]/16.6): of the one member of the name, the argument's own words, as clang++ converts it -- `no viable
%% conversion from 'N' to 'int *'' for a class's value with no conversion, `cannot initialize a parameter of type 'int *'
%% with an rvalue of type 'long *'' for a pointer of another type, a void pointer or one that drops a qualifier --; of
%% several, none of which takes the call, `no matching member function for call to 'g'' where an object is at hand and `no
%% matching function for call to 'g'' where none is. Through an object, a pointer and `this', and a member's own call, in
%% its class or in a member defined out of it; a static's qualified call is cpp_member_misfit/5's. They were `use of
%% undeclared identifier 'g'', `not lowered yet: no_member(g, O)' and `argument_mismatch', or built over the pointer's
%% bits. The program's code alone, over the class's own members of the name and no member template
%% ... WHERE THE CALL FOUND ITS MEMBER, that member is asked, by its own parameters: it misfits, and no member of the class's own
%% of the name that takes the count takes the call -- a base's overload that a using-declaration brings in is no member of
%% the class's own list, and an own member that fits where the found one does not leaves the call as it was
cpp_member_ptr_check(C, M, Name, As, Obj) :- ( cpp_found_type_misfit(C, M, Name, As, Obj, W) -> ( cpp_src_words(cpp_found_type_misfit(C, M, Name, As, Obj, W1)) -> true ; W1 = W ), cpp_refuse_prog(W1) ; true ).
cpp_found_type_misfit(C, M, Name, As, Obj, W) :- nb_getval('$cpp_in_lib', no), atom(M), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, M, _, _), _, fail),
    catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), cpp_arg_misfit_words(Ps, As, W0), length(As, K),
    findall(Ps1-V1, ( cpp_method_params(C, M, _, Ps1, V1), cpp_count_takes(Ps1, V1, K) ), L), \+ ( member(Ps2-_, L), \+ cpp_arg_misfit_words(Ps2, As, _) ), findall(x, cpp_class_method(C, M, _, _, _, _), LA),
    ( LA = [_, _|_] -> cpp_member_none_word(C, M, As, Obj, W) ;   % ... several of the name, another count's among them (1.6.214)
      cpp_passing(C, M, Ps, As, W0, W) ).
%% ... A LIBRARY CLASS'S MEMBER TOO (1.6.214), where a pointer stands for a number's parameter of the member that the call found, or a number for a pointer's: `v.push_back("a")'
%% over a std::vector<int> was built, the text's address an int
cpp_found_type_misfit(C, M, Name, As, yes, no_matching_member(M)) :- nb_getval('$cpp_in_lib', no), atom(M), atom(C), cpp_lib_class(C), cpp_lib_misfit(Name, As), nb_setval('$ir_fail_note', gnotes([])).   % (no note of the library's candidates)
cpp_lib_misfit(Name, As) :- catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), nth0(I, As, A), nonvar(A), nth0(I, Ps, P), cpp_lib_misfit_one(P, A), !.
cpp_lib_misfit_one(P, A) :- cpp_param_type_of(P, PT0), catch(( ccl_unref(PT0, PT), once(ccl_resolve_type(PT, RT)), cpp_arg_type(A, AT0), AT0 \== unknown, ccl_unref(AT0, AT), once(ccl_resolve_type(AT, RA)) ), _, fail),
    (   ( ccl_is_integer(RT) ; ccl_is_float(RT) ), \+ ir_bool_type(RT), ( RA = ptr(_, _) ; RA = arr(_, _) ) -> true
    ;   RT = ptr(_, _), ( ccl_is_integer(RA) ; ccl_is_float(RA) ), \+ cpp_null_constant_arg(A) ).
cpp_null_constant_arg(A) :- ( A == nullptr -> true ; catch(ccl_const_eval(A, V), _, fail), V == 0 ), !.
%% ... a member's parameters as its class reads them (1.6.214): `s.two(p)' of an `int *' over `two(pointer)' and `two(pointer, int)' built, a class's
%% own typedef no type outside it
cpp_method_params(C, M, Qs, Ps, V) :- cpp_class_method(C, M, Qs, _, Ps0, V), ( catch(cpp_in_class(C, cpp_resolved_params(Ps0, Ps1)), _, fail) -> Ps = Ps1 ; Ps = Ps0 ).
%% ... AND WHERE IT FOUND NONE, the class's own members of the name: one is its count's words where the count does not take the
%% call (1.6.26's, `too many arguments to function call, expected single argument 'p', have 2 arguments'), else its argument's
cpp_member_type_misfit(C, M, As, Obj, W) :- cpp_src_words(cpp_member_type_misfit_(C, M, As, Obj, W)).
cpp_member_type_misfit_(C, M, As, Obj, W) :- nb_getval('$cpp_in_lib', no), atom(M), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, M, _, _), _, fail),
    findall(Ps0-V0, cpp_method_params(C, M, _, Ps0, V0), L), L \== [], length(As, K),
    (   L = [Ps9-V1] -> cpp_out_shown(C, M, 0, Ps9, _, Ps1), ( cpp_count_takes(Ps1, V1, K) -> ( cpp_arg_misfit_words(Ps1, As, W0), cpp_passing(C, M, Ps1, As, W0, W) -> true ; cpp_arg_plain_words(Ps1, As, W) ) ; ( V1 == true -> V = true ; V = false ), cpp_count_words(callee(id(M)), Ps1, V, K, W0), cpp_member_line(C, M, Ls), cpp_noted(W0, [n(in(C, Ls), ['''', M, ''' declared here'])], W) )
    ;   \+ ( member(Ps2-V2, L), cpp_count_takes(Ps2, V2, K), \+ cpp_arg_misfit_words(Ps2, As, _), \+ cpp_arg_plain_words(Ps2, As, _) ), cpp_member_none_word(C, M, As, Obj, W) ).
%% ... an argument of no pointer for one and of a pointer for none, `cannot initialize a parameter of type 'int' with an lvalue of type 'const
%% char[2]'' (1.6.196): the call found no member, `no member named 'k' in 'S''
cpp_arg_plain_words([P|_], [A|_], cpp_no_conversion(initializing, B, R)) :- cpp_param_type_of(P, PT0), catch(cpp_type(PT0, PT), _, fail), PT = base(_, _), cpp_class_of_type(PT, C), cpp_rc_no_one_ctor(C), catch(( cpp_arg_type(A, AT0), ccl_unref(AT0, AT) ), _, fail), ccl_is_arith(AT), !, cpp_rc_arg_word(A, B), ir_type_aka(PT, R0), cpp_ctx_short(R0, R).   % a class that no one value makes
cpp_arg_plain_words([P|Ps], [A|As], W) :- ( cpp_rc_plain_misfit(P, A, param_mismatch(R, none, B0)) -> ( A = str(_) -> cpp_rc_arg_word(A, B), Cat = lvalue ; B = B0, ( catch(cpp_lvalue(A), _, fail) -> Cat = lvalue ; Cat = rvalue ) ), W = param_mismatch(R, Cat, B) ; cpp_arg_plain_words(Ps, As, W) ).
cpp_arg_misfit_words([P|Ps], [A|As], W) :- ( cpp_arg_misfit_word(P, A, W0) -> W = W0 ; cpp_arg_misfit_words(Ps, As, W) ).
cpp_arg_misfit_word(P, A, W) :- cpp_param_type_of(P, PT), cpp_set_arg_misfit(PT, A), !, cpp_set_misfit(A, PT, W).   % an overload set's name, none of whose functions the parameter takes (1.6.214)
cpp_arg_misfit_word(P, A, W) :- A == nullptr, !, cpp_param_type_of(P, PT0), catch(ccl_resolve_type(PT0, RT0), _, fail), cpp_null_param_word(PT0, RT0, W).   % `nullptr' for a scalar (1.6.74), below
cpp_arg_misfit_word(P, A, W) :- cpp_braced_scalar_arg(P, A, X), !, cpp_braced_scalar_words(P, X, W).
cpp_arg_misfit_word(P, A, with_notes(W, Ns)) :- cpp_param_type_of(P, T0), catch(cpp_type(T0, T), _, fail), catch(cpp_del_conv(T, A, W, Ns), _, fail), !.   % ... a deleted constructor's conversion (1.6.214)
cpp_arg_misfit_word(P, A, W) :- nonvar(A), A = init(Items), is_list(Items), !, cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT1), ccl_unref(PT1, PT), ( catch(cpp_default_ctor_fault(PT, init(Items), W0), error(not_lowered(_), _), fail) -> W = W0 ; cpp_cand_arg(call, fn, PT1, A, V, _), cpp_cand_arg_word(V, PT1, A, W) ).   % ... a braced list, the list's own words (1.6.65)
cpp_arg_misfit_word(P, A, W) :- cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT), cpp_cref_unmet(PT, A), !, cpp_cref_words(PT, A, W).   % a pointer for a const number's reference (1.6.214)
cpp_arg_misfit_word(P, A, W) :- cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT), catch(ccl_resolve_type(PT, RT), _, fail), \+ RT = ref(_, _), \+ RT = rref(_, _),
    cpp_arg_type(A, AT0), ccl_unref(AT0, AT), catch(ccl_resolve_type(AT, RA), _, fail), ( cpp_src_asked(A, ATs) -> true ; ATs = AT ),   % its words as its declaration writes it (1.6.214)
    (   cpp_scalar_kind(RT), cpp_record_type(AT), \+ ( cpp_class_of_type(AT, CA), cpp_converts_out(CA) )
    ->  ir_type_aka(ATs, AS0), ir_type_aka(PT, RS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), W = cpp_no_conversion(initializing, AS, RS)
    ;   RT = ptr(_, P0), catch(once(ccl_resolve_type(P0, PF)), _, fail), ( RA = fn(_, _, _) ; PF = fn(_, _, _), RA = ptr(_, _) ), cpp_fnptr_misfit(PF, RA, A, K)   % ... A FUNCTION OR A POINTER TO ONE FOR A POINTER PARAMETER (1.6.73), by 1.6.66's rule and its detail
    ->  ir_type_aka(PT, RS0), ir_type_aka(ATs, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), ( cpp_lvalue(A) -> Cat = lvalue ; Cat = rvalue ),
        ( K = fntype(D) -> cpp_fntype_words(D, DW), W = fn_mismatch(passing, RS, Cat, AS, DW) ; K == nx -> W = nx_mismatch(passing, RS, Cat, AS) ; W = param_mismatch(RS, Cat, AS) )
    ;   RT = ptr(_, P0), \+ cpp_lit_own(A, P0), ( RA = ptr(_, A0) ; RA = arr(_, A0) ), ccl_resolve_type(P0, PP), ccl_resolve_type(A0, AA), ( cpp_pointees_misfit(PP, AA) -> true ; cpp_strict_misfit(PP, AA, _) )
    ->  ir_type_aka(PT, RS0), ir_type_aka(ATs, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), ( cpp_lvalue(A) -> Cat = lvalue ; Cat = rvalue ), W = param_mismatch(RS, Cat, AS)
    ;   ( ccl_is_integer(RT) -> true ; ccl_is_float(RT) ), \+ cpp_enum_place(RT, _), cpp_cond_scoped(RA)   % ... a scoped enumeration (1.6.214)
    ->  ir_type_aka(PT, RS0), cpp_cond_arm_text(AT, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), ( cpp_lvalue(A) -> Cat = lvalue ; Cat = rvalue ), W = param_mismatch(RS, Cat, AS)
    ;   nb_current('$ccl_vecs', yes), cpp_vec_misfit(RT, RA)   % ... A VECTOR (1.6.196; clang's IsVectorConversion): one of another size, a scalar for GCC's, and a vector for a scalar
    ->  ir_type_aka(PT, RS0), ir_type_aka(AT, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), ( cpp_lvalue(A) -> Cat = lvalue ; Cat = rvalue ), W = param_mismatch(RS, Cat, AS)
    ;   cpp_enum_place(RT, EP), \+ cpp_enum_kept(A, RT, RA), cpp_enum_misfit(A, RA, EP, AT, AT1)   % ... AN INTEGER FOR AN ENUMERATION'S PARAMETER (1.6.106), cpp_enum_misfit/5's rule
    ->  ir_type_aka(PT, RS0), ir_type_aka(AT1, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), cpp_enum_words_value(A, A1), ( cpp_lvalue(A1) -> Cat = lvalue ; Cat = rvalue ), W = param_mismatch(RS, Cat, AS)
    ;   cpp_scoped_misfit(RT, RA) -> ir_type_aka(PT, RS0), ir_type_aka(AT, AS0), cpp_ctx_short(AS0, AS), cpp_ctx_short(RS0, RS), cpp_scoped_words_value(A, A1), ( cpp_lvalue(A1) -> Cat = lvalue ; Cat = rvalue ), W = param_mismatch(RS, Cat, AS) ).
%% ... AND ANY OTHER THAT THE CANDIDATES' TEST TELLS (1.6.196, cpp_cand_arg/6): a class that nothing converts the argument to, by value and by
%% a const reference, an rvalue reference for an lvalue and a class reference that drops a const -- `s.m(t)' over `m(Plain)' was `no
%% member named 'm' in 'S'', and `s.r(i)' over `r(int &&)' built
cpp_arg_misfit_word(P, A, W) :- cpp_param_type_of(P, PT0), cpp_param_ref(PT0, PT), catch(cpp_cand_arg(call, fn, PT, A, V, _), _, fail), cpp_cand_arg_word(V, PT, A, W).
cpp_cand_arg_word(known(AS, XS, _), _, init([item([], X)]), param_mismatch(XS, Cat, AS)) :- !, ( cpp_arg_lvalue(X) -> Cat = lvalue ; Cat = rvalue ).
cpp_cand_arg_word(known(_, _, _), PT, A, W) :- cpp_ref_class_lvalue(PT, A, W), !.   % a const lvalue of a derived class for an rvalue reference (1.6.214)
cpp_cand_arg_word(known(AS, _, _), PT, A, W) :- !, ccl_unref(PT, X), ir_type_aka(X, XS), ( ( cpp_arg_lvalue(A) ; cpp_string_literal(A, _) ) -> Cat = lvalue ; Cat = rvalue ), cpp_arg_type(A, AT0), ccl_unref(AT0, AT),
    (   cpp_rec_tag(X, C), ( PT = ref(_, _) ; PT = rref(_, _) ), \+ cpp_rec_tag(AT, _) -> ( Cat == lvalue -> W = ref_lvalue_bind(XS, AS) ; W = ref_rvalue_bind(XS, AS) )
    ;   cpp_rec_tag(X, C) -> cpp_ctor_notes(copy, C, [A], Ns), cpp_noted(cpp_no_conversion(initializing, AS, XS), Ns, W)
    ;   \+ PT = ref(_, _), \+ PT = rref(_, _), W = param_mismatch(XS, Cat, AS) ).
cpp_cand_arg_word(rvalue, PT, A, rref_lvalue_bind(XS, AS)) :- ccl_unref(PT, X), ir_type_aka(X, XS), cpp_arg_words(A, AS).
cpp_cand_arg_word(lvalue, PT, A, ref_temp_bind('non-const', XS, AS)) :- ccl_unref(PT, X), ir_type_aka(X, XS), cpp_arg_words(A, AS).
cpp_cand_arg_word(lose(_, Q, N), PT, A, ref_drops_bind(XS, AS, Q, N)) :- ccl_unref(PT, X), ir_type_aka(X, XS), cpp_arg_words(A, AS).
%% ... A LIST OF ONE VALUE FOR A SCALAR PARAMETER CONVERTS AS THE VALUE DOES (1.6.214; [over.ics.list]/10): `h({1})' over `void h(int *)', `s.m({1})', `S s({1})' over `S(int *)' and `h({}, {"a"})' over
%% `void h(int, char)' were built with no word, the value's bits the parameter's
cpp_braced_scalar_arg(P, A, X) :- nonvar(A), A = init([item([], X)]), nonvar(X), X \= init(_), nb_getval('$cpp_in_lib', no), cpp_param_type_of(P, PT0),
    catch(( cpp_type(PT0, PT), ( PT = ref(_, T) -> cpp_type_const(T) ; PT = rref(_, T) -> true ; T = PT ), cpp_braced_scalar_type(T), once(ccl_resolve_type(T, RT)), ( ccl_is_arith(RT) -> true ; RT = ptr(_, _) -> true ; cpp_enum_place(RT, _) ) ), _, fail), !.
cpp_braced_scalar_words(P, X, W) :- ( catch(cpp_arg_misfit_word(P, X, W0), _, fail) -> true ; catch(cpp_arg_plain_words([P], [X], W0), _, fail) ), !, W = W0.
%% the note of a one member's argument, `passing argument to parameter 'k' here' (1.6.196; F34 of the list), at the member's line, and the
%% words of several, each a note
cpp_passing(C, M, Ps, As, W0, W) :- cpp_passing_(C, M, Ps, As, W0, W1), !, W = W1, ( '$ccl_sub_args'(_, _, _, _), cpp_misfit_nth(Ps, As, 1, I) -> I0 is I - 1, nb_setval('$ccl_sub_arg', at(W, I0)) ; true ).   % (which argument, for its line: 1.6.270)
cpp_passing_(_, _, _, _, with_notes(deleted_use, Ns), with_notes(deleted_use, Ns)) :- !.
cpp_passing_(C, M, Ps, As, param_mismatch(D, _, _), W) :- cpp_misfit_nth(Ps, As, 1, I), nth1(I, As, A), nonvar(A), A \= init(_), catch(cpp_class_of_type_of(A, AC), _, fail), \+ cpp_lib_class(AC), nth1(I, Ps, P), cpp_param_type_of(P, PT), \+ catch(cpp_rec_tag(PT, _), _, fail), !,   % a class's value
    cpp_arg_type(A, AT0), ccl_unref(AT0, AT), ir_conv_notes_of(A, AT, PT, Ns), ir_type_aka(AT, S), cpp_passing(C, M, Ps, As, with_notes(cpp_no_conversion(initializing, S, D), Ns), W).   % that nothing converts (1.6.250)
cpp_passing_(C, M, Ps, As, W00, W) :- ( cpp_misfit_nth(Ps, As, 1, I), findall(PsR, ( cpp_class_method(C, M, _, _, PsR, _), length(PsR, NR), length(Ps, NR) ), [PsW]), nth1(I, PsW, PW), cpp_param_type_of(PW, PT), cpp_passing_type(W00, D, D1, W0), cpp_src_shown(PT, C, D, D1) -> true ; W0 = W00 ),   % the parameter's type as the member writes it (1.6.214)
    (   cpp_out_shown(C, M, 0, Ps, _, Ps1), cpp_misfit_param(Ps1, As, P, A), cpp_member_line(C, M, L) -> P =.. [param, _, N|_], ( atom(N), N \== anon, N \== none, \+ sub_atom(N, 0, 1, _, '$') -> Ws = ['passing argument to parameter ''', N, ''' here'] ; Ws = ['passing argument to parameter here'] ),
        ( A = init(_), \+ W0 = with_notes(ref_member_uninit(_), _) -> Ns2 = [n(in(C, L), Ws), n(in(C, L), Ws)] ; Ns2 = [n(in(C, L), Ws)] ),   % clang++ says it twice of a value in braces
        ( W0 = with_notes(W1, Ns) -> append(Ns, Ns2, Ns1), W = with_notes(W1, Ns1) ; W = with_notes(W0, Ns2) )
    ;   W = W0 ).
cpp_passing_type(param_mismatch(D, K, A), D, D1, param_mismatch(D1, K, A)).
cpp_passing_type(cpp_no_conversion(S, A, D), D, D1, cpp_no_conversion(S, A, D1)).
cpp_misfit_nth([P|Ps], [A|As], I0, I) :- ( cpp_misfit_param([P], [A], _, _) -> I = I0 ; I1 is I0 + 1, cpp_misfit_nth(Ps, As, I1, I) ).
cpp_misfit_param([P|Ps], [A|As], Q, B) :- ( ( catch(cpp_arg_misfit_word(P, A, _), _, fail) ; catch(cpp_lref_misfit([P], [A], _, _, _), _, fail) ) -> Q = P, B = A ; cpp_misfit_param(Ps, As, Q, B) ).
%% ... a base's, where the class has none of the name (1.6.214): `z(1, 2)' in a class derived of `int z(const char *)''s was undeclared
cpp_misfit_base(Ctx, M, C) :- \+ cpp_class_method(Ctx, M, _, _, _, _), cpp_conv_base(Ctx, C), \+ \+ cpp_class_method(C, M, _, _, _, _), !.
cpp_member_line(C, M, L) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(L0-Ps, ( member(method(L0, _, _, M, Ps, _, _), Ms), integer(L0), L0 > 0 ), [L1-Ps1]), cpp_out_shown(C, M, L1, Ps1, L, _).
cpp_member_none_word(C, M, As, Obj, W) :- ( Obj == yes -> W0 = no_matching_member(M) ; W0 = no_matching_call(M) ), cpp_member_notes(C, M, As, Ns), cpp_noted(W0, Ns, W).
cpp_vec_misfit(RT, RA) :- ( ccl_vector_type(RT) -> ( ccl_vector_type(RA) -> ccl_size_of(RT, N), ccl_size_of(RA, M), N =\= M ; ccl_vector_parts(RT, size, _, _) -> cpp_scalar_kind(RA) ; ir_vec_real(RA) -> fail ; cpp_scalar_kind(RA) ) ; ccl_vector_type(RA), cpp_scalar_kind(RT) ).
%% ... a nested class of the class whose member the call stands in by its own name, as the program names it there: clang++'s
%% `no viable conversion from 'N' to 'int *'' in O's member, where the spelling is `O::N'
cpp_ctx_short(S0, S) :- nb_current('$cpp_class_ctx', C), atom(C), C \== none, catch(dr_class_spelled(C, CS), _, fail), atom_concat(CS, '::', Pre), atom_concat(Pre, S1, S0), S1 \== '', !, S = S1.
cpp_ctx_short(S, S).
%% `nullptr' FOR A PARAMETER OF A SCALAR THAT IS NO POINTER, OR FOR A REFERENCE TO A CONST ONE ([conv.ptr]/1, [dcl.init.ref]/5; 1.6.74):
%% `s.add(nullptr)' over `add(int)' or `add(const int &)' built with a zero; clang++'s `cannot initialize a parameter of type 'int'
%% with an rvalue of type 'std::nullptr_t'' and `reference to type 'const int' could not bind to an rvalue of type 'std::nullptr_t''
cpp_null_param_word(_, ref(_, X), ref_rvalue_bind(XS, 'std::nullptr_t')) :- !, catch(ccl_resolve_type(X, RX), _, fail), RX = base(Q, _), memberchk(const, Q), cpp_null_scalar(RX), ir_type_aka(X, XS).
cpp_null_param_word(PT, RT, param_mismatch(RS, rvalue, 'std::nullptr_t')) :- cpp_null_scalar(RT), ir_type_aka(PT, RS).   % as the program wrote it: an enumeration by its name
cpp_null_scalar(R) :- R = base(_, S), is_list(S), \+ memberchk(nullptr_t, S), ( ccl_is_integer(R) ; ccl_is_float(R) ; memberchk(bool, S) ; member(X, S), compound(X), ( X = enum(_, _) ; X = enum_class(_, _) ) ), !.
%% a member template of the program's class whose candidates an argument misfits, and none took the call (1.6.66): clang++'s `no
%% matching member function for call to 'g'' (cpp_note_mt_misfit/3)
cpp_member_tmpl_misfit(C, M, no_matching_member(M)) :- nb_current('$cpp_mt_misfit', C1-M1), C1 == C, M1 == M, !.
%% AN ARGUMENT THAT NAMES NOTHING (1.6.27), in the program's code, is clang++'s `use of undeclared identifier 'nowhere'' before
%% the call's roads meet it: a template's deduction refused `cannot_deduce('T')' at no line, where the lowering words a plain
%% call's argument so (ir_undeclared/1). A name of the implementation's, `_', or of the desugaring's, `.', is none of them
cpp_undeclared_args(F, As) :- ( nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_uneval', yes), cpp_template_callee(F), cpp_undeclared_args(F, As, N) -> cpp_refuse_prog(undeclared_use(N)) ; true ).
cpp_undeclared_args(_, As, N) :- member(id(N), As), atom(N), \+ sub_atom(N, 0, _, _, '_'), \+ sub_atom(N, _, _, _, '.'), \+ cpp_local(N), cpp_declared_nowhere([], N).
%% A TEMPLATE'S DEPENDENT CALL THAT NEITHER LOOKUP FINDS ([temp.dep.candidate]/1, [basic.lookup.argdep]/2; 1.6.71): the reader
%% noted a dependent call of a name that no declaration in scope gave and that a later one gives (ccl_uses_check/1); at the
%% instance, where no argument brings a class or an enumeration whose namespace the later declaration is in, clang++ says
%% `call to function 'later' that is neither visible in the template definition nor found by argument-dependent lookup', where
%% the later function was called
cpp_dep_unfound(id(N), As) :- atom(N), nb_getval('$cpp_in_lib', no), nb_current('$ccl_dep_later', DL), DL \== [], nb_current('$cpp_line', L), memberchk(N-L, DL),
    \+ ( member(A, As), ( cpp_adl_arg_class(A, _) -> true ; \+ ( catch(ccl_type_of(A, T), _, fail), T \== unknown ) ) ), !, cpp_dep_note(N, As, Ns), cpp_noted(dep_unfound(N, L), Ns, W), cpp_refuse_prog(W).   % its line in the words: a candidate's check keeps the refusal and says it at no line
cpp_dep_unfound(_, _).
%% ... with clang++'s note of the later function that the call would take (1.6.214)
cpp_dep_note(N, As, [n(P, ['''', N, ''' should be declared prior to the call site'])]) :- \+ ( nb_current('$ccl_nsh_dep', Ds), memberchk(N, Ds), \+ ccl_nm_get('$ccl_prog_names', N, _) ),
    catch(findall(cand(fn(N, L), 'candidate function', Ps, V, fn), cpp_fn_cand(N, L, Ps, V), Cs), _, fail), member(C, Cs), catch(cpp_cand_viable(none, As, C), _, fail), !, arg(1, C, P).
cpp_dep_note(_, _, []).
%% A HIDDEN FRIEND THAT NO ARGUMENT'S CLASS FINDS (1.6.196; [basic.lookup.argdep]/4, [class.friend]/7): `one(5)' over `struct A { int k;
%% friend int one(const A &a) { ... } };' handed 5 as the reference with no word, and through `A(int)' made the A, where no lookup finds
%% the name -- clang++'s `use of undeclared identifier 'one''. The name is a friend's alone (cpp_note_friend_only/0), and no class that the
%% arguments bring (cpp_adl_arg_class/2), nor the class that holds one, defines the friend
cpp_friend_unfound(id(F), As) :- atom(F), nb_getval('$cpp_in_lib', no), '$cpp_friend_only'(F), \+ cpp_local(F),
    \+ ( member(A, As), A \= init(_), ( \+ ( catch(ccl_type_of(A, T), _, fail), T \== unknown ) ; cpp_adl_arg_class(A, C1), ( sub_atom(C1, _, _, _, '.') ; '$cpp_afriend'(C1, fn(F)) ; '$cpp_friend_inst'(C1, Fs), memberchk(function(_, _, _, F, _, _, _), Fs) ) ) ),   % a statement expression of a class has no type here
    \+ catch(cpp_template(F, _, _), _, fail), \+ catch('$cpp_lib'(F), _, fail), \+ ( '$cpp_cls'(Cx, cls(_, _, Ms, _, _, _)), ( memberchk(method(_, _, _, F, _, _, _), Ms) ; catch(cpp_data_member(Cx, F, _), _, fail) ) ), !, cpp_refuse_prog(undeclared_use(F)).
cpp_friend_unfound(_, _).
%% ... AND WHERE AN ARGUMENT BRINGS A NAMESPACE, THE CALL IS THAT NAMESPACE'S FUNCTION ALONE (1.6.196; [temp.dep.candidate]/1, the
%% unqualified lookup is the template's definition's): `template <class T> void show(T t) { foo("{}", t); }' before a file's
%% `foo(F, T)' and a namespace n's `foo(F, s)', over an n::s, called the file's, which the definition does not see, a silent wrong
%% answer; no argument of the call has a class at the file's scope, whose lookup would find it
cpp_dep_adl_only(F, As, Ks) :- nb_getval('$cpp_in_lib', no), nb_current('$ccl_dep_later', DL), DL \== [], nb_current('$cpp_line', L), memberchk(F-L, DL),
    findall(CP, ( member(A, As), cpp_adl_arg_class(A, C), ( cpp_own_class_path(C, CP) -> true ; CP = none ) ), CPs), CPs \== [], \+ memberchk([], CPs), \+ memberchk(none, CPs),
    findall(K, ( member(CP, CPs), cpp_ns_key(CP, F, K), K \== F ), Ks0), sort(Ks0, Ks), Ks \== [].
%% ... a function template's call alone (1.6.29): the rule of 1.6.27 asked every call's arguments, in every walk, and 1.6.27's
%% nets found fourteen fixtures of the C++ gate refused -- `offsetof(M2, b)', whose member's name is no value, `decltype(up(orig))'
%% of an earlier parameter in a parameter's type, unevaluated, and a member typedef that a walk that recovers took for a name;
%% a plain call's argument has the lowering's words (ir_undeclared/1)
cpp_template_callee(id(F)) :- atom(F), \+ cpp_local(F), ( catch('$cpp_tmplh'(F, _, _, _), _, fail) ; catch(cpp_template(F, _, _), _, fail) ), !.
%% a name in no namespace's key -- an anonymous namespace's function among them, `app::hidden(5)' --, of no function, object,
%% typedef, tag, enumerator or template's head -- a namespace's function template declared alone, `n::f()' --; and the namespace as
%% clang++ spells it. Five more guards stood here -- a function's name, a class, another read's function, an object's
%% paths, a function template's mark --, and 1.6.27's broken copies found that each held nothing beside the others, and all five
%% nothing together, over thirty-seven programs that name a function, an object, a class, a template, a typedef and an
%% enumerator of the program's, of a namespace and of libc++'s headers, and over the driver gate (1.6.28)
cpp_declared_nowhere(Path, F) :- \+ catch(cpp_ns_key(Path, F, _), _, fail), \+ catch(ccl_declared(F, _), _, fail), \+ catch(ccl_typedef_of(F, _), _, fail),
    \+ catch(ccl_enum_value(F, _), _, fail), \+ catch(ccl_tag(F, _), _, fail), \+ catch('$cpp_tmplh'(F, _, _, _), _, fail).
cpp_qualified_deleted_alone(Path, F) :- ( catch(cpp_ns_key(Path, F, K), _, fail) -> true ; K = F ),
    findall(Key, '$cpp_fn_del'(K, Key, _), [_]), \+ catch(ccl_declared(K, fn(_, _, _)), _, fail), \+ catch(cpp_template(K, _, _), _, fail), !.
%% the first part of a path that is no scope: undeclared at the path's head, no member of the namespace before it, or an object or a function, with its declaration's place. A part that
%% a type of any name is, or that a header of another library may declare, is asked nothing
cpp_qual_fault(Path, W) :- is_list(Path), \+ ( member(X, Path), \+ atom(X) ), ( Path = [global|P] -> H = no ; P = Path, H = yes ), cpp_path_walk(P, H, [], W).
cpp_path_walk([Q|R], H, Pre, W) :-
    (   ( catch('$cpp_ns_names'(Ns), _, fail), memberchk(Q, Ns) ; catch('$cpp_ns_alias'(As), _, fail), memberchk(Q, As) ) -> append(Pre, [Q], Pre1), cpp_path_walk(R, no, Pre1, W)
    ;   Q == std, Pre == [], cpp_std_absent -> ( H == yes -> W = undeclared_use(Q) ; W = no_member_in(Q, global) )
    ;   cpp_known_namespace(Q) -> fail
    ;   \+ cpp_names_no_type(Q) -> fail
    ;   ( cpp_local(Q), Pre == [], H == yes ; catch(ccl_declared(Q, _), _, fail) ) -> ( nb_current('$cpp_line', L) -> true ; L = 0 ),
        W = with_notes(fault(['\'', Q, '\' is not a class, namespace, or enumeration']), [n(near(Q, L), ['\'', Q, '\' declared here'])])
    ;   cpp_known_scope(Q) -> fail
    ;   H == yes, Pre == [] -> W = undeclared_use(Q)
    ;   cpp_ns_words(Pre, NS), W = no_member_in(Q, NS) ).
%% A NAME OF A PATH THAT THE CLASS BEFORE IT DOES NOT HAVE, AND ONE THAT IS NO SCOPE (1.6.294; [basic.lookup.qual.general]/1, [class.qual]/1): the walk of a path passes over a name that it does not know, as
%% the library's own forms need, so `A::Nope::g()' called A's g with no word, and `A::T::g()' over a typedef of an int and `A::s::g()' over a member had a word of another rule
cpp_path_gone(Path, N, W) :- nb_getval('$cpp_in_lib', no), is_list(Path), Path = [_|Rs], ( Rs == [] -> atom(N), Full = [_, _], append(Path, [N], Full), E = yes ; append(Path, [N], Full), E = no ), append(Pre, [S|Post], Full), Pre = [_|_], ( Post == [] -> Last = yes ; Last = no ), atom(S), \+ ( member(X, Pre), \+ atom(X) ), E \== skip,
    cpp_path_gone_(Last, Pre, S, W), !.
cpp_path_gone_(no, Pre, S, W) :- cpp_path_class_of(Pre, C), cpp_path_gone_in(C, S, W).
cpp_path_gone_(yes, Pre, S, fault(['no member named \'', S, '\' in \'', A, '\''])) :- append(P0, [E], Pre), P0 = [_|_], atom(E), cpp_path_class_of(P0, C), catch(cpp_class_typedef(C, E, base(_, [typedef(Tag)]), _), _, fail), atom(Tag), catch(ccl_tag(Tag, Ms), _, fail), is_list(Ms), Ms = [_|_], memberchk(enumerator(_, _), Ms), \+ memberchk(enumerator(S, _), Ms), cpp_class_named(Tag, A).
cpp_path_class_of(Pre, C) :- last(Pre, B), \+ memberchk(std, Pre), catch(cpp_scope_class(Pre, C), _, fail), atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_inst'(C, _), _, fail), catch(cpp_class_l(C, _), _, fail), ( C == B -> true ; atomic_list_concat(Ps, '.', C), last(Ps, B) -> true ; cpp_class_bare(C, B) ).
cpp_path_gone_in(C, S, W) :- \+ cpp_class_bare(C, S), \+ cpp_lib_based(C), \+ cpp_injected_up([C], [], S, [_|_]),
    (   catch(cpp_class_typedef(C, S, T, _), _, fail) -> catch(cpp_in_class(C, ccl_resolve_type(T, R)), _, fail), ( ccl_is_arith(R), \+ ( R = base(_, [Re]), compound(Re) ) -> true ; R = ptr(_, _) ), cpp_class_named(C, CA), ir_type_aka(R, RA), W = fault(['\'', CA, '::', S, '\' (aka \'', RA, '\') is not a class, namespace, or enumeration'])
    ;   ( catch(cpp_data_member(C, S, _), _, fail) ; catch(cpp_static_member(C, S, _), _, fail) ; catch(cpp_has_member(C, S), _, fail) ) -> W = with_notes(fault(['\'', S, '\' is not a class, namespace, or enumeration']), [n(member(C, S), ['\'', S, '\' declared here'])])
    ;   \+ catch(cpp_in_class(C, cpp_class_l(S, _)), _, fail), \+ catch('$cpp_tmplh'(S, _, _, _), _, fail), cpp_class_named(C, CA), W = fault(['no member named \'', S, '\' in \'', CA, '\'']) ).
cpp_lib_based(C) :- catch(cpp_derives(C, B), _, fail), B \== C, ( cpp_lib_class(B) ; catch('$cpp_inst'(B, _), _, fail) ), !.
cpp_class_named(C, A) :- ( catch(ir_type_aka(base([], [typedef(C)]), A0), _, fail) -> A = A0 ; dr_class_spelled(C, A) ).
%% no header of the C++ library that declares its namespace is read: its <stdio.h> does not
cpp_std_absent :- nb_current('$dr_inc_chains', Cs), is_list(Cs), \+ ( member(P-_, Cs), atom(P), sub_atom(P, _, _, _, '/c++/'), \+ sub_atom(P, _, _, 0, '/stdio.h') ).
cpp_ns_words(Path, global) :- \+ ( member(S, Path), atom(S), S \== global ), !.
cpp_ns_words(Path, ns(T)) :- findall(S, ( member(S, Path), atom(S), S \== global ), Ss), atomic_list_concat(Ss, '::', T).
%% one function of the name, no overload and no template: its parameters and its ellipsis -- one key with the ellipsis and
%% without it is two (1.6.38, cpp_fn_name_va/5)
cpp_one_function(K, Ps, V) :- \+ catch(cpp_template(K, _, _), _, fail),
    ( catch(cpp_seen_later(K, Later), _, fail) -> true ; Later = [] ),   % ... of the declarations that the call saw (1.6.172, ccl_call_seen/2): `::f(x)' between `int f(int, int)' and a later `int f(int)' is the count's words
    findall(Key-Vk, ( catch('$cpp_fn'(K, Key, _, _, Ok), _, fail), \+ memberchk(Key, Later), ( cpp_fn_variadic(Ok) -> Vk = true ; Vk = false ) ), Ks0), sort(Ks0, Ks),
    (   Ks = [Key-V] -> findall(Qs, catch('$cpp_fn'(K, Key, Qs, _, _), _, fail), [Ps0|Qss]), cpp_join_all(Qss, Ps0, Ps)   % the defaults of every declaration (1.6.238; [dcl.fct.default]/4): `n::r(5)' over `int r(int a, int b); int r(int a, int b = 4) { ... }' was refused, `expected 2, have 1'
    ;   Ks == [], catch(ccl_declared(K, fn(_, Ps, V0)), _, fail), ( ( V0 == true ; nonvar(V0), V0 = q(V1, _), V1 == true ) -> V = true ; V = false ) ).
%% A HEADER'S DELETED FUNCTION CALLED, and no overload that fits (0.219): libc++'s poison pill, `void strong_order() =
%% delete;' inside std::__strong_order (libc++ 21; and weak_order, partial_order, iter_move kin), stands where ordinary lookup
%% would find the object of the outer namespace, and the call is ill-formed but by argument-dependent lookup -- a refusal,
%% which takes the candidate out where its type is asked. A deleted function is declared in no table (reader 152), and the
%% call went on as one of an undeclared name: `decltype(strong_ordering(strong_order(t, u)))' was strong_ordering, the
%% candidate stood, and `std::strong_order(1, 2)' was `undeclared('__strong_order.strong_order')' in its body
cpp_deleted_hdr_fn(F) :- atom(F), \+ ccl_declared(F, fn(_, _, _)), catch(cpp_hdr_item(F, declaration(_, _, _, Vs)), _, fail), memberchk(var(F, fn(_, _, _), delete), Vs), !.
%% A CALL THAT CHOOSES A DELETED FUNCTION IS REFUSED, in clang's words and with its reason (0.257; [dcl.fct.def.delete]/2, P2573):
%% `call to deleted function 'g': call g(long)'. The deleted declaration was a candidate, chosen by the arguments it fits
%% best, and its call named a function nothing defines -- `not lowered yet: undeclared(g)'. Asked in the program's own code
%% alone: a library body here is made where clang makes none, and libc++'s poison pills answer its own lookups
%% A deleted function template is a candidate of its own since 0.258 (cpp_deleted_fn_item/2): 0.257's idiom, a template of its own type
%% parameters ranked by its arity alone ('$cpp_tmpl_del'), is gone with it
cpp_deleted_call(F, Ps, As) :- nb_getval('$cpp_in_lib', no), !,
    ( cpp_params_key(Ps, K), '$cpp_fn_del'(F, K, Why) -> ( catch('$cpp_fn_at'(operator(Op), K, Ps9, _, _), _, fail), atom(Op), cpp_free_operator(Op, Ps9, F1), F1 == F -> cpp_del_op(Op, K, As), cpp_refuse_stmt(deleted_call(operator(Op), Op, Why)) ; true ), cpp_del_fn(F, Ps, As), cpp_refuse_stmt(deleted_call(function, F, Why)) ; true ).
cpp_deleted_call(_, _, _).
%% A DELETED CANDIDATE CHOSEN IS REFUSED, in clang's words and with its reason (0.258): a function template's, an explicit
%% specialization's, a member template's (cpp_deleted_fn_item/2, cpp_norm_members_/3). Where a substitution asks the call, the
%% refusal takes the candidate out, as any refusal there does ([temp.deduct.general]/8: a deleted function chosen is a failure)
cpp_deleted_body_check(Body, Kind, N) :- ( nonvar(Body), Body = '$deleted'(Why) -> cpp_refuse_stmt(deleted_call(Kind, N, Why)) ; true ).
cpp_arrow_star(X, F, E) :- cpp_pm_check('->*', X, F), cpp_memptr_read(X, F, E0), cpp_memptr_qualify(ptr, X, E0, E).
cpp_ref_cast_addr(X, E) :- ( X = ccast(K, ref(_, T), Y), E = ccast(K, ptr([], T), addr(Y)) ; X = cast(ref(_, T), Y), E = cast(ptr([], T), addr(Y)) ), !, cpp_lvalue(Y), \+ ( cpp_class_of_type(T, C), catch(cpp_class_method(C, operator('&'), _, _, _, _), _, fail) ).
%% A CALL THROUGH AN OBJECT WHOSE operator() NOTHING FITS IS A REFUSAL (0.221; [over.call.object]/1, [temp.deduct.general]/8):
%% a temporary or an object of class type called, `compare_three_way()(t, u)', where no operator() of its class takes the
%% arguments -- one whose constraint fails among them -- is ill-formed, and where its type is asked the refusal takes the
%% candidate out. The call went on as `call(compound_lit(...), As)', of no type, and inside a functional cast, libc++'s
%% `strong_ordering(compare_three_way()(t, u))', the candidate had the cast's type and stood: `std::strong_order' over a
%% class with `==' and `<' and no `<=>' chose `__go(t, u, __priority_tag<0>())', and `std::compare_strong_order_fallback'
%% over it was `not lowered yet: call(compound_lit(... compare_three_way ...))'. A class with a conversion function to a
%% pointer or a reference to a function is left as it was ([over.call.object]/2's surrogate call functions)
cpp_object_unfit(F1, As, C) :- cpp_class_of_type_of(F1, C), \+ cpp_method(C, operator('()'), As, _, _),
    \+ ( cpp_class_method(C, operator(conv(T)), _, _, _, _), cpp_fn_target(T, fn(_, _, _)) ), !.
%% ... a value's of the program's class, `K(1)()' and `[](int a) { return a; }()' (1.6.214): clang++'s words of a local's (cpp_local_object_call/2)
cpp_object_unfit_refuse(C) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), ( cpp_closure_spelled(C, S) -> true ; dr_class_spelled(C, S) ), !, ( once(cpp_class_method(C, operator('()'), _, _, _, _)) -> W = no_matching_object_call(S) ; W = no_call_operator(S) ), cpp_refuse_prog(W).
cpp_object_unfit_refuse(C) :- cpp_refuse(0, no_call_operator_fits(C)).
%% A FUNCTION BEFORE A TEMPLATE WHOSE PARAMETERS ARE ITS OWN ([over.match.best]/2.4; 1.6.196): `abs(c)' of an unsigned char over C's `int abs(int)' and
%% libc++'s `template <class = int> int abs(int)' is C's; the arguments that no overload takes exactly went to the template first. Asked where each template of
%% the name has parameters that name none of its own, since another one may take the argument better
cpp_fn_twin(F, As, Ps, D) :- cpp_fn_candidates(F, Cands), Cands \== [], \+ ( member(TPs-function(_, _, _, _, Qs, _, _), Cands), cpp_tparam_in(TPs, Qs), \+ cpp_bitint_only(Qs, As) ), cpp_fn_best(F, As, Ps, D),
    member(_-function(_, _, _, _, Qs1, _, _), Cands), cpp_same_params(Ps, Qs1), \+ ( member(_-function(_, _, _, _, Qs2, _, _), Cands), cpp_exact_params(Qs2, As) ), !.
cpp_bitint_only(Qs, As) :- nth0(I, Qs, Q), arg(1, Q, T), T = base(_, Ss), is_list(Ss), memberchk(bitint(id(_)), Ss), nth0(I, As, A), catch(( cpp_arg_type(A, AT), ccl_resolve_type(AT, base(_, As1)) ), _, fail), \+ memberchk(bitint(_), As1), !.   % `_BitInt(N)' takes a _BitInt alone
cpp_tparam_in(TPs, Qs) :- member(TP, TPs), compound(TP), arg(_, TP, N), atom(N), N \== none, ck_sub_term(X, Qs), X == N, !.
cpp_abs_ambiguous(A) :- catch(( cpp_arg_type(A, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, R0), ( R0 = base(_, [enum(_, _)]) -> ccl_promote(R0, R) ; R = R0 ), R = base(_, Ss) ), _, fail), memberchk(unsigned, Ss), \+ memberchk(char, Ss), \+ memberchk(short, Ss),
    \+ '$cpp_fn'(abs, _, _, _, own(_)), catch(cpp_hdr_item(abs, I), _, fail), I = template(_, _, _), !.
%% ARGUMENT-DEPENDENT LOOKUP OF THE PROGRAM'S KEYED FUNCTIONS (0.221; [basic.lookup.argdep]/2, /3): a call written unqualified
%% whose name the program's namespace keyed apart from the library's (cpp_lib_quals/4), one of whose arguments is of a class of
%% that namespace, finds the keyed function there where it takes the arguments -- ahead of the library's of the name, which is
%% how C++ ranks a non-template that fits beside a library template. A block-scope object or a member of the class the call is in
%% stops it, as ordinary lookup that finds one does (/3); a C function that the walk declared again for its type in the
%% function's frame (cpp_c_decl_current/2: `std::abs(-4)' over libc++ 21 and <algorithm>) is no block-scope name, and `abs(v)'
%% after it in the same function went on as the C function's call. libc++ 18's `std::strong_order' over the program's `ns::Q'
%% calls `strong_order(t, u)' inside `__strong_order::__fn', and libc++ 21's names it `__strong_order.strong_order', its poison
%% pill's key: the bare name is asked, and the program's `ns::strong_order(const Q &, const Q &)' is the one found. A qualified
%% call comes as `scoped(...)' and asks no argument's namespace ([basic.lookup.argdep]/1)
cpp_call_adl(Ctx, paren_callee(F), As, E) :- !, cpp_call_one(Ctx, F, As, E).   % `(g)(a)' looks in no argument's namespace (1.6.22, the reader's paren_callee/1)
cpp_call_adl(Ctx, id(F), [addr(X)], E) :- atom(F), sub_atom(F, 0, _, _, '__ccl_drop_struct_'), catch(( ccl_type_of(X, T0), ccl_unref(T0, base(Q, S)) ), _, fail), is_list(Q), memberchk(const, Q), !, ccl_delete_one(Q, const, Q1), cpp_call_adl(Ctx, id(F), [cast(ptr([], base(Q1, S)), addr(X))], E0), ( E0 = call(G, [_]) -> E = call(G, [addr(X)]) ; E = E0 ).   % the drop of a const object, as a destructor's call is ([class.dtor]/4; 1.6.300)
cpp_call_adl(_, '$fn_key'(K), As, E) :- !, cpp_without_using(K, cpp_qualified_name(K, cpp_adl_call(K, As, E0))), cpp_global_callee(E0, E).   % (cpp_range_callee/2)
%% ... AND A HIDDEN FRIEND OF THE PROGRAM'S CLASS THAT THE LIBRARY CALLS BY ITS BARE NAME (1.6.294; [basic.lookup.argdep]/4.2): std::ranges::swap over `friend void swap(P &, P &)' of a class exchanged the objects itself,
%% and std::ranges::size and begin over the friends `size', `begin' and `end' were refused
cpp_call_adl(Ctx, id(F0), As, E) :- atom(F0), nb_current('$cpp_friend_names', Ns), Ns \== [], cpp_bare_name(F0, F), memberchk(F, Ns), ( nb_getval('$cpp_in_lib', yes) -> true ; F0 \== F, \+ catch('$cpp_own_ns'(F0, _), _, fail), \+ ( catch('$cpp_ns_own'(F0), _, fail), \+ cpp_lib_declares(F) ), \+ sub_atom(F0, 0, _, _, '$uj') -> true ; atom(Ctx), Ctx \== none, cpp_lib_class(Ctx) ), cpp_friend_called(F, As, Ps), !, cpp_fn_defined(F, Ps, D), cpp_free_call(F, Ps, D, As, E).
cpp_call_adl(_, F0, _, _) :- nb_current('$cpp_amb_any', yes), cpp_amb_in(F0, SN), !, cpp_amb_refuse(SN).
cpp_call_adl(_, id(F), As, _) :- cpp_adl_missed(F, As, W), !, cpp_refuse_prog(W).   % (1.6.282)
cpp_call_adl(_, id(F), As, E) :- atom(F), cpp_dep_adl_only(F, As, Ks), !, ( member(K, Ks), catch(cpp_adl_call(K, As, E0), error(not_lowered(_), _), fail) -> E = E0 ; nb_current('$cpp_line', L), cpp_refuse_prog(dep_unfound(F, L)) ).
%% A CALL OF A SET THAT THE LOOKUP OF THE NAME MADE (1.6.299, ccl_cpp_lookup.pl): of a path or a name in parentheses, `$ujq', with the words of a call of one function where it holds one; else with the arguments' namespaces'. Where
%% the sequences are not told, a set of one key is that key's call
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), sub_atom(F, 0, _, _, '$ujq'), !,
    catch(( cpp_ics_adl(F, As, V) -> cpp_ics_adl_go(V, F, As, E) ; findall(K, '$cpp_using_join'(F, K), [K1]) -> cpp_qualified_name(K1, cpp_call(Ctx, id(K1), As, E)) ; cpp_set_called(F, As, E) ), error(not_lowered(W), Wh), ( W = with_notes(no_matching_call(_), [n(fn(N9, L9), _)]), catch(cpp_one_said(N9, L9, As, W9), _, fail) -> throw(error(not_lowered(W9), Wh)) ; throw(error(not_lowered(W), Wh)) )).
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), sub_atom(F, 0, _, _, '$uj~'), \+ cpp_block_object(F), \+ cpp_ics_adl(F, As, _), findall(K, '$cpp_using_join'(F, K), [K1]), !, cpp_call_adl(Ctx, id(K1), As, E).
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), ( As = [_|_] -> true ; sub_atom(F, 0, _, _, '$uj') ), nb_getval('$cpp_in_lib', no), \+ cpp_block_object(F), \+ cpp_member_scope(Ctx, F), cpp_ics_adl(F, As, V), !, cpp_ics_adl_go(V, F, As, E).   % by the implicit conversion sequences (1.6.295, ccl_cpp_ics.pl)
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), nb_getval('$cpp_in_lib', no), \+ cpp_block_object(F), \+ cpp_member_scope(Ctx, F), cpp_adl_keys(F, As, Ks), cpp_set_ranked([F|Ks], As, V), !, cpp_set_call(V, As, E).   % the plain functions and the templates of both (1.6.219)
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), \+ cpp_block_object(F), \+ cpp_member_scope(Ctx, F), cpp_adl_joined(F, As, K, Ps), !, cpp_fn_defined(K, Ps, D), cpp_free_call(K, Ps, D, As, E).   % the argument's namespace's overload where it wins (1.6.22, cpp_adl_joined/4)
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), \+ cpp_block_object(F), \+ cpp_member_scope(Ctx, F), cpp_adl_joined_tmpl(F, As, K), catch(cpp_adl_call(K, As, E0), error(not_lowered(_), _), fail), !, E = E0.
cpp_call_adl(_, id(F), As, _) :- atom(F), sub_atom(F, 0, _, _, '$uj'), !, cpp_bare_name(F, N), ( '$cpp_using_join'(F, _) -> true ; ( catch('$cpp_lk_sug'(F, Sg8), _, fail) -> true ; Sg8 = none ), cpp_lk_none(none, none, N, Sg8, As, _) ), findall(cand(fn(K, L), 'candidate function', Ps, V, fn), ( '$cpp_using_join'(F, K), cpp_fn_cand(K, L, Ps, V) ), Cs),   % none of a block's using-declarations' functions (1.6.214)
    ( catch(cpp_cand_notes(call, none, Cs, As, Ns), _, fail) -> true ; Ns = [] ), cpp_noted(no_matching_call(N), Ns, W), cpp_refuse_prog(W).
cpp_call_adl(Ctx, id(F), As, E) :- atom(F), \+ cpp_block_object(F), cpp_adl_own_key(Ctx, F, As, K), cpp_adl_call(K, As, E0), !, E = E0.
%% A CALL BY A PATH, OR BY A NAME IN PARENTHESES, OF THE ONE FUNCTION OF ITS NAME RESOLVES NO OVERLOAD (1.6.218; [over.call.func]/2 finds one function, and clang++ initializes its parameters): `::tm(f())' of `void tm(M)' and a void f is
%% `no viable conversion from 'void' to 'M'' with the parameter's note, where an unqualified call is `no matching function for call to 'tm'' with the candidate's
cpp_call_adl(Ctx, F, As, E) :- F = scoped(_, N0), atom(N0), nb_current('$cpp_blkfns', B0), B0 \== [], !, nb_setval('$cpp_blkfns', []),   % (a path sees no block's declarations, 1.6.282; [basic.lookup.qual])
    ( catch(cpp_call_one(Ctx, F, As, E), X, ( nb_setval('$cpp_blkfns', B0), throw(X) )) -> nb_setval('$cpp_blkfns', B0) ; nb_setval('$cpp_blkfns', B0), fail ).
cpp_call_adl(Ctx, F, As, E) :- F = scoped(_, N0), atom(N0), !, cpp_call_one(Ctx, F, As, E).
cpp_call_adl(Ctx, F, As, E) :- cpp_call(Ctx, F, As, E).
cpp_set_called(F, As, _) :- cpp_bare_name(F, N), ( '$cpp_using_join'(F, _) -> true ; ( catch('$cpp_lk_sug'(F, Sg8), _, fail) -> true ; Sg8 = none ), cpp_lk_none(none, none, N, Sg8, As, _) ), findall(cand(fn(K, L), 'candidate function', Ps, V, fn), ( '$cpp_using_join'(F, K), cpp_fn_cand(K, L, Ps, V) ), Cs), ( catch(cpp_cand_notes(call, none, Cs, As, Ns), _, fail) -> true ; Ns = [] ), cpp_noted(no_matching_call(N), Ns, W), cpp_refuse_prog(W).
cpp_friend_called(F, As, Ps) :- length(As, N), member(A, As), cpp_adl_arg_class(A, C), atom(C), \+ cpp_lib_class(C), catch('$cpp_friend_inst'(C, Fs), _, fail), member(function(_, _, _, F, Ps, _, _), Fs), is_list(Ps), cpp_arity_fits(Ps, N), \+ cpp_params_lref_misfit(Ps, As, _), cpp_args_fit(Ps, As), !.
cpp_adl_own_key(Ctx, F, As, K) :- cpp_bare_name(F, N), catch('$cpp_ns_libkeyed'(N), _, fail), \+ cpp_member_scope(Ctx, N),
    member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_ns(C, P), cpp_ns_key(P, N, K), K \== F, !.
cpp_call_one(Ctx, F, As, E) :- nb_getval('$cpp_in_lib', no), !, catch(cpp_call(Ctx, F, As, E), error(not_lowered(W), Wh), cpp_one_words(W, Wh, As)).
cpp_call_one(Ctx, F, As, E) :- cpp_call(Ctx, F, As, E).
cpp_one_words(W, Wh, As) :- ( W = with_notes(no_matching_call(_), [n(fn(N, L), _)]), catch(cpp_one_called(N, L, As, W1), _, fail) -> throw(error(not_lowered(W1), Wh)) ; throw(error(not_lowered(W), Wh)) ).
cpp_one_called(N, L, As, W) :- \+ '$cpp_tmpl'(N, _, _), cpp_one_said(N, L, As, W).
cpp_one_said(N, L, As, W) :- '$cpp_fn_at'(N, _, Ps, _, L), cpp_one_said(Ps, N, L, As, W), !.
cpp_one_said(Ps, N, L, As, W) :- length(Ps, K), length(As, K), cpp_arg_misfit_words(Ps, As, W0), ( cpp_misfit_param(Ps, As, P, _) -> P =.. [param, _, PN|_] ; PN = none ),
    cpp_param_note(PN, Ws), ( W0 = with_notes(W2, Ns) -> true ; W2 = W0, Ns = [] ), append(Ns, [n(fn(N, L), Ws)], Ns1), W = with_notes(W2, Ns1), !.
%% THE ARGUMENT'S ASSOCIATED CLASSES ([basic.lookup.argdep]/3): its class, a plain struct or union, or an enumeration, each of the
%% namespace it is declared in -- a pointer's pointee's (0.221) -- and, for an instance of a class template, the classes of its
%% template's arguments too (0.221): `count(&s)' over the program's `ns::S *' and `size(v)' over a `std::vector<ns::S>' find
%% the program's `ns::count' and `ns::size'; ... AND A CLASS'S DIRECT AND INDIRECT BASES (/3.2; 0.221): `size(d)' over a `D :
%% ns::B' finds `ns::size(const ns::B &)'; ... AND A COMPOUND TYPE'S PARTS (0.229; /3.3, /3.5 to /3.7): a pointer's and an
%% array's element, a function type's parameters and its result, a pointer to member's class and its member's type --
%% `count(take)' over a `void take(ns::S)', `find(make)' over a `ns::S make()', `sort(&ns::M::x)', `size(arr)' over a
%% `ns::S[2]' -- AND A TEMPLATE TEMPLATE ARGUMENT'S NAMESPACE (/3.2): `data(Holder<ns::Box>{})' over a global `Holder'
%% THE ARGUMENT'S NAMESPACE'S OVERLOADS JOIN THE ORDINARY ONES (1.6.22; [basic.lookup.argdep]/1, [over.match.funcs]): where
%% two of the program's namespaces declare one function name, the global one keeps the bare name and the other's is keyed
%% (0.139), and a bare call `g(a)' of an `N::A' asked the bare name alone -- `g(...)' beside `N::g(A)' was called, 2 where
%% clang++ gives 1, a silent wrong answer. The plain overloads of the bare name and of its key in each argument's
%% namespace (cpp_adl_arg_class/2, cpp_own_class_path/2, cpp_ns_key/3) are ranked as one set (cpp_pick/3), and the keyed
%% one is called where it wins; where the bare one does, the call takes its road as before. A template of the namespace
%% takes 0.221's road (cpp_adl_own_key/4)
cpp_adl_joined(F, As, K, Ps) :- length(As, N), cpp_adl_keys(F, As, Ks),
    findall(K1-Ps0, ( member(K1, [F|Ks]), catch(cpp_fn_ready(K1), _, fail), '$cpp_fn'(K1, _, Ps0, _, O), \+ cpp_fn_hidden(K1, O, As), \+ cpp_blk_hidden(K1, Ps0), cpp_fn_arity_fits(Ps0, O, N), \+ cpp_raw_params(Ps0), cpp_args_no_clash(Ps0, As) ), KCs0), cpp_adl_fit(F, KCs0, As, KCs),
    findall(Ps0, member(_-Ps0, KCs), Cands), Cands \== [], cpp_joined_tie([F|Ks], KCs, As), cpp_pick(Cands, As, Ps), memberchk(K-Ps, KCs), K \== F.
%% ... those that the arguments convert to (1.6.282; [over.match.viable]/4): `r(u::D{})' beside the file's `template <class T> int r(const T &)' called u's `r(const C &)', with no word. None fits: the set as it is, whose words are the
%% call's, but where the bare name has a template
cpp_adl_fit(F, KCs0, As, KCs) :- nb_getval('$cpp_in_lib', no), member(_-Ps, KCs0), cpp_cand_misfits(As, Ps), !, findall(K-Qs, ( member(K-Qs, KCs0), \+ cpp_cand_misfits(As, Qs) ), KCs1), ( KCs1 == [], \+ catch(cpp_template(F, _, _), _, fail) -> KCs = KCs0 ; KCs = KCs1 ).
cpp_adl_fit(_, KCs, _, KCs).
%% ... A FUNCTION TEMPLATE OF THE ARGUMENT'S NAMESPACE JOINS THE ORDINARY PLAIN ONES (1.6.196; [over.match.best]/2: a template's exact instance is
%% better than a plain function that converts): `q(n::a)' beside the file's `int q(int)' and `n::q<T>(T)' called the file's, 90 for 9, with
%% no word. Asked in the program's code where the bare name has no template and no plain candidate takes the arguments exactly
cpp_adl_joined_tmpl(F, As, K) :- atom(F), sub_atom(F, 0, _, _, '$uj'), !, findall(K0, '$cpp_using_join'(F, K0), Ks), cpp_tmpls_ranked(F, Ks, [], As, K).   % a block's using-declarations' templates (1.6.214)
cpp_adl_joined_tmpl(F, As, K) :- nb_getval('$cpp_in_lib', no), \+ catch(cpp_template(F, _, _), _, fail), length(As, N),
    findall(K0, ( member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_path(C, CP), CP \== [], cpp_ns_key(CP, F, K0), \+ cpp_key_deeper(K0, CP), K0 \== F ), Ks0), sort(Ks0, Ks), findall(K1, ( member(K1, Ks), \+ \+ catch(cpp_template(K1, _, _), _, fail) ), KTs), KTs \== [],
    \+ ( member(K1, [F|Ks]), '$cpp_fn'(K1, _, Ps0, _, _), cpp_exact_count(Ps0, N, none, Ps1), cpp_exact_params(Ps1, As) ), !, ( KTs = [K] -> true ; cpp_tmpls_ranked(F, KTs, [], As, K) ).
%% ... AND WHERE THE BARE NAME HAS A TEMPLATE TOO, THE TWO SETS ARE RANKED AS ONE (1.6.214; [over.match.best]/2.5): `gen(p)' of an `N::P' beside the file's
%% `template <class T> int gen(T *)' was `no matching function', and N's `f(const Box<T> &)' lost to the file's `f(const T &)', with no word
cpp_adl_joined_tmpl(F, As, K) :- nb_getval('$cpp_in_lib', no), \+ \+ catch(cpp_template(F, _, _), _, fail), \+ cpp_lib_origin(F, yes), length(As, N),
    findall(K0, ( member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_path(C, CP), CP \== [], cpp_adl_key(CP, F, K0), \+ cpp_key_deeper(K0, CP), K0 \== F, \+ \+ catch(cpp_template(K0, _, _), _, fail) ), Ks0), sort(Ks0, Ks), Ks \== [],
    \+ ( member(K1, [F|Ks]), '$cpp_fn'(K1, _, Ps0, _, _), cpp_exact_count(Ps0, N, none, Ps1), cpp_exact_params(Ps1, As) ),
    cpp_tmpls_ranked(F, [F|Ks], [], As, K2), !, K2 \== F, K = K2.
%% A TEMPLATE OF std THAT THE CALL DOES NOT SEE ([basic.lookup.unqual], [basic.lookup.argdep]; 1.6.214): `apply([](int k) { return k; }, 4)' over the program's `int
%% apply(int (*)(int), int)' in a file of <tuple> took std::apply, `not lowered yet: ... tuple_size_v', since the lambda is no exact match. The program's functions
%% alone where the file writes no using and no argument is of a library's class
cpp_std_unseen(F, As) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$ccl_prog_using', yes), once(catch(cpp_template(F, _, _), _, fail)), cpp_lib_origin(F, yes), cpp_fn_of_program(F), \+ ( member(A, As), catch(cpp_class_of_type_of(A, C), _, fail), cpp_lib_class(C) ).
%% ... the one of several names whose template is the best for the arguments; two that nothing orders are an ambiguous call as one name's are (1.6.214): `t(b)' of an
%% `n::A' over the file's `template <class T> int t(T)' and n's called the file's
cpp_tmpls_ranked(F, Ns, TArgs, As, K) :- findall(N1-H1, ( member(N1, Ns), \+ \+ catch(cpp_template(N1, _, _), _, fail), cpp_held_quietly(N1, TArgs, As, Hs), member(H1, Hs) ), NHs), findall(H1, member(_-H1, NHs), Hs0), Hs0 \== [],
    cpp_ics_left(Hs0, As, Hs2), cpp_defined_first(Hs2, Hs3), cpp_most_special_fn(Hs3, Hs3, H), cpp_tmpl_tied(joined(F, NHs), [], H, Hs2), member(K-H3, NHs), H3 == H, !.
cpp_held_quietly(F, TArgs, As, Hs) :- cpp_fn_candidates(F, Cs), length(Cs, NC), ( nb_current('$cpp_first_refusal', W) -> true ; W = none ), nb_setval('$cpp_first_refusal', none),
    ( catch(cpp_softly(cpp_holding_set(F, TArgs, As, Cs, NC, Hs0)), _, fail) -> Hs = Hs0 ; Hs = [] ), nb_setval('$cpp_first_refusal', W).
%% the keys of a name in the arguments' namespaces, and those of its using-declarations (1.6.71)
cpp_adl_keys(F, As, Ks) :- ( sub_atom(F, 0, _, _, '$uj') -> cpp_bare_name(F, Fb) ; Fb = F ), findall(K0, ( member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_path(C, CP), CP \== [], cpp_adl_key(CP, Fb, K0), \+ ( catch('$cpp_type_ns'(K0, P0), _, fail), P0 \== CP ), K0 \== F ; catch('$cpp_using_join'(F, K0), _, fail) ), Ks0), sort(Ks0, Ks), Ks \== [].
%% THE PROGRAM'S PLAIN FUNCTIONS AND ITS TEMPLATES OF ONE NAME ARE ONE SET ([over.match.best]/2: the better conversions first, then the plain one; 1.6.219): a plain one
%% that takes the arguments exactly won, and else any template that takes them, so `p1(n, 'c')' over `int p1(N, int)' and `template <class T> int p1(T, double)' called the
%% template, which converts where the other promotes, `p6(n)' over `p6(const N &)' and `p6(T &)' the plain one, each with no word, and `f2(1, 2)' over `f2(long, int)' and
%% `f2(T, long)', each better at an argument, one of them. The best plain one and the best template are compared argument by argument; where a conversion's
%% rank is not told, a braced list's or a name's of several overloads, the older roads stand
cpp_set_ranked(Ks, As, V) :- nb_getval('$cpp_in_lib', no), As = [_|_], findall(K, ( member(K, Ks), \+ \+ ( catch(cpp_template(K, _, I), _, fail), cpp_fn_item(I, _) ), \+ cpp_lib_origin(K, yes) ), TKs), TKs \== [],
    cpp_set_plain(Ks, As, KP, Ps), cpp_set_tmpl(TKs, As, KT, H, Qs), cpp_set_cmps(Ps, Qs, As, Rs),
    ( memberchk(worse, Rs) -> ( memberchk(better, Rs) -> V = tie(KP-Ps, KT-H) ; V = tmpl(KT) ) ; V = plain(KP, Ps) ).
cpp_set_call(plain(K, Ps), As, E) :- cpp_fn_defined(K, Ps, D), cpp_free_call(K, Ps, D, As, E).
cpp_set_call(tmpl(K), As, E) :- cpp_tmpl_call(K, As, E).
cpp_set_call(tie(K-Ps, KT-H), As, _) :- H = h(_, _, function(LT, _, _, _, _, _, _), _, _), cpp_tmpl_with(H, BS), NT = n(fn(KT, LT), ['candidate function [with ', BS, ']']),
    ( cpp_params_key(Ps, PK), cpp_fn_cand(K, L, X, _), cpp_params_key(X, PK) -> true ; L = 0 ), NP = n(fn(K, L), ['candidate function']),
    cpp_tied_two(Ps, H, As, L-NP, LT-NT, Ns), cpp_tied_word(fn([K]), As, W0), cpp_noted(W0, Ns, W), cpp_refuse_prog(W).
%% the best plain one that the call saw, each of the program's
cpp_set_plain(Ks, As, K, Ps) :- length(As, N),
    findall(K0-Ps0, ( member(K0, Ks), catch(cpp_fn_ready(K0), _, fail), cpp_fn_of_program(K0), findall(C, ( '$cpp_fn'(K0, _, C, _, O), \+ cpp_fn_variadic(O), \+ cpp_fn_hidden(K0, O, As), \+ cpp_blk_hidden(K0, C), cpp_arity_fits(C, N), \+ cpp_raw_params(C) ), Cs0),
        cpp_seen_cands(K0, As, Cs0, Cs1), cpp_enif_cands(Cs1, As, Cs2), member(Ps0, Cs2), \+ cpp_cand_misfits(As, Ps0) ), KCs), KCs \== [],
    member(K-Ps, KCs), \+ ( member(_-Q, KCs), \+ ( cpp_set_cmps(Ps, Q, As, Rs), \+ memberchk(worse, Rs), ( memberchk(better, Rs) -> true ; cpp_same_params(Ps, Q) ) ) ), !.
cpp_set_tmpl(Ks, As, K, H, Qs) :- findall(N1-H1, ( member(N1, Ks), cpp_held_quietly(N1, [], As, Hs), member(H1, Hs) ), NHs), findall(H1, member(_-H1, NHs), Hs0), Hs0 \== [],
    cpp_ics_left(Hs0, As, Hs2), cpp_defined_first(Hs2, Hs3), cpp_most_special_fn(Hs3, Hs3, H), member(K-H3, NHs), H3 == H, !, H = h(_, _, F, B, _), cpp_tie_ps(F, Ps0), cpp_subst(Ps0, B, Qs).
cpp_set_cmps(_, _, [], []) :- !.
cpp_set_cmps(Ps, Qs, As, Rs) :- nb_getval('$cpp_in_lib', no), cpp_ics_pair(Ps, Qs, As, Rs0), !, Rs = Rs0.   % (1.6.295)
cpp_set_cmps([], Qs, [_|As], [R|Rs]) :- !, ( Qs = [_|Qs1] -> R = worse ; R = same, Qs1 = [] ), cpp_set_cmps([], Qs1, As, Rs).   % an ellipsis, the worst of all (1.6.271)
cpp_set_cmps([_|Ps], [], [_|As], [better|Rs]) :- !, cpp_set_cmps(Ps, [], As, Rs).
cpp_set_cmps([P|Ps], [Q|Qs], [A|As], [R|Rs]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, ( Q = param(QT, _) ; Q = param(QT, _, _) ), !, cpp_set_cmp(PT, QT, A, R), cpp_set_cmps(Ps, Qs, As, Rs).
cpp_set_cmp(PT, QT, A, R) :- cpp_set_rank(PT, A, K1), cpp_set_rank(QT, A, K2),
    ( K1 < K2 -> R = better ; K1 > K2 -> R = worse ; K1 =:= 4 -> cpp_param_core(PT, X), cpp_param_core(QT, Y), ( ( X == Y ; cpp_set_one_class(PT, QT) ) -> cpp_set_made_ref(PT, QT, A, R) ; cpp_set_two_classes(PT, QT, A) -> R = same ; cpp_arith_arg(A, A1), A1 \== A, \+ cpp_class_of_type(PT, _), \+ cpp_class_of_type(QT, _), cpp_set_cmp(PT, QT, A1, R) )   % ... by what its class's one function gives (1.6.250; [over.ics.rank]/3.3)
    ; cpp_ics_cmp(PT, QT, A, R0), ( R0 \== same -> R = R0 ; cpp_set_quals(PT, A, N1), cpp_set_quals(QT, A, N2), ( N1 < N2 -> R = better ; N1 > N2 -> R = worse ; cpp_list_refs(PT, QT, R) ) ) ).   % (two references to one temporary's type: the rvalue's, 1.6.252)
%% ... an object of another class by its conversion function's value (1.6.275): `f(u)' over `f(const T &)' and `f(T &&)' of a u with `operator T()' is the second's
cpp_set_by_value(PT, D) :- ccl_unref(PT, P), cpp_set_class(P, C), atom(C), D \== C, \+ cpp_derives(D, C), ( catch(cpp_conv_result(D, base([], [typedef(C)]), R), _, fail) -> R \= ref(_, _), R \= rref(_, _) ; true ).
%% ... two of one class that the argument makes a value of (1.6.271; [over.ics.rank]/3.3, /3.2.3): the rvalue's reference binds it better, `b(ci)' over `b(const S &)' and `b(S &&)'
cpp_set_made_ref(PT, QT, A, R) :- ( catch(cpp_class_of_type_of(A, D), _, fail) -> cpp_set_by_value(PT, D) ; true ), cpp_set_refkind(PT, K1), cpp_set_refkind(QT, K2), !, ( K1 == rref, K2 == lref -> R = better ; K1 == lref, K2 == rref -> R = worse ; R = same ).
cpp_set_made_ref(_, _, _, same).
cpp_set_one_class(PT, QT) :- ccl_unref(PT, P), cpp_set_class(P, C), ccl_unref(QT, Q), cpp_set_class(Q, D), C == D, !.
%% ... two classes, each made of a value that is no class's, are told apart by nothing: `d(i, i)' over `d(T &, C1)' and `d(T &&, Vt<int>)' is ambiguous
cpp_set_two_classes(PT, QT, A) :- ccl_unref(PT, P), ccl_unref(QT, Q), cpp_set_unrelated(P, A), cpp_set_unrelated(Q, A), cpp_set_makes(P, A), cpp_set_makes(Q, A).
%% ... each by a constructor that converts (1.6.275): `st("1")' over a `const std::string &' and a `const std::wstring &', whose other constructor is an explicit template, was `ambiguous'
cpp_set_makes(T, A) :- cpp_set_class(T, C), atom(C), once(( catch(cpp_converting_ctor(C, A), _, fail) ; \+ cpp_lib_class(C), cpp_class(C, cls(_, _, Ms, _, _, _)), cpp_set_va_ctor(C, Ms) )), \+ cpp_set_unmade(C, A).   % (one by its ellipsis, 1.6.277)
%% ... whose parameter the argument fits, a class template's instance's too: `str(const C *)' of a wide `str' takes no narrow text
cpp_set_unmade(C, A) :- \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, ctor, _, ctor(_, [], _, _, _)), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ cpp_set_va_ctor(C, Ms),
    \+ ( member(ctor(_, Qs, [P|Ps], _, _), Ms), \+ cpp_is_explicit(C, Qs), cpp_arity_fits([P|Ps], 1), \+ cpp_own_class_param(C, [P|Ps]), \+ catch(cpp_in_class(C, cpp_cand_misfits([A], [P])), _, fail) ).
cpp_set_refkind(T0, K) :- cpp_type_or_self(T0, T), ( T = rref(_, _) -> K = rref ; T = ref(_, _) -> K = lref ; K = val ).
%% the qualifiers that a pointer's conversion adds, and a pointer's to bool the last of its rank
cpp_set_quals(T, A, N) :- cpp_type_or_self(T, T1), ccl_unref(T1, T2), cpp_arg_type(A, AT0), ccl_unref(AT0, AT1), ( catch(ccl_resolve_type(AT1, arr(_, E)), _, fail), \+ catch(ccl_resolve_type(T2, arr(_, _)), _, fail) -> AT2 = ptr([], E) ; AT2 = AT1 ), cpp_quals_flat(T2, AT2, T3, AT),   % (an array as the pointer that it gives, 1.6.254)
    ( cpp_qualification_conv(T3, AT, K) -> N = K ; cpp_pointerish(AT), ccl_is_arith(T2) -> N = 9 ; N = 0 ).
%% ... a pointer to an array by its elements, whose qualifiers are the array's ([basic.type.qualifier]/5; 1.6.256): `h(s.arr)' over `h(int (*)[2])' and `h(const int (*)[2])'
cpp_quals_flat(T, U, T2, U2) :- catch(ccl_resolve_type(T, ptr(Q, A)), _, fail), catch(ccl_resolve_type(U, ptr(R, B)), _, fail), catch(ccl_resolve_type(A, arr(_, E)), _, fail), catch(ccl_resolve_type(B, arr(_, F)), _, fail), !, cpp_quals_flat(ptr(Q, E), ptr(R, F), T2, U2).
cpp_quals_flat(T, U, T, U).
%% a conversion's rank: 1 exact, 2 a promotion, 3 a conversion, 4 one by a class's function
cpp_set_rank(T, init(Is), K) :- !, cpp_type_or_self(T, T0), ccl_unref(T0, T1), cpp_set_rank_list(T1, Is, K).
cpp_set_rank(T, A, K) :- A \= init(_), \+ cpp_fn_set_src(A), catch(cpp_arg_type(A, AT0), _, fail), AT0 \== unknown, ccl_unref(AT0, AT), cpp_type_or_self(T, T0), ccl_unref(T0, T1), catch(once(ccl_resolve_type(T1, RT)), _, fail), catch(once(ccl_resolve_type(AT, RA)), _, fail), cpp_set_rank_(T1, AT, RT, RA, A, K0), !, K = K0.
%% ... a braced list (1.6.271; [over.ics.list]/7, /10): none for a scalar is the identity, one item as the item, and a class is made by its constructor or as an aggregate, `c({}, fn)' over
%% `c(B, U)' and `c(const int &, T (*)(T))'
cpp_set_rank_list(T, Is, K) :- ( cpp_set_class(T, C) -> \+ cpp_lib_class(C), Is == [], K = 4 ; catch(once(ccl_resolve_type(T, RT)), _, fail), ( ccl_is_arith(RT) ; RT = ptr(_, _) ), ( Is == [] -> K = 1 ; Is = [item([], A)], A \= init(_), cpp_set_rank(T, A, K) ) ), !.
cpp_set_rank_(T, AT, _, _, _, K) :- cpp_set_class(T, C), !, ( cpp_set_class(AT, D) -> ( D == C -> K = 1 ; cpp_derives(D, C) -> K = 3 ; K = 4 ) ; K = 4 ).
cpp_set_rank_(_, AT, RT, RA, _, K) :- cpp_set_class(AT, _), !, \+ cpp_bare_type(RT, RA), K = 4.
cpp_set_rank_(_, _, ptr(_, P), RA, A, K) :- !, ( cpp_null_constant(A) -> K = 3 ; RA = fn(_, _, _) -> K = 1 ; ( RA = ptr(_, E) ; RA = arr(_, E) ) -> cpp_strip_quals(P, _, P0), cpp_strip_quals(E, _, E0), cpp_type_key(P0, K1), cpp_type_key(E0, K2), ( K1 == K2 -> K = 1 ; K = 3 ) ).
cpp_set_rank_(_, _, RT, RA, A, K) :- ccl_nullptr_type(RT), !, ( ccl_nullptr_type(RA) -> K = 1 ; cpp_null_constant(A), K = 3 ).
cpp_set_rank_(_, _, arr(_, _), ptr(_, _), A, 1) :- cpp_string_literal(A, _), !.   % ... a literal, whose array is named here by its pointer (1.6.273): `f("xy")' over `f(...)', `f(T)' and `f(T &&)' was the ellipsis's with no word
cpp_set_rank_(_, _, arr(N, E), arr(M, F), _, K) :- !, catch(( ccl_const_eval(N, NV), ccl_const_eval(M, MV) ), _, fail), NV =:= MV, cpp_strip_quals(E, _, E0), cpp_strip_quals(F, _, F0), cpp_type_key(E0, K1), cpp_type_key(F0, K2), K1 == K2, K = 1.   % (whose bounds the older roads read, 1.6.255)
cpp_set_rank_(_, _, base(_, [enum(E1, _)]), base(_, [enum(E2, _)]), _, K) :- E1 \== anon, !, E1 == E2, K = 1.   % (an enumeration that its object's declaration defines, 1.6.255)
cpp_set_rank_(T, AT, RT, RA, _, K) :- cpp_bare_type(RT, B1), cpp_bare_type(RA, B2), ( B1 == B2 -> K = 1 ; ccl_is_arith(RT), ( ccl_is_arith(RA) -> ( cpp_promotes_to_underlying(AT, T) -> K = 1.5 ; cpp_promotes_to(AT, T) -> K = 2 ; K = 3 ) ; RA = ptr(_, _), K = 3 ) ).
%% ... a class or a plain struct, whose derived class's value ranks as a class's does (1.6.254)
cpp_set_class(T, C) :- ( cpp_class_of_type(T, C) -> true ; catch(cpp_rec_tag(T, C0), _, fail), ( C0 == anon -> catch(ccl_resolve_type(T, base(_, [R])), _, fail), R =.. [_, _, Ms|_], C = anon(Ms) ; C = C0 ) ).   % (an unnamed one by its members, 1.6.255)
%% ... AND TWO OF THE JOINED SET THAT TAKE THE ARGUMENTS EXACTLY AND RANK ALIKE ARE AMBIGUOUS (1.6.72; [over.ics.rank]/3.2, the
%% exact overloads' ties of 1.6.52 over one name's keys): `using N::f;' beside the file's `f(int &)', `N::f(int)' and an lvalue
%% `int', took the file's, where clang++ says `call to 'f' is ambiguous'
%% ... and each function is its own, two of one parameter list too (1.6.196): the file's `int f(n::S)' beside `n::f(S)', which was called
cpp_joined_tie(Gs, KCs, As) :- nb_getval('$cpp_in_lib', no), length(As, N), findall(K, ( member(K-_, KCs) ), Fs0), sort(Fs0, Fs),
    findall((K-Pk)-C, ( member(K, Fs), findall(C1, ( member(K-C1, KCs), cpp_exact_count(C1, N, none, C2), cpp_exact_params(C2, As) ), Ex), cpp_exact_keyed(Ex, [], EKs), member(Pk-C, EKs) ), Ks), Ks = [_, _|_],
    \+ ( member(KX-X, Ks), forall(( member(KY-Y, Ks), KY \== KX ), cpp_exact_better(X, Y, As)) ), !, findall(X, member(_-X, Ks), Xs), cpp_refuse_tied(fn(Gs), Xs, As).
cpp_joined_tie(_, _, _).
%% the key of a name in an argument's namespace, asked by a call of a namespace's own keyed function too (1.6.196): `f(y)' in `b' of a class derived from
%% `a::X', beside b's `int f(int)', is `a::f(X)', the outermost of the name that keeps it bare; it was `no matching function for call to 'f''
%% ... one of an unnamed namespace in the argument's, whose using-directive the lookup of the arguments' namespaces does not ask ([basic.lookup.argdep]/4.1; 1.6.299)
cpp_key_deeper(K, CP) :- catch('$cpp_type_ns'(K, P), _, fail), P \== CP, sub_atom(K, _, _, _, '_GLOBAL__N_'), !.
cpp_adl_key(CP, F, K) :- cpp_ns_key(CP, F, K).
cpp_adl_key(CP, F, K) :- atom(F), sub_atom(F, _, _, _, '.'), catch('$cpp_type_ns'(F, FP), _, fail), FP \== CP, cpp_bare_name(F, N), catch('$cpp_type_ns'(K, CP), _, fail), cpp_bare_name(K, N).
cpp_adl_arg_class(A, C) :- catch(cpp_class_of_type_of(A, C0), _, fail), !, cpp_adl_assoc(C0, C).
cpp_adl_arg_class(A, C) :- catch(cpp_arg_type(A, T), _, fail), ccl_unref(T, T1), catch(ccl_resolve_type(T1, R), _, fail),
    cpp_adl_type_classes(R, 0, C0), cpp_adl_assoc(C0, C).
cpp_adl_type_class(T, C) :- catch(cpp_class_of_type(T, C), _, fail), !.
cpp_adl_type_class(base(_, [S]), C) :- compound(S), ( S = struct(C, _) ; S = union(C, _) ; S = enum(C, _) ), atom(C), C \== anon.
cpp_adl_assoc(C, D) :- cpp_adl_assoc(C, 0, D).
cpp_adl_assoc(C, _, C).
cpp_adl_assoc(C, K, D) :- K < 5, catch('$cpp_inst'(C, inst(_, TArgs)), _, fail), is_list(TArgs), member(TA, TArgs), compound(TA),
    ( TA = tname(D) -> atom(D) ; catch(ccl_resolve_type(TA, R), _, fail), K1 is K + 1, cpp_adl_type_classes(R, 0, D0), cpp_adl_assoc(D0, K1, D) ), D \== C.   % (all that are associated with the argument's type, its class's bases, a pointer's pointee and a nested instance's arguments among them, 1.6.299)
cpp_adl_assoc(C, _, D) :- cpp_adl_base(C, 0, D).
cpp_adl_assoc(C, _, D) :- cpp_adl_outer(C, D).
%% ... and the class that a nested class or an enumeration is a member of ([basic.lookup.argdep]/3.2, /3.3; 1.6.300): `in(A::In{4})' over A's hidden friend `int in(const In &)' found none since 1.6.299
cpp_adl_outer(C, D) :- atom(C), \+ sub_atom(C, 0, _, _, 'lambda.'), ( catch('$cpp_encl'(C, D0), _, fail) -> D = D0 ; findall(B, sub_atom(C, B, 1, _, '.'), Bs), Bs \== [], last(Bs, B1), sub_atom(C, 0, B1, _, D), catch(cpp_class(D, _), _, fail) ), !.
%% a type's associated classes, its parts' too, some levels deep (a pointer to a function returning a pointer ...)
cpp_adl_type_classes(T, _, C) :- cpp_adl_type_class(T, C).
cpp_adl_type_classes(T, K, C) :- K < 6, cpp_adl_type_part(T, P0), cpp_adl_resolve(P0, P), K1 is K + 1, cpp_adl_type_classes(P, K1, C).
cpp_adl_type_part(ptr(_, P), P).
cpp_adl_type_part(arr(_, E), E).
cpp_adl_type_part(fn(R, _, _), R).
cpp_adl_type_part(fn(_, Ps, _), P) :- is_list(Ps), member(param(P, _), Ps).
cpp_adl_type_part(memptr(X, _, _), base([], [typedef(X)])).
cpp_adl_type_part(memptr(_, _, M), M).
%% ... a part as the declaration wrote it, resolved in the desugaring's words first: a function's parameter `ns::S' is
%% scoped([ns], 'S'), which the table's resolution alone does not name
cpp_adl_resolve(P0, P) :- ( catch(cpp_type(P0, P1), _, fail) -> true ; P1 = P0 ), catch(ccl_resolve_type(P1, P), _, fail).
cpp_adl_base(C, K, D) :- K < 32, catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), ( D = B ; K1 is K + 1, cpp_adl_base(B, K1, D) ).
%% the call qualified by the library's namespace, `std::f(...)' or `::std::f(...)', chosen with the program's own overloads of
%% the name hidden at its depth (cpp_fn_hidden/2)
cpp_lib_qualified(Path, F, G) :- ( Path = [std|_] ; Path = [global, std|_] ), !, nb_getval('$cpp_depth', D),
    ( nb_current('$cpp_libq', Q0) -> true ; Q0 = none ), nb_setval('$cpp_libq', F-D),
    ( catch(G, Ex, ( nb_setval('$cpp_libq', Q0), throw(Ex) )) -> nb_setval('$cpp_libq', Q0) ; nb_setval('$cpp_libq', Q0), fail ).
cpp_lib_qualified(_, _, G) :- call(G).
%% A QUALIFIED CALL TAKES NO OBJECT OF ANOTHER NAMESPACE (0.221; [namespace.qual]/2): a read keys apart only the names that collide
%% in it, so a bare name can hold a function template of std in one header's read and an object of std::ranges or std::ranges::views
%% in another's -- `<ranges>' holds `views::reverse' and `views::transform' bare, `<vector>' at C++20 `ranges::upper_bound' and
%% `ranges::for_each', `<algorithm>' `ranges::size' -- and `std::reverse(b, e)' went to the object's road, the adaptor's
%% operator(). A call qualified by std takes an object of the name only where one of the name's object items stands in std itself
%% (the AST's paths, `'$cpp_hdr_ast_ns''; an inline namespace's segment is none, so the comparison objects of <compare> are
%% std's); else it takes the functions' roads, and where nothing of std takes it, it is refused by name (`no_member_of_std(F)'):
%% `std::size(a)' at C++23 with <algorithm> alone, whose read holds `ranges::size' and no `std::size', called the object, where
%% clang++ over libc++ says "no member named 'size' in namespace 'std'". Another qualifier keeps its road (a namespace alias of
%% the program's names no path); a keyed name is its own
cpp_object_elsewhere(Path, F) :- findall(S, ( member(S, Path), atom(S), S \== global ), QP), last(QP, std), cpp_object_paths(F, NPs), NPs \== [],
    \+ ( member(NP, NPs), last(NP, std) ).
cpp_libq_elsewhere(F) :- nb_current('$cpp_libq', F-D), nb_getval('$cpp_depth', D), cpp_object_elsewhere([std], F).
%% ... and its function templates' candidates leave the program's own out, as its overloads do (cpp_fn_hidden/2): the program's
%% `template <class T> T max(T, T)' answered `std::max(2, 3)', 2 for clang's 3
cpp_libq_cands(F, Cs0, Cs) :- nb_current('$cpp_libq', F-D), nb_getval('$cpp_depth', D), \+ catch('$cpp_own_ns'(F, [std|_]), _, fail),
    catch('$cpp_own_tmplfn'(F, _, _), _, fail), !,
    findall(TPs-Fn, ( member(TPs-Fn, Cs0), \+ ( Fn = function(L, _, _, _, _, _, Body), catch('$cpp_own_tmplfn'(F, L, Body), _, fail) ) ), Cs).
cpp_libq_cands(_, Cs, Cs).
%% ... and IN A LIBRARY FUNCTION'S BODY its function templates' candidates leave the program's own out but by argument-dependent
%% lookup (0.233; two-phase lookup, cpp_fn_hidden/3)
cpp_lib_unq_cands(F, As, Cs0, Cs) :- nb_current('$cpp_in_lib', yes), \+ sub_atom(F, _, _, _, '.'), \+ catch('$cpp_own_ns'(F, [std|_]), _, fail),
    catch('$cpp_own_tmplfn'(F, _, _), _, fail), \+ cpp_adl_reaches_own(F, As), !,
    findall(TPs-Fn, ( member(TPs-Fn, Cs0), \+ ( Fn = function(L, _, _, _, _, _, Body), catch('$cpp_own_tmplfn'(F, L, Body), _, fail) ) ), Cs).
cpp_lib_unq_cands(_, _, Cs, Cs).
cpp_object_paths(F, NPs) :- findall(I, catch('$cpp_hdr_ast'(F, I), _, fail), Is), Is \== [], findall(P, catch('$cpp_hdr_ast_ns'(F, P), _, fail), Ps),
    cpp_cross_zip(Is, Ps, IPs), !, findall(NP, ( member(I-P, IPs), P \== c, cpp_object_item(I, F), cpp_ns_named_path(P, NP), NP \== [] ), NPs).
cpp_object_paths(_, []).
cpp_object_item(declaration(_, _, _, Vs), F) :- member(var(F, T, _), Vs), \+ T = fn(_, _, _), !.
cpp_bare_name(F, N) :- atomic_list_concat(Ss, '.', F), last(Ss, N), !.
cpp_block_object(N) :- ccl_locals(Fs), member(F, Fs), memberchk(N-T, F), T \= fn(_, _, _), !.
cpp_member_scope(Ctx, N) :- atom(Ctx), Ctx \== none, catch(cpp_has_member(Ctx, N), _, fail), !.
%% ... a name that the file declares outside every namespace is of none, whatever namespace has one of it (1.6.214): `k(a)' of the file's `A' looked in `namespace n { struct A ...'
cpp_own_class_ns(C, P) :- ( catch('$cpp_inst'(C, inst(C0, _)), _, fail) -> true ; C0 = C ), atom(C0), \+ catch('$cpp_file_has'(C0), _, fail), ( catch('$cpp_type_ns'(C0, P), _, fail) ; catch('$cpp_own_ns'(C0, P), _, fail) ), is_list(P), !.
%% an argument one of whose associated classes is the program's, of the namespace the program's function F is declared in, the
%% global one where it names none (0.233; two-phase lookup, cpp_fn_hidden/3): a class, a union or an enumeration no library
%% header declares
cpp_adl_reaches_own(F, As) :- ( catch('$cpp_own_ns'(F, FP0), _, fail) -> FP = FP0 ; FP = [] ), member(A, As), cpp_adl_arg_class(A, C), cpp_own_class_path(C, CP), CP == FP, !.
cpp_own_class_path(C, P) :- ( catch('$cpp_inst'(C, inst(C0, _)), _, fail) -> true ; C0 = C ), atom(C0), \+ cpp_lib_class(C0), \+ cpp_lib_class(C),
    ( cpp_own_class_ns(C, P0) -> P = P0 ; P = [] ).
cpp_adl_call(K, As, E) :- cpp_fn_exact(K, As, Ps, D), !, cpp_free_call(K, Ps, D, As, E).
cpp_adl_call(K, As, E) :- catch(cpp_template(K, _, Item), _, fail), cpp_fn_item(Item, _), catch(cpp_instantiate_function(K, [], As, Name), error(not_lowered(_), _), fail), !,
    cpp_fill_defaults(Name, As, As0), cpp_ref_args(Name, As0, As1), E = call(id(Name), As1).
cpp_adl_call(K, As, E) :- cpp_fn_best(K, As, Ps, D), !, cpp_free_call(K, Ps, D, As, E).
%% A TRIVIAL DESTRUCTOR'S CALL STILL EVALUATES ITS OBJECT EXPRESSION (0.136; [expr.call]/5): `(--__end_)->~value_type()' over an
%% int, in libc++'s valarray::__clear, decrements -- dropped with the call, the loop never ended (every std::valarray's
%% destructor). A plain name has nothing to evaluate.
%% THE EXCEPTION OBJECT'S DESTRUCTOR IS THERE FOR THE THROW ([except.throw]/5; 1.6.214): one deleted or private was thrown, with no word
cpp_throw_dtor(_, T) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(T, C), \+ cpp_lib_class(C), cpp_abstract_class(C), !, cpp_refuse_prog(throw_abstract(C)).
cpp_throw_dtor(Ctx, T) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type(T, C), !,
    ( cpp_acc_owner(C, '$dtor', O, A), A \== (public), \+ cpp_may_access(Ctx, O, A, '$dtor', none) -> cpp_refuse_prog(throw_dtor_access(A, O)) ; cpp_dtor_fault(C, _) -> cpp_del_dtor(C), cpp_refuse_prog(deleted_use) ; true ).
cpp_throw_dtor(_, _).
%% AN EXPLICIT DESTRUCTOR CALL ([class.dtor]/14, [expr.prim.id.dtor]; 1.6.214): a virtual destructor's is dispatched as any virtual call, `b->~B()' over a D's object, which called B's
%% alone, with no word; one by its class's scope, `p->B::~B()', is that class's own, over the base's part. The name is of the object's own type
cpp_dtor_call(Ctx, q(Path, N), X, E) :- !, ( atom(N), catch(cpp_scope_class(Path, C0), _, fail), atom(C0), cpp_not_base_of(C0, X) -> cpp_qual_none(X, Path, dtor(N), C0) ; true ), ( catch(cpp_qual_object(X, Path, none, C, B), error(not_lowered(_), _), fail), cpp_dtor(C, D) -> cpp_dtor_there(Ctx, C), E = call(id(D), [addr(B)]) ; cpp_dtor_pseudo(X, E) ).
cpp_dtor_call(Ctx, N, X, E) :- cpp_dtor_named(N, X), ( cpp_class_of_type_of(X, C), cpp_dtor(C, D) -> cpp_dtor_there(Ctx, C), ( X = deref(P) -> true ; P = addr(X) ), ( cpp_static_object(X) -> E = call(id(D), [P]) ; cpp_destroy(P, C, D, E) ) ; cpp_dtor_pseudo(X, E) ).
cpp_dtor_there(Ctx, C) :- cpp_check_access(Ctx, C, '$dtor'), ( cpp_dtor_fault(C, _) -> cpp_del_dtor(C), cpp_refuse_prog(deleted_use) ; true ).
cpp_dtor_pseudo(X, E) :- ( X = deref(P) -> cpp_pseudo_dtor(P, E) ; cpp_pseudo_dtor(X, E) ).
%% ... `a.~B()' over an A, and `i.~L()' over an int, were built
cpp_dtor_named(N, X) :- nb_getval('$cpp_in_lib', no), ( N = ty(T) -> true ; \+ catch(cpp_template(N, _, _), _, fail), T = base([], [typedef(N)]) ), catch(ccl_type_of(X, XT0), _, fail), XT0 \== unknown, ccl_unref(XT0, XT), \+ ( atom(N), cpp_rec_tag(XT, D), atom(D), cpp_own_name(D, N) ), cpp_dtor_misnamed(T, XT, W), !, cpp_refuse_prog(W).   % (the object's class has its own name in its scope, [basic.lookup.qual.general]/6; 1.6.300: `q->~B()' of a class of the second of two namespaces was refused in every version)
cpp_dtor_named(_, _).
cpp_dtor_misnamed(T, _, dtor_unknown(N)) :- cpp_type_unknown(T, _), !, T = base(_, [typedef(N)]).
cpp_dtor_misnamed(T0, XT, W) :- catch(cpp_type(T0, T), _, fail), once(ccl_resolve_type(T, RT)), once(ccl_resolve_type(XT, RX)), ( cpp_static_class(RT, C) -> true ; C = none ), ( cpp_static_class(RX, D) -> true ; D = none ), ir_type_aka(T, S), ir_type_aka(XT, SX),
    (   C \== none, D \== none -> C \== D, W = with_notes(dtor_misnamed(S, SX), [n(class(C), ['type ''', S, ''' found by destructor name lookup'])])
    ;   C == none, D == none, ir_unqual(RT, U1), ir_unqual(RX, U2), \+ cpp_same_type(U1, U2), W = pseudo_misnamed(SX, S) ).
%% ... A PSEUDO-DESTRUCTOR CALL IS VOID ([expr.call]/5; 1.6.106): its object expression evaluated and nothing else, so that a
%% statement of it throws no value away -- `(--e)->~T()' over an int was the comma `--e, 0', its zero `expression result unused'
cpp_pseudo_dtor(X, cast(base([], [void]), int(0))) :- ( X = id(_) ; X = this ), !.
cpp_pseudo_dtor(X, cast(base([], [void]), X)).
%% A BASE'S MEMBER TEMPLATE CALLED BARE WITH EXPLICIT ARGUMENTS (0.93): the class's own first, then each base's
%% ([class.member.lookup]: the bases are searched where the class itself has no such name), the signature checked in
%% the class that DECLARES it. libc++'s `__tuple_sfinae_base' declares `__do_test<_Trait>(...)' and every derived
%% trait calls it bare -- found in the derived class alone, the call fell to the CLASS-template road and refused
%% `template_without_body(__do_test)', which the static fold caught, leaving the trait's `value' an undefined extern.
cpp_member_template_of(C, M, TArgs, As, Name, C) :- '$cpp_mt'(C, M, _, _), !, cpp_member_template_call(C, M, TArgs, As, Name).
cpp_member_template_of(C, M, TArgs, As, Name, Owner) :- cpp_base_scope(C, B), cpp_member_template_of(B, M, TArgs, As, Name, Owner), !.
cpp_static_member_template(C, M) :- '$cpp_mt'(C, M, _, method(_, Qs, _, _, _, _, _)), memberchk(static, Qs), !.
%% THE CALL OF A MEMBER TEMPLATE WITH ITS ARGUMENTS GIVEN, through an object or a pointer (0.121): the class's own template or a BASE's, `this' moved through the base
%% sub-objects, null where the template is static, the defaults filled. libc++ 18's `variant::emplace' calls `__impl_.__emplace<_Ip>(...)' of a base of `__impl'.
cpp_member_tmpl_via(C, ObjLv, Ptr, M, TArgs, As, E) :-   % ... THE OBJECT the call is made on known to the candidates (0.206), as a call without arguments given has it: one with an explicit object parameter deduces its `Self' from it -- C++26's `v.visit<R>(f)', `template <class _Rp, class _Self, class _Visitor> _Rp visit(this _Self &&, _Visitor &&)' in libc++ 21, was `no_member_template(visit)'
    ( nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C) -> cpp_obj_state(ObjLv, cpp_member_template_of(C, M, TArgs, As, Name, Owner))   % ... and its const, its volatile and its category (1.6.280, 1.6.294): `p.get<0>()' of `template <int I> auto &get() const &' beside its twin of `&' was the first one declared, `read-only variable is not assignable'
    ; cpp_obj_const_now(K), cpp_with_obj_expr(ObjLv, cpp_with_obj_const(K, cpp_member_template_of(C, M, TArgs, As, Name, Owner))) ), cpp_fill_defaults(Name, As, As1),
    (   cpp_static_member_template(Owner, M) -> P = nullptr
    ;   cpp_base_hops(C, Owner, Hops), Hops \== [] -> cpp_hops(ObjLv, Hops, B), P = addr(B)
    ;   P = Ptr ),
    cpp_object_arg(Name, P, Obj), E = call(id(Name), [Obj|As1]).
%% A BARE CALL OF A STATIC MEMBER passes no object (0.115): a static method, or a static member TEMPLATE of the class
%% (cpp_static_member_template). Why: a hidden friend template walked in its class calls the static member template
%% `cur(i)' bare, and `this' was passed where none is declared, `undeclared(this)'. `friendtmpl.cpp'.
cpp_static_bare(C, M) :- ( cpp_static_method(C, M, _) ; cpp_static_member_template(C, M) ), !.
%% ... AND THE FUNCTION CHOSEN is the static one (0.117): `vector<bool>' declares `void swap(vector &)' and `static void swap(reference,
%% reference)', and `swap(__v)' in `reserve' went out with a null `this' because the NAME has a static overload -- a segmentation fault on
%% the first `reserve' of any `vector<bool>'. The name decides only what to ask; the chosen function decides the object. `vectorbool.cpp'.
cpp_static_bare(C, M, Name) :- ( cpp_static_method(C, M, Name) ; cpp_static_member_template(C, M) ), !.
cpp_static_method(C, M, Name) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, M, Ps, _, _), Ms), memberchk(static, Qs), cpp_mangle_q(C, M, Qs, Ps, Name), !.
%% A BASE'S STATIC MEMBER FUNCTION NAMED THROUGH THE DERIVED CLASS, `&D::one' and `D::one' (1.6.57; [class.member.lookup], [expr.unary.op]/3):
%% the class whose member it is, found as a call finds it, unless the derived class has a member of the name, which hides it. It
%% was `undeclared('D.one')' as a value, and its address took the pointer to member's road
cpp_xobj_named(Name) :- atom(Name), sub_atom(Name, _, _, _, '.x.'), !.
cpp_xobj_method(C, M, Name) :- cpp_class(C, cls(_, _, Ms, _, _, _)), findall(Qs-Ps, member(method(_, Qs, _, M, Ps, _, _), Ms), [Q-P]), memberchk(explicit_this(_, _), Q), cpp_mangle_q(C, M, Q, P, Name), !.
cpp_static_method_class(C, M, C) :- cpp_static_method(C, M, _), !.
cpp_static_method_class(C, M, O) :- \+ ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(X, Ms), cpp_member_named(X, M) ), cpp_base_scope(C, B), cpp_static_method_class(B, M, O), !.
%% A STATIC MEMBER FUNCTION'S BODY, in the program's code and evaluated (1.6.28; [class.static.mfct]/2, [expr.prim.this]/3,
%% [expr.prim.id.general]/4): no `this', no member that is not static and no call of a member function that is not static,
%% bare or named with its class or a base -- clang++'s `invalid use of 'this' outside of a non-static member function', `invalid
%% use of member 'a' in static member function', `call to non-static member function without an object argument'. Each
%% built: the desugaring gives a static method a `this' of its own, which the call passes as null. The signature is the
%% walk's class's own -- a local class's member function, and a lambda's, even a static one, are walked in their own
%% class --, and sizeof's and decltype's operands are unevaluated
cpp_static_body_now(Ctx) :- \+ nb_current('$cpp_uneval', yes), cpp_fsig_now(fsig(member, C, _, _, _, _, FQs, _)), C == Ctx, ( memberchk(static, FQs) -> true ; memberchk(explicit_this(_, _), FQs), \+ memberchk(closure, FQs) ).   % (the body of a member with an explicit object parameter names no member without it, 1.6.281; [expr.prim.this]/3)
%% ... whose words are of it
cpp_xobj_body_now :- cpp_fsig_now(fsig(member, _, _, _, _, _, FQs, _)), memberchk(explicit_this(_, _), FQs), \+ memberchk(closure, FQs).
cpp_static_use_refuse(N) :- cpp_fsig_now(fsig(_, _, _, _, _, _, FQs, _)), memberchk('$init', FQs), !, cpp_refuse_prog(fault(['invalid use of non-static data member \'', N, '\''])).   % a static member's initializer (1.6.214, cpp_static_walk/5)
cpp_static_use_refuse(N) :- cpp_xobj_body_now, !, cpp_refuse_prog(fault(['invalid use of member \'', N, '\' in explicit object member function'])).   % (1.6.281)
cpp_static_use_refuse(N) :- cpp_refuse_prog(static_member_use(N)).
%% a static member function of the name that the call chose, the class's own or a base's, an empty one's too, whose
%% sub-object no hop names (1.6.28: libc++'s num_get calls `__num_get_base::__get_base' so, `staticbase.cpp')
cpp_static_held(C, M, Name) :- cpp_static_bare(C, M, Name), !.
cpp_static_held(C, M, Name) :- cpp_base_scope(C, B), cpp_static_held(B, M, Name), !.
%% A LAMBDA THAT CAPTURED NO `this', MADE IN A MEMBER FUNCTION (1.6.29; [expr.prim.lambda.capture]/8): its body names no
%% member of the class that is not static, by itself, with its class or by `this', and calls none -- clang++'s `'this'
%% cannot be implicitly captured in this context', and in a static member function's lambda the static function's words
%% (cpp_static_body_now/1). They were `use of undeclared identifier 'm'', the words of a call with no object and the
%% lowering's `no_member(a, ...)'. The mark is the call operator's own signature, in the program's code and evaluated: the
%% closure's other members, which the desugaring writes, keep their `this'; a lambda made in another lambda is not asked
cpp_closure_uncaptured(Ctx, EC, K) :- \+ nb_current('$cpp_uneval', yes), cpp_closure_unthis(Ctx, EC, K).
%% ... AND IN ITS UNEVALUATED OPERANDS (1.6.31; [expr.prim.id.general]/4, [expr.prim.this]/2): `sizeof(a)', `decltype(a)' and
%% `sizeof(this->a)' of a member are typed through a null object of the class (cpp_null_object/2), as clang++ takes them;
%% they were `use of undeclared identifier 'a'', `decltype_unknown' and the lowering's `sizeof(arrow(id(this),a))'
cpp_closure_unthis(Ctx, EC, K) :- atom(Ctx), nb_getval('$cpp_in_lib', no), cpp_fsig_now(fsig(member, C, operator('()'), _, _, _, _, _)), C == Ctx,
    \+ cpp_closure_this(Ctx, _), catch('$cpp_pf_closure'(Ctx, Encl, _), _, fail), cpp_closure_outer(Encl, 0, EC, FQs), ( memberchk(static, FQs) -> K = static ; K = member ).
%% ... A LAMBDA MADE IN ANOTHER LAMBDA TOO (1.6.69): the function that the closures are made in, through each enclosing closure's
%% call operator -- `[this] { auto k = [] { return m; }; }' is clang++'s `'this' cannot be implicitly captured in this context',
%% where it was `use of undeclared identifier 'm''
cpp_closure_outer(Encl, D, EC, FQs) :- D < 16, cpp_fsig_unwrap(Encl, fsig(member, EC0, _, _, _, _, FQs0, _)), atom(EC0),
    ( catch('$cpp_pf_closure'(EC0, Encl1, _), _, fail) -> D1 is D + 1, cpp_closure_outer(Encl1, D1, EC, FQs) ; EC = EC0, FQs = FQs0 ).
cpp_null_object(EC, cast(ptr([], base([], [typedef(EC)])), int(0))).
%% ... with the note of the lambda that would capture it (1.6.219; clang's buildLambdaThisCaptureFixit), `explicitly capture 'this'' at its introducer; an explicit `[this]' in a lambda that holds none has no note
cpp_unthis_refuse(Ctx, K, X) :- ( K == member -> cpp_unthis_note(Ctx) ; true ), cpp_unthis_words(K, X, W), cpp_refuse_prog(W).
cpp_unthis_note(C) :- ( atom(C), catch(cpp_closure_place(C, _, L, _), _, fail) -> nb_setval('$ir_fail_note', gnotes([n(line(L), ['explicitly capture ''this'''])])) ; true ).
cpp_unthis_words(member, _, this_not_captured).
cpp_unthis_words(static, this, static_this).
cpp_unthis_words(static, use(N), static_member_use(N)).
cpp_unthis_words(static, call, nonstatic_no_object).
cpp_base_hops(C, C, []) :- !.
cpp_base_hops(Ctx, C, Hops1) :- cpp_class_l(Ctx, cls(B, _, _, _, _)), B \== none, cpp_base_hops(B, C, Hops), cpp_base_hop(B, ['$base'|Hops], Hops1).
cpp_base_hops(Ctx, C, [Slot|Hops]) :- '$cpp_base_slot'(Ctx, B, Slot), cpp_base_hops(B, C, Hops).
cpp_base_hops(Ctx, C, Hops) :- '$cpp_extra'(Ctx, Es), member(B, Es), \+ '$cpp_base_slot'(Ctx, B, _), cpp_base_hops(B, C, Hops).   % A LATER EMPTY BASE has no sub-object (0.121): its address is the object's, no hop -- `this->B::f()' in a class over two empty closures (the `overloaded' idiom)
%% `::operator new(n)' AND ITS KIN WRITTEN OUT, and libc++'s __builtin_operator_new and __builtin_operator_delete (0.202; malloc and
%% free before, an alignment dropped): the allocation or deallocation function a call of that name takes -- a replaceable one by its
%% arguments' kinds (the program's where it replaces it), a reserved placement form its pointer ([new.delete.placement]), any other the
%% program's own overload set
cpp_operator_new(Op, As, E) :- cpp_alloc_op(Op), cpp_arg_kinds(As, Ks), cpp_written_alloc(Op, Ks, As, E).
cpp_written_alloc(Op, [size, ptr], [_, P], cast(ptr([], base([], [void])), P)) :- memberchk(Op, [new, 'new[]']), !.
cpp_written_alloc(Op, [ptr, ptr], _, cast(base([], [void]), int(0))) :- memberchk(Op, [delete, 'delete[]']), !.
cpp_written_alloc(Op, Ks, As, E) :- cpp_alloc_sym(Op, Ks, F), !, cpp_copies(call(id(F), As), E).
cpp_written_alloc(Op, _, As, E) :- length(As, N), length(Qs, N), cpp_free_operator(Op, Qs, Set), cpp_call(none, id(Set), As, E).
%% what a pointer to a member function does not take of an invocation's object and arguments ([func.require]/1)
cpp_invoke_unfit(F, O, As, W) :- catch(( cpp_arg_type(F, FT), ccl_resolve_type(FT, memptr(C, _, MT)), ccl_resolve_type(MT, fn(_, Ps, VQ)) ), _, fail),
    (   \+ catch(cpp_invoke_object(O, C, _, _), _, fail) -> cpp_arg_type(O, OT), OT \== unknown, W = invoke_object(C)
    ;   cpp_fn_q(VQ, V, _), length(Ps, N), length(As, M), ( M < N, W0 = too_few_args(N, M) ; M > N, V \== true, W0 = too_many_args(N, M) ) -> W = W0
    ;   \+ cpp_args_fit(Ps, As), W = invoke_object(C) ).
%% nothing here is evaluated at compile time, so a run-time answer is the true one
cpp_builtin_call('__builtin_source_location', [], E) :- !, cpp_srcloc(E).   % the place of the call whose default argument it is: std::source_location::current() (0.166, below)
cpp_builtin_call(B, [], E) :- cpp_srcloc_builtin(B, K), !, cpp_srcloc_value(K, B, E).   % clang's `__builtin_FILE()', `__builtin_LINE()' and kin: the same place (0.201, below; glibc's `assert')
cpp_builtin_call('__builtin_invoke', [F, O|As], E) :-     % ... AND THROUGH A std::reference_wrapper THE OBJECT THAT IT HOLDS ([func.require]/1.2, 1.5; 1.6.288): `std::invoke(&Btn::click, std::ref(b), 1)' called the member on the wrapper itself
    cpp_class_of_type_of(O, WC), '$cpp_inst'(WC, inst(reference_wrapper, _)), cpp_arg_type(F, FT), ccl_resolve_type(FT, memptr(C, _, _)), C \== WC, cpp_call(none, member(O, get), [], O1), !, cpp_builtin_call('__builtin_invoke', [F, O1|As], E).
cpp_builtin_call('__builtin_invoke', [F, O|As], E) :-     % ... AND THROUGH A SMART POINTER, AN ITERATOR OR AN OPTIONAL WHAT ITS `*' GIVES ([func.require]/1.3, 1.6; 1.6.290): `std::invoke(&A::f, p)' over a shared_ptr called f on the handle's own bytes
    cpp_class_of_type_of(O, WC), cpp_arg_type(F, FT), ccl_resolve_type(FT, memptr(C, _, _)), atom(C), \+ cpp_record_is(WC, C), catch(cpp_has_member(WC, operator('*')), _, fail), catch(cpp_expr(none, deref(O), O1), error(not_lowered(_), _), fail), !, cpp_builtin_call('__builtin_invoke', [F, O1|As], E).
cpp_builtin_call('__builtin_invoke', [F, O], E) :-        % A POINTER TO A DATA MEMBER applied to an object is `o.*pm', and `p->*pm' for a pointer to the object ([func.require]/1.4, 1.5; 0.126): libc++ 21 writes std::invoke and __invoke_result on __builtin_invoke, where libc++ 18 had overloads of __invoke that read `std::forward<_A0>(__a0).*__f' -- a detection of `int Pt::*' called with a `Pt &' met no_member_type(__invoke_result_impl..., type)
    cpp_arg_type(F, FT), ccl_resolve_type(FT, memptr(C, _, MT)), MT \= fn(_, _, _), !,
    (   cpp_invoke_object(O, C, P, Const-Cat), cpp_memptr_read(P, F, E0) -> cpp_invoke_result(Const, Cat, E0, E)
    ;   cpp_refuse(0, invoke_object(C)) ).                    % an argument that is no object of the class (or derived) and no pointer to one: not invocable, which a detection reads
cpp_builtin_call('__builtin_invoke', [F, O|As], _) :- cpp_invoke_unfit(F, O, As, W), !, cpp_refuse(0, W).   % ... that takes the object and the arguments (1.6.294), which a detection reads: `std::is_invocable_v<void (P::*)(), int>' and `<void (P::*)(), P &, int>' held, and `std::jthread(&P::loop, this)' handed its stop_token to a loop that has no parameter
cpp_builtin_call('__builtin_invoke', [F, O|As], E) :- cpp_memptr_call(F, O, As, E), !.   % ... and a POINTER TO MEMBER as the callee is `(obj.*pm)(args...)': std::invoke and std::mem_fn are written on it
cpp_builtin_call('__builtin_invoke', [F|As], E) :- !, cpp_call(none, F, As, E).   % clang's __builtin_invoke(f, args...) is std::invoke: the callee applied to the arguments (a callable object through its operator(), a function by name); libc++'s __invoke_result asks it under a decltype
cpp_builtin_call('__builtin_is_constant_evaluated', [], E) :- !, ( nb_getval('$cpp_in_lib', no) -> E = call(id('__builtin_is_constant_evaluated'), []) ; E = bool(false) ).   % the program's stays a call (1.6.218): true to the evaluator of a constant (cpp_const_fold/2), false to the lowering
cpp_builtin_call('__atomic_always_lock_free', [S, P], B) :- cpp_const_value(S, K), !, ( ccl_lock_free_at(K, P) -> B = bool(true) ; B = bool(false) ).   % over the desugared pointer (0.194): libc++ 21's atomic_ref hands it `std::addressof' of an aligned instance
cpp_builtin_call('__builtin_classify_type', [X], int(K)) :- cpp_arg_type(X, T), ccl_type_class(T, K), !.   % the class of the operand's type, clang's numbers (0.194)
cpp_builtin_call('__builtin_launder', [P], P).
cpp_builtin_call('__builtin_addressof', [X], addr(X)).
cpp_builtin_call('__builtin_expect', [E, _], E).
cpp_builtin_call('__builtin_assume_aligned', [P|_], P).
cpp_builtin_call('__builtin_operator_new', As, E) :- cpp_operator_new(new, As, E).          % the global allocation function its arguments name (0.202): a size, an alignment, the nothrow tag
cpp_builtin_call('__builtin_operator_delete', As, E) :- cpp_operator_new(delete, As, E).
%% the memory builtins are the C library's functions, which the lowering declares when the file did not
%% (ir_cpp_prelude): libc++ relocates a vector's elements with __builtin_memcpy
cpp_builtin_call('__builtin_memcpy', As, call(id(memcpy), As)) :- cpp_lib_arg_count('__builtin_memcpy', As), cpp_builtin_written('__builtin_memcpy', memcpy, As).
%% THE MATH BUILTINS ARE LIBM'S FUNCTIONS, declared here when no header did: libc++'s <cmath> wrappers are
%% `inline float ceil(float __x) { return __builtin_ceilf(__x); }', which the hash table's rehash calls, and
%% <unordered_map>'s closure declares no `ceilf'. The long double form is libm's (`sqrtl'), a long double being x87's
%% 80 bits on x86-64 since 0.108; the prototype is emitted once, as a mangled declaration is (cpp_use_mangled).
cpp_builtin_call(B, As, call(id(B), As)) :- atom(B), ccl_lib_builtin(B, F, T), ( cpp_eval_fp_builtin(B, _) -> true ; cpp_lib_overloaded(F, T) ), !, cpp_lib_arg_count(B, As).   % by the builtin's own type where an overload has the function's name
cpp_builtin_call(B, As, call(id(F), As)) :- atom(B), atom_concat('__builtin_', F0, B), cpp_math_fn(F0, F, Ret, Ps), !, cpp_lib_arg_count(B, As), cpp_math_declared(F, Ret, Ps), ( ir_abs_fn(F, _, _, _) -> cpp_builtin_written(B, F, As) ; true ).
%% THE INTEGER ABSOLUTE VALUES (0.117, 1.6.21) are the lowering's builtins, `llvm.abs' (ccl_abs_builtin/2): libc++'s <stdlib.h>
%% writes `abs(long)' as `__builtin_labs(__x)', which `std::abs(-4L)' met as an undeclared name, and from 0.117 to 1.6.20
%% they were the C library's abs, labs and llabs by name -- a name that libc++ 23's `template <class = int> int abs(int)'
%% resolved to the C++ overloads of its own scope, chrono's template among them
cpp_builtin_call(B, As, call(id(B), As)) :- ccl_abs_builtin(B, _), !.
cpp_builtin_call('__builtin_memmove', As, call(id(memmove), As)) :- cpp_lib_arg_count('__builtin_memmove', As), cpp_builtin_written('__builtin_memmove', memmove, As).
cpp_builtin_call('__builtin_memset', As, call(id(memset), As)) :- cpp_lib_arg_count('__builtin_memset', As), cpp_builtin_written('__builtin_memset', memset, As).
cpp_builtin_call('__builtin_char_memchr', As, call(id(memchr), As)).   % clang's memchr over char: libc++'s char_traits<char>::find, which getline scans a buffer with
%% THE WIDE ONES are the C library's too, and are DECLARED here when no header did (as the math builtins are):
%% libc++ calls them through `__constexpr_wmemchr' and kin precisely so its <string> and <algorithm> need no
%% <cwchar>, and `std::find' of an INT goes that road -- `sizeof(int) == sizeof(wchar_t)' on this ABI
cpp_builtin_call('__builtin_wmemchr', As, call(id(wmemchr), As)) :- cpp_wide_fn(wmemchr, Ret, Ps), cpp_math_declared(wmemchr, Ret, Ps).
cpp_builtin_call('__builtin_wmemcmp', As, call(id(wmemcmp), As)) :- cpp_wide_fn(wmemcmp, Ret, Ps), cpp_math_declared(wmemcmp, Ret, Ps).
cpp_builtin_call('__builtin_wcslen', As, call(id(wcslen), As)) :- cpp_wide_fn(wcslen, Ret, Ps), cpp_math_declared(wcslen, Ret, Ps).
%% what this compiler can only answer at run time, or need not answer at all: a constant test is FALSE (nothing
%% here is folded past ccl_const_eval), an assumption and a prefetch are nothing, and an unreachable point is nothing
cpp_builtin_call('__builtin_constant_p', [X], E) :- nb_current('$cpp_in_lib', no), !, E = call(id('__builtin_constant_p'), [X]).   % IN THE PROGRAM'S CODE (1.6.81) the lowering's own test, 1 where X folds and else llvm.is.constant, as clang emits it
cpp_builtin_call('__builtin_constant_p', [_], int(0)).
cpp_builtin_call('__builtin_assume', [X], E) :- nb_current('$cpp_in_lib', no), !, E = call(id('__builtin_assume'), [X]).   % IN THE PROGRAM'S CODE (1.6.218) the lowering's: LLVM is told it, and clang++'s word of an effect; it was a 0, `expression result unused'
cpp_builtin_call('__builtin_assume', [_], int(0)).
cpp_builtin_call('__builtin_assume_dereferenceable', [_|_], int(0)).   % libc++'s `__assume_valid_range', which EVERY range algorithm over a vector's iterators calls
cpp_builtin_call('__builtin_unreachable', [], E) :- ( nb_current('$cpp_in_lib', yes) -> E = int(0) ; E = call(id('__builtin_unreachable'), []) ).   % the program's own call is LLVM's terminator, and the evaluator's trap (1.6.23); a library's body answers it as nothing, as before
cpp_builtin_call('__builtin_prefetch', As, E) :- nb_current('$cpp_in_lib', no), !, E = call(id('__builtin_prefetch'), As).   % IN THE PROGRAM'S CODE (1.6.81) the lowering's, `llvm.prefetch', and its count's words
cpp_builtin_call('__builtin_prefetch', [_|_], int(0)).
%% THE BIT COUNT, folded here where the argument folds: libc++ writes a type's `digits' as
%% `__builtin_popcountg(~__make_unsigned_t<type>(0)) - is_signed', and numeric_limits<ptrdiff_t>::__max is built
%% from it -- a static const that does not fold is emitted `extern' and the link finds nothing. cocolog's integers
%% are 61-bit, so `~0' is -1 and the count is taken from the type's WIDTH: 64 - popcount(\ -1) = 64 - 0.
cpp_builtin_call(N, [X], int(P)) :- cpp_popcount_name(N), ccl_bit_fold(N, X, [], P).   % over its parameter's width but a `g' form's (1.6.89)
%% ... AND THE OTHER LIBRARY BUILTINS ARE THE C LIBRARY'S FUNCTIONS (1.6.47; ccl_lib_builtin/3), declared here when no header
%% did: `__builtin_strcpy', `__builtin_printf', `__builtin_malloc' and `__builtin_abort' were `use of undeclared identifier',
%% and `__builtin_strlen', `__builtin_memcmp' and `__builtin_memchr' were their functions' calls that no declaration named,
%% `use of undeclared identifier 'strlen'' in a file that included no <string.h>
%% A VERBOSE TRAP'S STRING IS CONSTANT-EVALUATED (1.6.196; clang's manual, __builtin_verbose_trap): `msg(1)' of a constexpr function, `v.data()' of a
%% constexpr string_view, a constexpr object's or array's member are the string that the evaluator's pointer reads. Each was `not lowered yet:
%% verbose_trap_string(call)', since the lowering folds no call
cpp_builtin_call('__builtin_verbose_trap', As0, call(id('__builtin_verbose_trap'), As)) :- !, findall(A, ( member(A0, As0), ( cpp_trap_text(A0, Cs) -> cpp_folded_words(A0, str(Cs)), A = str(Cs) ; ( cpp_trap_not_char(A0) -> cpp_folded_words(A0, nullptr) ; true ), A = A0 ) ), As).
cpp_builtin_call(B, As, C) :- atom(B), sub_atom(B, 0, _, _, '__builtin_'), ( ccl_str_fold(B, As, _) -> true ; memberchk(B, ['__builtin_strlen', '__builtin_wcslen']), nb_getval('$cpp_in_lib', no), catch(cpp_eval_reduce(call(id(B), As), [], int(_)), _, fail) ), !, C = call(id(B), As).   % over a literal or a constant array it keeps its name, a constant to the evaluator and to the lowering (1.6.196, ccl_str_fold/3)
cpp_builtin_call(B, As, call(id(B), As)) :- memberchk(B, ['__builtin_alloca', '__builtin_alloca_uninitialized', '__builtin_alloca_with_align']), !, cpp_lib_arg_count(B, As).   % the frame's memory keeps its name, the lowering's `alloca' (1.6.54, ir_call/4): the C library has no function of the name
cpp_builtin_call(B, As, call(id(B), As)) :- atom(B), atom_concat('__builtin___', R, B), atom_concat(_, '_chk', R), ccl_lib_builtin(B, _, _), !, cpp_lib_arg_count(B, As).   % a _chk builtin keeps its name too, the lowering's as C's (1.6.167, ir_call/4): the library's `__memcpy_chk', which it was from 1.6.112 on, is a function that the program may call itself, and that call is no builtin's to clang++ -- no size's word, no format's
cpp_builtin_call(B, As, call(id(F), As)) :- ccl_lib_builtin(B, F, T), !, cpp_lib_arg_count(B, As), cpp_lib_declared(F, T), cpp_builtin_written(B, F, As), cpp_builtin_called(F, As).
%% ... BUT WHERE THE NAME IS AN OVERLOAD'S OF ANOTHER TYPE (1.6.196): libc++'s <cstdlib> declares `float fabs(float)' and no C `fabs', and
%% `__builtin_fabs(x)' of its `abs(double)' was a call of the C library's fabs with a float, `std::abs(-3.5)' -3.5 in every version; the builtin
%% keeps its name then, and the lowering calls the C library's function by the builtin's own type (ir_call/4)
cpp_lib_overloaded(F, fn(_, Ps, _)) :- ccl_declared(F, D), ccl_resolve_type(D, fn(_, Qs, _)), length(Ps, N), length(Qs, N), nth0(I, Ps, P), nth0(I, Qs, Q), arg(1, P, PT), arg(1, Q, QT), ccl_type_canon(PT, KP), ccl_type_canon(QT, KQ),
    ccl_resolve_type(PT, RP), ccl_resolve_type(QT, RQ), ccl_is_arith(RP), ccl_is_arith(RQ), KP \== KQ, \+ ( ir_unqual(RP, UP), ir_unqual(RQ, UQ), ccl_type_canon(UP, KU), ccl_type_canon(UQ, KU) ), !.
%% THE BUILTIN'S NAME AS WRITTEN (1.6.167) is kept for the one word of clang++'s that names it, the size rule's
%% (ir_memaccess_call/2, ir_cpp_written/3): `'__builtin_memcpy' call operates on objects of type 'const char' while the size
%% is based on a different type 'const char *'', where the function's own name stood from 1.6.124 on. The call's statement's
%% line names the call, and its desugared arguments where the desugaring has no line; the program's code alone, and the
%% functions that the rule asks; the table starts with the desugaring's run (ccl_cpp_units/2)
cpp_builtin_written(B, F, As) :- nb_current('$cpp_in_lib', no), ( catch(ir_memaccess_fn(F, _), _, fail) -> true ; ir_abs_fn(F, _, _, _) -> true ; ir_fmt_lib(F) ), !, ( nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ),
    ( nb_current('$cpp_bwritten', Ws) -> true ; Ws = [] ), ( member(w(L, F, B, As0), Ws), As0 == As -> true ; nb_setval('$cpp_bwritten', [w(L, F, B, As)|Ws]) ).
cpp_builtin_written(_, _, _).
%% ... and the calls that the program writes by a builtin's name, '$cpp_bicall'(F, Args) (1.6.196): clang folds `__builtin_strlen("abc")' in a constant
%% expression, and `strlen("abc")' is a call of a function that is not constexpr (cpp_eval_folded_fn/2)
cpp_builtin_called(F, As) :- ( nb_current('$cpp_in_lib', no), memberchk(F, [strlen, wcslen, memcmp, wmemcmp, memchr, wmemchr, strcmp]) -> assertz('$cpp_bicall'(F, As)) ; true ).
%% ... and each function that the program calls by its builtin's name, '$cpp_biname'(F), which is no call of a function that is not constexpr
cpp_builtin_named(B) :- ( atom(B), nb_current('$cpp_in_lib', no), atom_concat('__builtin_', F, B), \+ '$cpp_biname'(F) -> assertz('$cpp_biname'(F)) ; true ).
cpp_trap_text(A, Cs) :- A \= str(_), nb_current('$cpp_in_lib', no), \+ cpp_trap_not_char(A), catch(cpp_with_ce(cpp_eval_expr(A, [], P)), _, fail), P = ptr(_, _), catch(cpp_eval_cstr(P, 0, Cs), _, fail), !.
%% ... of a parameter's type, `const char *': a wide, a UTF-8 or a UTF-16 string is refused by its type (ir_trap_param/1), and was built as its characters (1.6.214)
cpp_trap_not_char(A) :- catch(ir_trap_arg_type(A, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), catch(ccl_resolve_type(T1, R), _, fail), ( R = ptr(_, E0) ; R = arr(_, E0) ), !, catch(ccl_resolve_type(E0, E), _, fail), ir_unqual(E, U), \+ cpp_same_type(U, base([], [char])).
%% a memory function that the program calls by its own name, noted beside the builtins of its line (1.6.196, ir_cpp_written/3)
cpp_builtin_plain(N, As) :- atom(N), \+ sub_atom(N, 0, 2, _, '__'), catch(ir_memaccess_fn(N, _), _, fail), \+ ( N == memset, cpp_own_memset(As) ), cpp_builtin_written(N, N, As).
%% ... but the desugaring's own zero of a member (cpp_own_zero/1), the memset that a constructor's body is given
cpp_own_zero(P) :- cpp_own_place(P, P1), ( nb_current('$cpp_own_zeros', Ps) -> true ; Ps = [] ), nb_setval('$cpp_own_zeros', [P1|Ps]).
%% ... and of a temporary and a new object, `B &&r = B();' over a class with a virtual function (1.6.300): `destination for this 'memset' call is a pointer to dynamic class', with no memset in the program
cpp_own_memset([A, int(0), _]) :- cpp_memset_base(A, N), sub_atom(N, 0, 1, _, '$'), findall(B, sub_atom(N, B, 1, _, '_'), Bs), Bs \== [], last(Bs, B1), B2 is B1 + 1, sub_atom(N, B2, _, 0, K), atom_number(K, K1), integer(K1), !.   % (a name of ccl_gensym/2)
cpp_own_memset([addr(P), int(0), sizeof_type(_)]) :- cpp_own_zeroed(P).
cpp_memset_base(id(N), N) :- !, atom(N).
cpp_memset_base(X, N) :- compound(X), ( X = addr(Y) ; X = deref(Y) ; X = index(Y, _) ; X = bin('+', Y, _) ; X = cast(_, Y) ), !, cpp_memset_base(Y, N).
cpp_own_zeroed(P) :- cpp_own_place(P, P1), nb_current('$cpp_own_zeros', Ps), member(P0, Ps), P0 == P1, !.
cpp_own_place(arrow(T, N), id(N)) :- ( T == this ; T == id(this) ), !.   % a member before its walk and after it
cpp_own_place(index(A, I), index(B, I)) :- !, cpp_own_place(A, B).
cpp_own_place(member(A, N), member(B, N)) :- !, cpp_own_place(A, B).
cpp_own_place(P, P).
%% A LIBRARY BUILTIN'S CALL GIVES ITS PROTOTYPE'S COUNT OF ARGUMENTS (1.6.47), in clang++'s words, as C's call does (ir_arg_count/4):
%% `__builtin_floor()' and `__builtin_memcpy(a, b, 2, 3)' were built from 0.117 on, and ran over what the registers held
cpp_lib_arg_count(B, As) :- ccl_lib_builtin(B, _, fn(_, Ps, Var)), !, length(Ps, N), length(As, M),
    (   Var == true -> ( M >= N -> true ; cpp_refuse(0, too_few_args_at_least(N, M)) )
    ;   M =:= N -> true
    ;   M > N -> cpp_refuse(0, too_many_args(N, M))
    ;   cpp_refuse(0, too_few_args(N, M)) ).
cpp_lib_arg_count(_, _).
%% a member pointer applied to an object: the object's address first, the pointer called as the function it is
cpp_memptr_call(F, O, As00, E) :-
    cpp_arg_type(F, FT), ccl_resolve_type(FT, memptr(C, _, fn(R, Ps, VQ))), cpp_memptr_object(O, C, P00), cpp_memptr_as(P00, C, P01), ( cpp_polymorphic(C), cpp_term_calls(P01) -> cpp_obj_held(P01, C, P, ObD), ObDs = [ObD] ; P = P01, ObDs = [] ), cpp_fn_q(VQ, V, Qs), cpp_memptr_obj_ok(O, C, Qs), ( cpp_params_lref_misfit(Ps, As00, WL) -> cpp_refuse_prog(WL) ; true ),
    cpp_ref_args_(Ps, As00, As0), cpp_copies_(Ps, As0, As),   % THE ARGUMENTS TAKE THE PARAMETERS' TYPES HERE AS IN ANY CALL (1.6.287; [expr.call]/7): `(c.*pg)("w")' of an S by value was `no conversion from 'char *' to 'S'', valid C++ refused
    ( nonvar(VQ), VQ = q(_, NQs), is_list(NQs), memberchk(noexcept, NQs) -> V9 = q(V, [noexcept]) ; V9 = V ), FnT = ptr([], fn(R, [param(ptr([], base([], [typedef(C)])), '$this')|Ps], V9)),   % its noexcept kept, for the call (1.6.196)
    MT = memptr(C, [], fn(R, Ps, VQ)),
    ccl_gensym('$pm', M), ccl_gensym('$pf', Fn),
    ( ccl_memptr_arm -> Adj = bin('>>', member(id(M), adj), int(1)) ; Adj = member(id(M), adj) ),   % ARM's adj is twice the adjustment (0.161)
    P1 = cast(ptr([], base([], [typedef(C)])), bin('+', cast(ptr([], base([], [char])), P), Adj)),   % THE ADJUSTMENT (0.108): `this' moves by the pointer's `adj' before anything is read through it -- a member of a second base, reached through a pointer converted to the derived class's member pointer
    (   cpp_memptr_virtual(C)
    ->  ( cpp_data_member(C, '$vptr', Hops) -> cpp_access(P1, '$vptr', Hops, Vptr) ; Vptr = deref(cast(ptr([], ptr([], base([], [char]))), P1)) ),   % (at the adjusted object's own start where C's first table is another base's or C has none, 1.6.214)
                  % the object's address AS THE MEMBER'S CLASS (a derived object's table pointer sits in that base sub-object; the lowering converts by the base's offset), read twice, never copied into a local the check would have to follow                                                  % THE VIRTUAL BIT ([expr.mptr.oper]; the ABI's representation, 0.100): an odd `ptr' is 1 + the slot's byte offset in the OBJECT'S table, an even one the function's address
        Bits = cast(base([], [long]), member(id(M), ptr)),
        (   ccl_memptr_arm -> Mark = bin('&', member(id(M), adj), int(1)), SlotOff = Bits   % ARM's (0.161): the mark adj's low bit, ptr the offset itself
        ;   Mark = bin('&', Bits, int(1)), SlotOff = bin('-', Bits, int(1)) ),
        Target = cond(Mark,
                      deref(cast(ptr([], ptr([], base([], [void]))), bin('+', cast(ptr([], base([], [char])), Vptr), SlotOff))),
                      member(id(M), ptr)),
        append(ObDs, [declaration(0, none, MT, [var(M, MT, F)]), declaration(0, none, FnT, [var(Fn, FnT, cast(FnT, Target))]), expr(0, call(id(Fn), [P1|As]))], EIs), E = stmt_expr(block(EIs))   % (the object's expression once, 1.6.214)
    ;   E = stmt_expr(block([declaration(0, none, MT, [var(M, MT, F)]), expr(0, call(cast(FnT, member(id(M), ptr)), [P1|As]))])) ).
%% A POINTER TO A MEMBER OF C MAY NAME A VIRTUAL FUNCTION where C is polymorphic (cpp_poly_class/1), and where a polymorphic class of the program derives from it, whose member's pointer a static_cast brings down (1.6.214)
cpp_memptr_virtual(C) :- cpp_poly_class(C), !.
cpp_memptr_virtual(C) :- nb_getval('$cpp_in_lib', no), atom(C), '$cpp_cls'(X, _), \+ cpp_lib_class(X), cpp_derives(X, C), cpp_polymorphic(X), !.
cpp_memptr_object(move(X), C, P) :- !, cpp_memptr_object(X, C, P).   % `(std::move(p).*f)()': the object it names (1.6.214)
cpp_memptr_object(O, C, O) :- cpp_arg_type(O, OT), ccl_resolve_type(OT, ptr(_, PT)), ( cpp_class_of_type(PT, C) ; ccl_resolve_type(PT, base(_, [struct(C, _)])) ), !.   % a pointer to the object: `(p->*pm)(...)' -- to a PLAIN struct too (0.126)
cpp_memptr_object(O, _, addr(O)).
%% THE OBJECT OF A CALL THROUGH A POINTER TO MEMBER FUNCTION has the rights the member's qualifiers give ([expr.mptr.oper]/6,
%% [over.match.funcs]/5; 0.181): a const object takes only a const member, an lvalue no `&&' member and an rvalue no `&' member
%% -- from C++20 one whose qualifiers are `const' (P0704) -- else no call, which a detection reads (`is_invocable<int (A::*)(),
%% const A &>' held). An object whose type the inference cannot settle passes, as before.
cpp_memptr_obj_ok(O, C, Qs) :-
    (   catch(( cpp_arg_type(O, OT0), OT0 \== unknown, ccl_unref(OT0, OT1),
                (   ccl_resolve_type(OT1, ptr(_, OT)) -> Cat = lv
                ;   OT = OT1, ( cpp_arg_lvalue(O) -> Cat = lv ; Cat = rv ) ) ), _, fail)
    ->  (   cpp_type_const(OT), \+ memberchk(const, Qs) -> cpp_refuse(0, non_const_member_on_const(pointer_to_member, C))
        ;   Cat == lv, memberchk('&&', Qs) -> cpp_refuse(0, ref_qualified_member(pointer_to_member, C, '&&'))
        ;   Cat == rv, memberchk('&', Qs), \+ cpp_rvalue_takes_lref(Qs) -> cpp_refuse(0, ref_qualified_member(pointer_to_member, C, '&'))
        ;   true )
    ;   true ).
cpp_rvalue_takes_lref(Qs) :- ccl_std_at_least(20), memberchk(const, Qs), \+ memberchk(volatile, Qs).   % from C++20 a `const &' member, exactly const (P0704: `const volatile &' stays refused, as clang++ has it)
%% the object of `pm' in an invocation (0.126): an object of the member's class or of a class derived from it (its address), or a pointer to one (itself);
%% the result carries the object's `const' ([expr.ref]/6: `const Pt &' gives `const int &'), and anything else is no object
cpp_invoke_object(O, C, P, Const-Cat) :- cpp_arg_type(O, OT0), ccl_unref(OT0, OT),
    (   ccl_resolve_type(OT, ptr(_, PT)) -> cpp_record_of(PT, X), cpp_record_is(X, C), P = O, Cat = lv, ( cpp_type_const(PT) -> Const = const ; Const = none )
    ;   cpp_record_of(OT, X), cpp_record_is(X, C), P = addr(O), ( cpp_arg_lvalue(O) -> Cat = lv ; Cat = rv ), ( cpp_type_const(OT) -> Const = const ; Const = none ) ), !.
cpp_record_of(T, X) :- ( cpp_class_of_type(T, X) -> true ; ccl_resolve_type(T, base(_, [struct(X, _)])) ).
cpp_record_is(X, C) :- ( X == C -> true ; cpp_derives(X, C) ).
cpp_invoke_result(Const, Cat, deref(cast(ptr(Q, MT), A)), E) :- !,
    ( Const == const -> ccl_add_quals([const], MT, MT1) ; MT1 = MT ), E0 = deref(cast(ptr(Q, MT1), A)),
    ( Cat == rv -> E = ccast(static, rref([], MT1), E0) ; E = E0 ).        % the member of an rvalue object is an xvalue, `int &&' ([expr.ref]/6)
cpp_invoke_result(_, _, E, E).
cpp_math_fn(F0, F, Ret, Ps) :-
    cpp_math_stem(F0, Stem, Sfx), cpp_math_shape(Stem, Arity, Kind),
    ( Sfx == f -> T = base([], [float]), F = F0 ; Sfx == l -> T = base([], [long, double]), F = F0 ; T = base([], [double]), F = F0 ),   % the l form is libm's own long double function (0.108: it went to the double one while a long double was lowered as a double)
    (   cpp_math_odd(Kind, T, Ret, Ps) -> true                                                           % the ones with an int or a pointer among their parameters (0.117)
    ;   ( Kind == same -> Ret = T ; Kind == long -> Ret = base([], [long]) ; Ret = base([], [long, long]) ),
        length(Ps, Arity), cpp_math_params(Ps, T) ).
cpp_math_stem(F0, Stem, Sfx) :- ( atom_concat(S1, f, F0), cpp_math_shape(S1, _, _) -> Stem = S1, Sfx = f ; atom_concat(S2, l, F0), cpp_math_shape(S2, _, _) -> Stem = S2, Sfx = l ; Stem = F0, Sfx = '' ), cpp_math_shape(Stem, _, _).
%% THE MATH BUILTINS WITH AN int OR A POINTER AMONG THEIR PARAMETERS (0.117; <complex>'s division calls `std::scalbn' and `std::logb' through
%% `__builtin_scalbn', which was `undeclared'): scalbn and ldexp take (T, int), frexp (T, int *), modf (T, T *), and ilogb answers an int
cpp_math_odd(int_arg, T, T, [param(T, anon), param(base([], [int]), anon)]).
cpp_math_odd(ptr_int, T, T, [param(T, anon), param(ptr([], base([], [int])), anon)]).
cpp_math_odd(ptr_same, T, T, [param(T, anon), param(ptr([], T), anon)]).
cpp_math_odd(int_ret, T, base([], [int]), [param(T, anon)]).
cpp_math_odd(ptr_int3, T, T, [param(T, anon), param(T, anon), param(ptr([], base([], [int])), anon)]).   % remquo, nexttoward and scalbln (1.6.47)
cpp_math_odd(ldouble_arg, T, T, [param(T, anon), param(base([], [long, double]), anon)]).
cpp_math_odd(long_arg, T, T, [param(T, anon), param(base([], [long]), anon)]).
cpp_math_odd(ptr_two, T, base([], [void]), [param(T, anon), param(ptr([], T), anon), param(ptr([], T), anon)]).
cpp_math_params([], _).
cpp_math_params([param(T, anon)|Ps], T) :- cpp_math_params(Ps, T).
cpp_math_shape(S, 1, same) :- memberchk(S, [ceil, floor, trunc, round, roundeven, rint, nearbyint, sqrt, fabs, exp, exp2, expm1, log, log2, log10, log1p, sin, cos, tan, asin, acos, atan, sinh, cosh, tanh, asinh, acosh, atanh, cbrt, erf, erfc, lgamma, tgamma, logb]).
cpp_math_shape(S, 2, same) :- memberchk(S, [pow, fmod, atan2, hypot, fmax, fmin, fdim, copysign, nextafter, remainder, fmaximum_num, fminimum_num]).   % C23's fmaximum_num and fminimum_num, clang 23's builtins (1.6.173)
cpp_math_shape(fma, 3, same).
cpp_math_shape(S, 2, int_arg) :- memberchk(S, [scalbn, ldexp]).
cpp_math_shape(frexp, 2, ptr_int).
cpp_math_shape(modf, 2, ptr_same).
cpp_math_shape(ilogb, 1, int_ret).
cpp_math_shape(remquo, 3, ptr_int3).
cpp_math_shape(nexttoward, 2, ldouble_arg).
cpp_math_shape(scalbln, 2, long_arg).
cpp_math_shape(sincos, 3, ptr_two).   % GNU's sincos, sincosf and sincosl, clang's library builtins (1.6.165)
cpp_math_shape(S, 1, long) :- memberchk(S, [lround, lrint]).
cpp_math_shape(S, 1, longlong) :- memberchk(S, [llround, llrint]).
cpp_math_declared(F, Ret, Ps) :- cpp_lib_declared(F, fn(Ret, Ps, false)).
%% a library function that a builtin names, declared where no header declared it (0.117; its variadic ones, 1.6.47)
cpp_lib_declared(F, _) :- '$cpp_math_decl'(F), !.
cpp_lib_declared(F, _) :- ccl_declared(F, _), !, assertz('$cpp_math_decl'(F)).   % a header declared it (the C math.h through <cmath>)
cpp_lib_declared(F, fn(Ret, Ps, Var)) :- assertz('$cpp_math_decl'(F)), cpp_isolated(ccl_declare(F, fn(Ret, Ps, Var))),
    cpp_as_lib(yes, cpp_add_instance_items([function(0, extern, Ret, F, Ps, Var, none)])).
cpp_wide_fn(wmemchr, ptr([], base([], [wchar_t])), [param(ptr([], base([const], [wchar_t])), s), param(base([], [wchar_t]), c), param(base([], [unsigned, long]), n)]).
cpp_wide_fn(wmemcmp, base([], [int]), [param(ptr([], base([const], [wchar_t])), a), param(ptr([], base([const], [wchar_t])), b), param(base([], [unsigned, long]), n)]).
cpp_wide_fn(wcslen, base([], [unsigned, long]), [param(ptr([], base([const], [wchar_t])), s)]).
cpp_popcount_name('__builtin_popcountg').
cpp_popcount_name('__builtin_popcount').
cpp_popcount_name('__builtin_popcountl').
cpp_popcount_name('__builtin_popcountll').
%% A SCALAR HAS NO MEMBER (0.127): an arithmetic value, an enum's, a pointer or an array named through `.', and through `->' a pointer to
%% one of them (or a scalar that is no pointer). Refused where the walk meets it, which is the immediate context of a `decltype' (SFINAE);
%% it reached the lowering, which refused the body that a detection should have passed over
cpp_scalar_object(XT) :- XT \== unknown, ccl_resolve_type(XT, R), ( R = ptr(_, _) ; R = arr(_, _) ; R = base(_, S), S \== [], \+ ( member(Sp, S), compound(Sp), \+ ( Sp = enum(_, _) ; Sp = enum_class(_, _) ) ), ccl_is_arith(R) ), !.
cpp_scalar_arrow(X, XT) :- ccl_type_of(X, XT0), XT0 \== unknown, ccl_unref(XT0, XT), ccl_resolve_type(XT, R),
    ( R = ptr(_, PT) -> ccl_unref(PT, PT1), cpp_scalar_object(PT1), \+ ccl_resolve_type(PT1, ptr(_, _)) ; R \= ptr(_, _), R \= arr(_, _), cpp_scalar_object(R) ), !.
%% A NON-CONST MEMBER FUNCTION CALLED ON A CONST OBJECT (1.6.76; [over.match.funcs]/5, [class.this]/2): clang++'s `'this'
%% argument to member function 'f' has type 'const S', but function is not marked const', in the program's code at the
%% statement's line
%% ... of a name with one function that is not const, whatever its arguments (1.6.214)
cpp_const_alone(X, C, M) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_obj_const(X, const), findall(Qs, cpp_class_method(C, M, Qs, _, _, _), [Qs1]), \+ memberchk(const, Qs1), \+ memberchk(static, Qs1), \+ memberchk(explicit_this(_, _), Qs1), \+ catch('$cpp_mt'(C, M, _, _), _, fail).
%% ... of a const object whose class, or the first base of it that has the name, has a member template of the name that is not const (1.6.280)
cpp_const_no_mt(X, C, M) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), cpp_obj_const(X, const), cpp_mt_home(C, M, D), \+ cpp_lib_class(D), catch('$cpp_mt'(D, M, _, method(_, Qs, _, _, _, _, _)), _, fail), \+ memberchk(const, Qs), \+ memberchk(static, Qs), !.
cpp_mt_home(C, M, C) :- ( catch('$cpp_mt'(C, M, _, _), _, fail) ; cpp_declares_name(C, M) ), !.
cpp_mt_home(C, M, D) :- cpp_base_scope(C, B), cpp_mt_home(B, M, D), !.
%% ... AND ONE NAMED WITH ITS CLASS IN A CONST MEMBER (1.6.214): `void h() const { B::f(); }' over B's `void f();' was called
cpp_qual_const_check(Ctx, C, M, As) :- ( nb_getval('$cpp_in_lib', no), atom(M), atom(Ctx), Ctx \== none, \+ cpp_lib_class(C), \+ cpp_static_body_now(Ctx), catch(cpp_base_hops(Ctx, C, _), _, fail), cpp_obj_const(deref(id(this)), const), \+ catch('$cpp_mt'(C, M, _, _), _, fail),
        \+ catch(cpp_with_obj_const(const, cpp_method(C, M, As, _, _)), _, fail), cpp_method_at(C, M, H) -> ( catch(cpp_member_line(H, M, Lh), _, fail) -> Ns = [n(in(H, Lh), ['''', M, ''' declared here'])] ; Ns = [] ), cpp_noted(const_this(M, Ctx), Ns, W), cpp_refuse_stmt(W) ; true ).
%% ... the overload for a const object where the member function around is const (1.6.282; [over.match.funcs.general]/4): `S::f()' in one called the `f()' that is not const
cpp_qual_method(Ctx, C, M, As, Name) :- nb_getval('$cpp_in_lib', no), atom(Ctx), Ctx \== none, \+ cpp_static_body_now(Ctx), catch(cpp_base_hops(Ctx, C, _), _, fail), cpp_obj_const(deref(id(this)), const), catch(cpp_with_obj_const(const, cpp_method(C, M, As, Name, _)), error(not_lowered(_), _), fail), !.
cpp_qual_method(_, C, M, As, Name) :- cpp_method(C, M, As, Name, _).
cpp_const_this_refuse(M, C) :- cpp_const_this_set(M, C), !, cpp_refuse_stmt(no_matching_member(M)).   % of several, the set's words (1.6.196)
cpp_const_this_refuse(M, C) :- nb_getval('$cpp_in_lib', no), !, nb_setval('$cpp_rc_cls', c(M, C)), cpp_refuse_stmt(const_this(M, C)).
cpp_const_this_refuse(M, C) :- cpp_refuse(0, non_const_member_on_const(M, C)).
%% ... THE OBJECT'S TYPE BY ITS TYPEDEF'S NAME, AND WHAT IT NAMES (1.6.83): `has type 'CS' (aka 'const S')'
cpp_const_this_refuse(M, C, T) :- nb_getval('$cpp_in_lib', no), nb_setval('$cpp_rc_cls', c(M, C)), T = base(Q, [typedef(_)]), \+ cpp_const_this_set(M, C), ( memberchk(const, Q) -> true ; cpp_type_const(T) ),   % a const of its own beside the name kept, `const T' (aka 'const S') (1.6.83, mended after chain87: it was 'const S'); a type that is no const, a lambda's capture's, is the object's own words (mended after chain87's C++ gate: lambda_method.cpp)
    catch(ir_type_aka(T, A), _, fail), atom(A), \+ sub_atom(A, _, _, _, '.'), !, cpp_refuse_stmt(const_this_as(M, A)).
cpp_const_this_refuse(M, C, _) :- cpp_const_this_refuse(M, C).
%% a member function of the name in the class or a base of it, its qualifiers
cpp_method_declared(C, M, Qs) :- cpp_class_method(C, M, Qs, _, _, _), !.
cpp_method_declared(C, M, Qs) :- \+ ( cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(_, M, _), Data) ), cpp_base_scope(C, B), cpp_method_declared(B, M, Qs), !.   % (a data member hides the base's function)
cpp_const_this_set(M, C) :- nb_getval('$cpp_in_lib', no), ( cpp_method_at(C, M, D) -> true ; D = C ), findall(x, cpp_class_method(D, M, _, _, _, _), [_, _|_]).
%% ... AND A MEMBER THAT IS NOT VOLATILE ON A VOLATILE OBJECT (1.6.152; [over.match.funcs]/4): clang++'s `'this' argument to member
%% function 'f' has type 'volatile A', but function is not marked volatile' where the class has one member of the name, and
%% `no matching member function for call to 'f'' where it has more; it was `no member named 'f' in 'volatile A''
cpp_vol_this_refuse(M, C) :- nb_setval('$cpp_rc_cls', c(M, C)), findall(x, cpp_class_method(C, M, _, _, _, _), Xs), ( Xs = [_] -> cpp_refuse_stmt(vol_this(M, C)) ; cpp_refuse_stmt(no_matching_member(M)) ).
%% AN ARRAY ASSIGNED (1.6.76): clang++'s `array type 'int[2]' is not assignable', the lowering's ir_arr_target/2, in the
%% program's code; the desugaring had made it a copy of the right operand's elements, or of a scalar
%% ... what a pointer to void points to is no place, and no element (1.6.214; [expr.unary.op]/1, [expr.sub]/1): `*v = 1' said the indirection's error alone, `++*v' none, and `v[0] = 2' was built
cpp_arr_target(A1) :- nb_getval('$cpp_in_lib', no), A1 = deref(_), cpp_void_place(A1, S, V), !, ( V == void -> W2 = fault(['incomplete type \'', V, '\' is not assignable']) ; W2 = read_only ), cpp_refuse_stmt(both(fault(['indirection not permitted on operand of type \'', S, '\'']), W2)).
cpp_arr_target(A1) :- nb_getval('$cpp_in_lib', no), cpp_string_literal(A1, _), !, cpp_refuse_stmt(read_only).   % a string literal's characters are const (1.6.214)
cpp_arr_target(A1) :- nb_getval('$cpp_in_lib', no), catch(ccl_type_of(A1, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, arr(_, _)), _, fail), ir_type_text(T, A), atom(A), !, cpp_refuse_stmt(arr_assign(A)).
cpp_arr_target(A1) :- nb_getval('$cpp_in_lib', no), catch(ccl_type_of(A1, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, fn(_, _, _)), _, fail), ir_type_text(T, A), atom(A), !, ( ir_type_aka(T, A2), atom(A2) -> true ; A2 = A ), cpp_refuse_stmt(fn_assign(A2)).   % ... and a function (1.6.196)
cpp_arr_target(_).
cpp_void_place(X, S, V) :- ( X = deref(P) ; X = index(P, _) ), catch(( ccl_type_of(P, T0), T0 \== unknown, ccl_unref(T0, T), ccl_resolve_type(T, ptr(_, E)), ccl_resolve_type(E, base(_, [void])) ), _, fail), ( cpp_src_words(cpp_arg_words(P, S)) -> true ; ir_type_aka(T, S) ), ir_type_text(E, V), !.
%% A MEMBER FUNCTION NAMED WITH NO CALL (1.6.214; [expr.ref]/7.3): `s.f;' and `int x = p->g;' were `no member named 'f' in 'S'', a bare `f' in a member function `use of undeclared identifier 'f''; clang++ says that it
%% must be called, that it can be with no arguments where one of the name can, and each of several as a possible target
cpp_uncalled(C, N) :- ( atom(N), cpp_uncalled_word(C, N, W) -> cpp_refuse_prog(W) ; true ).
cpp_uncalled_word(C, N, W) :- \+ catch(cpp_data_member(C, N, _), _, fail), \+ cpp_lib_class(C), cpp_uncalled_in(C, N, 0, Fs), \+ ( member(f(_, Qs, _), Fs), is_list(Qs), memberchk(static, Qs) ),
    ( member(f(_, _, Ps), Fs), Ps \== none, \+ ( member(P, Ps), \+ P = param(_, _, _) ) -> H = '; did you mean to call it with no arguments?' ; H = '' ), W0 = fault(['reference to non-static member function must be called', H]),
    ( Fs = [f(_, _, Px)], Px \== none -> W = W0 ; findall(n(L, ['possible target for call']), member(f(L, _, _), Fs), Ns), W = with_notes(W0, Ns) ).
cpp_uncalled_in(C, N, _, Fs) :- catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), findall(f(L, Qs, Ps), ( member(method(L, Qs, _, N, Ps, _, _), Ms) ; member(template(_, _, method(L, Qs, _, N, _, _, _)), Ms), Ps = none ), Fs), Fs \== [], !.
cpp_uncalled_in(C, N, K, Fs) :- K < 12, K1 is K + 1, catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), cpp_uncalled_in(B, N, K1, Fs), !.
%% ... AND A NAME THAT IS NO VALUE: a class's or an enumeration's, a typedef's, a class template's and a namespace's, `return S;' ([expr.prim.id]; clang's CheckDeclInExpr); each was `use of undeclared identifier'
%% A NESTED OR A LOCAL CLASS'S MEMBER FUNCTION HAS NO OBJECT OF THE CLASS AROUND IT ([class.nest]/1, [class.local]/1; 1.6.214): `m' of `struct S { int m; int f() { struct A { int g()
%% { return m; } }; ... } };' is found there and is clang++'s `use of non-static data member 'm' of 'S' from nested type 'A''; it was undeclared, and a global's of the name with no word
%% ... BUT IN AN UNEVALUATED OPERAND ([expr.prim.id.general]/4; 1.6.214): `struct P { int k; struct N { char q[sizeof(k)]; decltype(k) d; int f() { return sizeof(k); } }; };' names P's member, with no object. At the nested class's
%% own scope the bound was the size of nothing, 0, with no word, and each other form was refused: 12 of 12
cpp_outer_named(Ctx0, N, EC, Hops) :- nb_getval('$cpp_in_lib', no), atom(N), ( Ctx0 == none -> cpp_class_ctx(Ctx1) ; Ctx1 = Ctx0 ), atom(Ctx1), Ctx1 \== none, ( catch('$cpp_closure_made'(Ctx1, _), _, fail) -> ( cpp_closure_this(Ctx1, Ctx) -> true ; cpp_closure_unthis(Ctx1, Ctx, _) ), atom(Ctx) ; Ctx = Ctx1 ), \+ catch(cpp_data_member(Ctx, N, _), _, fail),
    cpp_encl_chain(Ctx, [_|Es]), Es \== [], cpp_outer_first(Es, N, data, EC, _), catch(cpp_data_member(EC, N, Hops), _, fail), !.
cpp_outer_member(Ctx, N, K, fault(W)) :- nb_getval('$cpp_in_lib', no), ( K == fn -> true ; \+ nb_current('$cpp_uneval', yes) ), atom(Ctx), Ctx \== none, atom(N), \+ catch('$cpp_closure_made'(Ctx, _), _, fail),
    cpp_encl_chain(Ctx, [_|Es]), Es \== [], cpp_outer_first(Es, N, K, E, Own), cpp_outer_name(E, O), cpp_outer_name(Ctx, I),
    (   Own == base -> ( K == data -> W = ['invalid use of non-static data member \'', N, '\''] ; W = ['call to non-static member function without an object argument'] )   % a base's
    ;   ( K == data -> H = 'use of non-static data member \'' ; H = 'call to non-static member function \'' ), W = [H, N, '\' of \'', O, '\' from nested type \'', I, '\''] ).
cpp_outer_first([E|Es], N, K, E1, Own) :-
    (   catch('$cpp_closure_made'(E, _), _, fail) -> fail
    ;   catch(cpp_data_member(E, N, Hops), _, fail) -> K == data, E1 = E, ( Hops == [] -> Own = own ; Own = base )
    ;   catch(cpp_class_method(E, N, _, _, _, _), _, fail) -> K == fn, \+ catch(cpp_static_held(E, N, _), _, fail), E1 = E, Own = own
    ;   catch(cpp_method_base(E, N, D), _, fail) -> K == fn, \+ catch(cpp_static_held(D, N, _), _, fail), E1 = D, Own = base
    ;   cpp_outer_first(Es, N, K, E1, Own) ).
cpp_outer_name(C, S) :- dr_class_spelled(C, S0), atom_codes(S0, Cs), cpp_outer_last(Cs, 0, [], Ds), reverse(Ds, Es), atom_codes(S, Es).
cpp_outer_last([], _, A, A).   % the last word, with no template arguments
cpp_outer_last([C|Cs], D, A, B) :- ( C =:= 0'< -> D1 is D + 1, cpp_outer_last(Cs, D1, A, B) ; C =:= 0'> -> D1 is D - 1, cpp_outer_last(Cs, D1, A, B) ; D > 0 -> cpp_outer_last(Cs, D, A, B) ; C =:= 0': -> cpp_outer_last(Cs, D, [], B) ; cpp_outer_last(Cs, D, [C|A], B) ).
cpp_name_no_value(Ctx, N, W) :- atom(N), \+ catch(ccl_declared(N, _), _, fail), \+ catch(ccl_enum_value(N, _), _, fail), \+ catch(cpp_named_later(N), _, fail),
    (   ( Ctx \== none, C = Ctx ; cpp_closure_this(Ctx, C) ), atom(C), cpp_uncalled_word(C, N, W) -> true
    ;   catch('$cpp_ns_names'(Ns), _, fail), memberchk(N, Ns) -> W = fault(['unexpected namespace name \'', N, '\': expected expression'])
    ;   ( catch('$cpp_tmpl'(N, _, declare(_, _)), _, fail) -> true ; catch('$cpp_tmplh'(N, _, K, _), _, fail), memberchk(K, [class, class_def]) ) -> W = with_notes(fault(['use of class template \'', N, '\' requires template arguments']), [n(class(N), ['template is declared here'])])
    ;   ( catch(cpp_class_l(N, _), _, fail) ; catch(ccl_tag(N, _), _, fail) ), \+ catch(ccl_typedef_of(N, base(_, [typedef(_)])), _, fail) -> cpp_type_no_value(N, W)
    ;   ( catch(ccl_typedef_of(N, _), _, fail) ; atom(Ctx), Ctx \== none, cpp_class_typedef(Ctx, N, T0, D), ( T0 = base(_, [typedef(X)]), atomic_list_concat([D, '.', N], X) -> K1 = tag ; K1 = td ) ) -> ( K1 == tag -> cpp_type_no_value(N, W) ; W = fault(['unexpected type name \'', N, '\': expected expression']) ) ).
%% ... A MEMBER OF AN ENCLOSING CLASS, which a nested class's object is not (1.6.214; [class.nest]/1, [expr.prim.id.general]/3): the nearest class around that declares the name; `m' and `m()' in `struct A { int m; struct I { ... }; }'
%% were `use of undeclared identifier 'm''
cpp_nested_use(Ctx, N, K, W) :- atom(Ctx), Ctx \== none, nb_getval('$cpp_in_lib', no), atom(N), \+ catch(cpp_closure_class(Ctx), _, fail), cpp_nested_outer(Ctx, N, EC), \+ cpp_lib_class(EC),
    ( K == data -> catch(cpp_data_member(EC, N, _), _, fail), H = 'use of non-static data member \'' ; catch(cpp_method_at(EC, N, D), _, fail), \+ ( cpp_class_method(D, N, Qs, _, _, _), memberchk(static, Qs) ), H = 'call to non-static member function \'' ),
    (   cpp_static_body_now(Ctx) -> ( K == data -> W = static_member_use(N) ; W = nonstatic_no_object )
    ;   ( cpp_fsig_now(none) ; \+ ( K == data -> cpp_data_member(EC, N, []) ; D == EC ) ) -> ( K == data -> W = fault(['invalid use of non-static data member \'', N, '\'']) ; W = nonstatic_no_object )   % a base's
    ;   cpp_class_bare_name(EC, A), cpp_class_bare_name(Ctx, I), W = fault([H, N, '\' of \'', A, '\' from nested type \'', I, '\'']) ).
cpp_class_bare_name(C, A) :- dr_class_spelled(C, S), ( sub_atom(S, B, 1, _, '<') -> true ; atom_length(S, B) ), findall(K, ( sub_atom(S, K0, 2, _, '::'), K0 < B, K is K0 + 2 ), Ks), ( Ks == [] -> A = S ; max_list(Ks, M), sub_atom(S, M, _, 0, A) ).
cpp_nested_named(Ctx, X) :- nb_getval('$cpp_in_lib', no), ck_sub_term(Y, X), nonvar(Y), Y = id(N), atom(N), \+ cpp_local(N), cpp_nested_use(Ctx, N, data, _), !.
cpp_nested_outer(C, N, EC) :- \+ cpp_nested_names(C, N), cpp_enclosing(C, E), E \== C, atom(E), E \== none, ( cpp_nested_names(E, N) -> EC = E ; cpp_nested_outer(E, N, EC) ).
cpp_nested_names(C, N) :- catch(( cpp_has_member(C, N) -> true ; cpp_data_member(C, N, _) -> true ; cpp_method_at(C, N, _) ), _, fail), !.
%% ... one that the file declares after the use alone is undeclared there
cpp_named_later(N) :- nb_current('$cpp_line', L), integer(L), nb_getval('$ccl_src_file', F), ( sub_atom(N, _, _, _, '.') -> fail ; true ), cpp_named_lines(F, Ns), findall(L1, member(N-L1, Ns), Ls),
    Ls \== [], \+ ( member(L2, Ls), L2 =< L ).
%% ... the names that a file's keywords declare and their lines, found once a file: a class of N member functions had the file lexed N times (1.6.229)
cpp_named_lines(F, Ns) :- ( nb_current('$dr_en_x', F) -> X = yes ; X = no ), ( nb_current('$cpp_named_lines', k(F, X, Ns0)) -> true ; dr_en_toks(F, Ts), cpp_named_in(Ts, Ns0), nb_setval('$cpp_named_lines', k(F, X, Ns0)) ), Ns = Ns0.
cpp_named_in([], []).
cpp_named_in([T|R], Ns) :- ( T = tok(kw, K, _), memberchk(K, [struct, class, union, enum, namespace, using]), ( R = [tok(id, N, L)|_] ; K == enum, R = [tok(kw, _, _), tok(id, N, L)|_] ), integer(L) -> Ns = [N-L|Ns1] ; Ns = Ns1 ), cpp_named_in(R, Ns1).
%% ... and the word of a statement that such a name begins, which clang++ reads as a declaration
cpp_type_lead(Ctx, E, W) :- compound(E), functor(E, F, _), ( F == call -> arg(1, E, X), compound(X), functor(X, G, _), memberchk(G, [member, arrow]) ; memberchk(F, [assign, bin]) -> arg(2, E, X) ; memberchk(F, [member, arrow, index, postinc, postdec, cond, comma]) -> arg(1, E, X) ),
    ( X = id(N) -> atom(N), \+ cpp_local(N), cpp_name_no_value(Ctx, N, W0), \+ ( W0 = fault([P|_]), P == 'unexpected namespace name \'' ), \+ ( ( W0 = fault([P1|_]) ; W0 = with_notes(fault([P1|_]), _) ), sub_atom(P1, 0, _, _, 'reference to') ),
        ( F == member -> W = 'cannot use dot operator on a type' ; F == arrow -> W = 'cannot use arrow operator on a type' ; W = 'expected unqualified-id' )
    ; cpp_type_lead(Ctx, X, W) ), !.
cpp_type_no_value(N, with_notes(fault(['\'', M, '\' does not refer to a value']), [n(At, ['declared here'])])) :- ( nb_current('$cpp_line', L) -> true ; L = 0 ),
    ( sub_atom(N, B, _, _, '.local_') -> sub_atom(N, 0, B, _, M) ; atomic_list_concat(Ps, '.', N), last(Ps, M) ), nb_getval('$ccl_src_file', F), ( catch(cpp_tag_line(F, M, L, L0), _, fail) -> At = L0 ; At = any_decl(M, L) ).
%% ... the line of the last `struct M' or `enum M' before a line
cpp_tag_line(F, M, L, L0) :- dr_en_toks(F, Ts), findall(L1, ( append(_, [tok(kw, K, _)|R], Ts), memberchk(K, [struct, class, union, enum]), ( R = [tok(id, M, L1)|_] ; K == enum, R = [tok(kw, _, _), tok(id, M, L1)|_] ), integer(L1), L1 =< L ), Ls), last(Ls, L0).
%% A MEMBER THAT ITS OBJECT'S TYPE DOES NOT HAVE, in the program's code (1.6.76): the lowering's words (ir_member_words/3) at
%% the statement's line; a library's refusal keeps its term, whose catch is a detection's
%% A TYPE WITH NO MEMBERS BEFORE `::' IN THE PROGRAM'S CODE ([basic.lookup.qual.general]/1; 1.6.285): `T::nope()', `T::v' and `typename T::t' over an int, clang's words with its instance's notes; the call looked
%% for a global function's name and the others were `not lowered yet: no_member(...)'
cpp_no_prior(A) :- nb_getval('$cpp_in_lib', no), cpp_inst_prior(A, W), !, cpp_refuse_stmt(W).
cpp_no_prior(_).
cpp_no_member(M, X, T) :- ( nb_getval('$cpp_in_lib', no), cpp_src_type(X, T1) -> cpp_no_member(M, T1) ; cpp_no_member(M, T) ).   % by the class's typedef that names it (1.6.214)
cpp_no_member(M, T) :- nb_getval('$cpp_in_lib', no), ir_member_words(M, T, W), !, cpp_refuse_stmt(W).
cpp_no_member(M, T) :- cpp_refuse(0, no_member(M, T)).
cpp_has_any_member(T, M) :- ( cpp_class_of_type(T, C), catch(cpp_has_member(C, M), _, fail) -> true ; ccl_members_of(T, Ms), member(member(_, N, _), Ms), N == M ), !.
%% ... `p->f()' over a pointer to what is no class, and over what is no pointer (1.6.214): it was `not lowered yet: no_member(f, ptr(...))'
cpp_no_arrow(M, X, T) :- nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, P) -> ir_type_aka(P, S), W = member_ref_base(S) ; ir_src_aka(X, T, S), W = fault(['member reference type \'', S, '\' is not a pointer']) ), !, cpp_refuse_stmt(W).
cpp_no_arrow(M, _, T) :- cpp_refuse(0, no_member(M, T)).
cpp_hops_class(C, [], C).
cpp_hops_class(C, [H|Hs], B) :- cpp_class_l(C, cls(B0, _, _, _, _)),
    (   H == '$base', B0 \== none, \+ cpp_empty_class(B0) -> cpp_hops_class(B0, Hs, B)
    ;   '$cpp_base_slot'(C, B1, H) -> cpp_hops_class(B1, Hs, B)
    ;   B0 \== none, cpp_empty_class(B0) -> cpp_hops_class(B0, [H|Hs], B) ).
%% A DISPATCH TAKES ITS ARGUMENTS THROUGH THE PASSES A DIRECT CALL DOES (0.112), read off the method chosen, whose
%% slot is called: the conversion operator, a null pointer constant and a template's name (cpp_ref_args_of), the
%% copy and the converting constructor (cpp_copies, which the call wrapper runs only on a call by name). A virtual
%% call took its arguments RAW: libc++'s `basic_stringbuf::seekpos' writes `this->seekoff(__sp, ...)' and handed an
%% fpos to an `off_type' (LLVM refused the sext of a struct; std::quoted over an istringstream), and a class taken by
%% value went bitwise to a callee that destroys it. A bare call inside a class missed the first pass too.
cpp_dispatch(Name, P, C, Slot, As, E) :- cpp_unavailable_use(Name), cpp_dep_use(Name), cpp_ref_args_of(Name, As, As1), cpp_dispatch_copied(Name, P, C, Slot, As1, E).
cpp_dispatch_copied(Name, P, C, Slot, As1, E) :- cpp_copies(call(id(Name), [P|As1]), call(_, [_|As2])), cpp_dispatch_as(Name, P, C, Slot, As2, E).
%% ... the call's value of the type that the chosen function gives, `P *' of `P *ptr() override' where the slot's is an `O *' (1.6.214; [class.virtual]/8): `P *z = pr.ptr();' and
%% `pr.self().only()' over a `P &pr' were refused in every version, the slot's result the base's
cpp_dispatch_as(Name, P0, C, Slot, As, E) :- cpp_held_object(P0, C, P, H), cpp_dispatch(P, C, Slot, As, Call), cpp_held_call(H, Call, E0), ( catch(cpp_dispatch_typed(Name, Call, E0, E1), _, fail) -> E = E1 ; E = E0 ).
%% THE OBJECT OF A VIRTUAL CALL IS EVALUATED ONCE (1.6.214; [expr.call]/8): its pointer stands twice in the call, for the table and for `this', and each hop's again, so `tab[i++]->f(1)' stepped i
%% twice and `pp(0)->np()->np()->f(0)' called pp twenty times, with no word in every version. An expression with an effect is held by a reference first
cpp_held_object(P, C, addr(id(Q)), held(Q, T, X)) :- cpp_term_calls(P), !, ( P = addr(X) -> true ; X = deref(P) ), ccl_gensym('$vobj', Q), T = ref([], base([], [typedef(C)])), ccl_declare(Q, T).
cpp_held_object(P, _, P, none).
cpp_held_call(none, E, E).
cpp_held_call(held(Q, T, P), Call, stmt_expr(block([declaration(0, none, T, [var(Q, T, P)]), expr(0, Call)]))).
cpp_slot_made(call(arrow(cast(ptr(_, base(_, [struct(VT, none)])), _), _), _)) :- atom(VT), sub_atom(VT, _, 3, 0, '.vt'), !.
cpp_slot_result(call(F, _), R) :- ccl_type_of(F, FT), ccl_resolve_type(FT, ptr(_, FT1)), ccl_resolve_type(FT1, fn(R0, _, _)), ccl_resolve_type(R0, R).
cpp_dispatch_typed(Name, Call, E0, E) :- ccl_declared(Name, fn(R1, _, _)), cpp_ita_ret_tag(R1, Y), cpp_slot_result(Call, R0), cpp_ita_ret_tag(R0, X), X \== Y,
    ccl_resolve_type(R1, R), ( R = ptr(_, _) -> E = cast(R1, E0) ; arg(2, R, T), D = deref(cast(ptr([], T), addr(E0))), ( R = ref(_, _) -> E = D ; E = move(D) ) ).
%% A VIRTUAL CALL OF A FUNCTION MARKED UNAVAILABLE (1.6.104; clang's `unavailable', the program's): the function that the call's
%% static type chooses, by its mangled name's declaration, `'f' is unavailable: no' at the statement's line, as a call by name
%% is (ir_unavailable_call/1) -- through the table the lowering met no name, and `s.f()' over `S &s' built and called the
%% overrider
cpp_unavailable_use(Name) :- \+ nb_getval('$cpp_in_lib', yes), atom(Name), catch(ccl_declared(Name, fn(base(Q, _), _, _)), _, fail), is_list(Q), memberchk(unavailable(L, M, B), Q), !, cpp_refuse_stmt(unavailable(B, M, L)).
cpp_unavailable_use(_).
%% A DEPRECATED FUNCTION'S USE OF WHICH THE LOWERING HAS NO CODE (1.6.196): a virtual one's call through the table, a call in an unevaluated operand,
%% `decltype(f(1))', and one in a default argument, at the argument's declaration. The desugaring keeps it, d(Name, Words, the attribute's line, the use's
%% line), and the driver puts it among the lowering's by its line (dr_dep_pre/2)
cpp_dep_use(N) :- nb_getval('$cpp_in_lib', no), atom(N), cpp_dep_mark(N, M, L), nb_current('$cpp_line', LN), integer(LN), LN > 0, \+ ( nb_current('$cpp_cur_fn', F), atom(F), F \== none, cpp_dep_mark(F, _, _) ), !,
    ( nb_current('$cpp_dep_uses', Us) -> true ; Us = [] ), nb_setval('$cpp_dep_uses', [d(N, M, L, LN)|Us]).
cpp_dep_use(_).
cpp_dep_mark(N, M, L) :- ( catch(ccl_declared(N, T), _, fail), nonvar(T), ( ccl_gattr_of(T, deprecated(L, M)) -> true ; T = fn(base(Q, _), _, _), is_list(Q), memberchk(unavailable(L, M0, _), Q), M = una(M0) ) -> true ;   % ... and clang's unavailable, an error (1.6.214)
    catch('$cpp_fattr'(N, deprecated(L, M)), _, fail) ), !.
cpp_dep_uneval(E) :- nb_getval('$cpp_in_lib', no), catch('$cpp_dep_base'(_), _, fail), !, forall(( ck_sub_term(S, E), compound(S), S = call(id(N), _) ), cpp_dep_use(N)).
cpp_dep_uneval(_).
%% ... an operand that calls a name with the attribute, which alone is walked for it
cpp_dep_operand(D) :- nb_getval('$cpp_in_lib', no), catch('$cpp_dep_base'(_), _, fail), ck_sub_term(S, D), compound(S), S = call(C, _), ( C = id(B) ; C = member(_, B) ; C = arrow(_, B) ; C = scoped(_, B) ; C = id(scoped(_, B)) ), atom(B), catch('$cpp_dep_base'(B), _, fail), !.
cpp_dep_default(D) :- ( cpp_dep_operand(D), catch(cpp_isolated(cpp_expr([], D, E)), _, fail) -> cpp_dep_uneval(E) ; true ).
%% p->$vptr->slot(p, args), the pointer to the table found through the base sub-objects
%% A DISPATCH READS THE OBJECT'S OWN CLASS'S TABLE: the pointer member is typed by the class that INTRODUCED the
%% table (`__shared_count.vt' under every libc++ facet), whose struct has that class's slots and none of the ones
%% a derived class adds -- ctype<char>::widen dispatching `do_widen' found no such member. The tables are laid out
%% base first, so the derived class's table struct extends the owner's, and the pointer is cast to it; its tag is
%% noted here where the walk meets it first, before the class's items are.
cpp_dispatch(P, C, Slot, As, call(arrow(cast(ptr([], base([], [struct(VT, none)])), Vptr), Slot), [P|As])) :-
    cpp_data_member(C, '$vptr', Hops), cpp_access(P, '$vptr', Hops, Vptr), cpp_vt_tag(C, VT), cpp_nx_slot(C, VT, Slot),
    (   ccl_tag(VT, _) -> true
    ;   cpp_class_l(C, cls(_, _, _, _, Slots)), cpp_vt_struct(0, C, Slots, declare(_, base(_, [struct(VT, VMs)]))), ccl_note_tag(VT, VMs) ).
%% ... the object of a call through a pointer to member function held by a reference, since it stands twice in the call (1.6.214, ir_dispatch_once/4)
cpp_obj_held(P, C, addr(id(Tmp)), declaration(0, none, T, [var(Tmp, ref([], T), B)])) :- ccl_gensym('$obj', Tmp), ( catch(ccl_type_of(P, T0), _, fail), T0 \== unknown, catch(ccl_resolve_type(T0, ptr(_, T1)), _, fail) -> T = T1 ; T = base([], [typedef(C)]) ), B = deref(P), ccl_declare(Tmp, ref([], T)).
%% a value whose dynamic type is its static one: a named object, or a member of one; not a reference
cpp_static_object(id(N)) :- ccl_declared(N, T), \+ T = ref(_, _), \+ T = rref(_, _).
cpp_static_object(member(X, M)) :- cpp_static_object(X), \+ cpp_member_is_ref(X, M).
cpp_static_object(stmt_expr(block(Is))) :- append(_, [expr(_, id(N))], Is), atom(N), sub_atom(N, 0, _, _, '$tmp'), cpp_static_object(id(N)).   % a temporary made where it stands (1.6.214): `X(5).c()' of a virtual c, and `X(y).c()', made the object twice and destroyed one
%% ... NOR A REFERENCE MEMBER OF ONE (1.6.214; [class.virtual]/1): `h.v.f()' over `struct H { V &v; } h{w};' and an overrider in W called
%% V's own f, with no word
cpp_member_is_ref(X, M) :- atom(M), ( catch(cpp_class_of_type_of(X, C), _, fail), cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(T, M, _), Data) -> true ; catch(ccl_type_of(X, XT), _, fail), XT \== unknown, ccl_unref(XT, XT1), catch(ccl_members_of(XT1, Ms), _, fail), memberchk(member(T, M, _), Ms) ),
    nonvar(T), ( T = ref(_, _) ; T = rref(_, _) ), !.
%% A METHOD THAT ANOTHER PATH OVERRIDES ([class.member.lookup]/6: the override in a class derived from the base dominates it): a call on a
%% named object of a class over a shared virtual base -- `z.f()' with `Z : X1, X2' where X2 overrides I's f -- is the final overrider's
%% (0.174), where the lookup down the first base found I's
cpp_dominated(C, M, Name) :- \+ memberchk(M, ['$dtor', '$dtor_del']), cpp_class_l(C, cls(_, _, _, _, Slots)), member(slot(M, K, _, _, _), Slots),
    cpp_slot_impl(C, M, K, Name), cpp_final_impl(C, M, K, IE, _), IE \== Name, !.
%% THE COPY DEDUCTION CANDIDATE ([over.match.class.deduct]/1.3; 0.112): `template <P...> C(C<P...>) -> C<P...>', so ONE
%% initializer that is a value of an instance of the template deduces that instance's arguments, before any guide:
%% `__format::__parse_number_result __r = __format::__parse_arg_id(...)' (`ctadcopy.cpp')
%% THE DEDUCED SPECIALIZATION SATISFIES ITS TEMPLATE'S CONSTRAINTS ([temp.names]/8; 0.132): `owning_view{c}' of a
%% `char' deduces `owning_view<char>' through its constructor, and `template <range _Rp> requires movable<_Rp> class
%% owning_view' does not take a char -- unchecked, libc++'s `views::all' held for a char through its third overload, so
%% `views::all_t<char>' named a type and views::split(s, ' ') took the guide over `views::all_t<_Pattern>'. The refusal
%% is the deduction's: a requirement that makes it is unmet, any other use an error, as C++ has it
cpp_ctad_args(N, As, Args) :- \+ ( atom(N), cpp_class_hides(N) ), cpp_ctad_caller(cpp_ctad_args_(N, As, Args)), cpp_ctad_satisfied(N, Args).
%% THE ARGUMENTS OF A DEDUCTION ARE THE CALLER'S (0.201): an argument that only the desugaring can type -- a data member named
%% bare in a member function, `shared_lock __lock{__mutex_};' in libc++'s <syncstream> -- is desugared in the words of the
%% class being walked, as a candidate's arguments are (cpp_as_callee/2, cpp_caller_ctx/2); typed with no class, it was
%% `unknown', the guides deduced nothing, `Lk lock{m_};' named the bare template, and every `std::osyncstream' was refused
cpp_ctad_caller(G) :- ccl_global('$cpp_caller', Old, none),
    ( Old == none -> nb_getval('$cpp_class_ctx', Cl), nb_setval('$cpp_caller', caller(Cl)) ; true ),
    ( catch(G, E, ( nb_setval('$cpp_caller', Old), throw(E) )) -> nb_setval('$cpp_caller', Old) ; nb_setval('$cpp_caller', Old), fail ).
%% A BRACED INITIALIZER DEDUCES THROUGH THE INITIALIZER-LIST CONSTRUCTORS FIRST ([over.match.class.deduct]/1, [over.match.list];
%% 0.201): the list as one argument, which only an `initializer_list<P>' parameter deduces from, each item a P -- `std::vector
%% v{1, 2, 3};' is a vector<int>, where its items were three arguments and no constructor deduced the element -- then the items
%% as the arguments; a list of one item of the template's own class, or a class derived from one, is its copy (P0702: `std::vector
%% w{v};' is v's type), and a designated list goes to the items as before. The one item is asked in the caller's words too (1.6.214): a closure
%% with a written result that captures a capture of the lambda around it, `return Gen{[f, g]() -> int { return f(g()); }};', was made once
%% with no class, its body's `f' no name, and `the check or the lowering failed without saying why'
cpp_ctad_init(TN, init(Items), As, Args) :- Items = [_|_], \+ cpp_designated_items(Items), \+ cpp_ctad_caller(cpp_ctad_copy_item(TN, As)), cpp_ctad_by_list(TN, cpp_ctad_args(TN, [init(Items)], Args)), \+ cpp_ctad_unknown(Args), !.   % a list deduces no other parameter ([temp.deduct.call]/1): `std::tuple t{1, 'c', 3.5};' is no tuple of one unknown
cpp_ctad_init(TN, _, As, Args) :- cpp_ctad_args(TN, As, Args).
%% ... and only a guide or a constructor whose first parameter is a std::initializer_list takes the list whole (1.6.288; [over.match.list]/1.1, [dcl.init.list]/2): `std::span s{v};' of a
%% vector took `span(T (&)[N]) -> span<T, N>', a span of one vector, and a walk over it stopped the program
cpp_ctad_by_list(TN, G) :- ( nb_current('$cpp_ctad_il', O) -> true ; O = none ), nb_setval('$cpp_ctad_il', TN), ( catch(G, X, ( nb_setval('$cpp_ctad_il', O), throw(X) )) -> nb_setval('$cpp_ctad_il', O) ; nb_setval('$cpp_ctad_il', O), fail ).
cpp_ctad_list_fits(N, Ps, As) :- ( As = [A], nonvar(A), A = init(_), nb_current('$cpp_ctad_il', N0), N0 == N -> Ps = [P|_], cpp_param_type_of(P, PT), cpp_il_param(PT, _) ; true ).
%% THE DECLARATORS OF ONE DEDUCED CLASS DEDUCE ONE TYPE ([dcl.type.class.deduct]/1, [dcl.spec.auto.general]/9; 1.6.214): `Box a(1), b(2.5);' was two types' objects, with no word
cpp_ctad_one(L, N, TN, Args, Vs) :- (   nb_getval('$cpp_in_lib', no), member(var(N2, base(_, [typedef(TN0)]), I2), Vs), cpp_ctad_name(TN0, TN1), TN1 == TN, cpp_init_args(I2, As2), As2 \== [],
        catch(( cpp_ctad_init(TN, I2, As2, Args2), cpp_type(base([], [typedef(tmpl(TN, Args))]), T1), cpp_type(base([], [typedef(tmpl(TN, Args2))]), T2) ), _, fail), T1 \== T2
    ->  ir_type_aka(T1, S1), ir_type_aka(T2, S2), cpp_refuse(L, ctad_differs(S1, N, S2, N2)) ; true ).
cpp_ctad_copy_item(TN, [A]) :- catch(cpp_init_arg_class(A, IC), error(not_lowered(_), _), fail), cpp_ctad_of_template(TN, IC), !.
cpp_ctad_of_template(TN, C) :- '$cpp_inst'(C, inst(TN, _)), !.
cpp_ctad_of_template(TN, C) :- cpp_base_scope(C, B), cpp_ctad_of_template(TN, B), !.
%% DEDUCTION THROUGH AN ALIAS TEMPLATE (1.6.283; C++20, [over.match.class.deduct]/3): `template <class R> using H = G<R>; H g(f);' was `unknown type name 'H'', and libc++ 23's std::any over a class that its buffer
%% does not hold with it. Each guide of the class template, written or a constructor's, is taken in the alias's terms -- its result's arguments matched with those of the alias's own type --, and its parameters deduce the
%% alias's from the call's arguments; an instance's object deduces them from its class
cpp_ctad_ext(N) :- ( nb_getval('$cpp_in_lib', no), \+ ccl_std_at_least(20), cpp_alias_template(N) -> cpp_warn(ctad_alias) ; true ).   % (clang takes it before C++20 with a word)
cpp_ctad_alias_of(N, TPs, D, DArgs) :- atom(N), cpp_alias_template(N), catch(cpp_class_template(N, TPs, typedef(_, Vs)), _, fail), member(var(_, T, _), Vs), T = base(_, [typedef(X)]), cpp_template_id(X, D, DArgs), !.
cpp_ctad_alias(_, TPs, _, _, [], Args) :- !, cpp_ctad_bind(TPs, [], Args), Args \== [].
cpp_ctad_alias(_, TPs, D, DArgs, [A], Args) :- catch(cpp_init_arg_class(A, IC), error(not_lowered(_), _), fail), '$cpp_inst'(IC, inst(D0, DA)), cpp_tmpl_short(D0, D), catch(cpp_match_targs(DArgs, DA, TPs, [], B), error(not_lowered(_), _), fail), cpp_ctad_bind(TPs, B, Args), !.
cpp_ctad_alias(N, TPs, D, DArgs, As, Args) :- cpp_ctad_alias_guide(D, DArgs, GTPs, Ps, B0), \+ cpp_pack_takes_list(Ps, As), cpp_subst(Ps, B0, Ps1), findall(P, ( member(P, GTPs), P = tparam(_, PN, _), \+ memberchk(PN-_, B0) ), Rs), append(TPs, Rs, TPs1),
    catch(cpp_signature_holds(N, TPs1, Ps1, [], As, B), error(not_lowered(_), _), fail), cpp_ctad_bind(TPs, B, Args), Args \== [], cpp_trace(ctad_alias(N, Args)), !.
cpp_ctad_alias_guide(D, DArgs, TPs, Ps, B) :- atom_concat('$guide.', D, G), findall(g(T, P, R), catch(cpp_template(G, T, deduction_guide(_, _, P, R)), _, fail), Gs), member(g(TPs, Ps, base(_, [typedef(tmpl(_, RArgs))])), Gs), catch(cpp_match_targs(RArgs, DArgs, TPs, [], B), error(not_lowered(_), _), fail).
cpp_ctad_alias_guide(D, DArgs, TPs, Ps, B) :- catch(cpp_class_template(D, TPs, Item), _, fail), cpp_template_class_def(Item), Item = declare(_, base(_, [Spec])), ( Spec = class(_, _, _, Ms) ; Spec = struct(_, Ms) ), Ms \== none, cpp_ctad_alias_binds(TPs, DArgs, [], B),
    cpp_guide_params(Ms, Ps0), cpp_guide_member_types(Ms, Ps0, Ps1), cpp_ctad_self(D, TPs, Ps1, Ps).
%% ... the class template's parameters by the arguments that the alias gives them, a default for the rest
cpp_ctad_alias_binds([], _, B, B).
cpp_ctad_alias_binds([requires(_)|TPs], As, B0, B) :- !, cpp_ctad_alias_binds(TPs, As, B0, B).
cpp_ctad_alias_binds([ttp(_, _)|TPs], As, B0, B) :- !, cpp_ctad_alias_binds(TPs, As, B0, B).
cpp_ctad_alias_binds([tparam(K, P, _)|_], As, B0, [P-pack(As)|B0]) :- cpp_pack_kind(K), !.
cpp_ctad_alias_binds([tparam(_, P, D)|TPs], As, B0, B) :- ( As = [A|As1] -> true ; D \== none, cpp_subst(D, B0, A), As1 = [] ), cpp_ctad_alias_binds(TPs, As1, [P-A|B0], B).
cpp_ctad_unknown(unknown) :- !.
cpp_ctad_unknown(T) :- compound(T), T =.. [_|As], member(A, As), cpp_ctad_unknown(A), !.
cpp_ctad_args_(N, As, Args) :- cpp_ctad_alias_of(N, TPs, D, DArgs), !, cpp_ctad_alias(N, TPs, D, DArgs, As, Args).   % (1.6.283)
cpp_ctad_args_(N, [], Args) :- !, atom(N), catch(cpp_class_template(N, TPs, Item), _, fail), cpp_template_class_def(Item), TPs \== [],   % NO ARGUMENT DEDUCES THE TEMPLATE'S DEFAULTS ([over.match.class.deduct]: the default constructor's guide; 0.201): `less{}' in libc++'s parallel algorithms is less<void>, where it was the bare template and no call took it
    \+ ( member(tparam(K, _, D), TPs), K \== pack, D == none ), catch(cpp_bind_targs(TPs, [], B), error(not_lowered(_), _), fail), cpp_ctad_bind(TPs, B, Args), Args \== [], !.
cpp_ctad_args_(N, [A], Args) :- atom(N), catch(cpp_init_arg_class(A, IC), error(not_lowered(_), _), fail), '$cpp_inst'(IC, inst(N, Args)), !.
cpp_ctad_args_(N, As, Args) :- atom(N), atom_concat('$guide.', N, G),   % THE WRITTEN DEDUCTION GUIDES FIRST ([over.match.class.deduct]; 0.108): libc++'s pair has template constructors only, and `std::pair{a, b}' deduces through `pair(_T1, _T2) -> pair<_T1, _T2>'
    findall(TPs-Ps-RT, catch(cpp_template(G, TPs, deduction_guide(_, _, Ps, RT)), _, fail), Gs),
    (   member([]-Ps-RT, Gs), cpp_ctad_exact(Ps, As), cpp_ctad_guide_args(N, [], Ps, RT, As, Args)   % A GUIDE THAT IS NO TEMPLATE AND TAKES THE ARGUMENTS EXACTLY WINS (1.6.111; [over.match.best]/2.4): `Box(Tag) -> Box<int>' over `template <class T> Box(T) -> Box<T>' for `Box q(Tag{9})', as clang chooses; it was no candidate, and q a `Box<Tag>'
    ->  true
    ;   cpp_ctad_best_guide(N, Gs, As, Args)   % A GUIDE WHOSE RESULT DOES NOT SUBSTITUTE IS NO CANDIDATE (0.132; the guide is a function template whose result is part of its signature): `split_view(_Range &&, _Pattern &&) -> split_view<views::all_t<_Range>, views::all_t<_Pattern>>' with `_Pattern = char' names `views::all_t<char>', which has no type, and the guide over `range_value_t<_Range>' is the one views::split(s, ' ') takes
    ->  true
    ;   member(TPs-Ps-RT, Gs), TPs \== [], cpp_ctad_guide_args(N, TPs, Ps, RT, As, Args) ), cpp_trace(ctad_guide(N, Args)), !.   % ... else the first that deduces, as before
cpp_ctad_args_(N, As, Args) :-
    catch(cpp_class_template(N, TPs, Item), _, fail), cpp_template_class_def(Item), Item = declare(_, base(_, [Spec])), ( Spec = class(_, _, Bs, Ms) ; Spec = struct(_, Ms), Bs = [] ), Ms \== none,   % a plain struct template reads as `struct(N, Ms)'
    cpp_guide_params(Bs, Ms, TPs, As, Ps00), cpp_guide_member_types(Ms, Ps00, Ps0), cpp_ctad_self(N, TPs, Ps0, Ps), cpp_ctad_list_fits(N, Ps, As), catch(cpp_signature_holds(N, TPs, Ps, [], As, B), error(not_lowered(_), _), fail),
    cpp_ctad_bind(TPs, B, Args), Args \== [], cpp_trace(ctad(N, Args)), !.
%% ... and the guide that is no template and takes the arguments through a conversion after those that deduce them ([over.best.ics]; 1.6.219): `Box(const char *) -> Box<Str>' was taken for
%% every argument, `Box c{4.5};' beside `template <class T> Box(T) -> Box<T>' refused, `no viable conversion from 'double' to 'Str'', a valid program
cpp_ctad_args_(N, As, Args) :- atom(N), atom_concat('$guide.', N, G), catch(cpp_template(G, [], deduction_guide(_, _, Ps, RT)), _, fail), length(As, K), length(Pre, K), append(Pre, Rest, Ps), \+ ( member(P, Rest), P \= param(_, _, _) ), catch(cpp_args_fit(Pre, As), error(not_lowered(_), _), fail),
    cpp_ctad_guide_args(N, [], Pre, RT, As, Args), !.
%% AN IMPLICIT GUIDE'S PARAMETER THAT NAMES A MEMBER TYPEDEF OF THE TEMPLATE is the typedef's type ([over.match.class.deduct]/1:
%% the guide is the constructor in the class template's own terms; 0.201): `explicit lock_guard(mutex_type &)' over `typedef
%% _Mutex mutex_type;' deduces `_Mutex' from a mutex -- C++17's `std::lock_guard g(m);', `std::unique_lock u(m);' and
%% `std::shared_lock s(sm);' named the bare template, a `no_member' at its first use or a lock that locked nothing
cpp_guide_member_types(Ms, Ps0, Ps) :- findall(A-T, ( member(typedef(_, Vs), Ms), member(var(A, T, _), Vs), atom(A) ), Map), Map \== [], !, cpp_guide_subst(4, Map, Ps0, Ps).
cpp_guide_member_types(_, Ps, Ps).
%% ... each argument of the type of its parameter, references and cv aside: a braced temporary `Tag{9}' as the reader wrote it of its
%% class's name (1.6.111)
cpp_ctad_exact([], []).
cpp_ctad_exact([P|Ps], [A|As]) :- ( P = param(PT, _) ; P = param(PT, _, _) ), !, cpp_ctad_arg_type(A, AT),
    catch(( ccl_unref(PT, P1), ccl_unref(AT, A1), ccl_resolve_type(P1, R1), ccl_resolve_type(A1, R2), cpp_bare_type(R1, B), cpp_bare_type(R2, B) ), _, fail), cpp_ctad_exact(Ps, As).
cpp_ctad_arg_type(braced_temp(call(id(T), _)), base([], [typedef(T)])) :- atom(T), !.
cpp_ctad_arg_type(A, T) :- catch(cpp_arg_type(A, T), _, fail), T \== unknown.
cpp_guide_subst(0, _, Ps, Ps) :- !.
cpp_guide_subst(K, Map, Ps0, Ps) :- cpp_subst(Ps0, Map, Ps1), ( Ps1 == Ps0 -> Ps = Ps0 ; K1 is K - 1, cpp_guide_subst(K1, Map, Ps1, Ps) ).
%% ... AND OF THE GUIDES THAT TAKE THE ARGUMENTS THE BEST, AS OF FUNCTION TEMPLATES (1.6.289; [over.match.class.deduct]/1, [temp.func.order], [temp.deduct.partial]/3.1: the parameters that have an argument):
%% `std::priority_queue q(std::from_range, v)' took `priority_queue(Compare, Container)', the first declared, the tag its comparison
cpp_ctad_best_guide(N, Gs, As, Args) :- length(As, K),
    findall(h(I, TPs, function(0, [], none, guide, PsK, false, none), B, C)-As1, ( nth0(I, Gs, TPs-Ps-RT), TPs \== [], cpp_conv_enter(Sv), ( cpp_ctad_guide_args(N, TPs, Ps, RT, As, As1, B), catch(cpp_types(As1, _), error(not_lowered(_), _), fail) -> cpp_conversions(C), cpp_conv_leave(Sv) ; cpp_conv_leave(Sv), fail ), ( length(PsK, K), append(PsK, _, Ps) -> true ; PsK = Ps ) ), HAs), HAs \== [],
    (   HAs = [_-Args] -> true
    ;   findall(H, member(H-_, HAs), Hs), ( catch(cpp_ics_left(Hs, As, Hs1), error(not_lowered(_), _), fail) -> true ; Hs1 = Hs ), ( catch(cpp_most_special_fn(Hs1, Hs1, HB), error(not_lowered(_), _), fail) -> true ; Hs1 = [HB|_] ), arg(1, HB, I), member(h(I, _, _, _, _)-Args, HAs) ), !.
cpp_ctad_guide_args(N, TPs, Ps, RT, As, Args) :- cpp_ctad_guide_args(N, TPs, Ps, RT, As, Args, _).
cpp_ctad_guide_args(N, TPs, Ps, RT, As, Args, B) :- cpp_ctad_list_fits(N, Ps, As), \+ cpp_pack_takes_list(Ps, As), catch(cpp_signature_holds(N, TPs, Ps, [], As, B), error(not_lowered(_), _), fail),
    RT = base(_, [typedef(tmpl(_, RArgs))]), cpp_subst(RArgs, B, Args), Args \== [].
%% ... A PACK'S PARAMETER DEDUCES NOTHING FROM A BRACED LIST ([temp.deduct.call]/1; 1.6.214): `template <class... J> P(J...) -> P<sizeof...(J)>;' with
%% `P p{I{1, 5}, I{2}};' was a P<1>, the whole list the pack's one argument, an object of one element and a wrong count with no word
cpp_pack_takes_list(Ps, As) :- append(Pre, [P|_], Ps), ( P = param(pack(_), _) ; P = param(pack(_), _, _) ; P = pack(_) ), !, length(Pre, K), length(Pre2, K), append(Pre2, Rest, As), member(X, Rest), nonvar(X), X = init(_), !.
cpp_ctad_satisfied(N, Args) :-
    (   catch(cpp_class_template(N, TPs, _), error(not_lowered(_), _), fail), memberchk(requires(_), TPs), catch(cpp_bind_targs(TPs, Args, B), error(not_lowered(_), _), fail)
    ->  cpp_constraints_hold(N, TPs, B)
    ;   true ).
%% THE INJECTED CLASS NAME IN A CONSTRUCTOR TAKEN AS A GUIDE is the class over its own parameters ([temp.local]/1;
%% 0.112): libc++ 18's `basic_format_context(_OutIt, basic_format_args<basic_format_context>, ...)' deduces `_CharT'
%% only from `basic_format_args<basic_format_context<_OutIt, _CharT>>', and `std::basic_format_context(...)' reached
%% the lowering as the bare template (`ctadself.cpp')
cpp_ctad_self(N, TPs, Ps0, Ps) :- findall(A, ( member(tparam(K, P, _), TPs), cpp_ctad_self_arg(K, P, A) ), SArgs), SArgs \== [], !,
    cpp_subst(Ps0, [N-base([], [typedef(tmpl(N, SArgs))])], Ps).
cpp_ctad_self(_, _, Ps, Ps).
cpp_ctad_self_arg(type, P, base([], [typedef(P)])) :- !.
cpp_ctad_self_arg(pack, P, pack(base([], [typedef(P)]))) :- !.
cpp_ctad_self_arg(template, P, tname(P)) :- !.
cpp_ctad_self_arg(vpack(_), P, pack(id(P))) :- !.
cpp_ctad_self_arg(_, P, id(P)).
%% ... AN AGGREGATE'S CANDIDATE IS MADE OF THE ELEMENTS THAT THE ITEMS INITIALIZE (1.6.284; [over.match.class.deduct]/1.8): its bases, then its data members, a last base that is a pack
%% expansion for all the rest, an earlier one for none, and an element of no dependent type its own elements' where the item is none of it (brace elision): `ov o{[](int) {}, [](char) {}};' of
%% `template <class... F> struct ov : F... { using F::operator()...; };' was `variable has incomplete type 'ov'', and an aggregate with fewer items than members too
cpp_guide_params(_, Ms, _, _, Ps) :- memberchk(ctor(_, _, _, _, _), Ms), !, cpp_guide_params(Ms, Ps).
cpp_guide_params(Bs, Ms, TPs, As, Ps) :- findall(T, ( member(base(K, B0), Bs), K \= virtual(_), ( B0 = pack(B1) -> T = pack(base([], [typedef(B1)])) ; T = base([], [typedef(B0)]) ) ; member(member(T, _, _), Ms) ), Es), cpp_ctad_elems(Es, As, TPs, Ps), Ps \== [].
cpp_ctad_elems(_, [], _, []) :- !.
cpp_ctad_elems([pack(T)], _, _, [param(pack(T), anon)]) :- !.
cpp_ctad_elems([pack(_)|Es], As, TPs, Ps) :- !, cpp_ctad_elems(Es, As, TPs, Ps).
cpp_ctad_elems([T|Es], [A|As], TPs, Ps) :- \+ cpp_ctad_dependent(T, TPs), cpp_ctad_elided(T, A, [A|As], Es1), !, append(Es1, Es, Es2), cpp_ctad_elems(Es2, [A|As], TPs, Ps).
cpp_ctad_elems([T|Es], [_|As], TPs, [param(T, anon)|Ps]) :- cpp_ctad_elems(Es, As, TPs, Ps).
cpp_ctad_dependent(T, TPs) :- member(TP, TPs), TP =.. [tparam, _, N|_], atom(N), cpp_names_in(T, N), !.
cpp_ctad_elided(_, A, _, _) :- nonvar(A), A = init(_), !, fail.
cpp_ctad_elided(T, A, As, Es) :- catch(ccl_resolve_type(T, arr(int(N), E)), _, fail), !, \+ cpp_string_literal(A, _), length(As, K), M is min(N, K), M > 0, findall(E, between(1, M, _), Es).
cpp_ctad_elided(T, A, _, Es) :- catch(cpp_type(T, T1), _, fail), cpp_agg_elements(T1, Es), Es \== [], catch(cpp_arg_type(A, AT), _, fail), AT \== unknown, \+ catch(cpp_convertible(AT, T1), _, fail).
cpp_guide_params(Ms, Ps) :- member(ctor(_, _, Ps, _, _), Ms), Ps \== [].                          % a constructor's parameters are the guide's
cpp_guide_params(Ms, Ps) :- \+ memberchk(ctor(_, _, _, _, _), Ms), findall(param(T, A), member(member(T, A, _), Ms), Ps), Ps \== [].   % an AGGREGATE: its members, in order
cpp_ctad_bind([], _, []).
cpp_ctad_bind([requires(_)|TPs], B, Args) :- !, cpp_ctad_bind(TPs, B, Args).
cpp_ctad_bind([ttp(_, _)|TPs], B, Args) :- !, cpp_ctad_bind(TPs, B, Args).
cpp_ctad_bind([tparam(pack, P, _)|TPs], B, Args) :- memberchk(P-pack(L), B), is_list(L), !, cpp_ctad_bind(TPs, B, Args0), append(L, Args0, Args).   % A PACK's elements are the arguments (0.201): `std::scoped_lock both(m, sm);' is scoped_lock<mutex, shared_mutex>, where the instance took the pack whole
cpp_ctad_bind([tparam(_, P, D)|TPs], B, [A|Args]) :- ( memberchk(P-A0, B) -> A = A0 ; D \== none, cpp_subst(D, B, A) ), cpp_ctad_bind(TPs, B, Args).
%% every argument a type or a constant: an expression that did not fold would name an instance by its spelling
cpp_targs_settled([]).
cpp_targs_settled([A|As]) :- ( cpp_is_type(A) -> true ; cpp_settled_value(A) -> true ; A = tname(_) -> true ; cpp_settled_place(A) ), cpp_targs_settled(As).
%% ... an object's address, an array's name, a null pointer and a pointer to member (1.6.196): `Get<&gg>().at()' and `Get<&S::d>{}.at(s)' were `not
%% lowered yet: expr(tmpl('Get', ...))'
cpp_settled_place(A) :- ( A == nullptr -> true ; A = addr(scoped([C], N)) -> atom(C), atom(N) ; ( A = addr(id(G)) ; A = id(G) ), atom(G), \+ cpp_local(G), catch(ccl_gdeclared(G, _), _, fail) ), !.
%% a value argument that names its instance: a literal of any integral kind or a bool, a typed value's cast (0.199: `S<5u>'
%% was `uint(5)' no longer turned into an int, and `S<5u>{}' over `template <auto N>' reached the lowering as the template-id)
cpp_settled_value(A) :- compound(A), functor(A, F, 1), memberchk(F, [int, uint, long, ulong, chr, wchr, u16chr, u32chr, bool]), !.
cpp_settled_value(cast(base(_, _), X)) :- cpp_settled_value(X).
cpp_settled_value(cast(memptr(_, Q, _), _)) :- is_list(Q), memberchk(mname(_), Q), !.   % a pointer to member (1.6.196, cpp_member_targ/2)
cpp_settled_value(id(F)) :- atom(F), cpp_nttp_fn_name(F), !.   % A FUNCTION'S NAME OR ADDRESS names its instance too (0.206): `NF<is_odd>()', libc++ 21's
cpp_settled_value(addr(id(F))) :- atom(F), cpp_nttp_fn_name(F), !.   % `__nttp_not_fn_t<_Fn>()', is a temporary of the instance, where it was refused `expr(tmpl(...))'
cpp_settled_value(id(N)) :- atom(N), nb_getval('$cpp_in_lib', no), \+ cpp_local(N), cpp_ref_targ(id(N), _), !.   % the object of a reference parameter (1.6.196): `W<k>()' over `template <const int &R>'
%% a name the program declares as a function (0.206)
cpp_nttp_fn_name(F) :- catch(ccl_type_of(id(F), T), _, fail), nonvar(T), T = fn(_, _, _).
%% A TYPE'S NAME CALLED: a temporary of the class it names, an aggregate of the items, the cast it looks like, or
%% its zero -- written once for the three names a type has here (a class-scope typedef, a file-scope one, and an
%% ALIAS TEMPLATE's template-id, `__make_unsigned_t<type>(0)', which libc++ takes a type's digits through)
%% ... A VOID VALUE CAST TO A decltype TYPE OF A NAME names the type as written (1.6.30): `decltype(mm)(f())' is clang++'s `no
%% matching conversion for functional-style cast from 'void' to 'decltype(mm)' (aka 'M')', where the words named `'M''
cpp_decltype_void_cast(id(N), T, [X1]) :- atom(N), cpp_void_value(X1), \+ ccl_void_typed(T), \+ nb_current('$cpp_in_lib', yes),
    ir_void_cast_word(functional, T, W0), W0 =.. [F, K, B], atom(B), !, char_code(M, 1), atomic_list_concat(['decltype(', N, ')'' (aka ''', B, M], B1), W =.. [F, K, B1], cpp_refuse_prog(W).
cpp_decltype_void_cast(_, _, _).
cpp_base_copy(D, C, X, E) :- catch(cpp_base_hops(D, C, Hops), _, fail), Hops \== [], cpp_arg_lvalue(X), cpp_hops(X, Hops, E0), cpp_own_copy(E0, base([], [typedef(C)]), E).
%% ... a class's value by a typedef's name, the words by the name (1.6.264)
cpp_type_call_as(TN, T, [X], cast(TN, XV)) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(X, _), \+ cpp_class_of_type(T, _), \+ cpp_record_type(T), !, cpp_ambig_cast(functional, cpp_ambig_to(TN, cpp_cast_to(X, T, XV))).
cpp_type_call_as(_, T, As, E) :- cpp_type_call(T, As, E).
cpp_type_call(T, As, E) :- cpp_inc_type(invalid, T), ( As = [X1] -> cpp_void_cast_check(functional, T, X1), cpp_fp_ptr_cast_check(functional, T, X1) ; true ),
    (   As = [X2], cpp_agg_name(T, C2), atom(C2), \+ catch(cpp_ret_constructs(C2), _, fail), cpp_class_of_type_of(X2, D2), D2 \== C2, cpp_base_copy(D2, C2, X2, E2) -> E = E2   % of a class derived from the plain struct of a typedef's name (1.6.214)
    ;   cpp_class_of_type(T, C1)
    ->  ( cpp_has_ctors(C1) -> cpp_temporary(T, C1, As, E) ; As = [_|_], cpp_class_l(C1, cls(_, DataE, _, _, _)), cpp_temp_elems(C1, DataE) -> cpp_temporary(T, C1, As, E) ; findall(item([], A), member(A, As), Items0), cpp_list_sans_empty(keep, T, init(Items0), init(Items1)), cpp_agg_skip_bases(C1, Items1, Items), cpp_set_items(init(Items), T, IS), E = compound_lit(T, IS) )   % its empty bases' items dropped here too (1.6.196)
    ;   As == [], cpp_record_type(T) -> E = compound_lit(T, init([]))                                  % VALUE-INITIALIZATION OF A PLAIN STRUCT OR UNION is every byte zero (0.122): libc++ 21's `__rep_ = __rep();' over `union __rep { __short __s; __long __l; }' was the scalar zero, an int stored into a union
    ;   As = [_|_], cpp_record_type(T), \+ ( As = [X0], cpp_record_own_value(X0, T) )   % A PLAIN STRUCT OR UNION NAMED THROUGH A TYPEDEF AND GIVEN ITEMS IS ITS AGGREGATE (0.161; [dcl.init.list]/3.4, C++20's parenthesized form): `T{k}' with `typedef S T;'
    ->  findall(item([], A), member(A, As), Items), cpp_set_items(init(Items), T, IS), E = compound_lit(T, IS)                    % was a cast of k to the struct, which LLVM refused (`sext i32 to %struct.S'); the struct's own name took the tag's road (cpp_tag_takes)
    ;   As = [X], nb_getval('$cpp_in_lib', no), cpp_record_type(T), T = base(_, [typedef(C0)]), atom(C0), ( cpp_alias_record(C0, C) -> true ; \+ catch(ccl_typedef_of(C0, _), _, fail), C = C0 ) -> cpp_call(none, id(C), [X], E)   % a value of its own type, by its tag's name (1.6.214): `TP(P{6}).v' over `typedef P TP;' of a plain struct was `not lowered yet: lvalue(cast(...))'
    ;   As = [X], cpp_class_of_type_of(X, _) -> cpp_ambig_cast(functional, cpp_cast_to(X, T, XV)), E = cast(T, XV)   % A CLASS'S VALUE BY A TYPEDEF OF A SCALAR IS ITS CONVERSION FUNCTION'S (1.6.264; [expr.type.conv]/1): `off_type(pos)' and `num(s)' were `cannot convert 'S' to 'long long' without a conversion operator', where `(num)s' and `long(s)' built
    ;   As = [X] -> cpp_cast_set_check(functional, T, X), E = cast(T, X)
    ;   As == [] -> cpp_zero_of(T, Z), ( ccl_nullptr_type(T) -> E = Z ; ccl_resolve_type(T, RT) -> E = cast(RT, Z) ; E = cast(T, Z) )   % THE ZERO OF ITS TYPE (0.221; [expr.type.conv]/2): `std::uint8_t{}' was the int 0, so libc++ 21's `__impl(uint8_t{})' deduced `_MaskT := int' and `std::__countr_zero<int>' failed its static assertion -- the type RESOLVED, as a deduction takes it: cast to `ptrdiff_t' as written, the pstl's `_DiffT()' made `optional<ptrdiff_t>' beside `optional<long>', two instances of one type
    ;   fail ).
%% A TAG'S OR A CLASS'S NAME CALLED WITH MORE ARGUMENTS THAN IT CAN TAKE IS NO TEMPORARY: namespaces flatten to
%% bare names here, and libc++ has both `_Algorithm::__fill_n', an EMPTY tag struct used as a template argument,
%% and `std::__fill_n(first, n, value)' -- so the call built an aggregate of three items for a type with no
%% members. An empty tag takes a cast or nothing, an enum a cast, an aggregate at most one item per member; a
%% class with constructors chooses among them as before.
%% ... the type and the operand of a cast to the class that constructs nothing and that the operand is
cpp_cast_own(X, T, Y) :- nonvar(X), cpp_cast_form(X, T0, Y), Y \== none, Y \= init(_), cpp_type(T0, T1), ir_unqual(T1, T), cpp_record_type(T), \+ ( cpp_class_of_type(T, C), cpp_ret_constructs(C) ), ( cpp_record_own_value(Y, T) -> true ; cpp_class_of_type(T, C1), cpp_class_of_type_of(Y, D), cpp_derives(D, C1) ).
%% A MEMBER OF A CAST TO THE PLAIN STRUCT THAT ITS OPERAND IS (1.6.214; [expr.static.cast]/4): `((S)s).a' and `S(s).a' of a typedef S were `not lowered yet: lvalue(cast(...))'
cpp_cast_opened(X, Y) :- nb_getval('$cpp_in_lib', no), ( X = cast(T, Y) ; X = ccast(K, T, Y), memberchk(K, [static, functional]) ), catch(( cpp_record_type(T), ir_unqual(T, T1), cpp_record_own_value(Y, T1) ), _, fail), !.
cpp_cast_opened(X, X).
cpp_cast_form(cast(T, Y), T, Y).
cpp_cast_form(ccast(K, T, Y), T, Y) :- memberchk(K, [static, functional]).
cpp_cast_form(call(G, [Y]), T, Y) :- G = id(_), cpp_value_called_type(G, T).
cpp_cast_form(braced_temp(X), T, Y) :- nonvar(X), X \= cast(_, _), cpp_cast_form(X, T, Y).
%% ... THAT OF AN OBJECT IS A NEW ONE (1.6.214; [expr.type.conv]/2, [class.temporary]): `const P &r = P(p); p.v = 9;' read 9 through r, and `f(P(p), p)' over `f(const P &, P &)' had one
%% object, with no word
cpp_own_copy(X, T, E) :- nb_getval('$cpp_in_lib', no), cpp_arg_lvalue(X), !, ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), E = stmt_expr(block([declaration(0, none, T, [var(Tmp, T, none)]), expr(0, assign('=', id(Tmp), X)), expr(0, id(Tmp))])).
cpp_own_copy(X, _, X).
%% one value of the record type T itself, its top-level qualifiers aside: the inference's type, else the desugaring's
cpp_record_own_value(X, T) :- ( catch(ccl_type_of(X, XT0), _, fail), XT0 \== unknown -> true ; catch(cpp_arg_type(X, XT0), _, fail), XT0 \== unknown ),
    ccl_unref(XT0, XT1), ( XT1 = base(_, S) -> cpp_same_type(base([], S), T) ; cpp_same_type(XT1, T) ), !.
%% A FUNCTION HIDES THE CLASS OF ITS NAME IN ITS SCOPE (1.6.214; [basic.scope.hiding]/2): `struct stat st; ::stat("/", &st)' over <sys/stat.h> made a
%% `struct stat' of the two arguments, `no viable conversion from 'stat' to 'int''
cpp_fn_hides_class(F) :- nb_getval('$cpp_in_lib', no), catch(ccl_gdeclared(F, T), _, fail), nonvar(T).   % ... an object too, `auto k = [](int a) { ... };' beside `struct k { int a; };'
%% the type of an aggregate, a class's or a plain struct's, in the program's code; an empty list is the type's own `T()' road
cpp_paren_list(T, Items) :- nb_getval('$cpp_in_lib', no), is_list(Items), T = base(_, [typedef(C)]), atom(C),
    ( catch(cpp_class_l(C, cls(_, _, _, _, _)), _, fail) -> cpp_aggregate_class(C) ; catch(ccl_tag(C, Data), _, fail), Data = [_|_], \+ ccl_is_enum_tag(Data) ), !.
cpp_tag_takes(Ms, As) :- ( Ms == [] -> ( As == [] -> true ; As = [_] ) ; ccl_is_enum_tag(Ms) -> ( As == [] -> true ; As = [_] ) ; length(As, K), length(Ms, N), K =< N -> true ; cpp_tag_elided(Ms, As) ).
%% ... or more items than members where its record members take theirs by brace elision (1.6.69; [dcl.init.aggr]/16): `O{8, &g, 10}'
%% over `struct O { R a; int z; }' and `struct R { int k; int *p; }' was a call of `O', `no owner behind'
cpp_tag_elided(Ms, As) :- is_list(Ms), findall(item([], A), member(A, As), Its), ccl_initialized_members(Ms, Ms1), catch(ccl_elide_members(Ms1, Its, _, Rest), _, fail), Rest == [], !.
cpp_class_takes(C, As) :- cpp_class(C, cls(_, Data, Ms, _, _, _)),
    (   memberchk(ctor(_, _, _, _, _), Ms) -> true
    ;   '$cpp_mt'(C, ctor, _, _) -> true                                % only a constructor TEMPLATE, which libc++'s __bind is built on: `typedef __bind<_Fp, _BoundArgs...> type; return type(f, args...)' took more arguments than the class has members and was left as a call to the class's name
    ;   length(As, K), length(Data, N0), ( cpp_aggregate_class(C), cpp_direct_bases(C, Bs) -> findall(B, ( member(B, Bs), ( cpp_empty_class(B) -> true ; \+ ( ( Sl = '$base' ; '$cpp_base_slot'(C, B, Sl) ), memberchk(member(_, Sl, _), Data) ) ) ), Es), length(Es, NE) ; NE = 0 ), N is N0 + NE, ( K =< N -> true ; cpp_aggregate_class(C), cpp_tag_elided(Data, As) ) ).   % an aggregate's empty bases take an item each (0.121)
cpp_this_form(deref(this), deref(id(this))) :- !.
cpp_this_form(X, X).
cpp_operand_class(Ctx, deref(id(this)), D) :- atom(Ctx), Ctx \== none, !, D = Ctx.
cpp_operand_class(_, X, D) :- catch(cpp_class_of_type_of(X, D), _, fail).
cpp_base_operator_call(X, C, Hops0, As, E) :-
    cpp_hops(X, Hops0, B0), length(As, N), cpp_method_on(B0, C, operator('()'), As, Name, Hops), cpp_hops(B0, Hops, B),
    cpp_fill_defaults(Name, As, As1), cpp_object_lref_check(X, C, Name, As), cpp_ref_args_of(Name, As1, As2),
    (   cpp_slot_call(C, operator('()'), N, Name, Slot), \+ cpp_static_object(X) -> cpp_dispatch_copied(Name, addr(B), C, Slot, As2, E)
    ;   cpp_object_arg(Name, addr(B), Obj), E = call(id(Name), [Obj|As2]) ).
%% THE operator() OF AN OBJECT THAT A MEMBER IS (1.6.214; [over.call.object]/1, [over.match.funcs]/4): the object X -- `h.f', `p->f', `this->f'
%% by its bare name, a lambda's member of its captured `this' -- chooses among its class's operator()s by its own const, volatile and
%% value category, as a named object's call and a named member's do: `const H h; h.f()' and `int g() const { return f(); }' over
%% `struct F { int operator()(); int operator()() const; }' called the first, with no word, and `h.f()' over a class of the first
%% alone was built. A call in the library's own bodies whose const fits none keeps the choice by the arguments, as it was: a
%% `mutable' and a typedef's const are not told there (cpp_member_own_const_/3)
cpp_op_call_method(X, C, As, Name, Hops) :- cpp_method_on(X, C, operator('()'), As, Name, Hops), !, cpp_op_access(C, operator('()')).
cpp_op_call_method(_, C, As, Name, Hops) :- nb_getval('$cpp_in_lib', yes), cpp_method(C, operator('()'), As, Name, Hops).
%% ... AND A VIRTUAL operator() IS THE DYNAMIC TYPE'S ([class.virtual]/1, 13): through a reference, a pointer's pointee and a reference
%% member, as a named method's call is (cpp_call_member_/5) -- `V &v = w; v()' and `h.v()' over a member `V &v' called V's own
cpp_op_call(_, C, _, _, As, _) :- cpp_rc_on, nb_current('$cpp_rc_unmade', Fs), Fs \== [], select(u(C, Lb, W0), Fs, Fs1), catch(cpp_rc_generic_unmade(C, As, W), _, fail), !, nb_setval('$ir_fail_note', none),
    ( W0 == said -> cpp_refuse_prog(W) ; nb_setval('$cpp_rc_unmade', [u(C, Lb, said)|Fs1]), nb_getval('$cpp_line', L), cpp_refuse_prog(faults([Lb-W0, L-W])) ).   % (1.6.219)
cpp_op_call(X, C, Name, Hops, As, E) :- cpp_op_lookup_check('()', C, X, As), length(As, N), cpp_fill_defaults(Name, As, As1), cpp_object_lref_check(X, C, Name, As),
    (   \+ cpp_static_object(X), cpp_slot_call(C, operator('()'), N, Name, Slot) -> cpp_dispatch(Name, addr(X), C, Slot, As1, E)
    ;   \+ cpp_static_object(X), Hops \== [], cpp_hops_class(C, Hops, HC), cpp_slot_call(HC, operator('()'), N, Name, Slot) -> cpp_hops(X, Hops, B), cpp_dispatch(Name, addr(B), HC, Slot, As1, E)
    ;   cpp_hops(X, Hops, B), cpp_object_arg(Name, addr(B), Obj), cpp_ref_args_of(Name, As1, As2), E = call(id(Name), [Obj|As2]) ).
%% a scalar parameter given a PLAIN struct or union, which converts to nothing (0.127)
cpp_scalar_param_plain_arg(PT0, A) :- cpp_param_ref(PT0, PT), \+ cpp_class_of_type(PT, _), ccl_resolve_type(PT, RT), ( ccl_is_arith(RT) ; RT = ptr(_, _) ),
    cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), cpp_plain_record(AT1), !.
cpp_plain_record(T) :- \+ cpp_class_of_type(T, _), ccl_resolve_type(T, base(_, [S])), compound(S), ( S = struct(_, _) ; S = union(_, _) ), !.
cpp_callee_mismatch([P|Ps], [A|As]) :- ( ( P = param(PT0, _) ; P = param(PT0, _, _) ), cpp_scalar_param_plain_arg(PT0, A) -> true ; cpp_callee_mismatch(Ps, As) ).
%% A TEMPORARY'S operator(), `__destroy_vector(*this)()', which is how libc++'s vector destroys itself: the callee
%% is no function but an object, and the call goes INSIDE the block that built it, where that object has an address.
cpp_temp_call(stmt_expr(block(Ss)), As, stmt_expr(block(Ss1))) :- !,
    cpp_class_of_type_of(stmt_expr(block(Ss)), C), cpp_temp_method(stmt_expr(block(Ss)), C, As, Name, Hops),
    append(Pre, [expr(L, Last)], Ss), cpp_hops(Last, Hops, B), cpp_object_arg(Name, addr(B), Obj),
    cpp_fill_defaults(Name, As, As1), cpp_object_lref_check(Last, C, Name, As), cpp_ref_args_of(Name, As1, As2), cpp_copies(call(id(Name), [Obj|As2]), Call),   % THE COPY PASS ON A TEMPORARY CALLEE'S CALL TOO (0.121): `std::hash<std::string>{}("hello")' handed the literal's address to a `const string &'
    append(Pre, [expr(L, Call)], Ss1).
%% `_Algorithm()(a, b, c)': an AGGREGATE temporary -- a class with no constructor, libc++'s algorithm dispatch
%% tags are such -- is a compound literal with no block of its own, so it gets one: declared, then its operator()
%% over its address, the block's value the call's. A `auto __result = ...' of it had no type at all.
cpp_temp_call(comma(I, X), As, comma(I, E)) :- nb_getval('$cpp_in_lib', no), X \= id(_), cpp_temp_call(X, As, E), !.   % ... the value of a call on a call's value (1.6.242): `mk(1).dup()(3)' was `no matching function for call to object of type 'T''
cpp_temp_call(compound_lit(T, init(Items)), As, stmt_expr(block([declaration(0, none, T, [var(Tmp, T, init(Items))]), expr(0, Call)]))) :-
    cpp_class_of_type(T, C), cpp_temp_method(compound_lit(T, init(Items)), C, As, Name, Hops), !,
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), cpp_hops(id(Tmp), Hops, B), cpp_object_arg(Name, addr(B), Obj),
    cpp_fill_defaults(Name, As, As1), cpp_object_lref_check(id(Tmp), C, Name, As), cpp_ref_args_of(Name, As1, As2), cpp_copies(call(id(Name), [Obj|As2]), Call).
cpp_temp_call(X, As, stmt_expr(block(Ss))) :- X = call(id(F), _), atom(F), ccl_declared(F, fn(R, _, _)), \+ R = ref(_, _), \+ R = rref(_, _), cpp_class_of_type(R, C), cpp_temp_method(X, C, As, Name, Hops), !,   % A CALL RETURNING A CLASS BY VALUE, CALLED: `g.key_comp()(3, 1)' -- the prvalue materialized in a temporary of the statement (destroyed with it where the class has a destructor), then its operator()
    cpp_type(R, T), ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T),
    (   cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]), First = expr(0, assign('=', id(Tmp), X))
    ;   First = declaration(0, none, T, [var(Tmp, T, X)]) ),
    cpp_hops(id(Tmp), Hops, B), cpp_object_arg(Name, addr(B), Obj), cpp_fill_defaults(Name, As, As1), cpp_ref_args_of(Name, As1, As2), cpp_copies(call(id(Name), [Obj|As2]), Call), Ss = [First, expr(0, Call)].
cpp_temp_call(X, As, E) :- cpp_addressable(X),                                                 % `(*p)(a)', `fs[i](a)' of an object: its own address, no temporary
    cpp_class_of_type_of(X, C), length(As, N), cpp_method_on(X, C, operator('()'), As, Name, Hops),
    cpp_hops(X, Hops, B),
    cpp_fill_defaults(Name, As, As1), cpp_object_lref_check(X, C, Name, As), cpp_ref_args_of(Name, As1, As2),
    (   cpp_slot_call(C, operator('()'), N, Name, Slot), \+ cpp_static_object(X)                % ... AND A VIRTUAL operator() DISPATCHES, as a named method already did: std::function calls the callable it holds
    ->  cpp_dispatch_copied(Name, addr(B), C, Slot, As2, E)                                     % through `(*__f_)(std::forward<_ArgTypes>(__args)...)', whose __base::operator() is PURE -- called directly, the link named it
    ;   cpp_object_arg(Name, addr(B), Obj), cpp_copies(call(id(Name), [Obj|As2]), E) ).
%% ... chosen for the temporary, no lvalue (1.6.281): `V{}(1)' of `int operator()(int) &' was built
cpp_temp_method(X, C, As, Name, Hops) :- ( nb_getval('$cpp_in_lib', no) -> cpp_method_on(X, C, operator('()'), As, Name, Hops), cpp_op_access(C, operator('()')) ; cpp_method(C, operator('()'), As, Name, Hops) ).
cpp_addressable(X) :- nb_getval('$cpp_in_lib', no), nonvar(X), functor(X, F, _), memberchk(F, [cond, assign, comma, call, stmt_expr]), \+ X = call(id(_), _), cpp_lvalue(X).   % `(c ? d : e)(4)' and `(a = b)(4)' over two objects (1.6.282)
cpp_addressable(X) :- nb_getval('$cpp_in_lib', no), nonvar(X), ( X = ccast(_, T, _) ; X = cast(T, _) ; X = paren(Y), cpp_addressable(Y), T = ref([], int) ), !, catch(cpp_type(T, T1), _, fail), ( T1 = ref(_, _) ; T1 = rref(_, _) ), !.   % ... and a cast to a reference, its type a decltype too (1.6.296): `static_cast<decltype(u)>(u)(i)'
cpp_addressable(deref(_)).
cpp_addressable(index(_, _)).
cpp_addressable(call(id(F), _)) :- atom(F), ccl_declared(F, fn(R, _, _)), ( R = ref(_, _) ; R = rref(_, _) ), !.   % a call whose result is a REFERENCE names an object: `std::declval<_WithoutKey>()(args...)', the type libc++'s __try_key_extraction returns
%% A FUNCTION'S CONST VALUE CAST TO ITS CLASS IS NOT CONST ([expr.static.cast]/4; 1.6.273): `k(static_cast<S>(cmk(1)))' over `const S cmk(int)' took the overload of a const value and `s.f()' the const
%% member, with no word. The value is a temporary's of the class, which an elision takes for the object that it makes
cpp_const_shed(T, A, E) :- nb_getval('$cpp_in_lib', no), nonvar(A), A = call(_, _), \+ cpp_type_const(T), cpp_class_of_type(T, C), catch(cpp_arg_type(A, AT), _, fail), cpp_type_const(AT), !, cpp_const_made(base([], [typedef(C)]), C, A, E).
%% ... and one cast to its const class is const, `k(static_cast<const S>(mk(1)))' (1.6.274)
cpp_const_shed(T, A, E) :- nb_getval('$cpp_in_lib', no), nonvar(A), A = call(_, _), cpp_type_const(T), cpp_class_of_type(T, C), catch(cpp_arg_type(A, AT), _, fail), \+ cpp_type_const(AT), !, cpp_const_made(base([const], [typedef(C)]), C, A, E).
cpp_const_shed(_, A, A).
cpp_const_made(T1, C, A, stmt_expr(block(Ss))) :- ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T1), S = expr(0, assign('=', id(Tmp), A)),
    (   cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> nb_setval('$cpp_temps', [tmp(Tmp, T1, Dtor)|Ts]), Ss = [S, expr(0, id(Tmp))]
    ;   T1 = base([], _) -> Ss = [declaration(0, none, T1, [var(Tmp, T1, none)]), S, expr(0, id(Tmp))]
    ;   Ss = [declaration(0, none, T1, [var(Tmp, T1, A)]), expr(0, id(Tmp))] ).
%% A TEMPORARY OF THE PROGRAM'S CLASS WHOSE DEFAULT CONSTRUCTOR OR DESTRUCTOR IS NOT THERE (1.6.55): `X()' value-initializes
%% ([dcl.init]/9, cpp_default_ctor_fault/3), and a temporary is destroyed at its full-expression's end, a returned one by its caller
%% `R(get(6))' OVER A PRVALUE OF R IS THAT PRVALUE ([dcl.init.general]/16.6.1, [class.copy.elision]; 1.6.196): the move constructor ran
%% and the call's own object was destroyed beside it, where clang++ runs neither
cpp_temporary(T, C, [A], E) :- nonvar(A), A = init(_), cpp_list_copy_args(C, [A], As), !, ( As = [init(_)] -> cpp_no_own_copy(C, cpp_temporary(T, C, As, E)) ; cpp_temporary(T, C, As, E) ).   % a list that the class's own move takes (1.6.295): `Q({1, 2})' in a template was the constructor's that takes it least badly
cpp_temporary(T, C, [A], E) :- cpp_own_prvalue(A, C), !, cpp_const_shed(T, A, E).
cpp_temporary(T, C, As, _) :- ( nb_getval('$cpp_in_lib', no) -> true ; atom(C), \+ cpp_lib_class(C) ), cpp_temp_fault(T, C, As, W), !, cpp_refuse_prog(W).
%% a temporary of the class: constructed in a statement expression, its value the last expression
cpp_temporary(T, C, [A], E1) :- cpp_class_of_type_of(A, D), D \== C, cpp_no_ctor_converts(C, A, D), ( nb_getval('$cpp_in_lib', no) -> How = explicit ; How = implicit ), cpp_conv_to(How, A, T, E1), E1 \== A, !.   % `__self_view(__str)': the class has no constructor taking the argument, and the argument's class CONVERTS to it -- the operator's result is the temporary ([over.match.copy])
cpp_temporary(_, C, [A], _) :- atom(C), cpp_dtor(C, _), cpp_lvalue(A), cpp_temp_copy([A], C), \+ cpp_written_copy_ctor(C), \+ cpp_cloned_class(C), cpp_holds_owners(base([], [typedef(C)])), !,
    cpp_refuse(0, copy_of_a_class_with_destructor(C)).   % ... whose copy nothing makes (1.6.214): two owners of one block, and `take(S(a))' ended in a double free
%% ... and of a derived class's value, its base part ([dcl.init.general]/16.6.1, [class.copy.ctor]/1; 1.6.294): `P(mk())' over a mk() that gives a D derived from P was `no viable conversion from 'D' to 'int''
cpp_temporary(_, C, [A], stmt_expr(block([declaration(0, none, DT, [var(X, DT, A)]), expr(0, E)]))) :- nb_getval('$cpp_in_lib', no), atom(C), A \= init(_), cpp_aggregate_class(C), \+ cpp_has_ctors(C), \+ cpp_lvalue(A), catch(cpp_class_of_type_of(A, D), _, fail), D \== C, \+ cpp_dtor(D, _), catch(cpp_base_hops(D, C, Hops), _, fail), !,
    ccl_gensym('$sl', X), DT = base([], [typedef(D)]), ccl_declare(X, DT), cpp_hops(id(X), Hops, E).
cpp_temporary(T, C, [A], stmt_expr(block(Ss))) :- cpp_temp_copy([A], C), cpp_aggregate_class(C), \+ cpp_cloned_class(C), ( \+ cpp_has_ctors(C) -> true ; \+ catch(cpp_ctor(C, [A], _), _, fail) ), !,   % `D{d}' and `D(d)', a copy of an aggregate class's own value (1.6.196), which was the first member's item
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), S = expr(0, assign('=', id(Tmp), A)),
    (   cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]), Ss = [S, expr(0, id(Tmp))]
    ;   Ss = [declaration(0, none, T, [var(Tmp, T, none)]), S, expr(0, id(Tmp))] ).
cpp_temporary(T, C, As, stmt_expr(block(Ss))) :- cpp_not_abstract(C), cpp_aggregate_class(C), As \== [], \+ cpp_temp_copy(As, C),   % AN AGGREGATE WHOSE MEMBER CONSTRUCTS is built member by member (cpp_aggregate_inits, 0.41's road for a local): the tree's `_InsertReturnType{end(), false, _NodeHandle()}' put a `__tree_iterator' into a `__tree_const_iterator' member bitwise, where its converting constructor was meant
    cpp_class_l(C, cls(_, Data, _, Defs, _)), ( member(member(MT, _, _), Data), cpp_class_of_type(MT, MC), cpp_has_ctors(MC) -> true ; Defs \== [] -> true ; cpp_temp_elems(C, Data) -> true ; cpp_implicit_ctor_needed(C) -> true ; cpp_dtor(C, _), ccl_global('$cpp_temps', Ts9, none), is_list(Ts9) ), !,   % ... and one with a destructor (1.6.196): `f(D{1})', `D{8};' and `D{7}.v' over `struct D { int v; ~D(); }' were literals that nothing destroyed ... AND ONE WITH A DEFAULT MEMBER INITIALIZER (1.6.56): a compound literal of the items alone gave such a member zero, `Z{6}.d' over `int d = a + 2;'
    ( cpp_temp_elems(C, Data), findall(item([], A9), member(A9, As), Its9), catch(cpp_agg_values(Data, Its9, As9), error(not_lowered(_), _), fail) -> true ; As9 = As ),
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), cpp_agg_asked_vals(Data, As9, id(Tmp), 0, Inits),
    (   cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts1]), Ss0 = Inits   % declared by the statement, destroyed with it (or elided into a result)
    ;   Ss0 = [declaration(0, none, T, [var(Tmp, T, none)])|Inits] ),
    append(Ss0, [expr(0, id(Tmp))], Ss).
cpp_temporary(T, C, As, compound_lit(T, IS)) :- cpp_not_abstract(C), cpp_aggregate_class(C), As \== [], \+ cpp_temp_copy(As, C), !, findall(item([], A), member(A, As), Items0), cpp_list_sans_empty(keep, T, init(Items0), init(Items1)), cpp_agg_skip_bases(C, Items1, Items), cpp_set_items(init(Items), T, IS0), cpp_ref_items_held(T, IS0, IS).   % an AGGREGATE, `__allocation_result{p, n}': braced, no constructor; its empty bases' items dropped (0.121)
cpp_temporary(T, C, [], stmt_expr(block([expr(0, assign('=', id(Tmp), compound_lit(T, init([])))), expr(0, id(Tmp))]))) :- cpp_dtor(C, Dtor), \+ cpp_abstract_class(C), cpp_trivial_default(C), ccl_global('$cpp_temps', Ts, none), is_list(Ts), !,   % ... `D{}' and `D()' too
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts]).
cpp_temporary(T, C, [], compound_lit(T, init([]))) :- cpp_not_abstract(C), cpp_trivial_default(C), !.   % `__less<>()': nothing to construct, as a member and a local already had it
%% A TEMPORARY OF A CLASS WITH A DESTRUCTOR is declared by the STATEMENT that holds it, never here: its slot and
%% its defer belong to the full expression's scope (cpp_stmt), and only the construction stays in place, where the
%% evaluation order puts it. Outside a statement walk ('$cpp_temps' unset) it is declared here as it always was.
cpp_temporary(T, C, As, stmt_expr(block([expr(0, Call), expr(0, id(Tmp))]))) :-
    cpp_not_abstract(C), cpp_dtor(C, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts), !,
    length(As, N), ( cpp_ctor(C, As, Name) -> true ; cpp_refuse_noctor(C, As, N) ), cpp_fill_defaults(Name, As, As0), cpp_ref_args_of(Name, As0, As1),
    cpp_copies(call(id(Name), [addr(id(Tmp))|As1]), Call0), cpp_ce_check(Name, T, Call0), cpp_temp_zeroed(C, As, T, Tmp, Call0, Call),   % THE COPY PASS ON A TEMPORARY'S CONSTRUCTOR CALL TOO: `pair<const string, int>("a", 1)' takes `pair(const T1 &, const T2 &)', and the literal went raw into the `const string &' -- the map's keys were the pointer's bytes
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts1]).   % the register READ AGAIN here: the copy pass above may have registered a temporary of its own (a string for a `const string &' parameter), and the list read at the head would have dropped it (undeclared('$tmp_8')); DECLARED here as well as by the statement that holds it: its block no longer carries the declaration, so nothing else could type the value the block yields
cpp_temporary(T, C, As, stmt_expr(block([declaration(0, none, T, [var(Tmp, T, none)]), expr(0, Call), expr(0, id(Tmp))]))) :-
    cpp_not_abstract(C), length(As, N), ( cpp_ctor(C, As, Name) -> true ; cpp_refuse_noctor(C, As, N) ), cpp_fill_defaults(Name, As, As0), cpp_ref_args_of(Name, As0, As1), ccl_gensym('$tmp', Tmp),
    cpp_copies(call(id(Name), [addr(id(Tmp))|As1]), Call0), cpp_ce_check(Name, T, Call0), cpp_temp_zeroed(C, As, T, Tmp, Call0, Call).
cpp_temp_ends(C) :- cpp_dtor(C, _), ccl_global('$cpp_temps', Ts, none), is_list(Ts).
cpp_temp_copy([A], C) :- A \= init(_), cpp_class_of_type_of(A, C1), C1 == C.
cpp_temp_fault(T, _, [], W) :- cpp_default_ctor_fault(T, value, W), !.
cpp_temp_fault(_, C, _, deleted_use) :- cpp_dtor_fault(C, _), cpp_del_dtor(C).
%% `R()' VALUE-INITIALIZES (0.127): with no argument, a class whose default constructor is not user-provided is zeroed before it runs
cpp_temp_zeroed(C, [], T, Tmp, Call0, comma(Zero, Call0)) :- cpp_value_zeroes(C), !,
    ( cpp_zero_not_null(T, id(Tmp), expr(_, Null)) -> Zero = Null ; Zero = call(id(memset), [addr(id(Tmp)), int(0), sizeof_type(T)]) ).   % a pointer to a data member's zero is -1 (0.161)
cpp_temp_zeroed(_, _, _, _, Call, Call).
%% A LIBRARY CLASS'S CONSTEVAL CONSTRUCTOR IS RUN AT COMPILE TIME where its object is made ([dcl.constexpr]/13,
%% [expr.const]; 0.164; dropped since 0.110): the check twin runs in the evaluator over a cell of the class's zero and the
%% constructor call's own arguments, std::is_constant_evaluated() true. A call of a library throw helper met on the way --
%% `__throw_format_error', `__throw_invalid_type_format_error' -- is the call that makes the expression no constant one:
%% the program is refused by name, the library's message in the refusal, as clang++ refuses it (`std::format("{} {}", 1)'
%% is `consteval_call_not_constant(basic_format_string.char.int, 'Argument index outside the valid range')'). A form the
%% evaluator cannot take leaves the check to the library's own parser at run time, as before (`consteval_ctor_unevaluated').
cpp_ce_check(Name, T, call(_, [_|As])) :- '$cpp_cecheck'(Name, Twin, C), !,
    nb_setval('$cpp_eval_abort', none), nb_setval('$cpp_eval_ce', on),
    (   catch(cpp_eval_construct(T, Twin, As, _), _, fail) -> nb_setval('$cpp_eval_ce', off), cpp_trace(consteval_ctor_checked(C))
    ;   nb_setval('$cpp_eval_ce', off), nb_current('$cpp_eval_abort', abort(Msg))
    ->  ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( As = [A|_], catch(cpp_ce_arg_text(A, AT), _, fail) -> true ; AT = none ), cpp_refuse(L, consteval_call_not_constant(C, Msg, AT))   % at the statement's line, as clang++ names it
    ;   cpp_trace(consteval_ctor_unevaluated(C)) ).
cpp_ce_check(_, _, _).
%% ... the constructor template's argument as clang++ deduces it from `const _Tp &', a literal's an array, for the driver's words of the call (1.6.214)
cpp_ce_arg_text(A, T) :- ( cpp_string_literal(A, arr(N, E)) -> true ; cpp_arg_type(A, T0), ccl_unref(T0, T1), ( T1 = arr(N, E) -> true ; T1 = E ) ), ( cpp_strip_top(E, E1) -> true ; E1 = E ), ir_type_aka(E1, S),
    ( nonvar(N) -> ( N = int(K) -> true ; K = N ), atomic_list_concat([S, '[', K, ']'], T) ; T = S ).
%% ... two operands, A0 the value so far whose last operand is L (cpp_comma_last/2)
cpp_comma_two(Ctx, A0, L, B, E) :- cpp_comma_operand(L), !, cpp_expr(Ctx, B, X), ( \+ cpp_void_value(X), cpp_operator(',', L, [X], none, E0), E0 \== none -> cpp_comma_put(A0, E0, E) ; cpp_dropped(L, L1), cpp_comma_put(A0, L1, A1), cpp_comma_made(A1, X, E) ).
cpp_comma_two(Ctx, A0, L, B, E) :- cpp_expr(Ctx, B, X), ( cpp_comma_operand(X), \+ cpp_void_value(L), cpp_operator(',', L, [X], none, E0), E0 \== none -> cpp_comma_put(A0, E0, E) ; cpp_comma_made(A0, X, E) ).
%% ... a prvalue of a class on the right is the comma's own value ([class.copy.elision]; 1.6.196): `T b = (T(2), T(3));' built b of T(3)'s bits and destroyed both
cpp_comma_made(A, stmt_expr(block(Is)), stmt_expr(block([expr(0, A1)|Is]))) :- nb_getval('$cpp_in_lib', no), append(_, [expr(_, id(N))], Is), atom(N), !,
    ( cpp_term_calls(A) -> A1 = A ; A1 = cast(base([], [void]), comma(A, int(0))) ).   % one that calls nothing too, with its own word (1.6.214): `S n = (0, S(16));' was the bits of a destroyed object
cpp_comma_made(A, X, comma(A, X)).
%% ... the value of the operands before, the last of them, and another in its place
cpp_comma_last(comma(_, B), L) :- !, cpp_comma_last(B, L).
cpp_comma_last(L, L).
cpp_comma_put(comma(D, B), X, comma(D, Y)) :- !, cpp_comma_put(B, X, Y).
cpp_comma_put(_, X, X).
cpp_comma_operand(X) :- cpp_op_operand(X), !.
cpp_comma_operand(X) :- catch(ccl_type_of(X, T), _, fail), T \== unknown, ccl_unref(T, T1), catch(once(ccl_resolve_type(T1, base(_, [S]))), _, fail), compound(S).   % a class, a plain struct or an enumeration
%% A VIRTUAL OPERATOR IS THE DYNAMIC TYPE'S ([class.virtual]/1, [over.match.oper]; 1.6.214), as a named method's call is (cpp_call_member_/5): `r + 1',
%% `r == o', `r[i]', `*r', `++r', `r->m', `r <=> o', `r = x' and a conversion, `(int) r', `if (r)', over a virtual member through a reference or
%% `*p' called the static class's own function, with no word, in every version; operator() alone was dispatched
cpp_op_dispatched(X0, C, M, Hops, call(id(Name), [_|As]), E) :- atom(Name), ( X0 = move(X) -> true ; X = X0 ), cpp_class_l(C, _), \+ cpp_static_object(X), length(As, N),
    (   cpp_slot_call(C, M, N, Name, Slot) -> P = addr(X), D = C
    ;   cpp_hops_class(C, Hops, HC), Hops \== [], cpp_slot_call(HC, M, N, Name, Slot) -> cpp_hops(X, Hops, B), P = addr(B), D = HC ), !,
    cpp_dispatch_as(Name, P, D, Slot, As, E).
cpp_op_dispatched(_, _, _, _, E, E).
%% an operator on a class-typed left operand: the class's member operator, else a free one declared, else the form as it is
%% A MEMBER OPERATOR THAT ITS ARGUMENT'S TYPE MISFITS IS NONE (1.6.214; [over.match.viable]/4): `m = "a";', `m += c;' and `m["a"]' over an `int *' parameter were built, the
%% pointer's bits taken; a free operator, a conversion and clang++'s words of the expression follow, as where the class has no such operator
cpp_op_misfits(C, M, Name, As) :- nb_getval('$cpp_in_lib', no), As = [_|_], atom(C), \+ cpp_lib_class(C), \+ catch('$cpp_mt'(C, M, _, _), _, fail), catch(ccl_declared(Name, fn(_, [_|Ps], _)), _, fail), catch(cpp_arg_misfit_words(Ps, As, _), _, fail),
    length(As, K), \+ ( cpp_class_method(C, M, _, _, Ps1, V1), cpp_count_takes(Ps1, V1, K), \+ catch(cpp_arg_misfit_words(Ps1, As, _), _, fail) ), !.
%% A FREE OPERATOR THAT TAKES EACH ARGUMENT AS IT IS BEATS A MEMBER THAT CONVERTS ONE (1.6.284; [over.match.oper]/3, [over.best.ics]/6): `std::cout << i' of a class with `operator int()' and its own `operator<<(std::ostream &, In)' printed
%% the int, with no word, since a conversion function of the parameter's very type counted as an exact match; and two members that convert beside an exact free one were `ambiguous'
cpp_operator(Op, A, Args, Plain, E) :- cpp_ics_op(Op, A, Args, F, V), cpp_ics_op_made(V, Op, A, Args, F, Plain, E0), !, E = E0.   % by the implicit conversion sequences, each type told (1.6.296)
cpp_operator(Op, A, Args, _, E) :- nb_getval('$cpp_in_lib', no), Args = [B], cpp_class_of_type_of(A, C), \+ cpp_lib_class(C), findall(Ps, ( catch(cpp_class_method(C, operator(Op), _, _, Ps, _), _, fail), length(Ps, 1) ), Pss), Pss = [_, _|_], \+ ( member([P], Pss), cpp_param_type_of(P, PT), catch(cpp_arg_exact(PT, B), _, fail) ),
    cpp_free_operator_call(Op, A, Args, E0), cpp_free_strict(E0, Args), !, cpp_cmp_used(Op, A, E0), cpp_copies(E0, E).
cpp_operator(Op, A, Args, Plain, E) :-
    (   cpp_class_of_type_of(A, C), cpp_op_lookup_check(Op, C, A, Args), cpp_method_on(A, C, operator(Op), Args, Name, Hops), \+ cpp_op_misfits(C, operator(Op), Name, Args)
    ->  ( nb_getval('$cpp_in_lib', no), cpp_lib_class(C), cpp_lib_misfit(Name, Args), cpp_src_words(cpp_arg_words(A, AT)) -> ( Op == '[]' -> cpp_refuse_stmt(no_viable_subscript(AT)) ; cpp_builtin_op_words(Op, A, Args, MW) -> cpp_refuse_stmt(MW) ; true ) ; true ),   % `m["a"]' over a std::map<int, int> (1.6.214)
        cpp_cmp_used(Op, A, call(id(Name), [])), cpp_null_member_check(Op, A, Args, Name), cpp_member_op_beaten(Op, A, Args, Plain, Name),   % `s + nullptr' over a member `operator+(int)' (1.6.80)
        (   \+ cpp_member_exact(Name, Args), cpp_free_operator_call(Op, A, Args, E0), cpp_prefer_free(E0, Name, Args) -> E = E0
        ;   cpp_member_by_conv(Name, Args), cpp_free_operator_call(Op, A, Args, E0), cpp_free_strict(E0, Args) -> cpp_copies(E0, E)
        ;   cpp_body_ctx(BC), cpp_check_access(BC, C, operator(Op)), fail   % AN OPERATOR USED AS ONE is a member named (0.127): its access asked from the body being walked   % ... and a member that takes the arguments by PROMOTIONS beats a free one that needs a conversion (0.127): `std::cout << c' of an enum is the member `operator<<(int)', never the free `char' template, which printed the byte; C++ weighs the members and the free ones TOGETHER: a free operator that fits EXACTLY beats a member that needs a conversion -- `cout << "hello"' is the free template over `const _CharT *', never the member over `const void *'
        ;   cpp_hops(A, Hops, B), cpp_fill_defaults(Name, Args, Args0), cpp_ref_args_of(Name, Args0, Args1), cpp_object_arg(Name, addr(B), Obj), cpp_copies(call(id(Name), [Obj|Args1]), E1), cpp_op_dispatched(A, C, operator(Op), Hops, E1, E) )   % THE COPY PASS HERE TOO (0.79): an operator's call is a call, and `w["apple"]' on a map of strings hands `const char *' to `operator[](const key_type &)', which takes it only through the string's converting constructor -- passed raw, the key was a pointer read as a string
    ;   cpp_free_operator_call(Op, A, Args, E0)
    ->  cpp_cmp_used(Op, A, E0), ( cpp_builtin_beats(Op, A, Args, Plain, E0, E1) -> E = E1 ; cpp_copies(E0, E) )
    ;   cpp_enum_operator_call(Op, A, Args, E0)
    ->  cpp_copies(E0, E)
    ;   cpp_relops_call(Op, A, Args, E0)
    ->  cpp_copies(E0, E)
    ;   cpp_rewritten_cmp(Op, A, Args, E0)
    ->  E = E0
    ;   Op == '[]', Plain \== none, nb_getval('$cpp_in_lib', no), cpp_operand_tag(A), cpp_src_words(cpp_builtin_op_words(Op, A, Args, W))   % a plain record's (1.6.214): `subscripted value is not an array, pointer, or vector'
    ->  cpp_refuse_stmt(W)
    ;   Plain \== none, cpp_scoped_op_check(Op, A, Args), cpp_builtin_via_conv(A, Args, Plain, E0)
    ->  E = E0
    ;   Plain \== none, \+ memberchk(Op, ['!', '&&', '||']), ( cpp_op_operand(A) ; Args = [B], cpp_op_operand(B) )   % ... never for `!', `&&' and `||', whose class operand converts contextually through its operator bool AFTER this road (0.72's rule 19, cpp_to_bool): `return !__f;' is how std::function compares with nullptr
    ->  ( cpp_deleted_operator(Op, [A|Args], Why) -> ( cpp_fn_cand(operator(Op), L9, Ps9, _), length([A|Args], N9), length(Ps9, N9) -> cpp_del_note(operator(Op), Op, [n(fn(operator(Op), L9), ['candidate function has been explicitly deleted'])]) ; true ), cpp_refuse_stmt(deleted_call(operator(Op), Op, Why)) ; cpp_src_words(cpp_builtin_op_words(Op, A, Args, W)) -> cpp_self_cmp_warn(Op, A, Args), cpp_refuse_stmt(W) ; cpp_lib_opnds(Op, [A|Args]), cpp_refuse(0, no_operator(Op)) )   % AN OPERATOR OVER A CLASS OPERAND THAT NO ROAD ANSWERS IS ILL-FORMED (0.94): kept as the raw form it read as an `int' in a `decltype', so libc++ 18's constraint on `operator==(const optional<_Tp> &, const _Up &)', `is_convertible_v<decltype(declval<const _Tp &>() == declval<const _Up &>()), bool>', HELD for `int == nullopt_t' and that generic candidate beat the `nullopt_t' one, whose body then met the same `int == nullopt_t' (stdoptional2: `type(unknown)' in the lowering); refused, a constraint's decltype is the substitution failure C++ has there, and elsewhere the defect is named
    ;   Op == '!', Plain \== none, cpp_builtin_op_words(Op, A, Args, W0) -> ( cpp_src_words(cpp_builtin_op_words(Op, A, Args, W1)) -> W = W1 ; W = W0 ), cpp_refuse_stmt(W)
    ;   E = Plain ).
%% ... and of a compound assignment, whose left operand may be no place
cpp_compound_expr(_, Op, _, A1, B1, E) :- cpp_ics_op(Op, A1, [B1], F, V), V = best(Id), Id \= bi(_), cpp_ics_op_made(V, Op, A1, [B1], F, none, E0), !, cpp_rhs_first(E0, E).   % the function that the set chose first (1.6.296)
cpp_compound_expr(Ctx, Op, A, A1, B1, E) :- cpp_place_checked(( cpp_const_static_write(Ctx, A), cpp_assignable_named(A, A1) ), A1, B1, E2), ( nonvar(E2) -> E = E2 ; cpp_fn_compound(A1, B1), cpp_uneval_compound(Op, A1, B1), ( Op == '+=' -> cpp_ptr_operands('+', A1, B1) ; Op == '-=' -> cpp_ptr_operands('-', A1, B1), cpp_ptr_minus_assign(A1, B1) ; true ), cpp_operator(Op, A1, [B1], assign(Op, A1, B1), E0), ( E0 = assign(Op, _, _) -> cpp_compound_back(Op, A1, B1) ; true ), cpp_rhs_first(E0, E) ).
%% A BINARY OPERATOR OVER TWO WALKED OPERANDS: the function that the set chose first (1.6.296; [over.match.oper]/2), whose operands the built-in one's words are not for: `F::f0 - nullptr' over an `operator-(F, T)' was refused
cpp_bin_expr(Op, A1, B1, E) :- cpp_ics_op(Op, A1, [B1], F, V), V = best(Id), Id \= bi(_), cpp_ics_op_made(V, Op, A1, [B1], F, bin(Op, A1, B1), E0), !, E = E0.
cpp_bin_expr(Op, A1, B1, E) :- cpp_ordering_operand(Op, A1, B1), cpp_set_operands(A1, B1), cpp_null_operands(Op, A1, B1), cpp_ptr_operands(Op, A1, B1), cpp_uneval_operands(Op, A1, B1), ( memberchk(Op, ['+', '-']) -> cpp_inc_use(arithmetic, A1, pointee), cpp_inc_use(arithmetic, B1, pointee) ; true ), cpp_inc_operands(A1, B1), cpp_ptr_composite(Op, A1, B1, A2, B2), cpp_operator(Op, A1, [B1], bin(Op, A2, B2), E).
%% ... what the set chose (cpp_ics_op/5): a member's call through the object, a free function's, the built-in operator over the operands' conversions, or the words of none and of several
cpp_ics_op_made(best(mem(C, D, Id)), Op, A, Args, _, _, E) :- M = operator(Op), cpp_body_ctx(BC), cpp_check_access(BC, C, M), ( C == D -> Hops = [] ; cpp_base_hops(C, D, Hops) ), ( Id = m(Qs, Ps) -> cpp_mangle_q(D, M, Qs, Ps, Name), cpp_use_member(D, Name) ; Id = t(H), cpp_where(member(D, M), cpp_member_held(H, D, Args, Name)) ),
    cpp_cmp_used(Op, A, call(id(Name), [])), cpp_hops(A, Hops, B), cpp_fill_defaults(Name, Args, Args0), cpp_ref_args_of(Name, Args0, Args1), cpp_object_arg(Name, addr(B), Obj), cpp_copies(call(id(Name), [Obj|Args1]), E1), cpp_op_dispatched(A, C, M, Hops, E1, E).
cpp_ics_op_made(best(free(Id)), Op, A, Args, F, _, E) :- cpp_ics_go(best(Id), F, [A|Args], E0), cpp_cmp_used(Op, A, E0), cpp_copies(E0, E).
cpp_ics_op_made(best(bi(_)), '<=>', A, [B], _, _, E) :- !, cpp_ics_scalar(A, A1), cpp_ics_scalar(B, B1), cpp_scalar_ordering(A1, B1, E).
cpp_ics_op_made(best(bi([lr(N0)|Ns])), _, A, Args, _, Plain, E) :- Plain \== none, ( cpp_class_of_type_of(A, _) -> cpp_ics_shown_type(N0, T0), cpp_conv_to(implicit, A, ref([], T0), A1), A1 \== A ; A1 = A ), ( Plain = assign(Op, _, _) -> Ns = [N1], Args = [B], cpp_ics_bi_to(N1, B, B1), E = assign(Op, A1, B1) ; Plain =.. [F, _], E =.. [F, A1] ), !.   % a compound assignment's and a step's
cpp_ics_op_made(best(Id), _, A, Args, _, Plain, E) :- Id = bi(_), Plain \== none, ( cpp_ics_bi_conv(Id, A, Args, Plain, E0) -> E = E0 ; cpp_builtin_via_conv(A, Args, Plain, E0) -> E = E0 ; \+ cpp_class_of_type_of(A, _), \+ ( Args = [B], cpp_class_of_type_of(B, _) ), E = Plain ).
cpp_ics_op_made(best(rw(R, O, F, Id)), Op, A, [B], _, _, E) :- ( R =:= 1 -> X = A, Y = B ; X = B, Y = A ), cpp_ics_op_made(best(Id), O, X, [Y], F, none, E0), ( Op == '<=>' -> cpp_ordering_mirror(A, B, E0, E) ; cpp_ics_rw_made(Op, R, E0, E) ), !.
cpp_ics_op_made(best(rw(_, O, F, Id)), Op, A, [B], _, _, _) :- Op \== '!=', Op \== '==', cpp_ics_op_made(best(Id), O, B, [A], F, none, E0), catch(ccl_type_of(E0, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), ir_type_aka(T, S), cpp_refuse_stmt(binary_operands(int, S)).   % (its value is compared with a zero)
cpp_ics_op_made(tie(Ws), Op, A, Args, F, _, _) :- cpp_ics_op_tied(Op, F, Ws, [A|Args]).
%% ... none: an operator that the language gives every operand, and one whose conversions this set does not ask, keep the older roads
cpp_ics_op_made(none, Op, _, _, _, Plain, Plain) :- ( Plain == none ; memberchk(Op, ['&&', '||', ',']) ), !.   % (the built-in one, or none)
cpp_ics_op_made(none, Op, A, Args, _, Plain, _) :- Plain \== none, \+ memberchk(Op, ['!', '&&', '||', ',', '()']), \+ ( Op == '&', Args == [] ), cpp_ics_args([A|Args], Vs9), findall(U9, ( member(v(U8, _, _, _, _), Vs9), cpp_ics_decay(U8, U7), cpp_ics_bare(U7, U9) ), Us9), ( memberchk(b(_, class(_)), Us9) -> true ; Us9 = [X9, Y9], cpp_ics_odd_pair(X9, Y9) ), !,
    \+ ( cpp_assign_op(Op), \+ ( member(B9, [A|Args]), cpp_class_of_type_of(B9, _) ) ),   % (over enumerations and pointers alone a compound assignment has words of its own)
    cpp_scoped_op_check(Op, A, Args), ( cpp_src_words(cpp_builtin_op_words(Op, A, Args, W)) -> true ; Args = [B], cpp_ics_operand_text(A, TA), cpp_ics_operand_text(B, TB), W = binary_operands(TA, TB) ), cpp_self_cmp_warn(Op, A, Args), cpp_refuse_stmt(W).
cpp_ics_op_made(amb(Id), Op, A, Args, _, _, _) :- cpp_tied_texts([A|Args], Ss), ( Id = mem(_, C, Id1) -> cpp_as_callee(C, cpp_ics_amb_said(member(C, operator(Op), []), Id1, Args, ambiguous_operator(Op, Ss), W)) ; Id = free(Id1) -> cpp_ics_amb_said(fn([operator(Op)]), Id1, [A|Args], ambiguous_operator(Op, Ss), W) ; W = ambiguous_operator(Op, Ss) ), cpp_refuse_prog(W).
%% ... over enumerations alone the built-in one, which the set does not ask where it takes none
cpp_ics_op_made(none, Op, A, Args, _, Plain, Plain) :- Plain \== none, \+ memberchk(Op, ['!', '()']), \+ ( Op == '&', Args == [] ), \+ ( member(X, [A|Args]), cpp_class_of_type_of(X, _) ), cpp_scoped_op_check(Op, A, Args), !.
%% ... an operand that no built-in operator has beside an enumeration: a null pointer, a pointer, one of a scoped enumeration
cpp_ics_operand_text(X, S) :- cpp_ics_arg(X, v(T, _, _, AT, _)), T = b(_, K), ( K = enum(_) ; K = scoped(_) ), !, cpp_top_unqual(AT, AT1), ir_type_aka(AT1, S0), cpp_enum_text(S0, S).
cpp_ics_operand_text(X, S) :- cpp_src_words(cpp_arg_words(X, S)).
cpp_ics_odd_pair(X, Y) :- ( X = b(_, enum(_)), Z = Y ; Y = b(_, enum(_)), Z = X ), ( Z = p(_, _) ; Z = b(_, nullptr) ; Z = b(_, scoped(_)) ; Z = m(_, _, _) ), !.
%% ... a pointer's operator and an arithmetic one whose class operand converts to several types: each operand by the type that the set chose for it
cpp_ics_bi_conv(bi(Ns), A, [B], Plain, E) :- cpp_ics_op_pair(Plain, F, Op, _, _), \+ memberchk(Op, ['&&', '||', ',']), \+ cpp_assign_op(Op), ( cpp_conv_many(A) -> true ; cpp_conv_many(B) ), Ns = [N1, N2], cpp_ics_bi_to(N1, A, A1), cpp_ics_bi_to(N2, B, B1), ( F == index -> E = index(A1, B1) ; E =.. [F, Op, A1, B1] ).
cpp_ics_op_pair(index(A, B), index, '[]', A, B) :- !.
cpp_ics_op_pair(bin(Op, A, B), bin, Op, A, B).
cpp_ics_bi_to(N, X, Y) :- ( cpp_class_of_type_of(X, _) -> cpp_ics_shown_type(N, T), cpp_conv_to(implicit, X, T, Y), Y \== X ; Y = X ).
cpp_ics_scalar(X, Y) :- ( cpp_class_of_type_of(X, _) -> ( cpp_scalar_conv(X, Y) -> true ; cpp_sub_operand(X, Y, _) ) ; Y = X ).
%% ... a rewritten comparison over the function's value ([over.match.oper]/8, /9): `!=' its negation, and a relation with zero in the order that the operands had
cpp_ics_rw_made('==', _, E, E) :- !, cpp_rw_result('==', E).
cpp_ics_rw_made('!=', _, E0, not(E0)) :- !, cpp_rw_result('!=', E0).
cpp_ics_rw_made(Op, R, E0, E) :- ( R =:= 1 -> O = Op ; cpp_cmp_mirror(Op, O) ), ( cpp_class_of_type_of(E0, _) -> cpp_operator(O, E0, [int(0)], bin(O, E0, int(0)), E) ; E = bin(O, E0, int(0)) ).
%% ... A MEMBER OPERATOR OF THE CLASS THAT CONVERTS THE ARITHMETIC OPERAND IS NO BETTER THAN THE BUILT-IN ONE THAT CONVERTS THE OBJECT (1.6.214; [over.match.best]/2,
%% [over.built]): `c + 3' over `C operator+(const C &)', `C(int)' and `operator bool()' is clang++'s `use of overloaded operator '+' is ambiguous'; the member was called
cpp_member_op_beaten(Op, A, [B], Plain, Name) :- nb_getval('$cpp_in_lib', no), Plain \== none, cpp_arith_operand(B), cpp_class_of_type_of(A, C), \+ cpp_lib_class(C), ccl_declared(Name, fn(_, [_, P], _)), cpp_param_t(P, T0), ccl_unref(T0, T1),
    catch(( ccl_type_of(B, TB0), ccl_unref(TB0, TB1), once(ccl_resolve_type(TB1, TB)), ir_unqual(TB, TU), cpp_promoted_arith(TU), once(ccl_resolve_type(T1, TP)), ir_unqual(TP, TQ) ), _, fail), \+ cpp_same_type(TQ, TU), cpp_builtin_via_conv(A, [B], Plain, _),
    ( \+ cpp_arith_conv_result(C, _), catch(cpp_ptr_conv_result(C, _), _, fail) -> TU = base(_, [long]) ; true ), !,   % beside a pointer the built-in one takes a ptrdiff_t, a conversion of its own: `k[1]' over `operator[](unsigned long) const' is the member's
    ccl_type_of(A, TA0), ccl_unref(TA0, TA1), ir_type_aka(TA1, SA), ir_type_aka(TB1, SB), cpp_refuse_stmt(ambiguous_operator(Op, SA, SB)).
cpp_member_op_beaten(_, _, _, _, _).
cpp_promoted_arith(T) :- ccl_is_arith(T), \+ ir_bool_type(T), ( ccl_is_float(T) -> true ; ccl_size_align(T, N, _), N >= 4 ).
%% ... AN OPERATOR THAT SEVERAL BASES DECLARE ([class.member.lookup]/6; 1.6.214): the first base's was called, with no word
cpp_op_lookup_check(Op, C, A, Args) :- nb_getval('$cpp_in_lib', no), atom(C), \+ cpp_lib_class(C), cpp_lookup_set(C, operator(Op), Es0), Es0 = [_, _|_], cpp_lookup_kept(Es0, Es), cpp_ambiguous_word(C, operator(Op), Es, W0), !, W0 =.. [F, _|Rs], atom_concat(operator, Op, S), W =.. [F, S|Rs],
    ( Op \== '()', Args = [B], cpp_src_words(( cpp_arg_words(A, TA), cpp_arg_words(B, TB) )) -> findall(n(in(X, L), ['candidate function']), ( member(e(X, _), Es), '$cpp_cls'(X, cls(_, _, Ms, _, _, _)), member(method(L, _, _, operator(Op), _, _, _), Ms) ), Ns), cpp_refuse_stmt(both(W, with_notes(ambiguous_operator(Op, [TA, TB]), Ns))) ; cpp_refuse_stmt(W) ).
cpp_op_lookup_check(_, _, _, _).
%% A SCOPED ENUMERATION HAS NO BUILT-IN OPERATOR BUT THE COMPARISON OF TWO OF ITS TYPE ([dcl.enum]/10, [conv.prom]/3, [expr.arith.conv]/1; 1.6.214): `-e', `!e', `e + 1',
%% `e == 1', `e & E::b', `p + e' and `a[e]' over an `enum class E' were built on its integer, with no word, in every version
%% ... nor has any enumeration a step ([expr.pre.incr]/1, [expr.post.incr]/1)
cpp_scoped_op_check(Op, A, _) :- memberchk(Op-D, ['++'-increment, '--'-decrement]), nb_getval('$cpp_in_lib', no), cpp_enum_typed(A, S), !, cpp_refuse_stmt(enum_step(D, S)).
cpp_scoped_op_check(Op, A, [B]) :- nb_getval('$cpp_in_lib', no), cpp_conv_enum(A, B, R), !, ( memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '<=>']), R == same -> true ; Op == ',' -> true ; cpp_src_words(( cpp_arg_words(A, TA), cpp_arg_words(B, TB) )), cpp_refuse_stmt(binary_operands(TA, TB)) ).
cpp_scoped_op_check(Op, A, Args) :- nb_getval('$cpp_in_lib', no), ( cpp_scoped_enum_typed(A, _) -> true ; Args = [B0], cpp_scoped_enum_typed(B0, _) ), cpp_scoped_op_word(Op, A, Args, W), !, cpp_refuse_stmt(W).
cpp_scoped_op_check(_, _, _).
cpp_scoped_op_word(Op, A, [], W) :- memberchk(Op, ['-', '+', '~', '!']), !, cpp_scoped_enum_typed(A, S), W = unary_operand(S).
cpp_scoped_op_word('*', A, [], pointer_operand(indirection, S)) :- !, cpp_scoped_enum_typed(A, S).
cpp_scoped_op_word('[]', _, [B], index_operand) :- !, cpp_scoped_enum_typed(B, _).
cpp_scoped_op_word(Op, A, [B], _) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '<=>', ',']), ( Op == ',' -> true ; cpp_scoped_enum_typed(A, S), cpp_scoped_enum_typed(B, S1), ( S == S1 -> true ; cpp_enum_key(A, K), cpp_enum_key(B, K1), K == K1 ) ), !, fail.   % (one by its alias's name and one by its own are of one type)
cpp_scoped_op_word(Op, A, [B], W) :- cpp_src_words(( cpp_arg_words(A, TA), cpp_arg_words(B, TB) )),
    ( cpp_assign_op(Op) -> Xs = [B-A] ; Xs = [A-B, B-A] ), ( nb_current('$cpp_line', L) -> true ; L = 0 ), findall(n(L, ['no implicit conversion for scoped enum; consider casting to underlying type']), ( member(X-Y, Xs), cpp_scoped_enum_typed(X, _), cpp_integral_operand(Y), \+ ( cpp_assign_op(Op), cpp_scoped_enum_typed(Y, _) ) ), Ns),
    ( Ns == [] -> W = binary_operands(TA, TB) ; W = with_notes(binary_operands(TA, TB), Ns) ).
%% ... A CLASS THAT CONVERTS TO A SCOPED ENUMERATION IS COMPARED AS ONE OF ITS TYPE (1.6.290; [over.built]/16): `w == E::B' over `operator E() const', a std::atomic<E> too, was `invalid operands', and
%% `w == 1' was built on the integer
cpp_conv_enum(A, B, R) :- ( cpp_conv_enum_key(A, K) -> true ; cpp_conv_enum_key(B, K) ), ( cpp_conv_side(A, K), cpp_conv_side(B, K) -> R = same ; R = other ).
cpp_conv_side(X, K) :- ( cpp_conv_enum_key(X, K0) -> true ; cpp_scoped_enum_typed(X, _), cpp_enum_key(X, K0) ), K0 == K.
cpp_conv_enum_key(X, K) :- catch(cpp_class_of_type_of(X, C), _, fail), atom(C), catch(cpp_scalar_conv(X, X1), _, fail), cpp_scoped_enum_typed(X1, _), cpp_enum_key(X1, K).
%% an operand of an enumeration type, of any kind, and its type's text; the enumeration's own name
cpp_enum_key(X, K) :- catch(( ccl_type_of(X, T0), ccl_unref(T0, T), once(ccl_resolve_type(T, R)), R = base(_, Ss), member(Y, Ss), compound(Y), ( Y = enum(K, _) ; Y = enum_class(K, _) ) ), _, fail), atom(K), K \== anon, !.
%% ... and an object that `auto' gave the enumeration has its bare name (1.6.214): `auto c = static_cast<Color>(5); c == Color::green' was refused, 'enum Color' beside 'Color'
cpp_enum_text(S0, S) :- ( atom_concat('enum ', S, S0) -> true ; S = S0 ).
cpp_enum_typed(X, S) :- catch(( ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), once(ccl_resolve_type(T, R)), R = base(_, Ss), member(Y, Ss), compound(Y), ( Y = enum(_, _) ; Y = enum_class(_, _) ), ir_unqual(T, T1), ir_type_aka(T1, S0), cpp_enum_text(S0, S) ), _, fail), !.
cpp_integral_operand(X) :- X \== nullptr, ( cpp_enum_typed(X, _) -> true ; catch(( ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), once(ccl_resolve_type(T, R)), ccl_is_integer(R) ), _, fail) ), !.   % whose conversion of the other to an integer clang's note offers
cpp_scoped_enum_typed(X, S) :- X \== nullptr, catch(( ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), once(ccl_resolve_type(T, R)), R = base(_, Ss), ( member(Y, Ss), compound(Y), ( Y = enum_class(_, _) -> true ; Y = enum(N, _), ccl_scoped_enum(N) ) -> true ; fail ), ir_unqual(T, T1), ir_type_aka(T1, S0), cpp_enum_text(S0, S) ), _, fail).
%% A BUILT-IN OPERATOR OVER A PLAIN STRUCT OR UNION IN THE PROGRAM'S OWN CODE IS REFUSED IN CLANG++'S WORDS (1.6.22;
%% [expr.unary.op], [expr.arith.conv]): `-s', `!s' and `s + 1' are `invalid argument type 'S' to unary expression' and
%% `invalid operands to binary expression ('S' and 'int')', `*s' `indirection requires pointer operand ('S' invalid)', as C's
%% lowering words them; they were `no_operator(...)', and `!s' reached LLVM's parser. A class's operand keeps its term, and
%% a library's body its own, which its substitution failures read
%% ... AND OVER A CLASS OF THE PROGRAM'S (1.6.196): `c + b' over a class whose `operator+(int)' takes no B was `not lowered yet: no_operator(+)'
cpp_builtin_op_words(Op, A, Args, W) :- \+ nb_current('$cpp_in_lib', yes), cpp_plain_operand_text(A, TA, RA),
    (   Args == [] -> ( Op == '*' -> W = pointer_operand(indirection, TA) ; memberchk(Op, ['-', '+', '~', '!']) -> W = unary_operand(TA)
                      ; Op == '++' -> W = step_record(add, TA) ; Op == '--' -> W = step_record(sub, TA) )
    ;   memberchk(Op, ['++', '--']), Args = [int(0)] -> ( Op == '++' -> W = step_record(add, TA) ; W = step_record(sub, TA) )   % `++s' over a plain struct (1.6.130) and `k++' over a class (1.6.214): `cannot increment value of type 'S'', which was `no_operator(++)'
    ;   Args = [B], cpp_plain_operand_text(B, TB, RB), ( RA == record ; RB == record ),
        ( RA == record, Op == '=' -> cpp_assign_words(A, B, W) ; RA == record, cpp_assign_op(Op) -> cpp_compound_words(A, Op, B, W) ; Op == '[]' -> cpp_subscript_words(A, B, TA, W)
        ; catch(cpp_op_notes(Op, A, [B], Ns), _, fail), Ns \== [] -> cpp_literal_operands(binary_operands(TA, TB), A, B, W1), cpp_noted(W1, Ns, W)   % ... the free ones, templates among them (1.6.280)
        ; cpp_literal_operands(binary_operands(TA, TB), A, B, W) ) ), !,
    ( Args == [] -> RA == record ; true ).
%% ... AND OVER A CLASS (1.6.214; [over.match.oper]): `c + 1', `-c', `c[1]', `c++' and `c == c' over a class whose operators, the free ones
%% and the built-in ones through its conversions take none are the same words, with a note of each operator of the name that the program
%% declares, where they were `not lowered yet: no_operator(+) (function file)'
cpp_builtin_op_words(Op, A, Args, W) :- \+ nb_current('$cpp_in_lib', yes), ( cpp_class_of_type_of(A, _) -> true ; Args = [B0|_], cpp_class_of_type_of(B0, _) ), \+ ( Op == '!', cpp_truth_converts(A) ), !,
    cpp_src_words(cpp_arg_words(A, TA)), ( \+ memberchk(Op, ['++', '--']), Args \== [], catch(cpp_op_notes(Op, A, Args, Ns), _, fail) -> true ; Ns = [] ),   % clang++ has no note of a unary one
    (   Op == '++' -> W0 = step_record(add, TA) ; Op == '--' -> W0 = step_record(sub, TA)
    ;   Args == [] -> ( Op == '*' -> W0 = pointer_operand(indirection, TA) ; memberchk(Op, ['-', '+', '~', '!']), W0 = unary_operand(TA) )
    ;   Args = [B], cpp_src_words(cpp_arg_words(B, TB)),
        ( cpp_assign_op(Op), cpp_class_of_type_of(A, _) -> W0 = no_viable_assign(Op) ; Op == '[]' -> ( Ns == [] -> cpp_subscript_words(A, B, TA, W0) ; W0 = no_viable_subscript(TA) ) ; W0 = binary_operands(TA, TB) ) ),
    cpp_noted(W0, Ns, W).
%% ... clang++'s word of an object compared with itself comes before the error (1.6.214)
cpp_self_cmp_warn(Op, A, [B]) :- nb_getval('$cpp_in_lib', no), memberchk(Op-R, ['<=>'-'''std::strong_ordering::equal''', '=='-true, '<='-true, '>='-true, '!='-false, '<'-false, '>'-false]), A = id(_), A == B, !, cpp_warn(self_cmp(R)).
cpp_self_cmp_warn(_, _, _).
%% ... a class whose value a condition takes: by its conversion to bool or to another scalar, or by a conversion that is not judged here
cpp_truth_converts(E) :- cpp_class_of_type_of(E, C), ( cpp_closure_class(C) ; cpp_converts_out(C) ), !.
%% ... the operators of the name, the class's and the program's free ones, none of which takes the operands
%% ... IN CLANG'S ORDER, THE TEMPLATES AMONG THEM (1.6.280; clang's CompareOverloadCandidatesForDisplay): those that an argument misfits, the templates that deduce nothing by the
%% rank of their failure, then those of another count by the distance. Of a binary operator clang holds each candidate to the count of the two operands, so that a member's, of one
%% parameter, is of the last group whatever its reason is, in the order in which the candidates were found: the free ones, the members, the free templates, the members' templates.
%% A template of the name was no note, and `v[3]' over a template alone was `type 'V' does not provide a subscript operator'
%% ... AND FROM C++20 ON THE REWRITTEN ONES ([over.match.oper]/3.4): a `==' and a `<=>' with the operands in the other order, `candidate function (with reversed parameter order)',
%% and of `!=' and of an ordering the `==' and the `<=>' that they are rewritten to. A reversed member's words are clang's own, whose first operand is the `object argument'
cpp_op_notes(Op, A, Args, Ns) :- nb_getval('$cpp_in_lib', no), length(Args, NA), ( memberchk(Op, ['()', '[]']) -> Bi = no, N1 = NA ; Bi = yes, N1 is NA + 1 ), cpp_op_sources(Op, A, Args, Ss),
    findall(KN, ( nth1(J, Ss, S), cpp_op_member_note(S, Bi, N1, J, KN) ), KN1),
    findall(I-f(O, L, R, Ps, V, Ky), ( Bi == yes, nth1(J, Ss, s(O, _, _, R)), findall(x(L9, P9, V9, Y9), cpp_op_free_fn(O, [A|Args], L9, P9, V9, Y9), X9), nth1(I9, X9, x(L, Ps0, V, Ky)), I is I9 * 10 + J, ( R == yes -> cpp_rev_target(O, free, Ps0, none), reverse(Ps0, Ps) ; Ps = Ps0 ) ), Fs),   % (of one line in the order that they stand there, the reversed one after its own)
    findall(K-N, ( member(I-f(O, L, R, Ps, V, F-Kp), Fs), cpp_op_wording(R, Wd0), cpp_op_implicit_word(O, _, L, Wd0, Wd), cpp_cand_verdict(cand(fn(operator(O), L), Wd, Ps, V, fn), 1, call, none, [A|Args], k(KA, KB, KC, _), n(P, [W1, W2, T0])), cpp_rc_in_ns(F, Kp, T0, T1), N = n(P, [W1, W2, T1]), ( KA == 4 -> K0 = c(KB, KC) ; K0 = b(KB, KC) ), cpp_op_key(Bi, 0, K0, Ps, L, I, K) ), KN2),
    findall(I-t(O, L, TPs, Ps, V, As), ( Bi == yes, nth1(J, Ss, s(O, X, Ys, R)), findall(x(T9, L9, P9, V9), cpp_op_free_tmpl(O, [X|Ys], T9, L9, P9, V9), X9), nth1(I9, X9, x(TPs, L, Ps, V)), I is I9 * 10 + J, ( R == yes -> cpp_rev_target(O, free, Ps, TPs) ; true ), As = [X|Ys] ), Ts),
    findall(K-n(fn(operator(O), L), T), ( member(I-t(O, L, TPs, Ps, V, As), Ts), cpp_op_tmpl_why(TPs, Ps, V, As, N1, none, K0, T), cpp_op_key(Bi, 2, K0, Ps, L, I, K) ), KN3),
    append([KN1, KN2, KN3], KNs), msort(KNs, So), findall(N, member(_-N, So), Ns).
%% ... the free functions that the lookup finds there: of a namespace around or of an operand's, no hidden friend of another class (1.6.280)
cpp_op_free_fn(O, As, L, Ps, V, F-K) :- cpp_free_operator(O, As, F), cpp_fn_cand(operator(O), L, Ps, V), ( catch(cpp_params_key(Ps, K0), _, fail) -> K = K0 ; K = none ), \+ cpp_op_unseen(O, F, K, Ps), \+ cpp_friend_elsewhere(operator(O), L, Ps, As), cpp_op_found(O, F, K, L, As).
%% ... ([over.match.oper]/3.2): one of the nearest namespace around that declares the operator, of a namespace that a using-directive names, or of an operand's class's; and a friend that its
%% class alone declares where an operand is of that class
cpp_op_found(Op, F, K, L, As) :- ( catch('$cpp_op_ns'(F, K, FP), _, fail) -> cpp_op_ns_found(F, FP, As) ; member(A, As), cpp_adl_arg_class(A, C), catch('$cpp_friend_inst'(C, Fs), _, fail), member(function(L, _, _, operator(Op), _, _, _), Fs) ), !.
cpp_op_tmpl_found(Op, F, L, Ps, As) :- \+ ( \+ ( nb_current('$cpp_making', Mk), Mk \== [] ), catch('$cpp_op_ns'(tmpl(F), L-Ps, _), _, fail), \+ cpp_op_tmpl_seen(F, L, Ps) ),
    (   findall(C, ( catch('$cpp_friend_inst'(C, Fs), _, fail), member(T9, Fs), ( T9 = template(_, _, I) -> cpp_fn_item(I, function(L, _, _, operator(Op), _, _, _)) ; T9 = function(L, _, _, operator(Op), Ps9, _, _), cpp_auto_params(Ps9, 0, _, [_|_]) ) ), Cs), Cs \== [] -> member(A, As), cpp_adl_arg_class(A, C1), memberchk(C1, Cs)
    ;   catch('$cpp_op_ns'(tmpl(F), L-Ps, FP), _, fail) -> cpp_op_ns_found(F, FP, As) ; true ), !.
%% ... its own line walked, or one of the same parameters, the prototype of a definition further down (1.6.296)
cpp_op_tmpl_seen(_, L, _) :- cpp_decl_seen(d(tmpl(L), _, _, _, _)), !.
cpp_op_tmpl_seen(F, L, Ps) :- catch('$cpp_op_ns'(tmpl(F), L2-Ps2, _), _, fail), L2 \== L, length(Ps, N), length(Ps2, N), \+ ( nth1(I, Ps, P), nth1(I, Ps2, P2), cpp_param_type_of(P, T), cpp_param_type_of(P2, T2), T \== T2 ), cpp_decl_seen(d(tmpl(L2), _, _, _, _)), !.
cpp_op_ns_found(F, FP, As) :- cpp_place_ns(Cur),
    (   ( Cur == unknown ; nb_current('$ccl_op_using', yes) ) -> true
    ;   nb_current('$cpp_usings', Us0), findall(Sg0, ( member(op(Op0, Sg0), Us0), member(N0, [1, 2]), length(Qs0, N0), cpp_free_operator(Op0, Qs0, F) ), Sgs), Sgs = [_|_] -> ( cpp_op_plain_path(FP, FQ9), member(Sg9, Sgs), ( Sg9 == [] -> FQ9 == [] ; append(_, Sg9, FQ9) ) -> true ; cpp_op_adl_ns(FP, As) )
    ;   append(FP, X, Cur), cpp_op_twin(F, F2), \+ ( member(G, [F, tmpl(F), F2, tmpl(F2)]), catch('$cpp_op_ns'(G, _, GP), _, fail), append(GP, Y, Cur), length(X, N), length(Y, M), M < N ) -> true
    ;   nb_current('$cpp_usings', Us), cpp_op_plain_path(FP, FQ0), member(ns(Sg), Us), append(_, Sg, FQ0) -> true
    ;   cpp_op_adl_ns(FP, As) ), !.
cpp_op_adl_ns(FP, As) :- cpp_op_plain_path(FP, FQ), member(A, As), cpp_adl_arg_class(A, C), ( cpp_own_class_path(C, CP) -> cpp_op_plain_path(CP, FQ) ; FQ == [] ), !.
cpp_op_plain_path(P, Q) :- ( cpp_ns_canon(P, Q0) -> Q = Q0 ; Q = P ).
%% ... the same operator of the other count, which hides an outer one too: the lookup asks the name ([basic.lookup.unqual]/1)
cpp_op_twin(F, G) :- ( atom(F), atom_concat(P, '2', F) -> atom_concat(P, '1', G) ; atom(F), atom_concat(P, '1', F) -> atom_concat(P, '2', G) ; G = F ).
%% THE NAMESPACES AROUND THE PLACE THAT IS WALKED (1.6.296): the item's, and in the making of a template's instance those of the template itself ([temp.res]/9), whose body sees
%% them wherever the instance is asked; `unknown' where the instance's function does not tell them
cpp_place_ns(P) :- ( nb_current('$cpp_making', [_|_]), cpp_fsig_now(S), S = fsig(Kd, C, N, _, _, _, _, _), cpp_place_sig(Kd, C, N, P0) -> P = P0 ; nb_current('$cpp_ns_at', C0), cpp_ns_named_path(C0, P1) -> P = P1 ; P = [] ).
cpp_place_sig(_, C, _, P) :- atom(C), C \== none, !, \+ cpp_ics_closure(C), \+ sub_atom(C, _, _, _, '.local_'), ( cpp_own_class_path(C, P0) -> P = P0 ; P = unknown ).
cpp_place_sig(_, _, N, P) :- ( atom(N), catch('$cpp_tmpl'(N, _, _), _, fail), \+ catch(cpp_lib_origin(N, yes), _, fail) -> ( catch('$cpp_type_ns'(N, P0), _, fail) -> P = P0 ; P = [] ) ; P = unknown ).
%% ... what the candidates are looked for with: an operator, its object, its other operands and whether that is the reversed order
cpp_op_sources(Op, A, [B], [s(Op, A, [B], no)|Ss]) :- ccl_std_at_least(20), cpp_op_extra(Op, Xs), !, findall(s(O, X, [Y], R), ( member(O-R, Xs), ( R == yes -> X = B, Y = A ; X = A, Y = B ) ), Ss).
cpp_op_sources(Op, A, Args, [s(Op, A, Args, no)]).
cpp_op_extra('==', ['=='-yes]).
cpp_op_extra('!=', ['=='-no, '=='-yes]).
cpp_op_extra('<=>', ['<=>'-yes]).
cpp_op_extra(Op, ['<=>'-no, '<=>'-yes]) :- memberchk(Op, ['<', '>', '<=', '>=']).
cpp_op_wording(no, 'candidate function').
cpp_op_wording(yes, 'candidate function (with reversed parameter order)').
%% ... each of the class's own, the count's reason before the object's; the implicit ones after those written; J the source's place
cpp_op_member_note(s(Op, A, Args, R), Bi, N1, J, KN) :- ( cpp_class_of_type_of(A, C1) -> true ; Op == '=', cpp_arg_type(A, AT0), ccl_unref(AT0, AT), cpp_rec_tag(AT, C1) ), (   % (a plain struct has its implicit assignments)
     cpp_op_class(C1, Op, C) -> true ; C = C1 ), atom(C), \+ cpp_lib_class(C), length(Args, NA), cpp_op_wording(R, Wd0),
    ( catch(cpp_obj_cat(A, OCat), _, fail) -> true ; OCat = none ), ( catch(cpp_obj_const(A, const), _, fail) -> cpp_src_words(cpp_arg_words(A, AS0)), ( sub_atom(AS0, 0, _, _, 'const ') -> AS = AS0 ; atom_concat('const ', AS0, AS) ) ; AS = none ),
    (   findall(cand(in(C, L), Wd1, Ps, V, fn)-Qs, ( cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, Qs, _, operator(Op), Ps, V0, _), Ms), integer(L), L > 0, ( V0 == true -> V = true ; V = false ), ( R == yes -> cpp_rev_target(Op, in(C1), Ps, none) ; true ), cpp_op_implicit_word(Op, C, L, Wd0, Wd1) ), Cs1), cpp_op_implicit(Op, A, Cs2), append(Cs1, Cs2, Cs),
        nth1(I0, Cs, Cd-Qs), Cd = cand(P, Wd, Ps, V, _), ( P = in(_, L) -> true ; L = 1000000 ), I is J * 1000 + I0,
        (   cpp_this_unfit(A, OCat, AS, Qs, Un), \+ cpp_rc_why_count(Ps, V, Args, NA, _, _), \+ ( R == yes, cpp_cand_verdict(Cd, 1, call, C, Args, _, _) ) -> K0 = b(10, 0), ( Un == const -> cpp_op_this_words(R, C1, C, AS, T) ; atomic_list_concat([' not viable: expects an ', Un, ' for object argument'], T) ), N = n(P, [Wd, T])
        ;   cpp_cand_verdict(Cd, 1, call, C, Args, k(KA, KB, KC, _), N0), ( KA == 4 -> K0 = c(KB, KC), cpp_required(Ps, Min), length(Ps, Max), cpp_cand_count(Ps, Min, Max, V, N1, T), N = n(P, [Wd, ' not viable: ', T]) ; K0 = b(KB, KC), ( R == yes, N0 = n(P, [W1, W2, T0]) -> cpp_op_rev_text(T0, T), N = n(P, [W1, W2, T]) ; memberchk(explicit_this(_, _), Qs), N0 = n(P, [W1, W2, T0]) -> cpp_ord_next(T0, T), N = n(P, [W1, W2, T]) ; N = N0 ) ) ),
        cpp_op_key(Bi, 1, K0, Ps, L, I, K)
    ;   findall(t(L, Qs, TPs, Ps, V), ( catch('$cpp_mt'(C, operator(Op), TPs, method(L, Qs, _, _, Ps, V, _)), _, fail), integer(L), ( R == yes -> cpp_rev_target(Op, in(C1), Ps, TPs) ; true ) ), Ts), nth1(I0, Ts, t(L, Qs, TPs, Ps8, V)), I is J * 1000 + I0, ( memberchk(explicit_this(XN, XT), Qs) -> Ps = [param(XT, XN)|Ps8], Args9 = [A|Args], N19 is N1 + 1 ; Ps = Ps8, Args9 = Args, N19 = N1 ),
        ( AS \== none, \+ memberchk(const, Qs), \+ memberchk(explicit_this(_, _), Qs) -> cpp_op_this_words(R, C1, C, AS, T0) ; T0 = none ), cpp_op_tmpl_why(TPs, Ps, V, Args9, N19, T0, K0, T9), ( N19 \== N1 -> cpp_obj_text(T9, T) ; T = T9 ), P = in(C, L), N = n(P, T), cpp_op_key(Bi, 3, K0, Ps, L, I, K) ),
    KN = K-N.
%% ... the `==' that a defaulted `<=>' brings, by clang's own words (1.6.281)
cpp_op_implicit_word('==', C, L, _, 'candidate function (the implicit ''operator=='' for this ''operator<=>)''') :- catch('$cpp_cmpdef'(C, '==', L, _, _, implicit), _, fail), !.
cpp_op_implicit_word(_, _, _, W, W).
%% ... and the first one the object's: `for object argument', `'this' argument has type 'const V', but method is not marked const'
cpp_obj_text([H0|T0], [H|T]) :- !, cpp_obj_text(H0, H), cpp_obj_text(T0, T).
cpp_obj_text(T0, T) :- atom(T0), sub_atom(T0, B, _, A, ' for 1st argument'), !, sub_atom(T0, 0, B, _, H), sub_atom(T0, _, A, 0, E), atomic_list_concat([H, ' for object argument', E], T).
cpp_obj_text(T0, T) :- atom(T0), sub_atom(T0, B, _, _, '1st argument ('), sub_atom(T0, B, _, 0, X), atom_concat('1st argument (', T1, X), atom_concat(S, ') would lose const qualifier', T1), !, sub_atom(T0, 0, B, _, H), atomic_list_concat([H, '\'this\' argument has type ', S, ', but method is not marked const'], T).
cpp_obj_text(T, T).
%% ... an argument after an explicit object parameter is the next one (1.6.281; clang counts the object): `for 2nd argument' of `f(this V &, int *)'
cpp_ord_next(T0, T) :- member(A-B, ['1st'-'2nd', '2nd'-'3rd', '3rd'-'4th', '4th'-'5th', '5th'-'6th']), atomic_list_concat([A, ' argument'], X), sub_atom(T0, P, _, Q, X), !, sub_atom(T0, 0, P, _, H), sub_atom(T0, _, Q, 0, E), atomic_list_concat([H, B, ' argument', E], T).
cpp_ord_next(T, T).
%% ... what the object of an operator should be for a member, by its qualifiers or by its explicit object parameter (1.6.281)
cpp_this_unfit(A, _, _, Qs, U) :- memberchk(explicit_this(_, T), Qs), !, cpp_xobj_misfit(T, A, U, _).
cpp_this_unfit(_, _, AS, Qs, U) :- AS \== none, \+ memberchk(const, Qs), \+ memberchk(static, Qs), !, U = const.
cpp_this_unfit(_, Cat, _, Qs, U) :- cpp_with_obj_cat(Cat, cpp_this_misfit(Qs, U)).
%% ... of a reversed member the operand that it takes is clang's object argument
cpp_op_rev_text(T0, T) :- atom_concat('1st argument (', T1, T0), atom_concat(S, ') would lose const qualifier', T1), !, atomic_list_concat(['''this'' argument has type ', S, ', but method is not marked const'], T).
cpp_op_rev_text(T0, T) :- sub_atom(T0, B, _, A, ' for 1st argument'), !, sub_atom(T0, 0, B, _, H), sub_atom(T0, _, A, 0, E), atomic_list_concat([H, ' for object argument', E], T).
cpp_op_rev_text(T, T).
%% ... WHICH FUNCTIONS HAVE A REVERSED CANDIDATE: a `<=>', and a `==' that no matching `!=' takes away; none of two parameters of one type, whose reversed one is no better
cpp_rev_target(Op, W, Ps, TPs) :- \+ ( Ps = [P1, P2], cpp_param_type_of(P1, T1), cpp_param_type_of(P2, T2), T1 == T2 ), ( Op == '==' -> \+ cpp_rev_ne(W, Ps, TPs) ; true ).
%% ... a candidate's place among the notes: by its reason, b(Fix, Wins) an argument's misfit, d(Rank) a deduction's failure and c(Distance, More) the count's, and of a binary
%% operator's members the count alone
cpp_op_key(yes, G, _, Ps, _, I, k(3, D, G, I, 0)) :- memberchk(G, [1, 3]), !, length(Ps, K), D is abs(2 - K).
cpp_op_key(yes, G, c(D, _), _, _, I, k(3, D, G, I, 0)) :- !.
cpp_op_key(_, G, c(D, S), _, _, I, k(3, D, S, G, I)) :- !.
cpp_op_key(_, _, d(R), _, L, I, k(2, R, L, I, 0)) :- !.
cpp_op_key(_, _, b(F, W), _, L, I, k(1, F, W, L, I)).
%% ... the object that a member that is not const takes not, by its own class or by a base's
cpp_op_this_words(no, C, C, AS, T) :- !, atomic_list_concat([' not viable: ''this'' argument has type ''', AS, ''', but method is not marked const'], T).
cpp_op_this_words(yes, C, C, AS, T) :- !, atomic_list_concat([' not viable: 1st argument (''', AS, ''') would lose const qualifier'], T).
cpp_op_this_words(R, _, C, AS, T) :- ir_type_aka(base([], [typedef(C)]), CS), ( R == no -> W = object ; W = '1st' ), atomic_list_concat([' not viable: no known conversion from ''', AS, ''' to ''', CS, ''' for ', W, ' argument'], T).
%% ... a template's reason, This the words of an object that it takes not once its arguments are deduced
cpp_op_tmpl_why(TPs, Ps, V, As, N1, This, K, T) :- length(As, N), ( once(cpp_rc_tmpl_why(TPs, Ps, V, As, N, S, T0)) -> true ; This \== none, S = none ),
    (   S = k(0, 5, R) -> K = d(R), T = [T0]
    ;   S = k(1, D, O) -> K = c(D, O), ( N1 =\= N, cpp_rc_why_count(Ps, V, As, N1, _, T1) -> T = ['candidate function template not viable: ', T1] ; T = [T0] )
    ;   This \== none -> K = b(10, 0), T = ['candidate function template', This]
    ;   S = k(0, F0, W), ( F0 =:= 0 -> F = 1 ; F = 9 ), K = b(F, W), T = [T0] ).
%% ... the free operator templates of the name that the program declares, a unary one's too, whose count clang says
cpp_op_free_tmpl(Op, Os, TPs, L, Ps, V) :- ( Qs = Os ; Os = [O, _], Qs = [O] ), cpp_free_operator(Op, Qs, F), catch('$cpp_tmpl'(F, TPs, I), _, fail), cpp_fn_item(I, function(L, _, _, _, Ps, V, _)), integer(L), L > 0, cpp_op_tmpl_found(Op, F, L, Ps, Os).
%% ... the class that declares the operator, the object's own or the first base of it that has the name
cpp_op_class(C, Op, C) :- ( once(cpp_class_method(C, operator(Op), _, _, _, _)) ; catch('$cpp_mt'(C, operator(Op), _, _), _, fail) ), !.
cpp_op_class(C, Op, D) :- Op \== '=', catch(cpp_base_scope(C, B), _, fail), cpp_op_class(B, Op, D).
%% ... the implicit assignment operators, the copy's and the move's, of a class that declares none that takes them away
cpp_op_implicit('=', A, Cs) :- !, ccl_type_of(A, T0), ccl_unref(T0, T1), cpp_rec_tag(T1, C), atom(C), \+ cpp_lib_class(C), T = base([], [typedef(C)]), Pl = class(C),
    ( catch(cpp_sdecl(C, copy_assign, _), _, fail) -> C1 = [] ; C1 = [cand(Pl, 'candidate function (the implicit copy assignment operator)', [param(ref([], base([const], [typedef(C)])), none)], false, fn)-[]] ),
    ( member(X, [copy_ctor, move_ctor, copy_assign, move_assign, dtor]), catch(cpp_sdecl(C, X, _), _, fail) -> C2 = [] ; C2 = [cand(Pl, 'candidate function (the implicit move assignment operator)', [param(rref([], T), none)], false, fn)-[]] ), append(C1, C2, Cs).
cpp_op_implicit(_, _, []).
%% ... an assignment's words with a note an operator= of the class, the implicit ones where it writes none (1.6.214; [class.copy.assign]/2, /4)
%% ... a converted value assigned by the class's own memberwise assignment where a part has one (1.6.296; [class.copy.assign]/12): `b = 6;' over `B(int)' of a class whose member writes an operator= copied the temporary's bytes, in every version
cpp_assign_made_value(C, A, B, E) :- nb_getval('$cpp_in_lib', no), ( cpp_dtor(C, _) ; cpp_dynamic_class(C) ; cpp_assigns_parts(C) ), cpp_implicit_assign(C, B, Name), Name \== none, !, cpp_object_arg(Name, addr(A), Obj), cpp_ref_args_of(Name, [B], [B2]), cpp_assign_called(call(id(Name), [Obj, B2]), B2, E1), cpp_rhs_first(E1, E).
cpp_assign_made_value(_, A, B, assign('=', A, B)).
%% THE CLASS'S operator= FOR A VALUE, THE IMPLICIT ONES BESIDE THE WRITTEN ([over.match.oper], [over.ics.rank]/3; 1.6.284): one that converts the value to another class by a constructor, where a constructor of the class
%% itself takes it too, is ambiguous with the implicit copy and move assignments: `x = "m"' over `U &operator=(S)' and `U(const char *)' called the first with no word
cpp_assign_method(C, A, B, Name, Hops) :- cpp_ics_assign(C, A, B, V), !, cpp_ics_assign_made(V, C, A, B, Name), Hops = [].   % by the implicit conversion sequences (1.6.296)
cpp_assign_method(C, A, B, Name, Hops) :- ( nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C) -> cpp_with_obj_expr(A, cpp_method(C, operator('='), [B], Name, Hops)), cpp_assign_ambig(C, A, B, Name) ; cpp_method(C, operator('='), [B], Name, Hops) ).
cpp_assign_ambig(C, A, B, Name) :- B \= init(_), \+ catch(cpp_sdecl(C, copy_assign, _), _, fail), ( cpp_class_of_type_of(B, D) -> D \== C, \+ cpp_derives(D, C) ; D = none ), cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(L, Qs, _, operator('='), [P], _, _), Ms), cpp_mangle_q(C, operator('='), Qs, [P], Name),
    cpp_param_type_of(P, PT0), catch(cpp_in_class(C, cpp_type(PT0, PT1)), _, fail), ccl_unref(PT1, PT), cpp_class_of_type(PT, PC), PC \== C, D \== PC, \+ ( atom(D), D \== none, cpp_derives(D, PC) ), catch(cpp_converting_ctor(C, B), _, fail), \+ cpp_ctor_none(copy, C, [B]), !,
    cpp_src_words(( cpp_arg_words(A, TA), cpp_arg_words(B, TB) )), ( member(X, [copy_ctor, move_ctor, move_assign, dtor]), catch(cpp_sdecl(C, X, _), _, fail) -> N2 = [] ; N2 = [n(class(C), ['candidate function (the implicit move assignment operator)'])] ),
    append([n(class(C), ['candidate function (the implicit copy assignment operator)'])|N2], [n(in(C, L), ['candidate function'])], Ns), cpp_refuse_stmt(with_notes(ambiguous_operator('=', [TA, TB]), Ns)).
cpp_assign_ambig(_, _, _, _).
%% ... the function that the set chose, or the words of none and of several; the implicit ones are the memberwise copy's road, which the failure leaves to it
cpp_ics_assign_made(best(m(Qs, Ps)), C, _, _, Name) :- cpp_mangle_q(C, operator('='), Qs, Ps, Name), cpp_use_member(C, Name).
cpp_ics_assign_made(best(t(H)), C, _, B, Name) :- cpp_where(member(C, operator('=')), cpp_member_held(H, C, [B], Name)).
cpp_ics_assign_made(best(imp(gone)), C, _, _, _) :- cpp_gone_note(implicit_assign, assign, C, C), cpp_refuse_stmt(deleted_call(implicit_assign, C, none)).   % (the implicit copy assignment, deleted)
cpp_ics_assign_made(none, _, A, B, _) :- cpp_src_words(cpp_assign_words(A, B, W)), cpp_refuse_stmt(W).
cpp_ics_assign_made(tie(Ws), C, A, B, _) :- findall(w(mem(C, C, Id), Ss, K), member(w(Id, Ss, K), Ws), Ws1), cpp_ics_op_tied('=', none, Ws1, [A, B]).
cpp_ics_assign_made(amb(_), _, A, B, _) :- cpp_tied_texts([A, B], Ss), cpp_refuse_prog(ambiguous_operator('=', Ss)).
cpp_assign_words(A, B, W) :- cpp_class_of_type_of(A, C), once(catch('$cpp_mt'(C, operator('='), _, _), _, fail)), catch(cpp_op_notes('=', A, [B], Ns), _, fail), Ns \== [], !, W = with_notes(no_viable_assign, Ns).   % ... its member templates among them (1.6.280)
cpp_assign_words(A, B, W) :- catch(( ccl_type_of(A, T0), ccl_unref(T0, T1), cpp_rec_tag(T1, C), cpp_assign_notes(C, B, Ns) ), _, fail), Ns \== [], !, W = with_notes(no_viable_assign, Ns).
cpp_assign_words(_, _, no_viable_assign('=')).
cpp_compound_words(A, Op, B, W) :- ( cpp_opeq_notes(A, Op, B, Ns) -> cpp_noted(no_viable_assign(Op), Ns, W) ; W = no_viable_assign(Op) ).
%% ... the notes of a class's own operator that does not take the operand
cpp_opeq_notes(A, Op, B, Ns) :- catch(( ccl_type_of(A, T0), ccl_unref(T0, T1), cpp_rec_tag(T1, C), \+ cpp_lib_class(C), cpp_class_method(C, operator(Op), _, _, _, _), cpp_member_notes(C, operator(Op), [B], Ns) ), _, fail), !.
cpp_assign_notes(C, B, Ns) :- \+ cpp_lib_class(C), ( catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail) -> true ; Ms = [] ), \+ ( member(M, Ms), nonvar(M), M = template(_, _, method(_, _, _, operator('='), _, _, _)) ),
    cpp_arg_type(B, BT0), BT0 \== unknown, ccl_unref(BT0, BT), ( cpp_string_literal(B, BT1) -> true ; BT1 = BT ), ir_type_aka(BT1, S), ir_assign_notes(B, BT, S, base([], [typedef(C)]), Ns).
%% ... an assignment's value that is no object of the class, of one derived from it nor of a class with a conversion function (1.6.214)
cpp_assign_apart(C, B) :- cpp_arg_type(B, BT), BT \== unknown, \+ ( cpp_class_of_type_of(B, D), ( D == C ; cpp_derives(D, C) ; cpp_converts_out(D) ) ), \+ B = init(_), \+ catch(cpp_converting_ctor(C, B), _, fail).
%% ... A SUBSCRIPT'S IS ITS LEFT OPERAND'S (1.6.26): `type 'S' does not provide a subscript operator', and over a pointer or an
%% array `no viable overloaded operator[] for type 'int *''; they were named as a binary operator's operands, `invalid
%% operands to binary expression ('set_int' and 'int')', which 1.6.25's net found in the ccllib gate
cpp_subscript_words(A, B, TA, W) :- ( catch(ccl_type_of(A, T), _, fail), ccl_is_pointer(T) -> W = no_viable_subscript(TA) ; cpp_opeq_notes(A, '[]', B, Ns) -> cpp_noted(no_viable_subscript(TA), Ns, W) ; W = no_subscript(TA) ).
%% ... A POINTER'S OR AN ARRAY'S WITH A CLASS'S VALUE THAT NOTHING CONVERTS TO AN INTEGER IN THE BRACKETS (1.6.214; [over.built]/12): `a[s]' over a class of constructors
%% alone, or of an `explicit operator int()', was `not lowered yet: no_operator([])'
cpp_index_no_int(A, I, no_viable_subscript(TA)) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(I, C), \+ cpp_lib_class(C), \+ cpp_conv_any(C, scalar), catch(ccl_type_of(A, T0), _, fail), T0 \== unknown, ccl_unref(T0, T1), \+ cpp_class_of_type(T1, _),
    catch(ccl_resolve_type(T1, R), _, fail), ( R = ptr(_, P) -> T = T1 ; R = arr(_, P), T = ptr([], P) ), nonvar(P), catch(ir_type_aka(T, TA), _, fail), !.
%% ... an assignment's over a class is its operator='s, clang++'s `no viable overloaded '+='' (1.6.24: it was named as a
%% binary operator's operands, `invalid operands to binary expression ('W' and 'int')')
cpp_assign_op(Op) :- memberchk(Op, ['=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=', '<<=', '>>=']).
%% ... AND OVER A CLASS OF THE PROGRAM'S (1.6.214): `-k', `~k', `*k', `k++' and `k + 1' that no operator of the class, no free one and no conversion takes were
%% `not lowered yet: no_operator(-)', and `!k' built
cpp_plain_operand_text(X, Text, K) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), \+ catch(cpp_class_of_type(T, _), _, fail),
    catch(ccl_resolve_type(T, R), _, fail), ( R = base(_, [S]), compound(S), ( S = struct(_, _) ; S = union(_, _) ) -> K = record ; K = scalar ),
    ( cpp_src_asked(X, T1), catch(ir_type_aka(T1, Text), _, fail), atom(Text) -> true ; K == record, ( \+ cpp_type_const(T), catch(cpp_obj_const(X, const), _, fail) -> catch(ccl_add_quals([const], T, T2), _, fail) ; T2 = T ), catch(ir_type_aka(T2, Text), _, fail), atom(Text) -> true ; K == scalar, catch(ir_type_aka(T, Text), _, fail), atom(Text) -> true ; catch(ir_type_text(T, Text), _, fail) ).   % ... a record's with its typedef's `(aka 'struct pt')' (1.6.196)
%% A VALUE'S TYPE AS ITS DECLARATION WRITES IT, FOR THE WORDS ALONE (1.6.214): a member function's result and a data member's type by the
%% class's own typedef, `'value_type *' (aka 'long *')' of `v.data()', `'pointer' (aka 'long *')' of `q.get()' and `'size_type' (aka
%% 'unsigned long')' of `v.size()', and a nested class as the member writes it, `'In'', where the words had the type that the desugaring
%% resolved, `'long *'' and `'S::In''. The class's record keeps each member as the text wrote it; the name found is a typedef of the
%% words alone, a block's typedef's kind (ck_blktd_name/2). A program that no word is said of asks none of it
cpp_src_type(E, base([], [typedef(K)])) :- compound(E), ccl_lang(cpp), nb_current('$cpp_in_lib', no), catch(ir_src_sized(E, K), _, fail), !.   % a size's and a distance's own names (1.6.214, ir_src_sized/2)
cpp_src_type(E, T) :- compound(E), ccl_lang(cpp), nb_current('$cpp_in_lib', no), catch(cpp_src_raw(E, C, R), _, fail), cpp_src_walk(R, C, T1, Ns), Ns \== [],
    catch(( ccl_type_of(E, ET0), ET0 \== unknown, ccl_unref(ET0, ET), ccl_type_canon(ET, K1), ccl_type_canon(T1, K2) ), _, fail), K1 == K2,
    ( cpp_record_type(ET), \+ cpp_type_const(T1), catch(cpp_obj_const(E, const), _, fail) -> catch(ccl_add_quals([const], T1, T), _, fail) ; T = T1 ), !.
%% ... asked where a word is said, never of an operand that is right: the words are made a second time under the mark
cpp_src_words(G) :- ( nb_current('$cpp_src_on', yes) -> call(G) ; nb_setval('$cpp_src_on', yes), ( catch(G, X, ( nb_setval('$cpp_src_on', no), throw(X) )) -> nb_setval('$cpp_src_on', no) ; nb_setval('$cpp_src_on', no), fail ) ).
cpp_src_asked(E, T) :- nb_current('$cpp_src_on', yes), ( catch(ir_sugar(E, T0), _, fail) -> T = T0 ; cpp_src_type(E, T) ).
%% ... the type of an expression as written, and the class in whose words it stands
cpp_src_raw(call(id(N), _), C, R) :- atom(N), ( F = N ; catch('$cpp_ita'(F, _, N), _, fail) ), catch('$cpp_src_var'(fn(F), _, C, R0), _, fail), cpp_src_unref(R0, R).   % the program's function, whose result names a class's typedef, `S::pointer f()'
cpp_src_raw(call(id(N), As), C, R) :- !, atom(N), cpp_src_class(N, As, C), cpp_class(C, cls(_, _, Ms, _, _, _)),
    member(method(_, Qs, R0, M, Ps, _, _), Ms), cpp_src_named_in(M, N), catch(cpp_mangle_q(C, M, Qs, Ps, N1), _, fail), N1 == N, !, cpp_src_unref(R0, R).
cpp_src_raw(member(X, F), C, R) :- !, atom(F), ccl_type_of(X, T0), ccl_unref(T0, T), cpp_class_of_type(T, C), cpp_src_field(C, F, R).
cpp_src_raw(arrow(P, F), C, R) :- !, atom(F), ccl_type_of(P, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, ptr(_, T)), cpp_class_of_type(T, C), cpp_src_field(C, F, R).
cpp_src_raw(id(N), C, R) :- !, atom(N), cpp_src_var(N, C0, W), ( W = auto(E) -> cpp_src_raw(E, C, R) ; W \== none, C = C0, cpp_src_unref(W, R) ).
cpp_src_raw(addr(X), C, ptr([], R)) :- !, cpp_src_raw(X, C, R).
cpp_src_raw(deref(X), C, R) :- !, cpp_src_raw(X, C, ptr(_, R)).
cpp_src_raw(index(X, _), C, R) :- !, cpp_src_raw(X, C, ptr(_, R)).
cpp_src_raw(comma(_, X), C, R) :- !, cpp_src_raw(X, C, R).
cpp_src_raw(bin(Op, X, _), C, R) :- memberchk(Op, ['+', '-']), catch(( ccl_type_of(X, T0), ccl_unref(T0, T), ccl_resolve_type(T, ptr(_, _)) ), _, fail), cpp_src_raw(X, C, R).
cpp_src_field(C, F, R) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(member(R0, F, _), Ms), !, cpp_src_unref(R0, R).
cpp_src_class(N, [O|_], C) :- catch(( ccl_type_of(O, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, ptr(_, T)), cpp_class_of_type(T, C) ), _, fail), atom(C), atom_concat(C, '.', P), sub_atom(N, 0, _, _, P), !.
cpp_src_class(N, _, C) :- catch('$cpp_cls'(C, _), _, fail), atom(C), atom_concat(C, '.', P), sub_atom(N, 0, _, _, P).   % a static one, by its name
cpp_src_named_in(M, N) :- ( atom(M) -> sub_atom(N, _, _, _, M) ; true ), !.
cpp_src_unref(T0, T) :- ( ( T0 = ref(_, T1) ; T0 = rref(_, T1) ) -> T = T1 ; T = T0 ).
%% ... its names given their typedefs, the list of those found
cpp_src_walk(base(Q, [typedef(X)]), C, base(Q, [typedef(K)]), [K]) :- cpp_src_word(X, C, W), cpp_in_class(C, cpp_type(base([], [typedef(X)]), T)), T \== base([], [typedef(X)]), !, cpp_src_key(W, T, X, K).
%% ... A NAME OF A NAMESPACE THAT A using-directive OR A using-declaration LETS STAND BARE, as the declaration writes it (1.6.280): `W w; w < 3;' under `using namespace n;' is clang++'s
%% `('W' and 'int')', which was `('n::W' and 'int')'
cpp_src_walk(base(Q, [typedef(X)]), C, base(Q, [typedef(K)]), [K]) :- cpp_src_opened(X, W), cpp_in_class(C, cpp_type(base([], [typedef(X)]), T)), !, cpp_src_key_(e, W, T, K).
cpp_src_walk(base(Q, [E]), C, base(Q, [typedef(K)]), [K]) :- cpp_src_elab(E, Kw, N), \+ catch('$cpp_localst'(_-_-anon-_, N), _, fail), cpp_in_class(C, cpp_type(base([], [typedef(N)]), T)), !, ir_local_off(N, N1), atomic_list_concat([Kw, ' ', N1], W), cpp_src_key_(e, W, T, K).   % a class by its elaborated name, `struct S s;' and `struct S { ... } s;': `'struct S'' (1.6.214)
cpp_src_walk(ptr(Q, T0), C, ptr(Q, T), Ns) :- !, cpp_src_walk(T0, C, T, Ns).
cpp_src_walk(ref(Q, T0), C, ref(Q, T), Ns) :- !, cpp_src_walk(T0, C, T, Ns).
cpp_src_walk(rref(Q, T0), C, rref(Q, T), Ns) :- !, cpp_src_walk(T0, C, T, Ns).
cpp_src_walk(T, _, T, []).
cpp_src_elab(E, Kw, N) :- compound(E), ( E = struct(N, _), Kw = struct ; E = union(N, _), Kw = union ; E = class(N, none), Kw = class ; E = class(Kw, N, _, _) ), !, atom(N), N \== anon.
cpp_src_opened(X, W) :- nonvar(X), nb_current('$ccl_nsh_used', [_|_]), ( atom(X) -> N = X, W = X ; X = tmpl(N, As), atom(N), is_list(As), findall(A, ( member(A0, As), cpp_src_targ(A0, A) ), Ts), length(As, K), length(Ts, K), atomic_list_concat(Ts, ', ', TT), atomic_list_concat([N, '<', TT, '>'], W) ),
    \+ sub_atom(N, _, _, _, '.'), catch('$cpp_type_ns'(N, P), _, fail), P = [_|_], ( nb_current('$cpp_ns_at', C0), cpp_ns_named_path(C0, Cur) -> true ; Cur = [] ), \+ append(P, _, Cur), !.
cpp_src_word(N, C, N) :- atom(N), !, cpp_class_typedef(C, N, _, _).
cpp_src_word(scoped(P, N), _, W) :- atom(N), is_list(P), cpp_src_path(P, PT), atom_concat(PT, N, W).
cpp_src_path([], '').
cpp_src_path([X|P], T) :- ( X == global -> S = '' ; atom(X) -> S = X ; X = tmpl(N, As), atom(N), is_list(As), findall(A, ( member(A0, As), cpp_src_targ(A0, A) ), Ts), length(As, K), length(Ts, K), atomic_list_concat(Ts, ', ', TT), atomic_list_concat([N, '<', TT, '>'], S) ),
    cpp_src_path(P, T0), atomic_list_concat([S, '::', T0], T).
cpp_src_targ(int(K), K) :- !.
cpp_src_targ(base([], [typedef(X)]), A) :- cpp_src_opened(X, A), !.
cpp_src_targ(T, A) :- ( T = base(_, _) ; T = ptr(_, _) ), \+ ( ck_sub_term(typedef(X), T), \+ atom(X) ), catch(ir_type_text(T, A), _, fail), atom(A), !.
%% ... AND A VARIABLE'S, A PARAMETER'S AND A FUNCTION'S, `S::pointer x;' and `S::vt f();' (1.6.214): what their declaration writes is noted where
%% it names a class's typedef or a scope, and `auto x = v.size();' by its initializer; a later declaration of the name in the file that writes
%% neither is noted too, and the last one at or before the statement's line is the name's. In an instance a scope may be a `typename T::P', whose word
%% the reader drops: the driver finds it in the file's text
cpp_src_note(C, N, T0) :- nb_current('$cpp_in_lib', no), N \== this, ( atom(N) -> true ; N = fn(F), atom(F) ), ( cpp_src_worth(T0, C), \+ cpp_src_deduced(N, T0) -> W = T0 ; catch('$cpp_src_var'(N, _, _, _), _, fail) -> W = none ; fail ), !,
    ( nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), asserta('$cpp_src_var'(N, L, C, W)).
cpp_src_note(_, _, _).
%% ... an `auto' that the reader deduced, `auto t = s;' of a `struct S s', writes no class's key
cpp_src_deduced(N, base(_, [S])) :- compound(S), nb_current('$ccl_auto_names', AL), nb_current('$cpp_line', L), memberchk(N-L-_, AL), !.
cpp_src_note_auto(N, T0, E) :- ( T0 = base(_, [auto]), atom(N), nb_current('$cpp_in_lib', no), compound(E), functor(E, K, _), memberchk(K, [call, member, arrow]) -> ( nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), asserta('$cpp_src_var'(N, L, none, auto(E))) ; cpp_src_note(none, N, T0) ).
cpp_src_note_vars(C, Vs) :- forall(( member(V, Vs), V = var(N, T0, _), atom(N), nonvar(T0) ), cpp_src_note(C, N, T0)).
cpp_src_note_params(C, Ps) :- ( is_list(Ps), nb_current('$cpp_in_lib', no) -> forall(( member(P, Ps), compound(P), functor(P, param, _), arg(1, P, T0), arg(2, P, N), atom(N), N \== none, nonvar(T0) ), cpp_src_note(C, N, T0)) ; true ).
cpp_src_worth(base(_, [typedef(X)]), _) :- cpp_src_opened(X, _), !.
cpp_src_worth(base(_, [typedef(X)]), C) :- !, ( nonvar(X), X = scoped(_, N) -> atom(N), \+ ( nb_current('$cpp_making', Ms), Ms \== [] ) ; atom(X), C \== none, catch(cpp_class_typedef(C, X, _, _), _, fail) ).
cpp_src_worth(base(_, [E]), _) :- !, cpp_src_elab(E, _, _).
cpp_src_worth(T, C) :- compound(T), T =.. [K, _, T1], memberchk(K, [ptr, ref, rref, arr]), cpp_src_worth(T1, C).
cpp_src_bare(base(_, [typedef(X)])) :- !, atom(X).
cpp_src_bare(base(_, [E])) :- !, cpp_src_elab(E, _, _).
cpp_src_bare(T) :- compound(T), T =.. [K, _, T1], memberchk(K, [ptr, ref, rref]), cpp_src_bare(T1).
cpp_src_var(N, C, W) :- cpp_src_line(L), catch('$cpp_src_var'(N, L0, C, W), _, fail), ( L == none -> true ; L0 =< L ), !.
%% ... the words of a declared type, D, by what its declaration writes: a parameter's by its function's, a variable's of its class's own typedef
%% by the note of it; one with a scope is the driver's, whose text has its `typename'
cpp_src_shown(T0, C, D, D1) :- ( T = T0 ; cpp_src_unref(T0, T), T \== T0 ), catch(cpp_in_class(C, cpp_type(T, T1)), _, fail), ir_type_aka(T1, D0), D0 == D, ( cpp_src_walk(T, C, T2, [_|_]) -> ir_type_aka(T2, D1) ; D1 = D ), !.
cpp_src_var_type(N, T, T1) :- atom(N), cpp_src_var(N, C, R), nonvar(R), R \= auto(_), cpp_src_bare(R), cpp_src_walk(R, C, T1, [_|_]), T1 \== T, catch(( ccl_type_canon(T, K1), ccl_type_canon(T1, K2) ), _, fail), K1 == K2, !.
cpp_src_line(L) :- ( nb_current('$ir_line', L1), integer(L1), L1 > 0 -> L = L1 ; nb_current('$cpp_line', L2), integer(L2) -> L = L2 ; L = none ).
%% ... a typedef's has its (aka ...), a class's or an enumeration's own name has none
cpp_src_key(W, T, X, K) :- ( cpp_src_own_name(T, X) -> Kd = e ; Kd = s ), cpp_src_key_(Kd, W, T, K).
cpp_src_key_(Kd, W, T, K) :- ( catch('$cpp_blktd'(src(Kd)-W-T1, K0), _, fail), T1 == T -> K = K0, ( catch(ccl_typedef_of(K, _), _, fail) -> true ; ccl_note_typedef(K, T) )   % the lowering's table is built again
    ;   findall(x, '$cpp_blktd'(src(_)-_-_, _), Xs), length(Xs, I), atomic_list_concat([W, '.blktd_', Kd, I], K), ccl_note_typedef(K, T), assertz('$cpp_blktd'(src(Kd)-W-T, K)) ).
cpp_src_own_name(T, X) :- ( X = scoped(_, N) -> true ; N = X ), T = base(_, [S]), ( S = typedef(A) ; compound(S), arg(1, S, A) ), atom(A), \+ catch(ccl_typedef_of(A, _), _, fail), ( A == N -> true ; atom_concat('.', N, D), sub_atom(A, _, _, 0, D) ), !.
%% a free operator declared deleted, for operands of this number, in the program's own code (0.257, cpp_note_op_del/3)
cpp_operand_tag(A) :- \+ cpp_class_of_type_of(A, _), catch(( ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T), cpp_rec_tag(T, _) ), _, fail), !.
cpp_deleted_operator(Op, Operands, Why) :- nb_getval('$cpp_in_lib', no), length(Operands, K), '$cpp_op_del'(Op, K, Why), !.
%% A BUILT-IN OPERATOR OVER A CLASS WITH A CONVERSION FUNCTION TO AN ARITHMETIC TYPE ([over.match.oper]/3.3, [over.built]; 0.117) is the
%% operator on what the function gives: `count += v[i]' over a vector<bool>'s `__bit_reference' (its `operator bool'), `m * 2' over a
%% `Meters' with `operator double'. Only after the class's own operators and the free ones have answered nothing, and only a
%% non-explicit function (cpp_scalar_conv); a compound assignment keeps its left side, which must be the object assigned to.
%% ... and the built-in subscript's ([over.built]/12; 1.6.214), its index and its pointer: `arr[a]' over a class with `operator int()' was
%% `no_operator([])'
%% ... AND A COMPOUND ASSIGNMENT AND A STEP OVER A CONVERSION TO A REFERENCE ([over.built]/3 to /5, /19, /20; 1.6.214): `s += 3', `++s' and `s--' over `operator int &()' assign to the
%% object that the function names; they were `no viable overloaded '+='' and `cannot increment value of type 'S''
cpp_builtin_via_conv(A, Bs, Plain, _) :- nb_getval('$cpp_in_lib', no), ( Bs = [B], Plain =.. [F, Op, _, _], memberchk(F, [bin, assign]), \+ memberchk(Op, ['=', '&&', '||', ',']) -> Es = [A, B] ; Bs == [], Plain =.. [F, _], memberchk(F-Op, [neg-'-', pos-'+', bitnot-'~']), Es = [A] ),
    member(E, Es), cpp_conv_many(E), !, findall(S, ( member(X, Es), cpp_src_words(cpp_arg_words(X, S)) ), Ss), cpp_refuse_stmt(ambiguous_operator(Op, Ss)).   % (1.6.214)
cpp_builtin_via_conv(A, [B], assign(Op, _, _), assign(Op, A1, B1)) :- Op \== '=', cpp_place_conv(A, A1), !, ( cpp_scalar_conv(B, B1) -> true ; \+ cpp_op_operand(B), B1 = B ).
cpp_builtin_via_conv(A, _, Plain, E) :- Plain =.. [F, _], memberchk(F, [preinc, predec, postinc, postdec]), !, cpp_place_conv(A, A1), E =.. [F, A1].
cpp_builtin_via_conv(A, Args, Plain, E) :- Plain =.. [F, Op, _, _], memberchk(F, [bin, assign]), \+ ( nb_getval('$cpp_in_lib', no), memberchk(Op, ['&&', '||']) ), Args = [B],   % (the logical ones' sides are converted to bool already, 1.6.284: `a && true' was `operator int()' beside `explicit operator bool()')
    (   cpp_scalar_conv(A, A1) -> true ; \+ cpp_op_operand(A), A1 = A ),
    (   cpp_scalar_conv(B, B1) -> true ; \+ cpp_op_operand(B), B1 = B ),
    ( A1 \== A ; B1 \== B ), ( F == assign -> A1 == A ; true ),
    E =.. [F, Op, A1, B1].
cpp_builtin_via_conv(A, [B], index(_, _), E) :- !, cpp_sub_operand(A, A1, KA), cpp_sub_operand(B, B1, KB), ( KA == ptr, KB == int -> true ; KA == int, KB == ptr ), ( A1 \== A ; B1 \== B ), !, E = index(A1, B1).   % THE BUILT-IN SUBSCRIPT OVER A CLASS'S CONVERSIONS ([over.built]/13; 1.6.196): `arr[x]' over `operator int()', `q[1]' over `operator int *()' and `1[q]' (1.6.214); three clauses more had said a part of it
cpp_builtin_via_conv(A, [], deref(_), deref(A1)) :- cpp_sub_operand(A, A1, ptr), A1 \== A, !.   % ... `*q' and `q + 2', `q - p', `q == p' over `operator int *()'
cpp_builtin_via_conv(A, [B], bin(Op, _, _), bin(Op, A1, B1)) :- memberchk(Op, ['+', '-', '==', '!=', '<', '>', '<=', '>=']), cpp_sub_operand(A, A1, KA), cpp_sub_operand(B, B1, KB), ( KA == ptr ; KB == ptr ), ( A1 \== A ; B1 \== B ),
    ( KA \== KB -> true ; Op \== '+' ), !.
%% ... a conversion template's by the pointer beside it (1.6.284; [over.built]/16): `q == p' of an `int *q' over `template <class T> operator T *() const' was `invalid operands to binary expression'
cpp_builtin_via_conv(A, [B], bin(Op, _, _), bin(Op, A1, B1)) :- memberchk(Op, ['==', '!=', '<', '>', '<=', '>=']), ( cpp_conv_beside(A, B, B1) -> A1 = A ; cpp_conv_beside(B, A, A1), B1 = B ), !.
cpp_builtin_via_conv(A, [], Plain, E) :- Plain =.. [F, _], memberchk(F, [neg, pos, bitnot]), cpp_scalar_conv(A, A1), E =.. [F, A1].
cpp_builtin_via_conv(A, [], deref(_), deref(E)) :- cpp_class_of_type_of(A, C), cpp_ptr_conv_result(C, PT), cpp_conv_to(A, PT, E), E \== A.   % `*p' over an `operator int *()' ([over.built]/6; 1.6.214)
cpp_builtin_via_conv(A, [], pos(_), E) :- cpp_class_of_type_of(A, C), cpp_ptr_conv_result(C, PT), cpp_conv_to(A, PT, E), E \== A.   % `T *operator+(T *)' ([over.built]/8; 1.6.1): `+[](int x) { ... }' is the closure's pointer to its function
cpp_place_conv(E, call(id(Name), [Obj])) :- nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(E, C), \+ cpp_lib_class(C), cpp_place_conv_of(C, CT0), cpp_method_on(E, C, operator(conv(CT0)), [], Name, Hops), cpp_op_access(C, operator(conv(CT0))), cpp_hops(E, Hops, B), cpp_object_arg(Name, addr(B), Obj), !.
cpp_place_conv_of(C, CT0) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), \+ cpp_is_explicit(C, Qs), cpp_conv_ct(C, CT0, CT), ccl_resolve_type(CT, ref(_, X)), ccl_resolve_type(X, RX), \+ cpp_type_const(RX), ( RX = ptr(_, _) -> true ; ccl_is_arith(RX) ).
cpp_place_conv_of(C, CT0) :- cpp_base_scope(C, B), cpp_place_conv_of(B, CT0).
%% ... AND BEFORE A FREE OPERATOR THAT CONVERTS THE ARITHMETIC OPERAND TO A CLASS (1.6.196; [over.best.ics], [over.match.oper]/3.3): `2.0 * n' over `N', which converts to double, took `V operator*(const V &, int)' for its V(int), and
%% printf read a V for a double. The built-in one is better in that operand; where the free one takes the class operand as it is, no candidate is the best, clang++'s `use of overloaded operator '+' is ambiguous'
cpp_builtin_beats(Op, A, [B], Plain, call(id(F), _), E) :- nb_getval('$cpp_in_lib', no), atom(F), ccl_declared(F, fn(_, [P1, P2], _)), cpp_param_t(P1, T1), cpp_param_t(P2, T2),
    ( cpp_arith_operand(A), \+ cpp_arith_operand(B) -> Tx = T1, Tc = T2, X = B ; cpp_arith_operand(B), \+ cpp_arith_operand(A), Tx = T2, Tc = T1, X = A ),
    ccl_unref(Tx, Ty), cpp_class_of_type(Ty, _), cpp_builtin_via_conv(A, [B], Plain, E), cpp_class_of_type_of(X, C),
    ( ccl_unref(Tc, Td), cpp_class_of_type(Td, D), ( D == C ; cpp_derives(C, D) ) -> ccl_type_of(A, TA0), ccl_unref(TA0, TA1), ir_type_aka(TA1, TA), ccl_type_of(B, TB0), ccl_unref(TB0, TB1), ir_type_aka(TB1, TB), cpp_refuse_stmt(ambiguous_operator(Op, TA, TB)) ; true ), !.
cpp_arith_operand(X) :- catch(ccl_type_of(X, T), _, fail), T \== unknown, ccl_unref(T, T1), \+ cpp_class_of_type(T1, _), catch(once(ccl_resolve_type(T1, R)), _, fail), ccl_is_arith(R).
cpp_sub_operand(A, A1, K) :- cpp_class_of_type_of(A, C), !, ( once(( catch(cpp_ptr_conv_each(C, PT), _, fail), \+ PT = ptr(_, fn(_, _, _)), cpp_conv_to(A, PT, A1), A1 \== A )), K = ptr ; cpp_scalar_conv(A, A1), K = int ).   % (a class that converts to both answers both, 1.6.214)
cpp_sub_operand(nullptr, nullptr, ptr) :- !.
cpp_sub_operand(A, A, K) :- ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T), ( ( T = ptr(_, _) ; T = arr(_, _) ) -> K = ptr ; ccl_is_integer(T) -> K = int ).
cpp_conv_beside(P, X, X1) :- cpp_class_of_type_of(X, C), catch('$cpp_mt'(C, operator(conv(_)), _, _), _, fail), \+ cpp_class_of_type_of(P, _), P \== nullptr, catch(ccl_type_of(P, T0), _, fail), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) -> PT = R ; R = arr(_, E), PT = ptr([], E) ), cpp_conv_to(X, PT, X1), X1 \== X, !.
cpp_scalar_conv(E, E1) :- cpp_class_of_type_of(E, C), cpp_arith_conv_result(C, RCT), cpp_conv_to(E, RCT, E1), E1 \== E.
cpp_arith_conv_result(C, RCT) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), \+ cpp_is_explicit(C, Qs),
    cpp_conv_ct(C, CT0, CT), ccl_resolve_type(CT, RCT0), ( RCT0 = ref(_, X) -> ccl_resolve_type(X, RCT) ; RCT = RCT0 ), ccl_is_arith(RCT), !.   % ... to a reference too (1.6.196; [over.built]/2): `r + 3' of a std::reference_wrapper<int> was `no_operator(+)'
cpp_arith_conv_result(C, RCT) :- cpp_base_scope(C, B), cpp_arith_conv_result(B, RCT).
cpp_ptr_conv_result(C, RCT) :- once(cpp_ptr_conv_each(C, RCT)).
%% ... each of them (1.6.256): a const object of `operator int *()' and `operator const int *() const' takes the second's, and `c[1]' was refused
cpp_ptr_conv_each(C, RCT) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(conv(CT0)), [], _, _), Ms), \+ cpp_is_explicit(C, Qs),
    cpp_conv_ct(C, CT0, CT), ccl_resolve_type(CT, RCT0), ( RCT0 = ref(_, X) -> ccl_resolve_type(X, RCT), ( RCT = ptr(_, _) -> true ; RCT = arr(_, _) ) ; RCT = RCT0, RCT = ptr(_, _) ).   % ... to a reference to one too, and to an array (1.6.214)
cpp_ptr_conv_each(C, RCT) :- cpp_base_scope(C, B), cpp_ptr_conv_each(B, RCT).
%% C++'S `+p' OVER A POINTER, AN ARRAY OR A FUNCTION IS THE POINTER'S VALUE ([expr.unary.op]/7, [conv.array], [conv.func];
%% 1.6.1): a cast to the pointer's own type, which the check sees through as it sees through any cast -- `int *q = +p;'
%% was `plain pointer not consumed' -- and which the lowering lowers, where it refuses `+' over a pointer as C does
cpp_pos_pointer(pos(X), cast(PT, X)) :- cpp_arg_type(X, T), T \== unknown, ccl_unref(T, T1), catch(ccl_resolve_type(T1, R), _, fail),
    ( R = ptr(_, P) -> PT = ptr([], P) ; R = arr(_, P) -> PT = ptr([], P) ; R = fn(_, _, _) -> PT = ptr([], R) ), !.
cpp_pos_pointer(E, E).
%% AN OPERAND OF ENUMERATION TYPE takes a free operator too ([over.match.oper]/1: a class OR AN ENUMERATION operand):
%% `bool operator==(E, E)' written by the program is what `==' on two E means, and libc++'s std::find over such an enum
%% compares through it -- the form stayed the built-in comparison, which found the wrong element (0.112;
%% test/cpp/run/enumeq.cpp). A candidate is an operator whose parameter takes the enum: the program's own are noted
%% before anything is walked (cpp_note_fns), a header's are loaded by the operator's name but for a comparison (0.127,
%% below), and with no candidate the built-in operator stands.
cpp_enum_operator_call(Op, A, Args, E) :-
    cpp_enum_operand_any([A|Args]),   % AN OPERAND OF AN ENUMERATION TYPE FIRST (0.136): the candidates' parameters were collected for every `<<' and `&' of two integers, each template's whole item copied to read them
    length(Args, N2), N3 is N2 + 1, length(Qs, N3), cpp_free_operator(Op, Qs, Name),
    ( memberchk(Op, ['==', '!=', '<', '>', '<=', '>=', '<=>']) -> true ; cpp_hdr_join(Name) ),
    findall(En0, ( cpp_enum_op_param(Name, PT), cpp_names_enum(PT, En0) ; cpp_own_op_any(Name), member(X, [A|Args]), cpp_enum_operand(X, En0) ), Ens0), sort(Ens0, Ens),
    member(En, Ens), ( cpp_enum_operand(A, En) -> true ; Args = [B], cpp_enum_operand(B, En) ), !,
    cpp_enum_args([A|Args], En, As1),
    catch(cpp_call(none, id(Name), As1, E), error(not_lowered(_), _), fail), E = call(id(F), _), atom(F), ccl_declared(F, fn(_, Ps, _)),
    \+ cpp_op_hidden(Name, F, As1),   % ... nor one that a nearer namespace's hides (1.6.196)
    \+ catch(cpp_operands_misfit(Ps, As1), error(not_lowered(_), _), fail), !.   % ... and only where its parameters take the operands (1.6.6), as a free operator over a class: `a.m | c' of an int and a Color, beside `Mask operator|(Mask, Color)', is the built-in operator, where the free one was called and refused, `no conversion from 'int' to 'Mask''
%% ... AND A HEADER'S OPERATORS JOIN, its templates among them (0.127): a SCOPED enum has no built-in arithmetic, `~b' of a
%% `std::byte' is libc++'s `operator~(byte)' and `b << 1' its `operator<<(byte, _Integer)' template; with the enum promoted
%% to its underlying type (0.127) the built-in gave `~15', -16, where the operator gives the byte 0xF0. A comparison keeps
%% the program's operators only: every enum has the built-in one, and `op.eq.2' is the biggest overload set of the library.
%% A TEMPLATE'S parameter is asked only where it names a type by its bare name: resolving `const duration<_Rep1, _Period1> &'
%% instantiated the class over its free names, and <ratio>'s `__static_gcd<_Yp, _Xp % _Yp>' recursed on spellings that never fold.
cpp_enum_op_param(Name, PT) :- catch('$cpp_fn'(Name, _, Ps, _, _), _, fail), member(P, Ps), cpp_param_type_of(P, PT).
cpp_enum_op_param(Name, base([], [typedef(N)])) :- catch('$cpp_tmpl'(Name, _, Item), _, fail), cpp_fn_item(Item, function(_, _, _, _, Ps, _, _)), member(P, Ps),
    cpp_param_type_of(P, PT0), ( PT0 = ref(_, B) -> true ; PT0 = rref(_, B) -> true ; B = PT0 ), B = base(_, [typedef(N)]), atom(N).
%% ... AND THE PROGRAM'S OWN TEMPLATE OVER A TYPE PARAMETER ITSELF, of any enumeration (1.6.214): `template <Flags E> constexpr E operator|(E a, E b)', the flags of every scoped enumeration, was no
%% candidate, `invalid operands to binary expression'; over an enumeration with no scope the built-in operator answered, with no word
cpp_own_op_any(Name) :- catch('$cpp_own_tmplfn'(Name, _, _), _, fail), catch('$cpp_tmpl'(Name, TPs, Item), _, fail), cpp_fn_item(Item, function(_, _, _, _, Ps, _, _)), member(P, Ps),
    cpp_param_type_of(P, PT0), ( PT0 = ref(_, B) -> true ; PT0 = rref(_, B) -> true ; B = PT0 ), B = base(_, [typedef(N)]), member(tparam(_, N, _), TPs), !.
cpp_enum_operand_any(Xs) :- member(X, Xs), ( X = id(N), atom(N), ccl_enum_value(N, _) -> true ; cpp_arg_type(X, T), T \== unknown, ccl_unref(T, T1), cpp_enum_named(T1, _) ), !.   % an enumerator by its name (cpp_enumerator_of below), else a value of an enumeration type
cpp_enum_operand(X, En) :- cpp_arg_type(X, T), T \== unknown, ccl_unref(T, T1), cpp_enum_named(T1, En), !.
cpp_enum_operand(X, En) :- cpp_enumerator_of(X, En).
%% AN ENUMERATOR'S TYPE IS ITS ENUM ([dcl.enum]/5; 0.112): the inference types one as `int' (0.100), so an operator the
%% program writes for the enum never saw `Red | Green' -- the built-in answered. Where such an operator is declared, an
%% enumerator operand of that enum is the enum's value (a cast), and the overload road chooses as for any enum value.
cpp_enumerator_of(id(N), En) :- atom(N), \+ cpp_local(N), ccl_tag(En, Ms), is_list(Ms), memberchk(enumerator(N, _), Ms), !.
cpp_enum_args([], _, []).
cpp_enum_args([X|Xs], En, [Y|Ys]) :- ( cpp_enumerator_of(X, En) -> Y = cast(base([], [typedef(En)]), X) ; Y = X ), cpp_enum_args(Xs, En, Ys).
cpp_names_enum(PT, En) :- catch(cpp_type_or_self(PT, PT1), _, fail), ccl_unref(PT1, PT2), cpp_enum_named(PT2, En).
cpp_enum_named(T, En) :- catch(ccl_resolve_type(T, base(_, S)), _, fail), member(Sp, S), ( Sp = enum(En, _) ; Sp = enum_class(En, _) ), !.
%% C++20's REWRITTEN CANDIDATES ([over.match.oper]/3.4): a class with an operator<=> and no operator< of its own
%% compares `a < b' as `(a <=> b) < 0' (and >, <=, >= alike), and one with an operator== compares `a != b' as
%% `!(a == b)' -- which is how a class with the two defaulted comparisons above answers all six
%% ... OF ENUMERATIONS TOO (1.6.284; [over.match.oper]/3.3.3, /3.4): `1 == Sz::m' over `bool operator==(Sz, int)' and `Sz::m < 2' over `operator<=>(Sz, int)' were `invalid operands to binary expression', and `a != b' beside the program's own
%% `operator==(E, E)' and `a < b' beside its `<=>' were the built-in comparisons, with no word. A template's instance gives way to the built-in one that takes the operands
cpp_rewritten_cmp(Op, A, [B], E) :- memberchk(Op, ['<', '>', '<=', '>=', '==', '!=']), nb_getval('$cpp_in_lib', no), ccl_std_at_least(20), \+ cpp_op_operand(A), \+ cpp_op_operand(B), cpp_enum_operand_any([A, B]), cpp_enum_rewritten(Op, A, B, E), !.
cpp_rewritten_cmp(Op, A, [B], E) :- memberchk(Op, ['<', '>', '<=', '>=']),
    cpp_class_of_type_of(A, C), cpp_method(C, operator('<=>'), [B], Name, Hops), !, cpp_hops(A, Hops, Base), cpp_object_arg(Name, addr(Base), Obj), ( nb_getval('$cpp_in_lib', no) -> cpp_ref_args_of(Name, [B], [B1]), cpp_copies(call(id(Name), [Obj, B1]), C0) ; C0 = call(id(Name), [Obj, B]) ),   % (the argument converted as any call's, 1.6.284: `a <= 2' over a `U(long)' read the int's bytes and what lay beside them)
    cpp_op_dispatched(A, C, operator('<=>'), Hops, C0, E0),
    ( cpp_class_of_type_of(E0, _), cpp_operator(Op, E0, [int(0)], none, E1), E1 \== none -> E = E1 ; E = bin(Op, E0, int(0)) ).   % the `<=>' answers <compare>'s class (0.101): `(a <=> b) < 0' is that class's hidden friend over the literal
%% ... through a FREE `operator<=>' too (C++20; 0.121): libc++ 18 writes a string's comparison as `operator<=>(const basic_string &, const basic_string &)' alone -- no `operator<' -- so `a < b' of two strings, and every
%% `std::map<std::string, ...>', `std::sort' of strings and `std::less<std::string>' at C++20, is `(a <=> b) < 0' over that function; only a member `<=>' was looked for, and the form was refused `no_operator(<)'.
cpp_rewritten_cmp(Op, A, [B], E) :- memberchk(Op, ['<', '>', '<=', '>=']), cpp_op_operand(A),
    cpp_free_operator_call('<=>', A, [B], E00), !, cpp_copies(E00, E0),   % the argument pass on the call, as a free operator's call has it (a literal for a `type_identity_t<basic_string_view>' parameter)
    ( cpp_class_of_type_of(E0, _), cpp_operator(Op, E0, [int(0)], none, E1), E1 \== none -> E = E1 ; E = bin(Op, E0, int(0)) ).
%% ... AND REVERSED ([over.match.oper]/3.4.3): `x < y' is `0 < (y <=> x)', i.e. `(y <=> x) > 0' -- the operands swapped and the comparison mirrored -- where only the right operand's class has a `<=>' that takes
%% them (`"b" < s' over `operator<=>(const basic_string &, const _CharT *)', `s < v' of a string and a string_view over the view's `operator<=>(basic_string_view, type_identity_t<basic_string_view>)').
cpp_rewritten_cmp(Op, A, [B], E) :- memberchk(Op, ['<', '>', '<=', '>=']), cpp_op_operand(B), cpp_cmp_mirror(Op, Op2),
    cpp_operator('<=>', B, [A], none, E0), E0 \== none, E0 = call(_, _), !,
    ( cpp_class_of_type_of(E0, _), cpp_operator(Op2, E0, [int(0)], none, E1), E1 \== none -> E = E1 ; E = bin(Op2, E0, int(0)) ).
cpp_rewritten_cmp('!=', A, [B], not(E)) :- \+ ( nb_getval('$cpp_in_lib', no), \+ ccl_std_at_least(20) ), ( cpp_op_operand(A) ; cpp_op_operand(B) ), !, cpp_rw_ne(cpp_operator('==', A, [B], none, E)), E \== none, cpp_rw_result('!=', E).   % a class on either side (0.115): `8 != b' is `!(b == 8)' reversed
%% ... and the REVERSED `==' (C++20, [over.match.oper]/3.4.4; 0.115): `x == y' takes `operator==(y, x)' where no
%% candidate takes the operands in order, and `x != y' is then `!(y == x)'. Asked once per comparison, never from
%% inside its own reversal (`'$cpp_reversing'', the pairs being reversed), and only from C++20. Why: libc++ 18 writes `operator==(const _CharT *,
%% __nul_terminator)' alone, and `sentinel_for<__nul_terminator, const char *>' asks `__nul_terminator == p', so
%% ranges::copy refused, `__write_escaped_code_unit' was not emitted, and std::print at C++23 stopped. `reversedeq.cpp'.
cpp_rewritten_cmp('==', A, [B], E) :- ccl_std_at_least(20), ( nb_current('$cpp_reversing', R0) -> true ; R0 = [] ),
    \+ ( member(X-Y, R0), X == A, Y == B ), ( cpp_op_operand(A) ; cpp_op_operand(B) ), !,
    nb_setval('$cpp_reversing', [B-A|R0]),
    (   catch(cpp_operator('==', B, [A], none, E0), Err, ( nb_setval('$cpp_reversing', R0), throw(Err) ))
    ->  nb_setval('$cpp_reversing', R0), E0 \== none, ( nb_current('$cpp_rw_ne', yes) -> true ; cpp_rw_result('==', E0) ), E = E0
    ;   nb_setval('$cpp_reversing', R0), fail ).
%% ... A MATCHING operator!= TAKES THE REVERSED == AWAY (1.6.280; [over.match.oper]/4): `3 == v' over `bool operator==(int p) const' beside `bool operator!=(int p) const', or over
%% the same two of a namespace, is clang++'s `invalid operands to binary expression', and the == was called with no word. The class of the reversed call's object or a base of it
%% is searched, the namespace of a free one, which finds no friend that its class alone declares; the parameters are of the same types, a template's by their places
cpp_rev_barred(operator(Op), C, Ps, TPs, [A]) :- Op == '==', nb_current('$cpp_reversing', [O-A1|_]), nb_getval('$cpp_in_lib', no), A == A1, \+ cpp_lib_class(C), cpp_class_of_type_of(O, OC), cpp_rev_ne(in(OC), Ps, TPs), !.
cpp_rev_free_barred('op.eq.2', F, [O, A]) :- nb_current('$cpp_reversing', [O1-A1|_]), nb_getval('$cpp_in_lib', no), O == O1, A == A1,
    ( catch('$cpp_fninst'(F, _, TPs, _, _, Ps, _), _, fail) -> cpp_rev_ne(free, Ps, TPs) ; ccl_declared(F, fn(_, Ps, _)), cpp_rev_ne(free, Ps, none) ), !.
cpp_rev_ne(in(C), Ps, TPs) :- cpp_op_class(C, '!=', D), ( TPs == none -> cpp_class_method(D, operator('!='), _, _, Qs, _), cpp_params_key(Ps, K), cpp_params_key(Qs, K1), K == K1 ; catch('$cpp_mt'(D, operator('!='), TQs, method(_, _, _, _, Qs, _, _)), _, fail), cpp_rev_alike(TPs, Ps, TQs, Qs) ), !.
cpp_rev_ne(free, Ps, none) :- !, cpp_params_key(Ps, K), catch('$cpp_op_ns'('op.ne.2', K, NP), _, fail), ( \+ '$cpp_op_ns'('op.eq.2', K, _) -> true ; '$cpp_op_ns'('op.eq.2', K, NP) ), !.
cpp_rev_ne(free, Ps, TPs) :- catch('$cpp_tmpl'('op.ne.2', TQs, I), _, fail), cpp_fn_item(I, function(_, _, _, _, Qs, _, _)), cpp_rev_alike(TPs, Ps, TQs, Qs), !.
cpp_rev_alike(TPs, Ps, TQs, Qs) :- findall(K-P, member(tparam(K, P, _), TPs), Xs), findall(K-P, member(tparam(K, P, _), TQs), Ys), length(Xs, N), length(Ys, N), \+ ( nth1(I, Xs, K1-_), nth1(I, Ys, K2-_), K1 \== K2 ),
    findall(Q-base([], [typedef(P)]), ( nth1(I, Xs, _-P), nth1(I, Ys, _-Q), P \== Q ), B), cpp_subst(Qs, B, Qs1), findall(T, ( member(P, Ps), cpp_param_type_of(P, T) ), Ts1), findall(T, ( member(P, Qs1), cpp_param_type_of(P, T) ), Ts2), Ts1 == Ts2.
cpp_enum_rewritten('!=', A, B, not(E)) :- !, ( cpp_enum_own_op('==', A, B, E) -> true ; cpp_enum_own_op('==', B, A, E) ), cpp_rw_result('!=', E).
cpp_enum_rewritten('==', A, B, E) :- !, cpp_enum_own_op('==', B, A, E), cpp_rw_result('==', E).
cpp_enum_rewritten(Op, A, B, E) :- ( cpp_enum_own_op('<=>', A, B, E0) -> O = Op ; cpp_enum_own_op('<=>', B, A, E0), cpp_cmp_mirror(Op, O) ), ( cpp_class_of_type_of(E0, _), cpp_operator(O, E0, [int(0)], none, E1), E1 \== none -> E = E1 ; E = bin(O, E0, int(0)) ).
%% THE operator== THAT A REWRITTEN COMPARISON SELECTS GIVES A bool ([over.match.oper]/9; 1.6.284): an integer's or an enumeration's result is clang++'s warning, any other is an error
cpp_rw_ne(G) :- ( nb_current('$cpp_rw_ne', O) -> true ; O = no ), nb_setval('$cpp_rw_ne', yes), ( catch(G, E, ( nb_setval('$cpp_rw_ne', O), throw(E) )) -> nb_setval('$cpp_rw_ne', O) ; nb_setval('$cpp_rw_ne', O), fail ).
cpp_rw_result(Op, E) :- nb_getval('$cpp_in_lib', no), E = call(id(F), _), atom(F), catch(ccl_type_of(E, T), _, fail), T \== unknown, catch(once(ccl_resolve_type(T, R)), _, fail), \+ R = base(_, [bool]), !, ir_type_aka(T, S), ( catch(cpp_callee_place(F, P), _, fail), arg(2, P, L), integer(L) -> Ns = [n(L, 'declared here')] ; cpp_rw_line(F, L) -> Ns = [n(L, 'declared here')] ; Ns = [] ),
    (   ( ccl_is_integer(R) ; R = base(_, [Y]), compound(Y), arg(1, Y, Tag), \+ ccl_scoped_enum(Tag), functor(Y, K, _), memberchk(K, [enum, enum_class]) ) -> atomic_list_concat(['ISO C++20 requires return type of selected ''operator=='' function for rewritten ''', Op, ''' comparison to be ''bool'', not ''', S, ''''], W), cpp_warn(say(W, ' [-Wrewrite-not-bool]', Ns))
    ;   findall(n(L1, [W1]), member(n(L1, W1), Ns), Ns1), cpp_refuse_stmt(with_notes(fault(['return type \'', S, '\' of selected \'operator==\' function for rewritten \'', Op, '\' comparison is not \'bool\'']), Ns1)) ).
cpp_rw_result(_, _).
%% ... an instance's line, a member template's or a free one's (1.6.296)
cpp_rw_line(F, L) :- ( catch('$cpp_minst'(F, C, M, TPs0, _, _, _, _, _), _, fail), '$cpp_mt'(C, M, TPs1, method(L, _, _, _, _, _, _)), TPs1 =@= TPs0 -> true ; catch('$cpp_fninst'(F, N, TPs, _, _, _, _), _, fail), catch('$cpp_tmpl'(N, TPs, function(L, _, _, _, _, _, _)), _, fail) ), !.
cpp_enum_own_op(Op, A, B, E) :- cpp_enum_operator_call(Op, A, [B], E0), E0 = call(id(F), _),
    \+ ( catch('$cpp_fninst'(F, _, _, _, _, _, _), _, fail), \+ ( ( cpp_scoped_enum_typed(A, _) ; cpp_scoped_enum_typed(B, _) ), \+ ( cpp_enum_operand(A, X), cpp_enum_operand(B, Y), X == Y ) ) ), cpp_copies(E0, E).
cpp_cmp_mirror('<', '>').
cpp_cmp_mirror('>', '<').
cpp_cmp_mirror('<=', '>=').
cpp_cmp_mirror('>=', '<=').
%% ... AND A LIBRARY HEADER'S OWN, which is a TEMPLATE: `operator==(const basic_string<C, T, A> &, const C *)' is how
%% a string compares, and the registry above holds only the program's written-out operators. The name is the same
%% (`op.eq.2'), so the free-function road takes it from here -- its lazy load, its candidates, its deduction. It
%% must ANSWER a call, or the form stays as it was and the scalar rule applies.
%% ... ON A CLASS OR A PLAIN STRUCT: a program writing `bool operator<(const S &, const S &)' over a struct of
%% plain members is everyday C++, and the struct is never PROMOTED to a class (0.84 promotes only one holding a
%% class), so the road was skipped and the form stayed the raw `bin(<, ...)' the lowering cannot take -- `type(unknown)'
cpp_op_operand(X) :- cpp_class_of_type_of(X, _), !.
cpp_op_operand(X) :- cpp_arg_type(X, T), T \== unknown, ccl_unref(T, T1), ccl_resolve_type(T1, R), ( R = base(_, [struct(_, _)]) ; R = base(_, [union(_, _)]) ), !.
cpp_free_operator_call(Op, A, Args, E) :-
    ( cpp_op_operand(A) -> true ; Args = [B], cpp_op_operand(B) ),   % a class on EITHER side: `"amy" < s' is libc++'s `operator<(const _CharT *, const basic_string &)', which the transparent comparator `less<>' writes as `std::forward<_T1>(__t) < std::forward<_T2>(__u)' -- with the class on the right only, the form stayed raw and the lowering compared a pointer with a struct
    length(Args, N2), N3 is N2 + 1, length(Qs, N3), cpp_free_operator(Op, Qs, Name),
    (   catch(cpp_call(none, id(Name), [A|Args], E0), error(not_lowered(W), H), ( W = instance_refused(_, _) -> throw(error(not_lowered(W), H)) ; nb_getval('$cpp_in_lib', no), ( W = with_notes(ambiguous_call(N9), Ns9) -> true ; W = ambiguous_call(N9), Ns9 = [] ), N9 == Name, cpp_tied_texts([A|Args], Ss9) -> cpp_noted(ambiguous_operator(Op, Ss9), Ns9, W9), cpp_refuse_prog(W9) ; cpp_trace(free_op_refused(Name, W)), fail ))   % a held candidate's body refused: the refusal, never the plain form; and two that tie, the operator's words (1.6.214): `invalid operands' was said
    ->  true ; cpp_trace(free_op_none(Name)), fail ),
    ( E0 = call(id(F0), _), ccl_declared(F0, fn(_, Ps, _)) -> true ; cpp_trace(free_op_undeclared(Name, E0)), fail ),
    \+ cpp_op_hidden(Name, F0, [A|Args]), \+ cpp_rev_free_barred(Name, F0, [A|Args]), \+ cpp_op_unseen_call(Op, Name, F0),
    ( catch(cpp_operands_misfit(Ps, [A|Args]), error(not_lowered(_), _), fail) -> cpp_trace(free_op_unfit(Name, F0)), fail ; E = E0 ).
%% ... NOT ONE THAT A NEARER NAMESPACE'S OPERATOR HIDES (1.6.196; [over.match.oper]/3.2, [basic.lookup.unqual]/1: the operator's name is looked up
%% from the expression's scope outwards and the first namespace that declares one ends the lookup): `namespace b { int operator+(K, K); int g(a::S
%% t, a::S s) { return t + s; } }' takes no `int operator+(a::S, a::S)' of the file, clang++'s `invalid operands to binary expression'; it was
%% called. An operand's class or enumeration of the operator's own namespace finds it still ([basic.lookup.argdep]); a unit that declares an
%% operator by a using-declaration or that names a namespace in a using-directive is not asked
cpp_op_hidden(N, F, As) :- nb_getval('$cpp_in_lib', no), atom_concat(N, KA, F), atom_concat('.', K, KA), cpp_op_friend_hidden(N, K, As), !.   % a hidden friend of a class that no operand has (1.6.296)
cpp_op_hidden(N, F, As) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$ccl_op_using', yes), F \== N, catch('$cpp_fninst'(F, N, _, _, _, Ps, _), _, fail), catch('$cpp_op_ns'(tmpl(N), _, _), _, fail), \+ ( '$cpp_op_ns'(tmpl(N), _-Ps1, FP), Ps1 =@= Ps, cpp_op_ns_found(N, FP, As) ), !.
cpp_op_hidden(N, F, As) :- nb_getval('$cpp_in_lib', no), \+ nb_current('$ccl_op_using', yes), ( atom_concat(N, KA, F), atom_concat('.', K, KA) -> true ; F == N, findall(K1, catch('$cpp_op_ns'(N, K1, _), _, fail), [K]) ), catch('$cpp_op_ns'(N, K, _), _, fail), \+ ( '$cpp_op_ns'(N, K, FP), cpp_op_ns_found(N, FP, As) ), !.   % one of a namespace that neither the place nor an operand sees (1.6.296)
cpp_op_hidden(N, F, As) :- nb_getval('$cpp_in_lib', no), nb_current('$cpp_ns_at', Cur0), Cur0 \== [], cpp_ns_named_path(Cur0, Cur), Cur \== [],
    findall(X, ( catch('$cpp_op_ns'(N, _, X), _, fail), X \== [], append(X, _, Cur) ), Xs0), Xs0 \== [], findall(L-X, ( member(X, Xs0), length(X, L) ), Xs1), msort(Xs1, Xs2), last(Xs2, _-Near),
    catch('$cpp_op_ns'(N, K, FP), _, fail), ( F == N -> \+ ( catch('$cpp_op_ns'(N, K2, _), _, fail), K2 \== K ) ; atomic_list_concat([N, '.', K], F) ), !,
    append(FP, [_|_], Near), \+ ( member(A, As), cpp_adl_arg_class(A, C), ( cpp_own_class_path(C, CP) -> CP == FP ; true ) ),
    \+ nb_current('$ccl_op_using', yes).
cpp_op_friend_hidden(N, K, As) :- cpp_op_named(N, Op), catch('$cpp_fn_at'(operator(Op), K, Ps, _, L), _, fail), cpp_friend_elsewhere(operator(Op), L, Ps, As), !.
%% ... the operator of a free operator's name, `op.plus.2'
cpp_op_named(N, Op) :- atom(N), atom_concat('op.', W0, N), sub_atom(W0, B, 1, 1, '.'), sub_atom(W0, 0, B, _, W), cpp_word_op(W, Op), !.
%% ... ONE WHOSE PARAMETERS TAKE THE OPERANDS, or none ([over.match.viable]/3; 1.6.1, a binary one since 1.6.6): the call's
%% road takes a lone candidate by its count alone, so `-m' over a class with `operator double()', beside a free `W
%% operator-(W)', called it and was refused, `no conversion from 'M' to 'W'', and `+m' beside `int operator+(E)' over a
%% scoped enum gave the enum's operator over the double made an enum; `M{} * 2.0' beside `W operator*(W, W)' was refused
%% so until 1.6.6, where clang++ gives 5.0. The built-in operator over the conversion's value is the road after this one.
%% AN OPERAND MISFITS where the parameter does not take it (cpp_arg_fit/3 scores it 0; an operand of no known type scores
%% 1) and no converting constructor of the parameter's class takes it ([over.ics.user]: `V{1} + 2' over `V operator+(V,
%% V)' and a `V(int)'); a misfit is proved, so a fit test that refuses keeps the operator, as the road kept it before
cpp_operands_misfit([P|Ps], [A|As]) :- ( cpp_param_type_of(P, PT), cpp_operand_misfit(PT, A) -> true ; cpp_operands_misfit(Ps, As) ).
cpp_operand_misfit(PT, A) :- cpp_overload_marker(A), cpp_conv_to(A, PT, B), B \== A, !, fail.   % a set, one of whose functions the parameter takes (1.6.214)
cpp_operand_misfit(PT, A) :- cpp_arg_fit(PT, A, S), !, S =:= 0, \+ ( cpp_param_takes_class(PT, C), cpp_converting_ctor(C, A) ).
%% a member operator takes its arguments EXACTLY: every parameter after `this' the argument's own type (cpp_arg_exact)
cpp_member_exact(Name, Args) :- ccl_declared(Name, fn(_, [_|Ps], _)), cpp_args_exact(Ps, Args).
%% ... THE FREE ONE WHERE IT FITS AT LEAST AS WELL, scored as the plain overloads are (0.127): before the promotions ranked, a member
%% that was not exact always gave way -- right for `cout << "hello"' (two pointer conversions: the free one), wrong for an enum, whose
%% promotion to the member's `int' beats the free `char' template's conversion
cpp_prefer_free(call(id(F), _), Name, Args) :- atom(F), ccl_declared(F, fn(_, [_|PsF], _)), ccl_declared(Name, fn(_, [_|PsM], _)), !,
    cpp_score(PsF, Args, SF), cpp_score(PsM, Args, SM), SF >= SM.
cpp_prefer_free(E0, Name, Args) :- ( cpp_free_exact(E0, Args) -> true ; \+ cpp_member_promotes(Name, Args) ).
%% ... whether a member takes an argument by the argument's conversion function, and a free operator takes each as it is (cpp_arg_exact/2)
cpp_member_by_conv(Name, Args) :- ccl_declared(Name, fn(_, [_|Ps], _)), nth0(I, Args, A), cpp_class_of_type_of(A, _), nth0(I, Ps, P), cpp_param_type_of(P, PT), \+ catch(cpp_arg_exact(PT, A), _, fail), !.
cpp_free_strict(call(id(F), _), Args) :- atom(F), ccl_declared(F, fn(_, [_|Ps], _)), length(Args, N), length(Ps, N), \+ ( nth0(I, Args, A), nth0(I, Ps, P), cpp_param_type_of(P, PT), \+ catch(cpp_arg_exact(PT, A), _, fail) ).
cpp_free_exact(call(id(F), _), Args) :- atom(F), ccl_declared(F, fn(_, [_|Ps], _)), cpp_args_exact(Ps, Args).
cpp_member_promotes(Name, Args) :- ccl_declared(Name, fn(_, [_|Ps], _)), cpp_args_promote(Ps, Args).
cpp_args_promote([], []).
cpp_args_promote([param(P, _)|Ps], [A|As]) :- ( cpp_arg_exact(P, A) ; cpp_arg_conv_exact(P, A) ; cpp_arg_promotes(P, A) ), !, cpp_args_promote(Ps, As).
cpp_arg_promotes(P, A) :- cpp_arg_type(A, AT), AT \== unknown, ccl_unref(AT, AT1), cpp_param_ref(P, P0), ccl_unref(P0, P1), cpp_promotes_to(AT1, P1).
cpp_args_exact([], []).
cpp_args_exact([param(P, _)|Ps], [A|As]) :- ( cpp_arg_exact(P, A) ; cpp_arg_conv_exact(P, A) ), !, cpp_args_exact(Ps, As).
%% ... AND A CLASS ARGUMENT WHOSE CONVERSION OPERATOR GIVES EXACTLY THE PARAMETER'S TYPE is as good as an exact one ([over.ics.rank]/3.3:
%% two user-defined conversions through the SAME function are ranked by the second standard conversion, and the identity
%% wins; 0.117): `cout << os.tellp()' is the member `operator<<(long long)' over an fpos's `operator streamoff()', never the
%% free `char' inserter that the operator's arithmetic result also converts to -- it printed the byte 6.
cpp_arg_conv_exact(PT0, A) :- cpp_class_of_type_of(A, D), catch(cpp_type_or_self(PT0, PT), _, fail), ccl_unref(PT, PT1), ccl_resolve_type(PT1, R1), \+ cpp_class_of_type(R1, _),
    cpp_conv_member(implicit, D, R1, _, RCT), cpp_bare_type(R1, B1), cpp_bare_type(RCT, B2), B1 == B2.
%% A NEW-EXPRESSION'S BLOCK (0.202; malloc's and calloc's before): the allocation function's (cpp_new_block/6) over sizeof(T), then
%% the initialization. An AGGREGATE FROM VALUES (C++20's parentheses, and braces at every level, one node after `new';
%% cpp_paren_aggregate/2, 0.197): its members initialized as a local's are (cpp_aggregate_inits), a plain struct or union from the
%% compound literal of its values
cpp_new(Spec, T, As, E) :- cpp_class_of_type(T, C), cpp_paren_aggregate(T, As), !, cpp_new_line(NL),   % ... at the statement's line (1.6.120): its words had none
    ccl_gensym('$new', P), PT = ptr([], T), ccl_declare(P, PT), cpp_class_l(C, cls(_, Data, _, _, _)),
    cpp_agg_asked_vals(Data, As, deref(id(P)), NL, Inits), cpp_new_block(Spec, T, garbage, P, Inits, E).
cpp_new(Spec, T, As, E) :- \+ cpp_class_of_type(T, _), \+ ccl_resolve_type(T, arr(_, _)), cpp_paren_aggregate(T, As), !, cpp_new_line(NL),
    findall(item([], A), member(A, As), Items0), cpp_list_sans_empty(keep, T, init(Items0), IL), cpp_set_items(IL, T, IS), ccl_gensym('$new', P), PT = ptr([], T), ccl_declare(P, PT),
    cpp_init_place(T, deref(id(P)), Pl), cpp_new_block(Spec, T, garbage, P, [expr(NL, assign('=', Pl, compound_lit(T, IS)))], E).
%% ... A CLASS WHOSE DEFAULT CONSTRUCTOR IS DEFAULTED BESIDE OTHERS AND HAS NOTHING TO DO (1.6.214; [dcl.init.general]/9): `new S()', `new S{}' and `new
%% (p) S{}' of `struct S { int k; S() = default; S(int); };' were `no matching constructor', and `S s{};' left what the stack held
cpp_new(Spec, T, [], E) :- cpp_class_of_type(T, C), cpp_has_ctors(C), cpp_trivial_default(C), !, cpp_new_zeroed(Spec, T, E).
cpp_new(Spec, T, As, E) :- cpp_class_of_type(T, C), ( cpp_has_ctors(C) -> true ; As = [A], cpp_cloned_value(C, A) ), !, ( As == [], cpp_value_zeroes(C) -> M = zeroed ; M = garbage ), cpp_new_ctor(Spec, M, T, C, As, E).
cpp_new(Spec, T, [], E) :- !, cpp_new_zeroed(Spec, T, E).
cpp_new(Spec, T, [V], E) :- cpp_class_of_type(T, C), cpp_dtor(C, _), ccl_gensym('$new', P), ( cpp_born_elided(V, C, V1) -> S = expr(0, born(deref(id(P)), V1)) ; cpp_class_of_type_of(V, C), cpp_prvalue_in_place(V, deref(id(P)), S) ), !, cpp_new_block(Spec, T, garbage, P, [S], E).   % a prvalue of a class with a destructor and no constructor is the object too (1.6.196)
cpp_new(Spec, T, [A], E) :- !, cpp_void_init_check(new_value, T, A), cpp_plain_copy_check(T, A), ccl_gensym('$new', P), cpp_init_place(T, deref(id(P)), Pl), S = assign('=', Pl, A),   % `new Q(Q{14})', the temporary the object (1.6.196)
    cpp_new_block(Spec, T, garbage, P, [expr(0, S)], E).   % `new T(v)' of a type with no constructor: v stored   % ... the store an initialization's (1.6.214, cpp_init_place/3): `new string("abc")' dropped what the storage held
cpp_new(_, T, _, _) :- nb_getval('$cpp_in_lib', no), catch(ccl_resolve_type(T, R), _, fail), ( ccl_is_arith(R) ; R = ptr(_, _) ), !, cpp_refuse_stmt(fault(['excess elements in scalar initializer'])).   % `new int(1, 2)' (1.6.214)
cpp_new(_, T, _, _) :- cpp_refuse(0, new_with_constructor(T)).
cpp_new_line(L) :- ( nb_current('$cpp_in_lib', no), nb_current('$cpp_line', L0), integer(L0) -> L = L0 ; L = 0 ).
%% ... OF A CLASS THAT THE PROGRAM DECLARES AND DOES NOT DEFINE (1.6.61; [expr.new]/1): clang++'s `allocation of incomplete type
%% 'Fwd'', where it was the lowering's `sizeof' words of the size it allocates, the class's names noted before the
%% desugaring (ir_cpp_note_tags/1). A plain aggregate, which the desugaring registers as no class, has its members in the
%% tag table: the rule's first form refused `new P(7, 8)' of a defined one. The program's code alone
cpp_new_incomplete(T0) :- cpp_bef_type(T0, _, W), !, cpp_refuse_prog(incomplete_new(W)).
cpp_new_incomplete(T0) :- nb_getval('$cpp_in_lib', no), T0 = base(_, [typedef(TI)]), compound(TI), catch(cpp_type(T0, T), _, fail), T = base(_, [typedef(N)]), ( cpp_undef_inst(N) -> C = undef(N) ; cpp_spec_undefined(N), C = fwd(N) ), !, ( C = fwd(_) -> dr_class_spelled(N, W), cpp_refuse_prog(incomplete_new(W)) ; cpp_inc_refuse(new, C) ).
cpp_new_incomplete(T) :- nb_getval('$cpp_in_lib', no), T = base(_, [typedef(N)]), atom(N), ir_cpp_class_spelled(N), \+ cpp_class_of_type(T, _), \+ catch(cpp_class_l(N, _), _, fail), \+ catch(ccl_tag(N, _), _, fail), \+ cpp_new_nested(T), !,
    cpp_refuse_prog(incomplete_new(N)).
%% ... BUT A NESTED CLASS BY ITS NAME IN A MEMBER DEFINED OUT OF ITS CLASS IS NONE (1.6.214; [basic.scope.class], [class.nest]/3): `S::S() : p(new
%% Impl) { }' of `struct S { struct Impl; Impl *p; S(); };', Impl defined in S or after it, was `allocation of incomplete type 'Impl''
cpp_new_nested(T) :- catch(cpp_type(T, T1), _, fail), T1 = base(_, [S]), compound(S), arg(1, S, N1), atom(N1), T1 \=@= T, ( S = typedef(_), catch(cpp_class_l(N1, _), _, fail) -> true ; catch(ccl_tag(N1, Ms), _, fail), is_list(Ms) ), !.
%% `new T()' and `new T{}' VALUE-INITIALIZE (0.127; [expr.new]/24, [dcl.init]/8): a scalar is its zero and a type with nothing to
%% construct every byte zero (the zeroed block, whose own fields the check takes as null), a class whose default constructor is not
%% user-provided zeroed BEFORE that constructor runs. `new T' alone, the reader's `new_default(T)', default-initializes: the
%% constructor, or the block's bytes as they are. Both were malloc's bytes: `new int()' over reused memory was garbage, as was the
%% member of `new R()' that R's implicit constructor leaves alone.
cpp_new_default(Spec, T, E) :- cpp_class_of_type(T, C), cpp_has_ctors(C), \+ cpp_trivial_default(C), !, cpp_new_ctor(Spec, garbage, T, C, [], E).
cpp_new_default(Spec, T, E) :- ccl_gensym('$new', P), cpp_new_block(Spec, T, garbage, P, [], E).
cpp_new_ctor(Spec, _, T, C, [V], E) :- ccl_gensym('$new', P), ( cpp_born_elided(V, C, V1) -> S = expr(0, born(deref(id(P)), V1)) ; catch(cpp_class_of_type_of(V, VC), _, fail), VC == C, cpp_prvalue_in_place(V, deref(id(P)), S) ), !, cpp_new_block(Spec, T, garbage, P, [S], E).   % `new S(mk(6))', `new S(S(9))': the prvalue is the new object (1.6.196, cpp_born_value/2), where a copy constructor ran and the value's destructor
cpp_new_ctor(Spec, Mode, T, C, As00, E) :- cpp_list_copy_args(C, As00, As), !, cpp_new_ctor(Spec, Mode, T, C, As, E).   % (1.6.250)
cpp_new_ctor(Spec, Mode, T, C, As00, E) :- cpp_copy_init_conv(ctor(As00), T, C, As00, As), As \== As00, !, cpp_new_ctor(Spec, Mode, T, C, As, E).   % ... and what it gives is the object, elided (1.6.196)
cpp_new_ctor(Spec, Mode, T, C, As, E) :-   % a value that only its conversion function makes the class (1.6.113): `new Plain(Conv{})'
    length(As, N), ( cpp_ctor(C, As, Name) -> true ; cpp_refuse_noctor(C, As, N) ), cpp_fill_defaults(Name, As, As0), cpp_ref_args_of(Name, As0, As1), ccl_gensym('$new', P),
    cpp_copies(call(id(Name), [id(P)|As1]), Call), Ctor = expr(0, Call),   % ... ITS ARGUMENTS CONVERTED AND COPIED AS A LOCAL'S ARE (1.6.113; [expr.new]/24, [dcl.init]/17.6.2): `new B(t)' of a class `t' through its
                                                                           % `operator int()' was `no conversion from 'T' to 'int'', a global `B q(t);' too, and a class taken by value was the caller's bytes, its copy constructor never run   % A CONSTRUCTOR THAT THROWS GIVES THE BLOCK BACK ([expr.new]/26; 0.201, its deallocation function's since 0.202): the unwinding's cleanup only (cpp_new_block/6)
    ( Mode == zeroed, cpp_zero_not_null(T, deref(id(P)), Null) -> Inits = [Null, Ctor] ; Inits = [Ctor] ),
    cpp_new_block(Spec, T, Mode, P, Inits, E).
cpp_new_zeroed(Spec, T, E) :- \+ ccl_resolve_type(T, arr(_, _)), cpp_scalar_type(T), cpp_zero_of(T, Z), !,
    ccl_gensym('$new', P), cpp_init_place(T, deref(id(P)), Pl), cpp_new_block(Spec, T, garbage, P, [expr(0, assign('=', Pl, Z))], E).
cpp_new_zeroed(Spec, T, E) :- ccl_gensym('$new', P), ( cpp_zero_not_null(T, deref(id(P)), Null) -> Inits = [Null] ; Inits = [] ), cpp_new_block(Spec, T, zeroed, P, Inits, E).
%% A TYPE WHOSE ZERO BYTES ARE NOT ITS ZERO (0.161): one that holds a pointer to a data member, whose null is -1 (ir_null_const/3) --
%% its object zero-initialized by calloc or memset is given the type's zero after the bytes, a compound literal with no items, which the
%% lowering spells with the -1s; an array of them keeps the bytes
cpp_zero_not_null(T, Place, expr(0, assign('=', Place, compound_lit(T, init([]))))) :- \+ ccl_resolve_type(T, arr(_, _)), ir_nonzero_null(T).
%% PLACEMENT NEW constructs WHERE IT IS TOLD and allocates nothing: `::new ((void *) p) T(args)', which is what
%% `std::__construct_at' is and what every libc++ container makes its elements with. Read as the allocating new it
%% looks like, it called malloc and dropped the block: a vector's size grew and its elements were never stored.
cpp_new_at(Ps, T, As, E) :- cpp_new_at(value, Ps, T, As, E).
cpp_new_at(Init, Ps, T, As00, E) :- cpp_class_of_type(T, C), cpp_has_ctors(C), ( nb_current('$cpp_copy_init', C) -> How = copied ; How = ctor(As00) ), cpp_copy_init_conv(How, T, C, As00, As), As \== As00, !, cpp_new_at(Init, Ps, T, As, E).   % a value that only its conversion function makes the class (1.6.113): a global's `Plain g = Conv{};', a copy-initialization, which asks the conversion function where no constructor takes the value AS IT IS (1.6.214; [over.match.copy]): `Plain g = Both{8};' over `Both::operator int()' too was Plain(int)'s 8, a wrong value with no word
cpp_new_at(_, [P], T, As, stmt_expr(block([declaration(0, none, PT, [var(N, PT, cast(PT, P))])|Ss]))) :-   % AN AGGREGATE CLASS FROM VALUES (cpp_paren_aggregate/2, 0.197): `v.emplace_back(14)' places it so (std::construct_at)
    cpp_class_of_type(T, C), cpp_paren_aggregate(T, As), !,
    ccl_gensym('$at', N), PT = ptr([], T), ccl_declare(N, PT), cpp_class_l(C, cls(_, Data, _, _, _)),
    cpp_agg_asked_vals(Data, As, deref(id(N)), 0, Inits), append(Inits, [expr(0, id(N))], Ss).
cpp_new_at(_, [P], T, [V], stmt_expr(block([declaration(0, none, PT, [var(N, PT, cast(PT, P))]), expr(0, born(deref(id(N)), V1)), expr(0, id(N))]))) :-   % ... nor over a call's prvalue of the class, which is the object (1.6.196, cpp_born_value/2)
    cpp_class_of_type(T, C), cpp_has_ctors(C), cpp_born_elided(V, C, V1), !, ccl_gensym('$at', N), PT = ptr([], T), ccl_declare(N, PT).
cpp_new_at(_, [P], T, [V], stmt_expr(block([declaration(0, none, PT, [var(N, PT, cast(PT, P))]), S, expr(0, id(N))]))) :-   % ... nor over a temporary of the class, `new M[2]{M(30), 31}' (1.6.196)
    cpp_class_of_type(T, C), cpp_has_ctors(C), catch(cpp_class_of_type_of(V, VC), _, fail), VC == C, ccl_gensym('$at', N), cpp_prvalue_in_place(V, deref(id(N)), S), !, PT = ptr([], T), ccl_declare(N, PT).
cpp_new_at(Init, [P], T, As, stmt_expr(block([declaration(0, none, PT, [var(N, PT, cast(PT, P))])|Ss]))) :-
    cpp_class_of_type(T, C), cpp_has_ctors(C), \+ cpp_trivial_copy_init(C, As), \+ ( As == [], cpp_trivial_default(C) ), !,
    length(As, K), ( cpp_ctor(C, As, CName) -> true ; cpp_refuse_noctor(C, As, K) ), cpp_fill_defaults(CName, As, As0), cpp_ref_args_of(CName, As0, As1), cpp_copies(call(id(CName), [id(N)|As1]), Call),   % ... and converted (1.6.113)   % the copy pass, as a temporary's constructor call has it (0.83): a converting constructor's argument
    ccl_gensym('$at', N), PT = ptr([], T),
    ( Init == value, As == [], cpp_value_zeroes(C) -> ( cpp_zero_not_null(T, deref(id(N)), Nl) -> Ns = [Nl] ; Ns = [] ), append([expr(0, call(id(memset), [id(N), int(0), sizeof_type(T)]))|Ns], [expr(0, Call), expr(0, id(N))], Ss) ; Ss = [expr(0, Call), expr(0, id(N))] ).   % `new (p) T()' zeroes a class whose default constructor is not user-provided (0.127); a pointer to a data member's zero is -1 (0.161)
cpp_new_at(default, [P], T, [], stmt_expr(block([declaration(0, none, PT, [var(N, PT, cast(PT, P))]), expr(0, id(N))]))) :- !,   % `new (p) T' with nothing to construct: its bytes as they are ([dcl.init]/7; 0.127)
    ccl_gensym('$at', N), PT = ptr([], T).
cpp_new_at(_, [P], T, As, stmt_expr(block([declaration(0, none, PT, [var(N, PT, cast(PT, P))]), expr(0, assign('=', Pl, V)), expr(0, id(N))]))) :-
    cpp_placed_value(T, As, V), !,
    ccl_gensym('$at', N), PT = ptr([], T), cpp_init_place(T, deref(id(N)), Pl).
cpp_new_at(_, Ps, T, As, _) :- length(Ps, NP), length(As, NA), cpp_refuse(0, placement_new(T, NP, NA)).
%% WHAT A PLACEMENT NEW STORES where no constructor runs ([expr.new]/24, [dcl.init]): with no argument the type
%% VALUE-INITIALIZED -- a scalar's zero, a struct's or a union's every byte zero (`new (p) T' alone, which leaves the
%% bytes, is the reader's `new_default(T)' since 0.127); one value of the type itself, or a scalar's one value,
%% copied; anything else a struct's items, braced or (C++20) in parentheses. A plain struct had taken the scalar
%% zero of cpp_zero_of/2, an `int' stored into a struct (0.112; test/cpp/run/placeplain.cpp).
cpp_placed_value(T, [], V) :- !, \+ ccl_resolve_type(T, arr(_, _)), ( cpp_record_type(T) -> V = compound_lit(T, init([])) ; \+ cpp_class_of_type(T, _), cpp_zero_of(T, V) ).
cpp_placed_value(T, [V0], V) :- ( \+ cpp_record_type(T) ; cpp_same_record(T, V0) ), !, V = V0.
cpp_placed_value(T, As, compound_lit(T, IS)) :- cpp_record_type(T), \+ ccl_resolve_type(T, arr(_, _)), findall(item([], A), member(A, As), Is0), cpp_list_sans_empty(keep, T, init(Is0), IL), cpp_set_items(IL, T, IS).
cpp_record_type(T) :- catch(ccl_resolve_type(T, base(_, Sp)), _, fail), ( memberchk(struct(_, _), Sp) ; memberchk(union(_, _), Sp) ; memberchk(class(_, _, _, _), Sp) ), !.
cpp_same_record(T, V) :- ( ccl_type_of(V, VT0), VT0 \== unknown -> true ; catch(cpp_arg_type(V, VT0), _, fail) ), VT0 \== unknown, ccl_unref(VT0, VT), catch(( cpp_same_type(VT, T) ; cpp_same_unqualified(VT, T) ), _, fail), !.   % a CONST value of the class is the class's value too (its cv is no other type); the value's type read off its DESUGARED form where the inference has none (0.122): `std::construct_at(p, std::forward<const S &>(x))' of a plain struct had a call for its argument, took it for the first item of a braced list, and stored a struct into an int
%% A VALUE OF THE CLASS ITSELF placed where the class writes no copy or move constructor of its own (`= default', or
%% none) and holds nothing that needs one is the IMPLICIT one, a copy of the bytes ([class.copy.ctor]/14): a map's
%% node takes its `pair<int, int>' so, through std::__construct_at. A class whose members have constructors of
%% their own waits for the memberwise one (not done).
cpp_trivial_copy_init(C, [E]) :- cpp_class_of_type_of(E, C), \+ cpp_copy_ctor(C, _), \+ cpp_dtor(C, _), \+ cpp_implicit_ctor_needed(C).
%% `delete p' ([expr.delete]/6-11; 0.202): where p is not null, the object's destructor, then the deallocation function --
%% the class's own unless `::delete', else the global one (cpp_usual_delete/7). A class with a VIRTUAL DESTRUCTOR is deleted by
%% its deleting destructor through the table (the Itanium ABI's D0, cpp_d0_fn/4): the dynamic type's destructor and the dynamic
%% type's deallocation function over the complete object, which a secondary table's thunk finds; `::delete' of one is the complete
%% object's destructor and the global function over the address its table's offset-to-top gives (delete_poly, 0.108). A
%% DESTROYING delete (C++20, [expr.delete]/9) runs in place of the destructor. The pointer is a name or a temporary of its own
%% (cpp_delete_operand/3): the check frees a borrow otherwise.
cpp_delete(_, X, _) :- cpp_delete_word(X), fail.
cpp_delete(G, X, E) :- cpp_pointee_class_of(X, C), cpp_slot(C, '$dtor', 0, _), !, cpp_dtor(C, DName), cpp_delete_operand(X, Pre, Q),
    (   G == no -> cpp_slot(C, '$dtor_del', 0, Slot), cpp_dispatch(Q, C, Slot, [], D0), D = dealloc(D0, none, Q)
    ;   cpp_destroy(Q, C, DName, D1), ( cpp_alloc_align(base([], [typedef(C)]), A) -> AA = ulong(A) ; AA = none ), D = delete_poly(Q, D1, AA) ),
    cpp_delete_expr(Pre, D, E).
cpp_delete(_, X, _) :- cpp_delete_inc(X), fail.
cpp_delete(G, X, E) :- cpp_delete_pointee(X, T), ( cpp_own_member_place(X) -> Pre = [], Q = X ; cpp_delete_operand(X, Pre, Q) ), cpp_usual_delete(G, delete, T, Q, sizeof_type(T), Free, K),
    (   K = cls([objptr, destroying|_]) -> D = dealloc(none, Free, Q)
    ;   cpp_class_of_type(T, C), cpp_dtor(C, DName) -> cpp_destroy(Q, C, DName, D1), D = dealloc(D1, Free, Q)
    ;   D = dealloc(none, Free, Q) ),
    cpp_delete_expr(Pre, D, E).
%% A DELETE THROUGH A POINTER TO A CLASS THAT HAS VIRTUAL FUNCTIONS AND NO VIRTUAL DESTRUCTOR (1.6.214; clang's CheckVirtualDtorCall): of an abstract
%% class always, of another under -Wall; none of a final class
cpp_delete_word(X) :- nb_getval('$cpp_in_lib', no), cpp_pointee_class_of(X, C), cpp_polymorphic(C), \+ catch(cpp_slot(C, '$dtor', 0, _), _, fail), \+ '$cpp_final'(C), \+ cpp_lib_class(C), ir_type_aka(base([], [typedef(C)]), A),
    (   cpp_abstract_class(C) -> atomic_list_concat(['delete called on ''', A, ''' that is abstract but has non-virtual destructor'], W), cpp_warn(say(W, ' [-Wdelete-abstract-non-virtual-dtor]', []))
    ;   nb_current('$dr_wextra', yes), wx_on('delete-non-abstract-non-virtual-dtor'), atomic_list_concat(['delete called on non-final ''', A, ''' that has virtual functions but non-virtual destructor'], W), cpp_warn(say(W, ' [-Wdelete-non-abstract-non-virtual-dtor]', [])) ).
cpp_delete_expr([], D, D) :- !.
cpp_delete_expr(Pre, D, stmt_expr(block(Ss))) :- append(Pre, [expr(0, D)], Ss).
%% an own member by its name, `delete m;' in a member function (1.6.214): the member itself is given back, whose record's fields the function has freed by it, `free(m->body)'; under
%% another name they were `owner leaked'
cpp_own_member_place(X) :- ( X = arrow(id(_), F) ; X = member(id(_), F) ), atom(F), catch(ccl_type_of(X, T), _, fail), T \== unknown, ck_own_type(T).
cpp_delete_operand(X, [], X) :- ( X = id(_) -> true ; X = cast(ptr([], _), id(_)) ), !.   % (a pointer to an array's, by its elements, 1.6.219, cpp_delete_rows/2)
cpp_delete_operand(X, [declaration(0, none, PT, [var(P, PT, X1)])], id(P)) :- ( ccl_type_of(X, PT), PT \== unknown -> true ; PT = ptr([], base([], [void])) ), ccl_gensym('$del', P),
    ( ck_own_type(PT), ( X = index(_, _) ; X = member(_, _) ; X = arrow(_, _) ) -> X1 = move(X) ; X1 = X ).   % an owner's place gives its pointer away (1.6.214): `delete v[i].p' was `a borrow stored where it cannot be followed'
%% ... of a class that is not complete, clang++'s warning, and of a class template's that nothing defines its error (1.6.214; [expr.delete]/5)
cpp_delete_inc(X) :- nb_getval('$cpp_in_lib', no), cpp_delete_pointee(X, T), cpp_inc_class(T, C), ( C = fwd(N) -> atomic_list_concat(['deleting pointer to incomplete type \'', N, '\' is incompatible with C++2c and may cause undefined behavior'], W), cpp_warn(say(W, ' [-Wdelete-incomplete]', [tag(N)])) ; cpp_inc_refuse(delete, C) ).
cpp_delete_pointee(X, T) :- catch(( ccl_type_of(X, PT0), ccl_resolve_type(PT0, ptr(_, T)) ), _, fail), !.
cpp_delete_pointee(_, base([], [void])).
cpp_destroy(P, C, _, E) :- cpp_slot(C, '$dtor', 0, Slot), !, cpp_dispatch(P, C, Slot, [], E).
cpp_destroy(P, _, DName, call(id(DName), [P])).

%% ---- THE ALLOCATION FUNCTIONS (0.202) ------------------------------------------------------------------------------
%% A new-expression OBTAINS ITS STORAGE BY CALLING AN ALLOCATION FUNCTION, and a delete-expression gives it back by a
%% DEALLOCATION FUNCTION ([expr.new]/9, /12, [expr.delete]/9, [basic.stc.dynamic], [class.free]): for a class type not
%% written `::new', the class's own if it or a base declares one, else the global one -- the program's where it replaces it
%% ([replacement.functions]), else the library's. Every `new' was malloc and every `delete' free (M6): a program's
%% `operator new' was never called, nor a class's, nor the matching delete where a constructor throws, and an alignment past
%% 16 was never asked for. The global replaceable functions are their Itanium symbols (`_Znwm' ..., cpp_free_operator/3), so a
%% program's replaces the library's at the link as clang's does. What a new-expression makes is `alloc(Mode, T, Call)', T's
%% block from Call (Mode garbage, or zeroed(Size) for value-initialization's zero bytes, nzeroed(Size) under a function that
%% may answer null), and a delete-expression's `dealloc(Destroy, Free, X)': where X is not null, its destructor, then its
%% deallocation -- which the check reads as the allocation and the free they are.
cpp_alloc_op(new).  cpp_alloc_op('new[]').  cpp_alloc_op(delete).  cpp_alloc_op('delete[]').
cpp_dealloc_kind(new, delete).  cpp_dealloc_kind('new[]', 'delete[]').
cpp_new_form(new(_, _)).  cpp_new_form(new_brace(_, _)).  cpp_new_form(new_default(_)).  cpp_new_form(new_array(_, _)).  cpp_new_form(new_array_init(_, _, _)).
cpp_new_form(new_at(_, _)).  cpp_new_form(delete(_)).  cpp_new_form(delete_array(_)).
%% A const OBJECT THAT A new-expression LEAVES WITH NO INITIALIZER IS REFUSED, AS A DECLARED ONE IS ([dcl.init.general]/8; 1.6.291): `new const int' and `new const int[2]' built, the value what the storage held
cpp_new_const(N, T, W) :- nonvar(T), ( N = new_array(_, B) -> catch(ccl_const_eval(B, K), _, fail), integer(K), T1 = arr(int(K), T) ; T1 = T ), catch(once(ccl_resolve_type(T, R)), _, fail), ( R = base(Q, _) ; R = ptr(Q, _) ), is_list(Q), memberchk(const, Q),
    ( ( R = ptr(_, _) ; ccl_is_arith(R) ) -> ir_type_aka(T1, A), W = default_const_init(A) ; catch(cpp_const_class_default(T1, W), _, fail) ).
%% the replaceable forms by their parameters' kinds ([new.delete.single], [new.delete.array]), and their symbols; then the reserved
%% placement forms, which libc++ defines inline ([new.delete.placement])
cpp_alloc_sym(new, [size], '_Znwm').
cpp_alloc_sym(new, [size, align], '_ZnwmSt11align_val_t').
cpp_alloc_sym(new, [size, nothrow], '_ZnwmRKSt9nothrow_t').
cpp_alloc_sym(new, [size, align, nothrow], '_ZnwmSt11align_val_tRKSt9nothrow_t').
cpp_alloc_sym('new[]', [size], '_Znam').
cpp_alloc_sym('new[]', [size, align], '_ZnamSt11align_val_t').
cpp_alloc_sym('new[]', [size, nothrow], '_ZnamRKSt9nothrow_t').
cpp_alloc_sym('new[]', [size, align, nothrow], '_ZnamSt11align_val_tRKSt9nothrow_t').
cpp_alloc_sym(delete, [ptr], '_ZdlPv').
cpp_alloc_sym(delete, [ptr, size], '_ZdlPvm').
cpp_alloc_sym(delete, [ptr, align], '_ZdlPvSt11align_val_t').
cpp_alloc_sym(delete, [ptr, size, align], '_ZdlPvmSt11align_val_t').
cpp_alloc_sym(delete, [ptr, nothrow], '_ZdlPvRKSt9nothrow_t').
cpp_alloc_sym(delete, [ptr, align, nothrow], '_ZdlPvSt11align_val_tRKSt9nothrow_t').
cpp_alloc_sym('delete[]', [ptr], '_ZdaPv').
cpp_alloc_sym('delete[]', [ptr, size], '_ZdaPvm').
cpp_alloc_sym('delete[]', [ptr, align], '_ZdaPvSt11align_val_t').
cpp_alloc_sym('delete[]', [ptr, size, align], '_ZdaPvmSt11align_val_t').
cpp_alloc_sym('delete[]', [ptr, nothrow], '_ZdaPvRKSt9nothrow_t').
cpp_alloc_sym('delete[]', [ptr, align, nothrow], '_ZdaPvSt11align_val_tRKSt9nothrow_t').
cpp_alloc_sym(new, [size, ptr], '_ZnwmPv').
cpp_alloc_sym('new[]', [size, ptr], '_ZnamPv').
cpp_alloc_sym(delete, [ptr, ptr], '_ZdlPvS_').
cpp_alloc_sym('delete[]', [ptr, ptr], '_ZdaPvS_').
%% a parameter list's kinds: the size (std::size_t), the alignment (std::align_val_t), the nothrow tag (const std::nothrow_t &), the
%% destroying tag (std::destroying_delete_t), a pointer to void, a pointer to an object (a destroying delete's), anything else
cpp_alloc_shape([], []).
cpp_alloc_shape([P|Ps], [K|Ks]) :- nonvar(P), cpp_param_type_of(P, T), nonvar(T), cpp_alloc_kind(T, K), cpp_alloc_shape(Ps, Ks).
cpp_alloc_kind(T, K) :- once(cpp_alloc_kind_(T, K)).
cpp_alloc_kind_(ref(_, T), nothrow) :- cpp_alloc_named(T, nothrow_t).
cpp_alloc_kind_(T, align) :- cpp_alloc_named(T, align_val_t).
cpp_alloc_kind_(T, destroying) :- cpp_alloc_named(T, destroying_delete_t).
cpp_alloc_kind_(ptr(_, base(_, [void])), ptr).
cpp_alloc_kind_(ptr(_, _), objptr).
cpp_alloc_kind_(T, size) :- cpp_alloc_named(T, size_t).
cpp_alloc_kind_(T, size) :- catch(ccl_resolve_type(T, base(_, S)), _, fail), msort(S, [long, unsigned]).
cpp_alloc_kind_(_, other).
cpp_alloc_named(base(_, [typedef(N)]), L) :- ( atom(N) -> N == L ; N = scoped(_, L1), L1 == L ), !.
cpp_alloc_named(base(_, [Sp]), L) :- ( Sp = enum(L1, _) ; Sp = enum_class(L1, _) ; Sp = struct(L1, _) ; Sp = class(_, L1, _, _) ), L1 == L, !.
%% an argument's kind, by the type the desugaring gives it: an integer is a size
cpp_arg_kinds([], []).
cpp_arg_kinds([A|As], [K|Ks]) :- cpp_arg_kind(A, K), cpp_arg_kinds(As, Ks).
cpp_arg_kind(A, K) :- ( catch(cpp_arg_type(A, T0), _, fail), T0 \== unknown, ccl_unref(T0, T) -> once(cpp_arg_kind_(T, K)) ; K = other ).
cpp_arg_kind_(T, nothrow) :- cpp_alloc_named(T, nothrow_t).
cpp_arg_kind_(T, align) :- cpp_alloc_named(T, align_val_t).
cpp_arg_kind_(T, destroying) :- cpp_alloc_named(T, destroying_delete_t).
cpp_arg_kind_(T, ptr) :- catch(ccl_resolve_type(T, R), _, fail), ( R = ptr(_, _) ; R = arr(_, _) ), !.
cpp_arg_kind_(T, size) :- catch(ccl_resolve_type(T, R), _, fail), ccl_is_integer(R), !.
cpp_arg_kind_(_, other).
%% THE USUAL DEALLOCATION FUNCTIONS ([basic.stc.dynamic.deallocation]/3), whose first parameter is the block given back: an OWNER to
%% the safe part, its body frees it -- `void operator delete(void *p) noexcept { free(p); }' was refused `a borrow consumed'. A
%% placement deallocation function's first parameter is as the program writes it.
cpp_alloc_own_params(Where, Op, Ps0, Ps) :- memberchk(Op, [delete, 'delete[]']), cpp_alloc_shape(Ps0, Sh), cpp_alloc_usual(Where, Sh), Ps0 = [param(PT0, N)|Rest], cpp_own_pointer(PT0, PT), !, Ps = [param(PT, N)|Rest].
cpp_alloc_own_params(_, _, Ps, Ps).
cpp_alloc_usual(_, Sh) :- memberchk(Sh, [[ptr], [ptr, size], [ptr, align], [ptr, size, align]]), !.
cpp_alloc_usual(global, Sh) :- memberchk(Sh, [[ptr, nothrow], [ptr, align, nothrow]]), !.
cpp_alloc_usual(class, [objptr, destroying|Ks]) :- memberchk(Ks, [[], [size], [align], [size, align]]).
cpp_own_pointer(ptr(Q, base(Q2, S)), ptr(Q, base(Q3, S))) :- ( memberchk(own, Q2) -> Q3 = Q2 ; Q3 = [own|Q2] ).
%% ... at namespace scope, before the namespaces are resolved: a function or a declaration of one, a class's defined out of it
cpp_alloc_units([], []).
cpp_alloc_units([unit(Is0)|Us0], [unit(Is)|Us]) :- !, cpp_alloc_items(Is0, Is), cpp_alloc_units(Us0, Us).
cpp_alloc_units([U|Us0], [U|Us]) :- cpp_alloc_units(Us0, Us).
cpp_alloc_items([], []).
cpp_alloc_items([I0|Is0], [I|Is]) :- cpp_alloc_item(I0, I), cpp_alloc_items(Is0, Is).
cpp_alloc_item(function(L, Sto, R, operator(Op), Ps0, V, B), function(L, Sto, R, operator(Op), Ps, V, B)) :- !, cpp_alloc_own_params(global, Op, Ps0, Ps).
cpp_alloc_item(function(L, Sto, R, scoped(P, operator(Op)), Ps0, V, B), function(L, Sto, R, scoped(P, operator(Op)), Ps, V, B)) :- !, cpp_alloc_own_params(class, Op, Ps0, Ps).
cpp_alloc_item(declaration(L, Sto, T, Vs0), declaration(L, Sto, T, Vs)) :- !, cpp_alloc_vars(Vs0, Vs).
cpp_alloc_item(namespace(L, N, Is0), namespace(L, N, Is)) :- !, cpp_alloc_items(Is0, Is).
cpp_alloc_item(extern_c(L, Is0), extern_c(L, Is)) :- !, cpp_alloc_items(Is0, Is).
cpp_alloc_item(include(L, S, file(P, raw, unit(Js0))), include(L, S, file(P, raw, unit(Js)))) :- !, cpp_alloc_items(Js0, Js).   % the program's own header, read whole
cpp_alloc_item(I, I).
cpp_alloc_vars([], []).
cpp_alloc_vars([var(operator(Op), fn(R, Ps0, V), I)|Vs0], [var(operator(Op), fn(R, Ps, V), I)|Vs]) :- !, cpp_alloc_own_params(global, Op, Ps0, Ps), cpp_alloc_vars(Vs0, Vs).
cpp_alloc_vars([X|Vs0], [X|Vs]) :- cpp_alloc_vars(Vs0, Vs).
%% THE IMPLICIT DECLARATIONS ([basic.stc.dynamic]/2): the replaceable functions are declared in every unit -- here under their symbols,
%% where nothing declared them (the program's replacement, <new>) -- the size and the alignment unsigned longs, a deallocation
%% function's block an owner
cpp_alloc_declare_implicit :- forall(( cpp_alloc_sym(Op, Sh, F), \+ memberchk(Sh, [[size, ptr], [ptr, ptr]]), \+ ccl_gdeclared(F, _) ), ( cpp_alloc_decl_type(Op, Sh, T), ccl_gdeclare([F-T]) )).
cpp_alloc_decl_type(Op, Sh, fn(R, Ps, false)) :- ( memberchk(Op, [new, 'new[]']) -> R = ptr([], base([], [void])) ; R = base([], [void]) ), cpp_alloc_decl_params(Sh, 1, Ps).
cpp_alloc_decl_params([], _, []).
cpp_alloc_decl_params([K|Ks], I, [param(T, N)|Ps]) :- cpp_alloc_decl_param(K, T), atom_concat('$a', I, N), I1 is I + 1, cpp_alloc_decl_params(Ks, I1, Ps).
cpp_alloc_decl_param(size, base([], [unsigned, long])).
cpp_alloc_decl_param(align, base([], [unsigned, long])).
cpp_alloc_decl_param(nothrow, ref([], base([const], [typedef(nothrow_t)]))).
cpp_alloc_decl_param(ptr, ptr([], base([own], [void]))).
%% the class whose allocation or deallocation functions of kind Op a new- or a delete-expression of class C finds ([class.free]: in the class,
%% else its bases, as a member's name is)
cpp_alloc_owner(C, Op, C) :- '$cpp_alloc_m'(C, Op), !.
cpp_alloc_owner(C, Op, O) :- cpp_base_scope(C, B), cpp_alloc_owner(B, Op, O), !.
cpp_alloc_class_of(T, C) :- catch(cpp_class_of_type(T, C), _, fail), !.
%% a type of NEW-EXTENDED ALIGNMENT ([basic.align]/3, [expr.new]/19): past __STDCPP_DEFAULT_NEW_ALIGNMENT__, 16 here as in clang
cpp_alloc_align(T, A) :- catch(( ccl_resolve_type(T, R), ccl_size_align(R, _, A) ), _, fail), A > 16.
cpp_align_value(A, cast(base([], [typedef(align_val_t)]), ulong(A))).
%% THE NEW-EXPRESSIONS: Spec = aspec(Kind, Global, Placement), the placement arguments desugared once
%% A NEW-EXPRESSION OF THE PROGRAM'S CLASS WHOSE DEFAULT CONSTRUCTOR IS NOT THERE, AND AN ARRAY'S WHOSE DESTRUCTOR IS NOT (1.6.55;
%% cpp_default_ctor_fault/3, cpp_dtor_fault/2): `new T', `new T()' and `new T[n]' were built as C builds a struct -- an array's
%% elements are destroyed where a later one's construction throws ([expr.new]/22), a single object never by its new-expression.
%% clang++'s words, an array's type by its bound, `X[]' where the bound is no constant
%% A NEW-EXPRESSION OF AN ARRAY TYPE BY ITS NAME IS THE ARRAY'S (1.6.219; [expr.new]/6): `new A2' and `new A2{1, 2}' over `typedef int A2[2];' are `new int[2]' and `new int[2]{1, 2}', an `int *'; they were `cannot initialize a
%% variable of type 'int *' with an rvalue of type 'A2 *'' and `not lowered yet: new_with_constructor(...)', valid programs. AND AN ARRAY OF ARRAYS OF OBJECTS HAS EACH OBJECT CONSTRUCTED, and its cookie counts them ([expr.new]/10,
%% [expr.delete]/6; Itanium 2.7): `new S[3][2]' over `S() { ... }' built with no word and ran no constructor, and `delete[]' of it no destructor
cpp_new_expr(_, _, _, N, _) :- nb_current('$cpp_uneval', yes), nb_getval('$cpp_in_lib', no), cpp_new_list_bad(N), !, cpp_refuse_stmt(fault(['no matching constructor for initialization'])).   % `decltype(new T{dv<U>()})' (1.6.294, cpp_list_bad/4)
cpp_new_expr(Ctx, G, Ps, N0, E) :- cpp_new_converted(N0, N), !, cpp_new_expr(Ctx, G, Ps, N, E).   % `new P(q)' over a class with no constructor of its own and a value that converts to it (1.6.294)
cpp_new_expr(Ctx, G, Ps, N0, E) :- cpp_new_counted(N0, N1), !, cpp_new_expr(Ctx, G, Ps, N1, E).
cpp_new_expr(Ctx, G, Ps, N0, E) :- cpp_new_named_array(N0, N1), !, cpp_new_expr(Ctx, G, Ps, N1, E).
cpp_new_expr(Ctx, G, Ps, N0, E) :- cpp_new_nested(N0, T, N1), !, cpp_new_expr(Ctx, G, Ps, N1, E1), ( E1 = stmt_expr(block(Ss)), append(Ss1, [expr(L, V)], Ss) -> append(Ss1, [expr(L, cast(ptr([], T), V))], Ss2), E = stmt_expr(block(Ss2)) ; E = cast(ptr([], T), E1) ).
cpp_new_expr(Ctx, G, Ps, new(T0, [A]), E) :- nb_getval('$cpp_in_lib', no), catch(cpp_type(T0, T), error(not_lowered(_), _), fail), cpp_agg_value(A, T), !, cpp_new_expr(Ctx, G, Ps, new(T0, [cast(T, A)]), E).   % of a class that converts to the plain struct (1.6.214, cpp_agg_converts/2)
cpp_new_expr(_, _, _, N0, _) :- ( nb_getval('$cpp_in_lib', no) -> true ; cpp_new_own_class(N0) ), cpp_new_fault(N0, W), !, cpp_refuse_prog(W).
cpp_new_expr(_, _, _, N, _) :- nb_getval('$cpp_in_lib', no), cpp_new_node_type(N, _, T0), cpp_type_unknown(T0, W), !, cpp_refuse_prog(W).   % ... a type name that nothing declares (1.6.63, cpp_type_unknown/2)
cpp_new_expr(_, _, _, N, _) :- ( cpp_new_valued(N, T0, _) ; N = new_default(T0) ), cpp_new_incomplete(T0), !.   % a class that the program declares and does not define (1.6.61, cpp_new_incomplete/1)
%% A BRACED NEW OF A CLASS WITH AN INITIALIZER-LIST CONSTRUCTOR takes the list through it FIRST ([dcl.init.list]/3.7, [over.match.list]/1;
%% 1.6.62), as a braced temporary does (cpp_il_braced/3): `new std::vector<int>{4, 5, 6}' is three elements, where the reader's
%% `new T{args}' was `new T(args)' and the vector's constructors of three arguments were asked, `no_constructor(..., 3)'
cpp_new_expr(Ctx, G, Ps, new_brace(T0, As), E) :- As \== [], cpp_type(T0, T), cpp_class_of_type(T, C), findall(item([], V), member(V, As), Items), cpp_il_braced(C, Items, ET), !,
    cpp_check_access(Ctx, C, '$ctor'), cpp_il_of(C, cpp_init_list(Ctx, ET, Items, IL)), cpp_new(aspec(new, G, Ps), T, [IL], E).
cpp_new_expr(Ctx, G, Ps, new_brace(T0, [X]), E) :- \+ cpp_overload_marker(X), cpp_type(T0, T), cpp_braced_scalar_type(T), \+ cpp_class_of_type(T, _), !, cpp_new_expr(Ctx, G, Ps, new(T0, ['$narrow_checked'(T, X)]), E).   % a scalar's braced new, its narrowing asked (1.6.75)
cpp_new_expr(Ctx, _, _, new(T0, [A0]), _) :- nb_getval('$cpp_in_lib', no), A0 \= init(_), catch(cpp_type(T0, T), _, fail), T = base(_, _), catch(cpp_new_one_word(Ctx, T, A0, C), _, fail), !, cpp_refuse_stmt(no_matching_ctor(C)).   % `new Al(1)' over a plain record before C++20 (1.6.214)
cpp_new_expr(Ctx, G, Ps, N, E) :- cpp_new_valued(N, T0, As0), !, cpp_type(T0, T), ( As0 = [A0], nb_getval('$cpp_in_lib', no), cpp_overload_marker(A0) -> cpp_set_value(A0, T, A1), As = [A1] ; As = As0 ), cpp_exprs(Ctx, As, As10), ( As10 = [X0], nb_getval('$cpp_in_lib', no), catch(cpp_braced_scalar_type(T), _, fail) -> ( ( N = new_brace(_, _) ; As0 = ['$narrow_checked'(_, _)], once(ccl_resolve_type(T, RT0)), cpp_cast_kind(RT0, enum), \+ X0 = str(_) ) -> true ; cpp_int_ptr_check(new_value, T, X0) ), cpp_value_from(direct, T, X0, X9), As1 = [X9] ; N = new_brace(_, _), cpp_new_converted(T, As10, As1) -> true ; As1 = As10 ), ( N = new_brace(_, _) -> cpp_new_narrow(T, As1) ; nb_setval('$cpp_list_ctor', none) ), ( cpp_class_of_type(T, CN), \+ cpp_ctor_copies(CN, As1) -> cpp_check_access(Ctx, CN, '$ctor') ; true ), cpp_new(aspec(new, G, Ps), T, As1, E).
cpp_new_expr(Ctx, G, Ps, new_default(T0), E) :- !, cpp_type(T0, T), ( cpp_class_of_type(T, CN) -> cpp_check_access(Ctx, CN, '$ctor') ; true ), cpp_new_default(aspec(new, G, Ps), T, E).   % `new T' with no initializer (0.127)
%% `new T[n]' of a class that constructs or destroys, or that keeps a cookie (cpp_new_objects); `new T[n]()' AND `new T[n]{}'
%% VALUE-INITIALIZE every element ([expr.new]/24), which for a scalar and for a class with nothing to run is its zero bytes
%% (cpp_new_scalars); libc++'s `make_unique<_Tp[]>(__n)' is `unique_ptr<_Tp>(new _Up[__n]())'
cpp_new_expr(Ctx, G, Ps, new_array_init(T0, N, Items), E) :- cpp_type(T0, T), cpp_dropped_elem(T), !, cpp_new_count(Ctx, N, N1), cpp_new_dropped(Ctx, aspec('new[]', G, Ps), T, N1, Items, E).
cpp_new_expr(Ctx, G, Ps, new_array_init(T0, N, Items), E) :- cpp_type(T0, T), cpp_class_of_type(T, C), ( \+ cpp_trivial_class(C) ; cpp_agg_member_constructs(C) ; cpp_has_dmi(C) ; cpp_array_cookie(T, Ck), Ck > 0 ), !, cpp_new_count(Ctx, N, N1), cpp_new_objects(Ctx, aspec('new[]', G, Ps), T, C, N1, Items, E).
cpp_new_expr(Ctx, G, Ps, new_array_init(T0, N, Items0), E) :- !, cpp_type(T0, T), ( cpp_new_lit_long(T, N, Items0, W9) -> cpp_refuse_prog(W9) ; true ), ( member(I0, Items0), \+ I0 = item(_, _), cpp_item_elided(T, I0) -> cpp_elems_braced(T, Items0, Items) ; Items = Items0 ), ( nb_getval('$cpp_in_lib', no), catch(ccl_const_eval(N, KN), _, fail), integer(KN), length(Items, LN), LN > KN, \+ ( Items = [S9], nonvar(S9), ccl_string_item(S9) ) -> cpp_refuse_prog(excess_elements(array)) ; true ), cpp_new_count(Ctx, N, N1), cpp_new_scalars(Ctx, aspec('new[]', G, Ps), T, N1, Items, E).   % `new int[n]{a, b}': the items, the rest zero
cpp_new_expr(Ctx, G, Ps, new_array(T0, N), E) :- cpp_type(T0, T), cpp_class_of_type(T, C), ( \+ cpp_trivial_class(C) ; cpp_has_dmi(C) ; cpp_array_cookie(T, Ck), Ck > 0 ), !, cpp_new_count(Ctx, N, N1), cpp_new_objects(Ctx, aspec('new[]', G, Ps), T, C, N1, [], E).
cpp_new_expr(Ctx, G, Ps, new_array(T0, N), E) :- !, cpp_type(T0, T), cpp_new_count(Ctx, N, N1), cpp_new_scalars(Ctx, aspec('new[]', G, Ps), T, N1, none, E).
%% PLACEMENT: `new (p) T' over a pointer is the reserved form, which constructs where it is told and allocates nothing (cpp_new_at/4,
%% unless the class's own allocation function takes the pointer); any other placement is an allocation function's arguments
cpp_new_expr(Ctx, _, [], new_at([P], N0), _) :- nb_getval('$cpp_in_lib', no), cpp_placement_undeclared(Ctx, P, N0), !, ( functor(N0, NF, _), memberchk(NF, [new_array, new_array_init]) -> Op = 'new[]' ; Op = new ), cpp_refuse_prog(fault(['no matching \'operator ', Op, '\' function for non-allocating placement new expression; include <new>'])).
cpp_new_expr(Ctx, G, [], new_at(Ps, N0), E) :- !, cpp_exprs(Ctx, Ps, Ps1),
    (   cpp_reserved_placement(G, Ps1, N0) -> cpp_new_placed(Ctx, Ps1, N0, E)
    ;   cpp_new_expr(Ctx, G, Ps1, N0, E) ).
cpp_new_expr(Ctx, G, [], delete(X), E) :- !, cpp_expr(Ctx, X, X1), cpp_delete_fault(X1), cpp_dealloc_gone(G, X1, delete), cpp_delete_rows(X1, X2), ( X2 \== X1 -> cpp_delete_rows_warn(X1), cpp_delete_array(G, X2, E) ; ( cpp_pointee_class_of(X1, DC), cpp_dtor(DC, _) -> cpp_delete_access(Ctx, DC) ; true ), cpp_delete(G, X1, E) ).   % ... and where one is deleted (0.127)
cpp_new_expr(Ctx, G, [], delete_array(X), E) :- !, cpp_expr(Ctx, X, X0), cpp_delete_fault(X0), cpp_dealloc_gone(G, X0, 'delete[]'), cpp_delete_rows(X0, X1), cpp_delete_array(G, X1, E).
%% THE PLACEMENT FUNCTION IS <new>'s (1.6.223; [expr.new]/9, [new.delete.placement]): `new (&a) int' in a file that includes no header and declares no `operator new' of its own names a function
%% that nothing declares, clang++'s error with the header's name, and was built. A file that includes a header is asked nothing: which of them brings <new> is the library's
cpp_placement_undeclared(Ctx, P, N0) :- nb_current('$ccl_src_file', F), ( catch(dr_inc_lines(F, []), _, fail) -> true ; catch(pp_defined('_LIBCPP_VERSION'), _, fail), \+ ( member(G, ['_LIBCPP_NEW', '_LIBCPP___NEW_PLACEMENT_NEW_DELETE_H']), catch(pp_defined(G), _, fail) ), \+ catch(pp_defined('_LIBCPP___CXX03_NEW'), _, fail), \+ ( catch(dr_raw_tokens(F, TsR), _, fail), member(tok(pp, TxR, _), TsR), atom(TxR), sub_atom(TxR, _, _, _, include), sub_atom(TxR, _, _, _, '<new>') ) ),   % (or libc++'s headers that bring no <new>, by its guard, 1.6.284)
    catch(cpp_unevaluated(cpp_expr(Ctx, P, P1)), _, fail), catch(ccl_type_of(P1, T0), _, fail), catch(ccl_resolve_type(T0, T), _, fail), ( T = ptr(_, _) ; T = arr(_, _) ),
    nb_current('$ccl_placed_news', Pl), once(( member(Ps0, Pl), Ps0 =@= [P] )), catch(dr_file_tokens(F, Ts), _, fail), \+ append(_, [tok(_, operator, _), tok(_, new, _)|_], Ts),   % (one that the program writes: the desugaring's own places an object so, 1.6.224, 1.6.228)
    \+ ( cpp_nx_new_of(N0, T1, _), catch(cpp_type(T1, T2), _, fail), cpp_class_of_type(T2, C), cpp_nx_method_quals(C, operator(new), [_|_]) ), !.
%% the count of an array's new-expression, of which a class's value that no conversion function makes an integer is none (1.6.214; [expr.new]/8): `new int[s]' was
%% `no viable conversion from 'S' to 'unsigned long''
cpp_new_count(Ctx, N, N1) :- cpp_expr(Ctx, N, N0), ( nb_getval('$cpp_in_lib', no), catch(( cpp_arg_type(N0, T0), ccl_unref(T0, T1), cpp_rec_tag(T1, C), \+ cpp_lib_class(C) ), _, fail) ->
        ( catch(( cpp_scalar_conv(N0, N9) ; cpp_conv_to(N0, base([], [unsigned, long]), N9), N9 \== N0 ), _, fail) -> N1 = N9 ; catch(cpp_conv_any(C, scalar), _, fail) -> N1 = N0 ; ir_unqual(T1, T), ir_type_aka(T, A), cpp_refuse_stmt(new_size_type(A)) ) ; N1 = N0 ).
%% ... in a library's body over the program's class too (1.6.214): `std::make_unique<M>()' over a struct whose member's default constructor is deleted, or that holds a
%% const or a reference, was built with no word, the member as the zeroed storage held it, and `std::unique_ptr<D>' over `~D() = delete' destroyed nothing
cpp_new_converted(new_at(Ps, N0), new_at(Ps, N)) :- !, cpp_new_converted(N0, N).
cpp_new_converted(new(T0, [A]), new(T0, [cast(T, A)])) :- nb_getval('$cpp_in_lib', no), nonvar(A), A \= init(_), A \= cast(_, _), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, C), cpp_aggregate_class(C), cpp_conv_to_class(A, C).
cpp_new_own_class(N0) :- ( N0 = new_default(T0) ; N0 = new(T0, []) ), !, cpp_own_object(T0).
cpp_own_object(T0) :- catch(( cpp_type(T0, T), cpp_object_class(T, _, _, Cls) ), _, fail), ( Cls = class(C) -> \+ cpp_lib_class(C) ; true ).
cpp_called_own_class(id(N)) :- atom(N), \+ cpp_local(N), ( catch('$cpp_cls'(N, _), _, fail) -> \+ cpp_lib_class(N) ; catch(ccl_tag(N, Ms), _, fail), is_list(Ms) ), !.
cpp_called_own_class(type(T)) :- cpp_own_object(T).
cpp_new_fault(new_default(T0), W) :- cpp_type(T0, T), cpp_default_ctor_fault(T, none, W).
cpp_new_fault(new(T0, []), W) :- cpp_type(T0, T), cpp_default_ctor_fault(T, paren, W).
cpp_new_fault(new(T0, As), W) :- As = [_|_], nb_getval('$cpp_in_lib', no), \+ ccl_std_at_least(20), cpp_type(T0, T), cpp_rec_tag(T, C), atom(C), \+ catch(cpp_has_ctors(C), _, fail), C \== anon, \+ cpp_lib_class(C), \+ ( As = [A], catch(( cpp_unevaluated(cpp_expr(none, A, A1)), cpp_arg_type(A1, AT0), ccl_unref(AT0, AT), \+ ccl_is_arith(AT), \+ ccl_resolve_type(AT, ptr(_, _)) ), _, true) ), !,
    cpp_ctor_notes(call, C, As, Ns), cpp_noted(no_matching_ctor(C), Ns, W).   % a plain struct's value of other arguments than one of its own (1.6.214)   % `new T()' value-initializes, `new T{}' list-initializes (1.6.62)
cpp_new_fault(new_brace(T0, As), W) :- cpp_type(T0, T), findall(item([], V), member(V, As), Items), cpp_default_ctor_fault(T, init(Items), W).
cpp_new_fault(new_brace(T0, As), W) :- As = [_|_], cpp_type(T0, T), catch(cpp_agg_ref_members(T, Ms), _, fail), cpp_new_ref_item(Ms, As, MT, V0), cpp_ref_init_asked(MT), cpp_ref_init_form(V0, V), ( catch(cpp_ref_init_words(MT, V, W), _, fail) -> true ; catch(cpp_ref_init_called(MT, V, W), _, fail) ), !.   % `new G{mk(1)}' over `struct G { A &r; }' (1.6.196), by the function that the call chooses
cpp_new_fault(new_array(T0, N), W) :- cpp_type(T0, T), ( N = int(K), integer(K) -> Bd = int(K) ; Bd = none ),
    ( cpp_default_ctor_fault(arr(Bd, T), none, W0) -> W = W0 ; cpp_object_class(T, _, _, Cls), cpp_object_dtor_gone(Cls) -> W = deleted_use ).
cpp_new_fault(new_array_init(T0, N, []), W) :- cpp_new_fault(new_array(T0, N), W).
cpp_new_one_word(Ctx, T, A0, C) :- ( cpp_class_of_type(T, C) -> \+ ccl_std_at_least(20), \+ cpp_lib_class(C), cpp_aggregate_class(C) ; cpp_plain_record(T) ), cpp_quiet_type(Ctx, A0, A, AT0), ccl_unref(AT0, AT), \+ cpp_rec_tag(AT, _),
    ( nonvar(C) -> catch(cpp_braced_scalar_type(AT), _, fail) ; cpp_cast_value_words(functional, T, T, A, W), ( W = with_notes(W1, _) -> true ; W1 = W ), W1 = class_cast_no_ctor(_, _, C) ).
cpp_narrow_list(T, Items, W) :- cpp_object_class(T, _, object, Cls), ( Cls = class(C) -> cpp_aggregate_class(C) ; true ), cpp_agg_parts(Cls, Data, _), \+ ( member(item(D, _), Items), D \== [], D \== none ),
    findall(V, member(item(_, V), Items), Vs), cpp_narrow_walk(Data, Vs, W), !.
cpp_narrow_walk([member(MT, _, _)|Ds], [V|Vs], W) :- nonvar(V),
    (   ( V = init(Sub) -> cpp_narrow_list(MT, Sub, W) ; cpp_braced_scalar_type(MT), catch(cpp_narrow_words(MT, V, W), _, fail) ) -> true ; cpp_narrow_walk(Ds, Vs, W) ).
cpp_new_ref_item([member(MT0, _, _)|Ms], [V0|Vs], MT, V) :- ( ( MT0 = ref(_, _) ; MT0 = rref(_, _) ), V0 \= init(_), MT = MT0, V = V0 ; cpp_new_ref_item(Ms, Vs, MT, V) ).
%% ... AND A DELETE OF AN OBJECT WHOSE DESTRUCTOR IS NOT THERE (1.6.55): `attempt to use a deleted function', where it freed the block
%% ... a plain struct's or union's too (1.6.214): `delete p' of a `union U { int i; D d; }' whose member's destructor is not trivial was left to the safe part
cpp_deleted_record_gone(X) :- cpp_arg_type(X, T0), ccl_unref(T0, T1), ccl_resolve_type(T1, ptr(_, T)), cpp_object_class(T, _, object, Cls), Cls \= class(_), cpp_object_dtor_gone(Cls).
cpp_delete_fault(X1) :- ( catch(cpp_pointee_class_of(X1, C), error(not_lowered(_), _), fail), cpp_dtor_fault(C, _) -> cpp_del_dtor(C), cpp_refuse_prog(deleted_use) ; catch(cpp_deleted_record_gone(X1), error(not_lowered(_), _), fail) -> cpp_refuse_prog(deleted_use) ; cpp_delete_nonptr(X1, A) -> cpp_refuse_stmt(delete_nonptr(A)) ; true ).
%% ... and of an object whose class's own operator delete is deleted ([class.free]/5, [dcl.fct.def.delete]/2; 1.6.291): `delete p' over `void operator delete(void *) = delete;' called the library's. `::delete p' looks in no class
cpp_bits_member(C, N) :- catch(ccl_members_of(base([], [typedef(C)]), Ms), _, fail), cpp_member_width(Ms, N, W), nonvar(W), W \== none, W \== no_unique_address, !.   % (`&A::v' of a bit-field, 1.6.291)
cpp_dealloc_gone(G, X1, Op) :- ( nb_getval('$cpp_in_lib', no), G == no, catch(cpp_pointee_class_of(X1, C), error(not_lowered(_), _), fail), atom(C), cpp_dealloc_in(C, Op, 16, D), '$cpp_mem_del'(D, operator(Op), _, Ps, _) -> cpp_del_mark(use, D, operator(Op), Ps), cpp_refuse_prog(deleted_use) ; true ).
cpp_dealloc_in(C, Op, K, D) :- K > 0, \+ cpp_lib_class(C), ( '$cpp_mem_del'(C, operator(Op), _, _, _) -> D = C ; catch(cpp_class_l(C, cls(_, _, _, _, _)), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ member(method(_, _, _, operator(Op), _, _, _), Ms), cpp_direct_bases(C, Bs), member(B, Bs), atom(B), K1 is K - 1, cpp_dealloc_in(B, Op, K1, D) ), !.
%% ... AND A DELETE OF WHAT IS NO POINTER (1.6.76; [expr.delete]/1): clang++'s `cannot delete expression of type 'int'' -- a
%% scalar, an enumeration, or a class with no conversion function; the lowering's test of the null pointer was LLVM's
%% parser's error
%% a name that a class of the program has not, `S::nosuch' and `S::nosuch()', and a data member with no object, `S::a' (1.6.214): the lowering's `undeclared(S.nosuch)'
cpp_method_only(C, N) :- cpp_class(C, cls(_, _, Ms, _, _, _)), ( member(method(_, Qs, _, N, _, _, _), Ms) -> \+ memberchk(static, Qs), \+ ( member(method(_, Q2, _, N, _, _, _), Ms), memberchk(static, Q2) ) ; \+ catch(cpp_data_member(C, N, _), _, fail), cpp_direct_bases(C, Bs), member(B, Bs), atom(B), \+ cpp_lib_class(B), cpp_method_only(B, N) ), !.
cpp_scoped_none(C, N, W) :- nb_getval('$cpp_in_lib', no), atom(C), atom(N), \+ cpp_lib_class(C), atomic_list_concat([C, '.', N], Nm), \+ catch(ccl_declared(Nm, _), _, fail), \+ nb_current('$cpp_uneval', yes), catch(dr_class_spelled(C, S), _, fail),
    ( ( catch(cpp_data_member(C, N, _), _, fail) -> true ; catch(ccl_tag(C, Ms), _, fail), is_list(Ms), memberchk(member(_, N, _), Ms) ) -> W = ['invalid use of non-static data member \'', N, '\''] ; \+ catch(cpp_has_member(C, N), _, fail), \+ catch(cpp_class_typedef(C, N, _), _, fail), \+ cpp_class_enumerates(C, N, 16), W = ['no member named \'', N, '\' in \'', S, '\''] ), !.   % (an enumerator of a nested enumeration is one, `G<0>::v')
cpp_class_enumerates(C, N, K) :- K > 0, K1 is K - 1, ( catch('$cpp_cls'(C, cls(_, _, Ms, _, _, _)), _, fail), is_list(Ms), member(M, Ms), nonvar(M), ( M = nested(base(_, [enum(_, Es)])) ; M = member(base(_, [enum(_, Es)]), _, _) ), is_list(Es), memberchk(enumerator(N, _), Es) -> true
    ; catch(cpp_direct_bases(C, Bs), _, fail), member(B, Bs), atom(B), cpp_class_enumerates(B, N, K1) ), !.
%% ... with the declaration that deletes it (1.6.214)
cpp_delete_nonptr(X1, A) :- nb_getval('$cpp_in_lib', no), cpp_string_literal(X1, _), !, cpp_arg_words(X1, A).   % `delete[] "a"' (1.6.214)
cpp_delete_nonptr(X1, A) :- nb_getval('$cpp_in_lib', no), X1 = id(_), catch(( ccl_type_of(X1, T), ccl_resolve_type(T, fn(_, _, _)), ir_type_aka(T, A) ), _, fail), atom(A), !.   % a function's name (1.6.214)
cpp_delete_nonptr(X1, A) :- nb_getval('$cpp_in_lib', no), catch(ccl_type_of(X1, T0), _, fail), nonvar(T0), T0 \== unknown, ccl_unref(T0, T), catch(ccl_resolve_type(T, R), _, fail),
    R = base(_, _), \+ ( catch(cpp_class_of_type(T, C), _, fail), cpp_class_method(C, operator(conv(_)), _, _, _, _) ), ir_val_text(X1, T, A), atom(A), !.
cpp_new_placed(Ctx, Ps1, N0, E) :-
    (   cpp_new_valued(N0, '$copied'(T0), As) -> cpp_type(T0, T), cpp_exprs(Ctx, As, As1), ( cpp_class_of_type(T, C) -> true ; C = none ), ( As1 = [A1] -> nb_setval('$cpp_noctor_how', copy(C, T, A1)) ; true ), cpp_ambig_to(T0, cpp_as_copy_init(C, cpp_new_at(Ps1, T, As1, E)))   % a global's `= E' is a copy-initialization (1.6.196, cpp_dynamic_init/6)
    ;   cpp_new_valued(N0, T0, As) -> cpp_type(T0, T), cpp_exprs(Ctx, As, As10), ( As10 = [X0], nb_getval('$cpp_in_lib', no), catch(cpp_braced_scalar_type(T), _, fail) -> cpp_value_from(direct, T, X0, X9), As1 = [X9] ; As1 = As10 ), ( N0 = new_brace(_, _), As1 = [_|_], catch(cpp_class_of_type(T, C9), _, fail), cpp_aggregate_class(C9) -> cpp_new_narrow(T, As1) ; true ), cpp_new_at(Ps1, T, As1, E)
    ;   N0 = new_default(T0) -> cpp_type(T0, T), cpp_new_at(default, Ps1, T, [], E)   % `new (p) T' (0.127)
    ;   N0 = new_array(T0, N), Ps1 = [P1] -> cpp_new_at_array(Ctx, P1, T0, N, none, E)
    ;   N0 = new_array_init(T0, N, Items), Ps1 = [P1] -> cpp_new_at_array(Ctx, P1, T0, N, Items, E)
    ;   cpp_refuse(0, placement_new_array) ).
cpp_reserved_placement(G, [P], N0) :- cpp_arg_kind(P, ptr),
    \+ ( G == no, cpp_new_node_type(N0, K, T0), catch(cpp_type(T0, T), _, fail), cpp_alloc_class_of(T, C), cpp_alloc_owner(C, K, _), cpp_class_alloc(C, K, T, sizeof_type(T), [P], _, _, _) ),
    \+ cpp_global_placement(N0, P).
cpp_new_node_type(new(T, _), new, T).  cpp_new_node_type(new_brace(T, _), new, T).  cpp_new_node_type(new_default(T), new, T).  cpp_new_node_type(new_array(T, _), 'new[]', T).  cpp_new_node_type(new_array_init(T, _, _), 'new[]', T).
%% a new-expression of one object with its initializer: parenthesized, `new(T, As)', or braced, the reader's `new_brace(T, As)' (1.6.62)
cpp_new_valued(new(T, As), T, As).
cpp_new_valued(new_brace(T, As), T, As).
%% ... the items of a braced one over a plain struct or an aggregate, a class's value by its own conversion function (1.6.214, cpp_list_converts/1)
cpp_new_converted(T, As0, As) :- \+ ( cpp_class_of_type(T, C), cpp_has_ctors(C) ), findall(item([], V), member(V, As0), Is0), cpp_list_converts(init(Is0)), nb_setval('$cpp_raw_items', none), cpp_init_convs(T, init(Is0), init(Is)), findall(V, member(item(_, V), Is), As).
%% ... NOR WHERE A GLOBAL PLACEMENT ALLOCATION FUNCTION OF THE PROGRAM'S TAKES THE POINTER TO AN OBJECT ([expr.new]/19, [over.match.best]:
%% the pointer exact, or converted to a base, beats the reserved form's conversion to `void *'; 0.203): `void *operator new(std::size_t,
%% Arena *)' and `new (&ar) S' were read as the reserved placement new, a silent wrong answer. A `void *' is the reserved form's
%% exact match; the set is asked only where the program declares one of two parameters (cpp_global_alloc/9 then calls it)
cpp_global_placement(N0, P) :- cpp_new_node_type(N0, K, T0), cpp_free_operator(K, [_, _], Set), '$cpp_fn'(Set, _, _, _, _), !,
    catch(( cpp_arg_type(P, PT0), ccl_unref(PT0, PT1), ccl_resolve_type(PT1, ptr(_, AT)), \+ ccl_resolve_type(AT, base(_, [void])) ), _, fail),
    catch(cpp_type(T0, T), _, fail),
    catch(cpp_call(none, id(Set), [sizeof_type(T), P], call(id(F), _)), _, fail), atom(F), F \== Set,
    ccl_declared(F, fn(_, [_, param(QT, _)|_], _)), catch(( ccl_resolve_type(QT, ptr(_, QP)), \+ ccl_resolve_type(QP, base(_, [void])) ), _, fail).
%% the block a new-expression is: its pointer P over the block the allocation function gives, its initialization Inits (statements over
%% id(P)) under a cleanup that gives the block back where they throw ([expr.new]/26), P its value; under a non-throwing allocation
%% function the initialization runs only where there is a block ([expr.new]/20)
cpp_new_block(Spec, T, Mode, P, Inits, stmt_expr(block(Ss))) :-
    ( Inits = [expr(_, assign('=', deref(id(P0)), compound_lit(_, _)))], P0 == P, catch(ck_owner_in_type(T), _, fail), cpp_own_pointer(ptr([], T), PT) -> true ; PT = ptr([], T) ),   % a plain record that owns, `new msg{strdup(s), 1}' (1.6.214): the block is an owner's from its birth, and its item was `no owner behind: '*$new''
    S = sizeof_type(T), cpp_alloc_call(Spec, T, S, P, Call, Undo, NT),
    ( ( Mode == zeroed ; catch(ck_has_own_array(T), _, fail) ) -> ( NT == yes -> M = nzeroed(S) ; M = zeroed(S) ) ; M = garbage ),   % an own array is zero at its birth (1.6.233): the constructor's `b[i] = nullptr;' freed what the block held before
    Decl = declaration(0, none, T, [var(P, PT, alloc(M, T, Call))]),
    ( Undo \== none, Inits \== [] -> Body = [eh_cleanup(0, block([expr(0, Undo)]))|Inits] ; Body = Inits ),
    (   NT == yes, Body \== [] -> Ss = [Decl, if(0, id(P), block(Body), none), expr(0, id(P))]
    ;   append([Decl|Body], [expr(0, id(P))], Ss) ).
%% cpp_alloc_call(+Spec, +T, +Size, +P, -Call, -Undo, -NoThrow): the call of the allocation function a new-expression of T makes over
%% Size and the placement arguments; Undo the call that gives the block, id(P), back where its initialization throws (the matching
%% deallocation function, [expr.new]/27; none where none matches); NoThrow `yes' for a non-throwing allocation function
cpp_alloc_call(aspec(K, no, Ps), T, S, P, Call, Undo, NT) :- cpp_alloc_class_of(T, C), cpp_alloc_owner(C, K, _),
    cpp_class_alloc(C, K, T, S, Ps, Call, Qs, AAs), !, cpp_op_access(C, operator(K)),
    ( memberchk(noexcept, Qs) -> NT = yes ; NT = no ),
    cpp_dealloc_kind(K, DK), ( cpp_class_undo(C, DK, T, S, AAs, Ps, Call, P, Undo0) -> Undo = Undo0 ; Undo = none ).
cpp_alloc_call(aspec(K, G, Ps), T, S, P, Call, Undo, NT) :- cpp_global_alloc(G, K, T, S, Ps, P, Call, Undo, NT), !.
cpp_alloc_call(aspec(K, _, Ps), T, _, _, _, _, _) :- length(Ps, N), cpp_refuse(0, no_allocation_function(K, T, N)).
%% the CLASS'S OWN ([class.free]/1): its static `operator new' over the size, the alignment first where the type asks for one and a
%% function takes it ([expr.new]/19), and the placement arguments
cpp_class_alloc(C, K, T, S, Ps, Call, Qs, AAs) :-
    ( cpp_alloc_align(T, A) -> cpp_align_value(A, AV), Tries = [[AV], []] ; Tries = [[]] ),
    member(AAs, Tries), append([S|AAs], Ps, As),
    catch(cpp_call(none, scoped([C], operator(K)), As, Call0), _, fail), Call0 = call(id(Name), _), cpp_alloc_method(C, K, Name, Qs, _), !,
    cpp_copies(Call0, Call).
cpp_alloc_method(C, K, Name, Qs, Ps) :- cpp_alloc_owner(C, K, O), cpp_class(O, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, operator(K), Ps, _, _), Ms),
    catch(cpp_mangle_q(O, operator(K), Qs, Ps, N1), _, fail), N1 == Name, !.
cpp_alloc_method(C, K, Name, Qs, Ps) :- cpp_alloc_owner(C, K, O), '$cpp_inst'(Name, O), '$cpp_mt'(O, operator(K), _, method(_, Qs, _, operator(K), Ps, _, _)), !.   % A MEMBER TEMPLATE'S INSTANCE (0.203; [temp.mem]): `template <class... Ts> static void *operator new(std::size_t, Ts...)' was refused, no_allocation_function(new, A, 2)
%% ... the matching deallocation function where the initialization throws: the usual one for a usual allocation, else the class's
%% placement deallocation function whose parameters after the first are the allocation function's after the first ([expr.new]/27)
cpp_class_undo(C, DK, T, S, [], [], _, P, Undo) :- !, cpp_usual_delete(no, DK, T, id(P), S, Undo, _).
cpp_class_undo(C, DK, _, _, AAs, Ps, call(id(AName), _), P, call(id(DName), [nullptr, id(P)|Rest])) :- cpp_dealloc_kind(K, DK),
    cpp_alloc_method(C, K, AName, _, [_|APs]), cpp_alloc_owner(C, DK, O), cpp_class(O, cls(_, _, Ms, _, _, _)),
    member(method(_, DQs, _, operator(DK), [_|DPs], _, _), Ms), cpp_params_key(APs, KA), cpp_params_key(DPs, KD), KA == KD, !,
    member(method(_, DQs, _, operator(DK), DPs1, _, _), Ms), DPs1 = [_|DPs], cpp_mangle_q(O, operator(DK), DQs, DPs1, DName), append(AAs, Ps, Rest).
%% the GLOBAL ONES: a replaceable form by the arguments -- none, the nothrow tag -- the alignment first where the type asks for one; any
%% other placement the program's own overload set ([expr.new]/19: with the alignment, then without). A non-placement allocation's matching
%% deallocation is the one a delete-expression would call ([expr.new]/27): the class's own unless `::new', else the global one
cpp_global_alloc(G, K, T, S, [], P, call(id(F), [S|AA]), Undo, no) :- !,
    cpp_alloc_align_parts(T, AK, AA), cpp_alloc_sym(K, [size|AK], F), cpp_aligned_check(F), cpp_dealloc_kind(K, DK), cpp_new_undo(G, DK, T, P, S, Undo).
cpp_global_alloc(_, K, T, S, [N], P, call(id(F), As), call(id(DF), DAs), yes) :- cpp_arg_kind(N, nothrow), !,
    cpp_alloc_align_parts(T, AK, AA), append([[size], AK, [nothrow]], Sh), cpp_alloc_sym(K, Sh, F), cpp_aligned_check(F), append([[S], AA, [N]], As),
    cpp_dealloc_kind(K, DK), append([[ptr], AK, [nothrow]], DSh), cpp_alloc_sym(DK, DSh, DF), cpp_aligned_check(DF), append([[id(P)], AA, [N]], DAs).
cpp_global_alloc(_, K, T, S, Ps, P, Call, Undo, no) :-
    cpp_alloc_align_parts(T, _, AA0), ( AA0 == [] -> Tries = [[]] ; Tries = [AA0, []] ),
    member(AA, Tries), append([S|AA], Ps, As), length(As, KN), length(Qs, KN), cpp_free_operator(K, Qs, Set),
    catch(cpp_call(none, id(Set), As, Call0), _, fail), Call0 = call(id(F), _), atom(F), ccl_declared(F, fn(_, _, _)), !,
    cpp_copies(Call0, Call), cpp_dealloc_kind(K, DK), ( cpp_global_undo(Set, F, DK, P, AA, Ps, Undo0) -> Undo = Undo0 ; Undo = none ).
%% ... the global function that a new-expression's object goes back by where its constructor throws, as clang++ picks it (1.6.196): the
%% one of the alignment alone for an over-aligned type, else the sized one, an array's too
cpp_new_undo(G, DK, T, P, S, Undo) :- G == no, cpp_alloc_class_of(T, C), cpp_alloc_owner(C, DK, _), !, cpp_usual_delete(G, DK, T, id(P), S, Undo, _).
cpp_new_undo(_, DK, T, P, S, call(id(F), [id(P)|Rest])) :- cpp_alloc_align_parts(T, AK, AA),
    ( AK \== [] -> Ks = AK, Rest = AA ; cpp_global_sized(delete, T) -> Ks = [size], Rest = [S] ; Ks = [], Rest = [] ), cpp_alloc_sym(DK, [ptr|Ks], F), cpp_aligned_check(F).
cpp_alloc_align_parts(T, [align], [ulong(A)]) :- cpp_alloc_align(T, A), !.
cpp_alloc_align_parts(_, [], []).
cpp_global_undo(Set, F, DK, P, AA, Ps, call(id(DName), [id(P)|Rest])) :-
    cpp_set_member(Set, F, [_|APs]), cpp_params_key(APs, KA), length([_|APs], N), length(Qs, N), cpp_free_operator(DK, Qs, DSet),
    catch('$cpp_fn'(DSet, _, [D1|DPs], _, _), _, fail), cpp_params_key(DPs, KD), KD == KA, !,
    cpp_fn_name(DSet, [D1|DPs], yes, DName), append(AA, Ps, Rest).
cpp_set_member(Set, Name, Ps) :- catch('$cpp_fn'(Set, _, Ps, _, _), _, fail), catch(cpp_fn_name(Set, Ps, yes, N0), _, fail), N0 == Name, !.
%% cpp_usual_delete(+Global, +DK, +T, +X, +Size, -Call, -Kind): the usual deallocation function of kind DK for an object of type T at X,
%% Size its block's size ([expr.delete]/10): the class's own unless `::delete' -- a DESTROYING one first (C++20), then by the
%% alignment the type asks for, then the one without a size -- else the global one, by the alignment, SIZED for a complete type and for an
%% array of a class with a non-trivial destructor, as the standard selects it (clang 19 and later, `-fsized-deallocation'; clang 18 calls the
%% unsized one); Kind cls(Shape) or glob(Shape)
cpp_usual_delete(no, DK, T, X, S, Call, cls(Sh)) :- cpp_alloc_class_of(T, C), cpp_alloc_owner(C, DK, O), cpp_op_access(C, operator(DK)), cpp_class(O, cls(_, _, Ms, _, _, _)),
    findall(u(Sh0, Qs0, Ps0), ( member(method(_, Qs0, _, operator(DK), Ps0, _, _), Ms), cpp_alloc_shape(Ps0, Sh0), cpp_alloc_usual(class, Sh0) ), Us), Us \== [], !,
    cpp_usual_pick(Us, T, u(Sh, Qs, Ps)), cpp_mangle_q(O, operator(DK), Qs, Ps, Name),
    Sh = [_|Ks], cpp_usual_rest(Ks, S, T, Rest), Call = call(id(Name), [nullptr, X|Rest]).
cpp_usual_delete(_, DK, T, X, S, call(id(F), [X|Rest]), glob([ptr|Ks])) :- cpp_alloc_align_parts(T, AK, AA),
    ( cpp_global_sized(DK, T) -> Ks = [size|AK], Rest = [S|AA] ; Ks = AK, Rest = AA ), cpp_alloc_sym(DK, [ptr|Ks], F), cpp_aligned_check(F).
%% AN OVER-ALIGNED new AND delete BELOW macOS 10.13 ARE CLANG++'S WORDS (1.6.164; clang's Sema::diagnoseUnavailableAlignedAllocation):
%% the program's new-expression or delete-expression whose global function takes std::align_val_t, on a Darwin target below 10.13 where
%% the system's library has not the function, is `aligned allocation function of type 'void *(__size_t, enum std::align_val_t)' is only
%% available on macOS 10.13 or newer' at its line, and a deallocation function's `void (void *, __size_t, enum std::align_val_t)
%% noexcept' likewise -- `std::size_t' and `std::align_val_t' where <new> was read --, unless -faligned-allocation says that the
%% program supplies them. The functions were called, and the link missed them. The new-expression's matching deallocation function is
%% asked after its allocation function, so the first word is clang's first; and each is a word of the unit's with its note (1.6.196), so a
%% later new-expression's and a delete-expression's are said too, where the first was the only one
cpp_aligned_check(F) :-
    (   sub_atom(F, _, _, _, align_val_t), nb_getval('$cpp_in_lib', no), \+ nb_current('$ccl_aligned_alloc', yes), catch(pp_macos_below(101300), _, fail),
        cpp_aligned_words(F, K, Ty)
    ->  ( nb_current('$cpp_line', L) -> true ; L = 0 ), atomic_list_concat(['aligned ', K, ' function of type \'', Ty, '\' is only available on macOS 10.13 or newer'], Tx),
        cpp_warn(say(Tx, error, [n(L, 'if you supply your own aligned allocation functions, use -faligned-allocation to silence this diagnostic')]))
    ;   true ).
cpp_aligned_words(F, K, Ty) :- cpp_alloc_sym(Op, Sh, F), !, ( memberchk(Op, [new, 'new[]']) -> K = allocation ; K = deallocation ),
    ( catch(pp_defined('_LIBCPP_NEW'), _, fail) -> SZ = 'std::size_t', AL = 'std::align_val_t' ; SZ = '__size_t', AL = 'enum std::align_val_t' ),
    findall(W, ( member(P, Sh), cpp_aligned_word(P, SZ, AL, W) ), Ws), atomic_list_concat(Ws, ', ', PL),
    (   K == allocation -> ( memberchk(nothrow, Sh) -> Tail = ') noexcept' ; Tail = ')' ), atomic_list_concat(['void *(', PL, Tail], Ty)
    ;   atomic_list_concat(['void (', PL, ') noexcept'], Ty) ).
cpp_aligned_word(ptr, _, _, 'void *').
cpp_aligned_word(size, SZ, _, SZ).
cpp_aligned_word(align, _, AL, AL).
cpp_aligned_word(nothrow, _, _, 'const std::nothrow_t &').
cpp_global_sized(_, _) :- catch(pp_macos_below(101200), _, fail), !, fail.   % below macOS 10.12 the unsized one, as clang's -fno-sized-deallocation there (1.6.161, pp_darwin_gone/1)
cpp_global_sized(delete, T) :- catch(( ccl_resolve_type(T, R), \+ R = base(_, [void]), ccl_size_align(R, _, _) ), _, fail), !.
cpp_global_sized('delete[]', T) :- cpp_alloc_class_of(T, C), cpp_dtor(C, _), !.
cpp_usual_pick(Us, T, U) :- ( cpp_alloc_align(T, _) -> OA = yes ; OA = no ),
    findall(k(D, AP, SP)-U0, ( member(U0, Us), U0 = u(Sh, _, _), ( Sh = [objptr, destroying|_] -> D = 0 ; D = 1 ), ( memberchk(align, Sh) -> HA = yes ; HA = no ), ( HA == OA -> AP = 0 ; AP = 1 ), ( memberchk(size, Sh) -> SP = 1 ; SP = 0 ) ), KUs),
    msort(KUs, [_-U|_]).
cpp_usual_rest([], _, _, []).
cpp_usual_rest([size|Ks], S, T, [S|As]) :- !, cpp_usual_rest(Ks, S, T, As).
cpp_usual_rest([align|Ks], S, T, [AV|As]) :- !, ( catch(( ccl_resolve_type(T, R), ccl_size_align(R, _, A) ), _, fail) -> true ; A = 16 ), cpp_align_value(A, AV), cpp_usual_rest(Ks, S, T, As).
cpp_usual_rest([destroying|Ks], S, T, [compound_lit(base([], [typedef(destroying_delete_t)]), init([]))|As]) :- !, cpp_usual_rest(Ks, S, T, As).
cpp_usual_rest([_|Ks], S, T, As) :- cpp_usual_rest(Ks, S, T, As).
%% THE DELETING DESTRUCTOR (0.202), the Itanium ABI's D0, in a class's table where its destructor is virtual: the complete object's
%% destructor, then the class's usual deallocation function over it ([class.dtor]/16: the one a delete-expression in the destructor's
%% class would find) -- or the class's destroying delete alone. The slot held the complete destructor, so a `delete' through the
%% table -- the program's, and the library's own `delete this' of a facet the program made -- destroyed and kept the block. A shipped
%% class's is the library's (its D1's symbol with D0); the program's and the library's instances' are functions of the unit,
%% made with the table (cpp_primary_entry/9) and called by a secondary table's thunk. LINKONCE, AND THE PROGRAM'S BY ITS
%% ITANIUM SYMBOL (1.6.147, cpp_member_itas/0): a clang++ unit whose table names the class's `_ZN2VBD0Ev' finds it in the unit
%% that defines the destructor, as clang's own; two units that each make the table keep one. It was static, of no symbol
cpp_d0_name(C, D0) :- catch(cpp_own_dtor(C, D1), _, fail), atom_concat('_Z', _, D1), atom_concat(Pre, 'D1Ev', D1), !, atom_concat(Pre, 'D0Ev', D0).
cpp_d0_name(C, D0) :- atomic_list_concat([C, '.dtor_del.0'], D0).
cpp_d0_fn(L, C, D0, Fs) :- cpp_d0_name(C, D0), atom_concat('_Z', _, D0), !,   % the library's, declared once
    ( cpp_instance_done(D0) -> Fs = [] ; cpp_instance_note(D0, mangled), cpp_this_type(C, [], [dying], ThisT), Fs = [function(L, extern, base([], [void]), D0, [param(ThisT, this)], false, none)] ).
cpp_d0_fn(L, C, D0, [function(L, linkonce, base([], [void]), D0, [param(ThisT, this)], false, block(Body))]) :-
    cpp_d0_name(C, D0), cpp_this_type(C, [], [dying], ThisT), T = base([], [typedef(C)]),
    cpp_usual_delete(no, delete, T, id(this), sizeof_type(T), Free, K),
    ( K = cls([objptr, destroying|_]) -> Body = [expr(L, Free)] ; cpp_dtor(C, D1), Body = [expr(L, call(id(D1), [id(this)])), expr(L, Free)] ),
    ( '$cpp_libfn'(D0) -> true ; assertz('$cpp_libfn'(D0)) ).
%% A CALL OF A TEMPLATE'S INSTANCE, cpp_call/4's: the plain overloads of the name where no template holds
cpp_tmpl_call(F, As, E) :-
    nb_setval('$cpp_fn_refusal', none),
    (   catch(cpp_instantiate_function(F, [], As, Name), error(not_lowered(W), H), ( nb_setval('$cpp_fn_refusal', W), nb_setval('$cpp_fn_refusal_at', H), nb_setval('$cpp_fn_refusal_of', F), fail ))
    ->  cpp_fill_defaults(Name, As, As0), cpp_ref_args(Name, As0, As1), E = call(id(Name), As1)   % THE INSTANCE'S DEFAULTS FILLED (0.93, as at the explicit call above), then THE ARGUMENT PASS RUNS ON A TEMPLATE'S INSTANCE TOO (the free road's since 0.79): a class value where the instance's parameter wants another class goes through its conversion operator, and `std::__concatenate_strings(a.get_allocator(), __lhs, __rhs)' -- whose parameters are `__type_identity_t<basic_string_view<...>>' -- stored a basic_string's bytes into a string_view, which LLVM refused
    ;   nb_getval('$cpp_fn_refusal', W5), W5 = empty_fold(_), nb_getval('$cpp_fn_refusal_at', H5), H5 = where(_, line(L5)), integer(L5), L5 > 0 -> throw(error(not_lowered(W5), H5))   % the body's own line (1.6.214)
    ;   nb_getval('$cpp_fn_refusal', W0), W0 = instance_refused(_, _) -> ( cpp_site_refused(W0, L0) -> cpp_refuse(L0, W0) ; cpp_refuse(0, W0) )        % a template HELD and its body refused: no plain overload stands in for it; a site's words at the body's line (1.6.67)
    ;   nb_getval('$cpp_fn_refusal', W2), W2 = deleted_call(_, _, _) -> cpp_refuse_prog(W2)            % a DELETED template or specialization chosen (0.258): no plain overload stands in for it either, and the call's line is the refusal's
    ;   cpp_fn_best(F, As, Ps, D) -> ( cpp_no_overload_fits(F, As) -> cpp_refuse_nofn(F, As) ; cpp_free_call(F, Ps, D, As, E) )                                % no template held: the plain overloads of the name, ONE overload set with them
    ;   nb_getval('$cpp_fn_refusal', W1), ( W1 == none -> ( cpp_prog_unmatched(F, no_matching_template(F)) -> cpp_refuse_prog(no_matching_call(F)) ; cpp_refuse(0, no_matching_template(F)) ) ; W1 = no_matching_call(_) -> cpp_refuse_prog(W1) ; ( W1 == argument_mismatch ; cpp_prog_undeduced(F, W1) ), nb_getval('$cpp_in_lib', no) -> cpp_refuse_nofn(F, As) ; cpp_refuse(0, W1) ) ).   % a template's misfit by its count at the call's line (1.6.26), and by an argument that its parameter takes not (1.6.56): it was `not lowered yet: argument_mismatch'
