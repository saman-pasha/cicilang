%% ccl_cpp_template.pl -- templates, instantiated on use: a header's templates joining the program's, the types and
%% typedefs a walk names, decltype, the emitted items, an instance asked again, a class template's member defined out
%% of its class, extern templates, specializations and partial ordering, variable templates, the candidate sets. A
%% part of the C++ desugaring that ccl_cpp.pl loads (0.223): its rules as they stood there, in their order.

%% ---- templates, instantiated on use --------------------------------------------------
%% '$cpp_templates' = [Name-tmpl(TParams, Item) ...]; '$cpp_instances' = [InstanceName-Template ...];
%% '$cpp_instance_items' the items the instances made, newest first
cpp_template_name(function(_, _, _, N, _, _, _), N) :- atom(N).
cpp_template_name(function(_, _, _, operator(Op), Ps, _, _), N) :- cpp_free_operator(Op, Ps, N).   % a FREE OPERATOR TEMPLATE: named by its word and arity, as a written-out one is, so a header indexes and registers it
cpp_template_name(declare(_, base(_, [class(_, N, _, _)])), N) :- atom(N).
cpp_template_name(declare(_, base(_, [struct(N, _)])), N) :- atom(N).
cpp_template_name(declare(_, base(_, [class(N, none)])), N) :- atom(N).                     % a forward declaration (its defaults count)
cpp_template_name(declare(_, base(_, [union(N, _)])), N) :- atom(N).
cpp_template_name(declaration(_, _, _, [var(N, _, _)]), N) :- atom(N).      % a variable template
cpp_template_name(declaration(_, _, _, [var(operator(Op), fn(_, Ps, _), _)]), N) :- cpp_free_operator(Op, Ps, N).   % A FREE OPERATOR TEMPLATE'S DECLARATION (0.126), as its definition is: libc++ 21 declares `template <class _Tp, __enable_if_t<is_floating_point<_Tp>::value, int> = 0> complex<_Tp> operator*(const complex<_Tp> &, const complex<_Tp> &);' and defines it later WITHOUT the default, which only the declaration gives (cpp_fn_merge_defaults) -- unregistered, the definition's `$anon2' had none, `cannot_deduce($anon2)' dropped it, and `a * b' of two complex<double> had no operator (stdcomplex.cpp, enabledecl.cpp)
cpp_template_name(deduction_guide(_, N, _, _), G) :- atom(N), atom_concat('$guide.', N, G).   % a DEDUCTION GUIDE, by its class's name under `$guide.' (0.108): `pair(_T1, _T2) -> pair<_T1, _T2>'
cpp_template_name(concept(_, N, _), N) :- atom(N).                           % a CONCEPT (C++20): indexed by its name, registered on the first ask (cpp_hdr_join_concept)
cpp_template_name(typedef(_, [var(N, _, _)]), N) :- atom(N).                 % an alias template
%% THE ARGUMENT OF A REFERENCE PARAMETER IS THE OBJECT THAT IT NAMES, NOT ITS VALUE (1.6.196; [temp.arg.nontype]/2, [temp.type]/2.7): over
%% `const int k = 3; static const int s = 3;', `template <const int &R> int &cnt() { static int n; return n; }' was ONE instance for k and s,
%% `cnt.3', by the constant that each name folds to, so the two shared n, and `&R' was `cannot take the address of an rvalue'. Where the
%% program has a template with such a parameter, each argument written there is marked before anything folds it (`'$tref'(E)'),
%% and is the object's name (cpp_ref_targ/2), whose Itanium spelling `L_Z1kE', `L_ZL1sE', the mangler has (cpp_ita_value/3)
cpp_ref_targs(Units0, Units) :- findall(N-I, cpp_ref_tparam(Units0, N, I), L0), ( L0 == [] -> Units = Units0 ; sort(L0, L), cpp_ref_targs_(Units0, L, Units) ).
cpp_ref_tparam(T, N, I) :- compound(T), T \= str(_), T \= include(_, system(_), _),
    (   T = template(_, TPs, It), is_list(TPs), nth0(I, TPs, tparam(K, _, _)), compound(K), K = ref(_, _), cpp_ref_tmpl_name(It, N)
    ;   T =.. [_|As], member(A, As), cpp_ref_tparam(A, N, I) ).
cpp_ref_tmpl_name(method(_, _, _, N, _, _, _), N) :- !, atom(N).
cpp_ref_tmpl_name(nested(T), N) :- !, cpp_template_name(declare(0, T), N).
cpp_ref_tmpl_name(It, N) :- cpp_template_name(It, N).
cpp_ref_targs_(T, _, T) :- ( \+ compound(T) ; T = str(_) ; T = include(_, system(_), _) ), !.
cpp_ref_targs_(var(N, T0, I0), L, var(N, T, I)) :- compound(N), !, cpp_ref_targs_(T0, L, T), cpp_ref_targs_(I0, L, I).   % the class of an out-of-class definition's name, `int W<R>::n', is the template's own words
cpp_ref_targs_(function(Ln, S, R0, N, Ps0, V, B0), L, function(Ln, S, R, N, Ps, V, B)) :- compound(N), !, cpp_ref_targs_(R0, L, R), cpp_ref_targs_(Ps0, L, Ps), cpp_ref_targs_(B0, L, B).
cpp_ref_targs_(tmpl(N, As0), L, tmpl(N, As)) :- atom(N), is_list(As0), memberchk(N-_, L), !, cpp_ref_targs_at(As0, 0, N, L, As).
cpp_ref_targs_(T0, L, T) :- T0 =.. [F|As0], cpp_ref_targs_all(As0, L, As), T =.. [F|As].
cpp_ref_targs_all([], _, []).
cpp_ref_targs_all([A0|As0], L, [A|As]) :- cpp_ref_targs_(A0, L, A), cpp_ref_targs_all(As0, L, As).
cpp_ref_targs_at([], _, _, _, []).
cpp_ref_targs_at([A0|As0], I, N, L, [A|As]) :- cpp_ref_targs_(A0, L, A1), ( memberchk(N-I, L), cpp_ref_targ_name(A1) -> A = '$tref'(A1) ; A = A1 ), I1 is I + 1, cpp_ref_targs_at(As0, I1, N, L, As).
cpp_ref_targ_name(id(N)) :- atom(N).
cpp_ref_targ_name(scoped(_, N)) :- atom(N).
cpp_ref_targ_name(base([], [typedef(X)])) :- ( atom(X) -> true ; X = scoped(_, N), atom(N) ).
%% AN OVERLOAD SET'S NAME AS A TEMPLATE'S ARGUMENT IS THE FUNCTION OF ITS PARAMETER'S TYPE ([temp.arg.nontype]/2, [over.over]/1.7; 1.6.214): `nt<g>()' over
%% `template <int (*F)(long)> int nt()' was refused, `reference to overloaded function could not be resolved', and beside declarations alone its call named `g',
%% which nothing defines. The parameter's type is of the arguments before it, `template <class T, int (*F)(T)>'
cpp_targ_sets(TPs, As0, As) :- nb_getval('$cpp_in_lib', no), member(A, As0), compound(A), cpp_fn_set_src(A), !, cpp_targ_sets_(TPs, As0, [], As).
cpp_targ_sets(_, As, As).
cpp_targ_sets_([tparam(K, P, _)|TPs], [A0|As0], B, [A|As]) :- \+ cpp_pack_kind(K), !, cpp_targ_set(K, B, A0, A), cpp_targ_sets_(TPs, As0, [P-A|B], As).
cpp_targ_sets_([T|TPs], As0, B, As) :- T \= tparam(_, _, _), !, cpp_targ_sets_(TPs, As0, B, As).
cpp_targ_sets_(_, As, _, As).
cpp_targ_set(K, B, A0, A) :- K \== type, K \== template, compound(A0), nb_getval('$cpp_in_lib', no), cpp_fn_set_src(A0), cpp_subst(K, B, K1), cpp_conv_to(A0, K1, A), A \== A0, !.
cpp_targ_set(_, _, A, A).
%% an argument for its parameter: a reference's keeps the object that it named already, any other is evaluated
cpp_targ_bound(ref(_, _), id(N), A) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_ref_targ(id(N), A), !.
cpp_targ_bound(K, A0, A) :- cpp_targ_conv(K, A0, A), !.
cpp_targ_bound(_, A0, A) :- cpp_targ_value(A0, A).
%% ... and a class's constant object for a parameter of an integer type is its conversion function's value ([temp.arg.nontype]/2; 1.6.214): `V<cc>' over `template <int N> struct V' was an
%% instance of a name that nothing fills, `undeclared('V.cc.v')'
cpp_targ_conv(K, id(N), int(V)) :- atom(N), compound(K), K = base(_, _), nb_getval('$cpp_in_lib', no), cpp_class_of_type_of(id(N), _), \+ cpp_class_of_type(K, _), catch(ccl_is_integer(K), _, fail), cpp_const_int(id(N), V), integer(V).
cpp_targs_conv(N, As0, As) :- nb_getval('$cpp_in_lib', no), is_list(As0), member(id(_), As0), cpp_class_template(N, TPs, _), cpp_targs_conv_(TPs, As0, As), As \== As0.
cpp_targs_conv_([tparam(K, _, _)|TPs], [A0|As0], [A|As]) :- !, ( cpp_targ_conv(K, A0, A) -> true ; A = A0 ), cpp_targs_conv_(TPs, As0, As).
cpp_targs_conv_(_, As, As).
%% ... the object: a namespace's or the file's by its key, a class's static data member by its own name
cpp_ref_targ(base([], [typedef(X)]), A) :- !, ( atom(X) -> E = id(X) ; E = X ), cpp_ref_targ(E, A).
cpp_ref_targ(id(N), id(K)) :- cpp_class_ctx(C), C \== none, catch(cpp_static_member(C, N, K), _, fail), !.
cpp_ref_targ(id(N), id(N)) :- catch(ccl_declared(N, T), _, fail), \+ ccl_enum_value(N, _), \+ catch(ccl_resolve_type(T, fn(_, _, _)), _, fail).
cpp_ref_targ(scoped(P, N), id(K)) :- ( cpp_ns_object(P, N, K0) -> K = K0 ; catch(cpp_scope_class(P, C), _, fail), catch(cpp_static_member(C, N, K), _, fail) ), !.
cpp_template(N, TPs, Item) :- cpp_hdr_join(N), '$cpp_tmpl'(N, TPs, Item).
%% A HEADER'S TEMPLATES AND FUNCTIONS OF A NAME JOIN THE PROGRAM'S, one overload set: loaded on the first ask whether
%% or not the program has one already -- a friend `operator<<' of the program's class registered `op.shl.2' first,
%% the lookup found it and never loaded libc++'s inserters, and every string went to the `const void *' member
cpp_hdr_join(N) :- ( atom(N), cpp_hdr_item(N, _) -> ( cpp_hdr_load(N) -> true ; true ) ; true ).
%% a class template's primary: the definition when one was read after a forward declaration
cpp_class_template(N, TPs, Item) :- ( '$cpp_tmplh'(N, _, _, _) -> true ; cpp_hdr_load(N) ),   % the light record (cpp_tmpl_kind/2): no item copied but the one chosen (0.241)
    (   '$cpp_tmplh'(N, TPs0, class_def, _) -> K = class_def                    % a class's definition first (std::pmr::vector, an alias, shares the flattened name)
    ;   '$cpp_tmplh'(N, TPs0, defined, _) -> K = defined
    ;   '$cpp_tmplh'(N, TPs0, _, _) -> K = any ),
    cpp_tmpl_item(N, TPs0, K, Item),
    findall(N-tmpl(TPs2, x), '$cpp_tmplh'(N, TPs2, _, _), Ts), cpp_merge_defaults(N, TPs0, Ts, TPs).
%% the item of the first clause of the kind the light record chose: its parameters, bound, pass every other clause by without its item
cpp_tmpl_item(N, TPs, any, Item) :- !, '$cpp_tmpl'(N, TPs, Item), !.
cpp_tmpl_item(N, TPs, K, Item) :- '$cpp_tmpl'(N, TPs, Item), cpp_tmpl_kind(Item, K), !.
%% TWO CLASS TEMPLATES OF ONE FLATTENED NAME, from two headers' summaries (0.117): `<variant>' defines `template <class _Tp, size_t _Idx>
%% struct __overload' in `std::__variant_detail', and `<__algorithm/copy_move_common.h>' `template <class _F1, class _F2> struct __overload
%% : _F1, _F2' in `std' -- the namespace keys (cpp_ns_quals) tell two paths apart only inside ONE flattened unit, and `<iterator>' pulls
%% `<variant>' in without the algorithm, so the variant's took the bare name and `std::copy' of trivially copyable ints, reached from
%% `std::vector<int> v = {1, 2, 3}', found the wrong `__overload' (arity_mismatch). Where the name has class templates of DIFFERENT
%% parameter kinds, the first whose parameters bind the arguments is the one (C++ has the namespaces; the flattening lost them).
cpp_class_template(N, Args, TPs, Item) :-
    findall(K0, ( '$cpp_tmplh'(N, TPs0, class_def, _), cpp_tparam_kinds(TPs0, K0) ), Ks0), sort(Ks0, Ks), Ks = [_, _|_],   % the kinds from the light record (0.241)
    findall(K-(TPs1-Item1), ( '$cpp_tmpl'(N, TPs1, Item1), cpp_template_class_def(Item1), cpp_tparam_kinds(TPs1, K) ), Rows),
    member(_-(TPs-Item), Rows), cpp_kinds_fit(TPs, Args), catch(cpp_bind_targs(TPs, Args, _), error(not_lowered(_), _), fail), !.
cpp_class_template(N, _, TPs, Item) :- cpp_class_template(N, TPs, Item).
cpp_tparam_kinds([], []).
cpp_tparam_kinds([tparam(K, _, _)|Ps], [F/A|Ks]) :- !, functor(K, F, A), cpp_tparam_kinds(Ps, Ks).
cpp_tparam_kinds([_|Ps], Ks) :- cpp_tparam_kinds(Ps, Ks).
%% the arguments' KINDS against the parameters': a type for a type parameter, anything but a type for a value one, a pack takes the rest
cpp_kinds_fit([], []).
cpp_kinds_fit([requires(_)|Ps], As) :- !, cpp_kinds_fit(Ps, As).
cpp_kinds_fit([ttp(_, _)|Ps], As) :- !, cpp_kinds_fit(Ps, As).
cpp_kinds_fit([tparam(K, _, _)|_], _) :- ( K == pack ; K = vpack(_) ), !.
cpp_kinds_fit([tparam(K, _, _)|Ps], [A|As]) :- !, cpp_kind_fits(K, A), cpp_kinds_fit(Ps, As).
cpp_kinds_fit([tparam(_, _, D)|Ps], []) :- D \== none, cpp_kinds_fit(Ps, []).
cpp_kind_fits(type, A) :- !, cpp_is_type(A).
cpp_kind_fits(template, _) :- !.
cpp_kind_fits(_, A) :- \+ cpp_is_type(A).
%% a default the definition lacks comes from another declaration of the name (C++ merges them), its parameters renamed to these
cpp_merge_defaults(N, TPs0, Ts, TPs) :- findall(TPs2, ( member(N-tmpl(TPs2, _), Ts), TPs2 \== TPs0, length(TPs2, K), length(TPs0, K) ), Others), cpp_merge_defaults_(TPs0, 1, TPs0, Others, TPs).
cpp_merge_defaults_([], _, _, _, []).
cpp_merge_defaults_([tparam(K, P, none)|Ps], I, All, Others, [tparam(K, P, D)|Qs]) :-
    member(TPs2, Others), ccl_nth(I, TPs2, tparam(_, _, D2)), D2 \== none, !,
    cpp_rename_params(TPs2, All, B), cpp_subst(D2, B, D), I1 is I + 1, cpp_merge_defaults_(Ps, I1, All, Others, Qs).
cpp_merge_defaults_([P|Ps], I, All, Others, [P|Qs]) :- I1 is I + 1, cpp_merge_defaults_(Ps, I1, All, Others, Qs).
cpp_rename_params([], [], []).
cpp_rename_params([tparam(K, P2, _)|Ps2], [tparam(_, P, _)|Ps], B) :- ( P2 == P -> B = B1 ; ( K == type ; K == pack ; K == template ) -> B = [P2-base([], [typedef(P)])|B1] ; B = [P2-id(P)|B1] ), cpp_rename_params(Ps2, Ps, B1).
cpp_rename_params([requires(_)|Ps2], Ps, B) :- cpp_rename_params(Ps2, Ps, B).
cpp_rename_params([ttp(_, _)|Ps2], Ps, B) :- cpp_rename_params(Ps2, Ps, B).
cpp_rename_params(Ps2, [requires(_)|Ps], B) :- cpp_rename_params(Ps2, Ps, B).
cpp_rename_params(Ps2, [ttp(_, _)|Ps], B) :- cpp_rename_params(Ps2, Ps, B).
cpp_template_class_def(declare(_, base(_, [class(_, _, _, Ms)]))) :- Ms \== none.
cpp_template_class_def(declare(_, base(_, [struct(_, Ms)]))) :- Ms \== none.
cpp_template_class_def(declare(_, base(_, [union(_, Ms)]))) :- Ms \== none.
%% a template-id as a type: a class template's instance, or an alias template's type under the bindings
cpp_instantiate_type(N, Args0, T) :- atom(N), cpp_targs_conv(N, Args0, Args), !, cpp_instantiate_type(N, Args, T).
cpp_instantiate_type(N, Args, T) :- atom(N), cpp_nested_template(N, MN), !, cpp_instantiate_type(MN, Args, T).   % a MEMBER CLASS TEMPLATE named bare inside its class, whatever road asks (cpp_path_class walks `_CheckArrayPointerConversion<_Pp>::value' here)
cpp_instantiate_type(N, Args, T) :- atom(N), cpp_nested_alias(N, C, TPs, T0), !, cpp_alias_targs_check(N, Args),                                          % a MEMBER ALIAS TEMPLATE named bare inside its class: optional's `_CheckOptionalArgsCtor<_Up>::template __enable_implicit<_Up>()' (0.47 resolved one only through `C::template _Select<A, B>')
    cpp_targ_values(Args, Args1), cpp_alias_args_fit(N, TPs, Args1), cpp_bind_targs(TPs, Args1, B), cpp_in_class(C, ( cpp_subst(T0, B, T1), cpp_type(T1, T) )).   % no more arguments than parameters (0.182; below)
cpp_instantiate_type(N, Args, T) :- cpp_targs_check(N, Args), cpp_instantiate_type_ns(N, Args, T).
%% A CLASS TEMPLATE'S ARGUMENTS ARE AS MANY AS ITS PARAMETERS TAKE AND OF THEIR KINDS (1.6.214; [temp.arg.general]/1, [temp.arg.type]/1, [temp.arg.nontype]/1):
%% `tc<int, int>' and `tc<>' over `template <class T> struct tc', `tc<1>' and `te<int, int>' over a `template <class T, int N>' made instances with no word; each is
%% clang++'s, with the template's or the parameter's place. A pack takes what is left, a default, a redeclaration's among them, stands for what is not
%% given, and an argument that the walk cannot tell a type from a value is taken
cpp_targs_check(N, Args) :- ( nb_current('$cpp_null_targ', yes) -> Nl = yes, nb_setval('$cpp_null_targ', no) ; Nl = no ), ( nb_getval('$cpp_in_lib', no), atom(N), is_list(Args), catch(cpp_targs_fault(N, Args, W, Nt), _, fail), \+ ( Nl == yes, W = [W1], sub_atom(W1, 0, _, _, 'conversion from \'int\' to') ) -> nb_setval('$ir_fail_note', Nt), cpp_targs_refuse(W) ; true ).
cpp_targs_refuse(W0) :- ( W0 = at(Pl, W) -> ( nb_current('$ccl_src_file', F), catch(dr_en_part_line(Pl, F, L), _, fail) -> cpp_refuse(L, fault(W)) ; cpp_refuse_stmt(fault(W)) ) ; cpp_refuse_stmt(fault(W0)) ).
%% ... an alias template's argument for its template template parameter (1.6.291)
cpp_targs_fault(N, Args, W, gnotes(Ns)) :- cpp_class_template(N, TPs0, typedef(_, _)), memberchk(ttp(_, _), TPs0), cpp_lib_origin(N, no), cpp_targs_params(TPs0, TPs), nth0(J, Args, A1), nth0(J, TPs, tparam(template, P2, _)), memberchk(ttp(P2, In), TPs0), cpp_ttp_unfit(In, A1, tparam(N, P2), W, Ns), !.
cpp_targs_fault(N, Args, W, Nt) :- cpp_class_template(N, TPs0, Item), \+ Item = typedef(_, _), cpp_lib_origin(N, no), cpp_targs_fault_(N, TPs0, Args, class, 0, W, Nt).
%% ... an alias template's that a class has, at its declaration's line (1.6.214)
cpp_alias_targs_check(N, Args) :- ( nb_getval('$cpp_in_lib', no), is_list(Args), catch(( cpp_targs_params(N, TPs, in(alias, N, L)), cpp_targs_fault_(N, TPs, Args, alias, L, W, Nt) ), _, fail) -> nb_setval('$ir_fail_note', Nt), cpp_targs_refuse(W) ; true ).
cpp_targs_fault_(N, TPs0, Args, Kd, AL, W, Nt) :- cpp_targs_fault_at(N, TPs0, Args, Kd, AL, W, At, Ps), ( At = notes(Ns) -> Nt = gnotes(Ns) ; Ps == [] -> Nt = gnotes([]) ; Nt = gnotes([n(At, Ps)]) ).
cpp_targs_fault_at(N, TPs0, Args, Kd, AL, W, At, Ps) :- \+ ( member(A, Args), compound(A), functor(A, F, _), memberchk(F, [pack, expand, unpack]) ),
    cpp_targs_params(TPs0, TPs), ( sub_atom(N, _, 1, _, '.'), atomic_list_concat(Ss, '.', N), last(Ss, B) -> true ; B = N ), length(Args, NA), length(TPs, NP),
    (   \+ ( last(TPs, tparam(K, _, _)), cpp_pack_kind(K) ), NA > NP -> W = ['too many template arguments for ', Kd, ' template \'', B, '\''], ( AL > 0 -> At = line(AL) ; At = tmpl(B) ), Ps = ['template is declared here']
    ;   nth0(I, TPs, tparam(K1, _, none)), \+ cpp_pack_kind(K1), I >= NA, \+ ( '$cpp_tmpl'(N, TPs1, _), cpp_targs_params(TPs1, TPs2), nth0(I, TPs2, tparam(_, _, D)), D \== none ) -> W = ['too few template arguments for ', Kd, ' template \'', B, '\''], ( AL > 0 -> At = line(AL) ; At = tmpl(B) ), Ps = ['template is declared here']
    ;   nth0(J, TPs, tparam(pack, P2, _)), memberchk(ttp(P2, _), TPs0), nth0(J1, Args, A1), J1 >= J, cpp_targ_misfits(template, A1, W) -> ( AL > 0 -> At = line(AL) ; At = tparam(B, P2) ), Ps = []   % a pack of templates
    ;   nth0(J, Args, A1), nth0(J, TPs, tparam(K2, P2, _)), cpp_targ_misfits(K2, A1, W) -> ( AL > 0 -> At = line(AL) ; At = tparam(B, P2) ), ( K2 == template -> Ps = [] ; Ps = ['template parameter is declared here'] )
    ;   nth0(J, Args, A1), nth0(J, TPs, tparam(K2, P2, _)), cpp_targ_unconv(K2, A1, W) -> ( AL > 0 -> At = line(AL) ; At = tparam(B, P2) ), Ps = ['template parameter is declared here']
    ;   nth0(J, Args, A1), nth0(J, TPs, tparam(K2, P2, _)), K2 = base(_, [typedef(TP)]), atom(TP), nth0(I2, TPs, tparam(type, TP, _)), I2 < J, nth0(I2, Args, KT1), cpp_targ_of_param(KT1, A1, W, Nd) -> ( AL > 0 -> At0 = line(AL) ; At0 = tparam(B, P2) ), ( Nd == yes -> At = At0, Ps = ['template parameter is declared here'] ; At = none, Ps = [] )   % a value parameter of an earlier parameter's type (1.6.294), `A<int *, 3>'
    ;   nth0(J, Args, A1), nth0(J, TPs, tparam(template, P2, _)), memberchk(ttp(P2, In), TPs0), ( AL > 0 -> Pl = line(AL) ; Pl = tparam(B, P2) ), cpp_ttp_unfit(In, A1, Pl, W, Ns), At = notes(Ns), Ps = []
    ;   nth0(J, Args, A1), nth0(J, TPs, tparam(K2, P2, _)), compound(K2), \+ cpp_pack_kind(K2), ( K2 = base(_, [auto]) -> A1 = str(_), W0 = 'pointer to subobject of string literal is not allowed in a template argument' ; catch(once(( cpp_type(K2, KT), ccl_resolve_type(KT, RT), ( RT = ptr(_, _) ; RT = ref(_, _) ), cpp_targ_unfit(RT, KT, A1, W0) )), _, fail) ),
        W = [W0], ( A1 = int(_) -> ( AL > 0 -> At = line(AL) ; At = tparam(B, P2) ), Ps = ['template parameter is declared here'] ; At = none, Ps = [] ) ).   % (1.6.219; a literal at each level, 1.6.294)
%% ... its words, by the type that the earlier argument gives: a pointer's or an enumeration's of an integer, an integer's of a scoped enumerator, of a floating value and of one that it does not hold
cpp_targ_of_param(KT0, A, W, Nd) :- catch(cpp_type(KT0, KT), _, fail), catch(ccl_resolve_type(KT, RT), _, fail),
    (   A = int(V), \+ ( V =:= 0, RT = ptr(_, _) ), ( RT = ptr(_, _) ; RT = base(_, [S]), compound(S), functor(S, enum_class, _) ) -> ir_type_aka(KT, T), W = ['value of type \'int\' is not implicitly convertible to \'', T, '\''], Nd = yes
    ;   cpp_targ_unconv(KT, A, W) -> Nd = yes
    ;   ccl_is_integer(RT), \+ ( RT = base(_, [S2]), compound(S2) ), cpp_targ_unfit(RT, KT, A, W0), ( sub_atom(W0, 0, _, _, conversion) -> W = [W0], Nd = yes ; W = [W0, ' [-Wc++11-narrowing]'], Nd = no ) ), !.
%% A TEMPLATE WHOSE LIST DOES NOT TAKE WHAT THE TEMPLATE TEMPLATE PARAMETER'S NAMES ([temp.arg.template]/3 and /4, P0522; 1.6.291): `S<P>' of `template <template <class> class C> struct S' over a `template <class A, class B> struct P' was an
%% instance with no word. The parameter's own list is read as arguments of the template: too many, too few, one of another kind; a pack on either side takes the rest. The program's templates alone
cpp_ttp_unfit(In, A, Pl, W, Ns) :- is_list(In), cpp_ttp_named(A, X), cpp_lib_origin(X, no), cpp_class_template(X, XPs0, Item), cpp_targs_params(XPs0, XPs), cpp_targs_params(In, IPs), IPs \== [], length(IPs, NI), length(XPs, NX), ( sub_atom(X, _, 1, _, '.') -> atomic_list_concat(Ss, '.', X), last(Ss, B) ; B = X ), ( Item = typedef(_, _) -> Kd = 'alias template' ; Kd = 'class template' ),
    \+ ( member(tparam(K0, _, _), IPs), cpp_pack_kind(K0) ), nb_getval('$cpp_line', CL), integer(CL), Hd = [n(line(CL), ['template template argument has different template parameters than its corresponding template template parameter']), n(Pl, ['previous template template parameter is here'])],
    (   \+ ( member(tparam(K1, _, _), XPs), cpp_pack_kind(K1) ), NI > NX -> W = ['too many template arguments for ', Kd, ' \'', B, '\''], append(Hd, [n(tmpl(B), ['template is declared here'])], Ns)
    ;   nth0(I, XPs, tparam(K2, _, none)), I >= NI, \+ cpp_pack_kind(K2), \+ ( '$cpp_tmpl'(X, TPs1, _), cpp_targs_params(TPs1, TPs2), nth0(I, TPs2, tparam(_, _, D)), D \== none ) -> W = ['too few template arguments for ', Kd, ' \'', B, '\''], append(Hd, [n(tmpl(B), ['template is declared here'])], Ns)
    ;   nth0(I, IPs, tparam(K3, _, _)), ( nth0(I, XPs, tparam(K4, XP, _)) -> true ; last(XPs, tparam(K4, XP, _)) ), cpp_ttp_kind(K3, KA), cpp_ttp_kind(K4, KB), KA \== KB, ( KB == value, KA == type -> W = at(Pl, ['template argument for non-type template parameter must be an expression']) ; KB == type, KA == value, W = at(Pl, ['template argument for template type parameter must be a type']) ),
        ( atom(XP), XP \== anon -> XPl = tparam(B, XP) ; XPl = tmpl(B) ), append(Hd, [n(XPl, ['template parameter is declared here'])], Ns) ), !.
%% ... A TEMPLATE WHOSE LIST THE TEMPLATE TEMPLATE PARAMETER'S DOES NOT FIT IS NOT DEDUCED ([temp.arg.template]/3, [temp.deduct.type]/8; 1.6.300): `f(TT<T>)' of a `template <class> class TT' was deduced from an `I<3>' of `template <int N>
%% struct I', `h(TT<Ts...>)' of a `template <class...> class TT' from an `Ar<int, 2>', and the call took it, and the partial specialization of `X<TT<T>>', with no word
cpp_ttp_refuses(N, N1, TPs) :- memberchk(ttp(N, In), TPs), nb_getval('$cpp_in_lib', no), is_list(In), atom(N1), cpp_class_template(N1, XAll, _), cpp_targs_params(In, IPs), IPs \== [], cpp_targs_params(XAll, XPs), \+ cpp_ttp_fits(IPs, In, XPs, XAll, N1), !.
cpp_ttp_fits([], _, Xs, _, N1) :- !, \+ ( member(tparam(K, P, none), Xs), \+ cpp_pack_kind(K), \+ cpp_ttp_defaulted(N1, P) ).
cpp_ttp_fits([tparam(K, P, _)|_], In, Xs, XAll, _) :- cpp_pack_kind(K), !, cpp_ttp_pkind(K, P, In, KA), \+ ( member(tparam(K1, P1, _), Xs), \+ cpp_ttp_pkind(K1, P1, XAll, KA) ).
cpp_ttp_fits([tparam(K, P, _)|Is], In, [X|Xs], XAll, N1) :- X = tparam(K1, P1, _), cpp_ttp_pkind(K, P, In, KA), cpp_ttp_pkind(K1, P1, XAll, KA), ( cpp_pack_kind(K1) -> Xs1 = [X|Xs] ; Xs1 = Xs ), cpp_ttp_fits(Is, In, Xs1, XAll, N1).
cpp_ttp_pkind(K, P, L, KA) :- ( K == pack -> ( memberchk(ttp(P, _), L) -> KA0 = template ; KA0 = type ) ; cpp_ttp_kind(K, KA0) ), !, KA = KA0.
%% ... a default that an earlier declaration of the template gives
cpp_ttp_defaulted(N1, P) :- '$cpp_tmpl'(N1, TPs, _), member(tparam(_, P, D), TPs), D \== none, !.
cpp_ttp_named(A, X) :- ( A = tname(X) ; A = id(X) ; A = base(_, [typedef(X)]) ), atom(X), !.
cpp_ttp_kind(type, type).
cpp_ttp_kind(pack, type).
cpp_ttp_kind(template, template).
cpp_ttp_kind(vpack(_), value) :- !.
cpp_ttp_kind(K, value) :- compound(K).
%% ... and a function template's written ones, which make the candidate none ([temp.arg.explicit]/2, [temp.deduct.general]/2): more than it takes, or one of another kind
cpp_explicit_misfits(TPs0, Args, How, P) :- \+ ( member(A, Args), compound(A), functor(A, F, _), memberchk(F, [pack, expand, unpack]) ), cpp_targs_params(TPs0, TPs), length(Args, NA), length(TPs, NP),
    (   \+ ( member(tparam(K, _, _), TPs), cpp_pack_kind(K) ), NA > NP -> How = many, P = none
    ;   ( append(Pre, [tparam(K9, P9, D9)|_], TPs), cpp_pack_kind(K9) -> ( K9 == pack, \+ memberchk(ttp(P9, _), TPs0) -> K8 = type ; K9 = vpack(K8) -> true ; K8 = template ), length(Pre, N9), findall(tparam(K8, P9, D9), ( between(1, NA, X9), X9 > N9 ), Es), append(Pre, Es, TPs2) ; TPs2 = TPs ),   % the pack takes every argument after its place, `template <class... Ts, bool F = false>'
        nth0(J, Args, A1), nth0(J, TPs2, tparam(K2, P, _)), ( cpp_targ_misfits(K2, A1, [W]) -> true ; K2 == template, memberchk(ttp(P, In), TPs0), cpp_ttp_unfit(In, A1, line(0), W9, _), ( W9 = at(_, W8) -> true ; W8 = W9 ), atomic_list_concat(W8, W) -> true ; compound(K2), \+ cpp_pack_kind(K2), A1 = id(V), atom(V), cpp_local(V), \+ ( catch(cpp_targ_bound(K2, A1, A2), _, fail), ( A2 \= id(_) -> true ; cpp_tpo_name(A2) ) ), W = 'non-type template argument is not a constant expression' ; compound(K2), \+ cpp_pack_kind(K2), catch(once(( cpp_type(K2, KT), ccl_resolve_type(KT, RT), cpp_targ_unfit(RT, KT, A1, W) )), _, fail) ) -> How = kind(W) ).
%% ... or whose value its parameter's type does not take, a converted constant ([temp.arg.nontype]/2; 1.6.214): `f<1.5>()', `g<300>()' of a `char' and `h<0>()' of an `int *' were
%% called with the value cut to the type, with no word; the read's faulty arguments are asked (ccl_targ_const/2)
cpp_targ_unfit(ptr(_, _), KT, A, W) :- ( A = int(_) -> ir_type_aka(KT, T), atomic_list_concat(['conversion from \'int\' to \'', T, '\' is not allowed in a converted constant expression'], W) ; A = str(_), W = 'pointer to subobject of string literal is not allowed in a template argument' ), !.
cpp_targ_unfit(ref(_, _), _, A, W) :- ( A = str(_) -> W = 'reference to string literal is not allowed in a template argument' ; A = index(str(_), _), W = 'reference to subobject of string literal is not allowed in a template argument' ), !.
%% ... and below C++20 no part of an object, but an array's first element for a pointer ([temp.arg.nontype]/2 of C++17; 1.6.219): `pf<&g[3]>()' and `rf<s.b>()' were called
cpp_targ_unfit(RT, _, A, W) :- \+ ccl_std_at_least(20), ( RT = ptr(_, _) -> P = '&', ( A = addr(E) -> true ; A = bin('+', id(N), I) -> E = index(id(N), I) ; A = member(_, _), E = index(A, int(0)) ), \+ ( E = index(id(_), I0), ccl_const_eval(I0, 0) ) ; ( RT = ref(_, _) ; RT = rref(_, _) ), P = '', E = A ),
    cpp_targ_part(E, S), !, atomic_list_concat(['non-type template argument refers to subobject \'', P, S, '\''], W).
cpp_targ_unfit(RT, KT, A, W) :- ccl_is_integer(RT), ( nb_current('$ccl_targ_faults', Fs), member(f(E, V), Fs), E == A -> true ; cpp_targ_value(A, AV), ccl_const_eval(AV, V), integer(V) ), !, ir_type_aka(KT, T),
    (   V == none -> W = 'non-type template argument is not a constant expression'
    ;   V = fp(FA) -> atomic_list_concat(['conversion from \'', FA, '\' to \'', T, '\' is not allowed in a converted constant expression'], W)
    ;   ( ccl_is_bool_type(RT) -> \+ memberchk(V, [0, 1]) ; ccl_cv_wrapped(RT, V, V1), V1 \== V ), atomic_list_concat(['non-type template argument evaluates to ', V, ', which cannot be narrowed to type \'', T, '\''], W) ).
cpp_targ_part(index(E, I), S) :- !, ccl_const_eval(I, K), ( E = id(S0) -> atom(S0), catch(( ccl_type_of(E, T), ccl_resolve_type(T, arr(_, _)) ), _, fail) ; cpp_targ_part(E, S0) ), atomic_list_concat([S0, '[', K, ']'], S).
cpp_targ_part(member(E, F), S) :- atom(F), ( E = id(S0) -> atom(S0) ; cpp_targ_part(E, S0) ), atomic_list_concat([S0, '.', F], S).
%% ... a scoped enumeration's enumerator and a null pointer for an integral parameter ([temp.arg.nontype]/2, [expr.const]/10; 1.6.291): `S<E::A>' over `template <int N> struct S' was an instance of 0
cpp_targ_unconv(K, A, ['value of type \'', AT, '\' is not implicitly convertible to \'', KT, '\'']) :- compound(K), \+ cpp_pack_kind(K), catch(cpp_type(K, T), _, fail), catch(ccl_resolve_type(T, R), _, fail), R = base(_, Rs), \+ ( member(Ry, Rs), compound(Ry) ), ccl_is_arith(R), ( A == nullptr -> AT = 'std::nullptr_t' ; compound(A), cpp_scoped_enum_typed(A, AT) ), ir_type_text(T, KT), !.
cpp_targs_params(TPs0, TPs) :- findall(tparam(K, P, D), member(tparam(K, P, D), TPs0), TPs).
cpp_targ_misfits(type, A, ['template argument for template type parameter must be a type']) :- !, cpp_targ_kind(A, value).
cpp_targ_misfits(template, A, ['template argument for template template parameter must be a class template or type alias template']) :- !, ( A = int(_) -> true ; cpp_targ_kind(A, value) -> true ; A = base(_, [S|_]), atom(S) -> cpp_targ_kind(A, type) ; A = base(_, [typedef(X)]), atom(X), ( cpp_type_name_only(X) -> true ; \+ ccl_known_template(X), catch(ccl_tag(X, _), _, fail) ), \+ catch('$cpp_inst'(X, _), _, fail) ).
cpp_targ_misfits(K, A, ['template argument for non-type template parameter must be an expression']) :- compound(K), \+ cpp_pack_kind(K), cpp_targ_kind(A, type).
cpp_targ_kind(A, value) :- ( number(A) ; compound(A), functor(A, F, _), memberchk(F, [int, uint, long, ulong, llong, ullong, bool, chr, float, bin, neg, not, sizeof, sizeof_type, addr, str, cond]) ), !.
cpp_targ_kind(id(N), value) :- atom(N), !, ( cpp_local(N) -> true ; catch(ccl_enum_value(N, _), _, fail) -> true ; catch(ccl_gdeclared(N, _), _, fail) ), \+ catch(cpp_class_l(N, _), _, fail), !.
cpp_targ_kind(A, type) :- compound(A), functor(A, F, _), memberchk(F, [ptr, ref, rref, arr]), !.
cpp_targ_kind(base(_, Ss), type) :- is_list(Ss), ( Ss = [typedef(X)] -> atom(X), ( catch(cpp_class_l(X, _), _, fail) -> true ; catch(ccl_typedef_of(X, _), _, fail) -> true ; catch(ccl_tag(X, _), _, fail) ) ; forall(member(S, Ss), atom(S)) ), !.
cpp_instantiate_type_ns('__make_integer_seq', [A1, TA, NA], T) :- !,                          % CLANG'S BUILTIN TEMPLATE `__make_integer_seq<S, T, N>' IS `S<T, 0, 1, ..., N-1>': libc++'s index sequences, which the piecewise pair behind map::operator[] is built on
    ( A1 = tname(B) -> true ; A1 = base(_, [typedef(B)]), atom(B) ),
    ( cpp_targ_value(NA, NV) -> true ; NV = NA ), ( ccl_const_eval(NV, N) -> true ; cpp_refuse(0, integer_seq_size(NA)) ),
    findall(int(I), ( between(1, N, I0), I is I0 - 1 ), Is),
    cpp_type(base([], [typedef(tmpl(B, [TA|Is]))]), T).
cpp_instantiate_type_ns('__type_pack_element', [NA|Ts], T) :- !,                                % CLANG'S BUILTIN `__type_pack_element<I, Ts...>' IS THE I-TH OF Ts: libc++'s tuple_element, which tuple's get<I> is typed by
    ( cpp_targ_value(NA, NV) -> true ; NV = NA ), ( ccl_const_eval(NV, I) -> true ; cpp_refuse(0, type_pack_index(NA)) ),
    ( nth0(I, Ts, T0) -> true ; cpp_refuse(0, type_pack_index(NA)) ), cpp_type(T0, T).
cpp_instantiate_type_ns(N, Args, T) :-
    (   cpp_class_template(N, TPs, Item), Item = typedef(_, [var(_, T0, _)]) -> cpp_alias_args_fit(N, TPs, Args), cpp_bind_targs(TPs, Args, B), cpp_subst(T0, B, T1), cpp_type(T1, T)   % an alias template (the class definition wins the name)
    ;   cpp_instantiate_class(N, Args, Name), T = base([], [typedef(Name)]) ).
%% A TEMPLATE-ID QUALIFIED BY A SCOPE NAMES THAT SCOPE'S TEMPLATE, NEVER A MEMBER TEMPLATE OF THE CLASS BEING WALKED
%% ([basic.lookup.qual]/1; 0.182): the clauses of cpp_type/2 before the door take a class's own member templates through the
%% class, and what comes here qualified is a namespace's, which flattens. libc++ 22's vector declares `template <class _Up,
%% class _Alloc> using __split_buffer = std::__split_buffer<_Up, _Alloc, __split_buffer_pointer_layout>;', and the alias's
%% body, flattened, found the alias again in vector's class context, binding two of its three arguments, without end and
%% with no trace line: every std::vector over libc++ 22 ran past the memory cap.
cpp_instantiate_type_of(X, N, Args, T) :- ( X = scoped(_, _) -> cpp_instantiate_type_ns(N, Args, T) ; cpp_instantiate_type(N, Args, T) ).
%% AN ALIAS TEMPLATE TAKES NO MORE ARGUMENTS THAN IT HAS PARAMETERS ([temp.arg]/1; 0.181), a pack aside: more is no use of
%% it, refused by name. cpp_bind_targs/3 dropped the arguments past the parameters, and an alias whose body names its own
%% flattened name -- std::pmr::basic_string, `std::basic_string<_CharT, _Traits, polymorphic_allocator<_CharT>>', bare
%% beside a class template that <iosfwd> declares and nothing defines -- resolved itself without end: a call over
%% `const std::string &' with <string> unread ran to the memory cap with no trace line (exceptionptr.cpp, <stdexcept>'s
%% runtime_error). Such an alias is keyed apart since (cpp_qualify_item/4); this stops any other such loop by its name
cpp_alias_args_fit(N, TPs, Args) :-
    (   ( member(tparam(K, _, _), TPs), cpp_pack_kind(K) ; memberchk(pack(_), Args) ) -> true
    ;   findall(x, member(tparam(_, _, _), TPs), Ps), length(Ps, NP), length(Args, NA), NA =< NP -> true
    ;   cpp_refuse(0, too_many_template_arguments(N)) ).
cpp_nested_alias(N, C, TPs, T0) :- nb_getval('$cpp_class_ctx', C0), atom(C0), C0 \== none, cpp_nested_alias_of(C0, N, C, TPs, T0).
cpp_nested_alias_of(C, N, C, TPs, T0) :- '$cpp_mt'(C, N, TPs, typedef(_, [var(_, T0, _)|_])), !.
cpp_nested_alias_of(C, N, C1, TPs, T0) :- cpp_enclosing(C, EC), !, cpp_nested_alias_of(EC, N, C1, TPs, T0).
cpp_nested_alias_of(C, N, C1, TPs, T0) :- cpp_base_scope(C, B), cpp_nested_alias_of(B, N, C1, TPs, T0), !.
cpp_template_defined(declare(_, base(_, [class(_, _, _, Ms)]))) :- Ms \== none.
cpp_template_defined(declare(_, base(_, [struct(_, Ms)]))) :- Ms \== none.
cpp_template_defined(declare(_, base(_, [union(_, Ms)]))) :- Ms \== none.
cpp_template_defined(declaration(_, _, _, _)).
cpp_template_defined(typedef(_, _)).
%% template arguments as the bindings take them: a type resolved, an expression desugared and folded to its constant
cpp_targ_values([], []).
cpp_targ_values([A0|As], [A|Bs]) :- cpp_targ_value(A0, A), cpp_targ_values(As, Bs).
%% ... A CLASS'S VALUE THAT A CONSTRUCTOR MAKES, `F<A{3}>' and `w<A(6)>' (1.6.283; [temp.arg.nontype]/1), keeps its form, each argument its value: the parameter's object runs the constructor (cpp_class_nttp/4), as a function template's argument does. Walked here, where no
%% statement holds a temporary, it was `no matching constructor for initialization of 'A''
cpp_targ_prvalue(A0, A) :- nb_getval('$cpp_in_lib', no), nonvar(A0), ( A0 = braced_temp(call(F, Vs)), A = braced_temp(call(F, Ws)) ; A0 = call(F, Vs), A = call(F, Ws) ), Vs = [_|_], ( F = id(N), atom(N) -> true ; F = scoped(_, _) ), \+ ( F = id(N1), cpp_names_function(N1) ),
    cpp_targ_prv_name(F, F1), catch(cpp_type(base([], [typedef(F1)]), T), _, fail), cpp_class_of_type(T, C), atom(C), \+ cpp_lib_class(C), cpp_has_ctors(C), \+ cpp_aggregate_class(C), \+ ( member(V, Vs), nonvar(V), V = init(_) ), cpp_targ_values(Vs, Ws), \+ ( member(W, Ws), cpp_is_type(W) ).
cpp_targ_prv_name(id(N), N) :- !.
cpp_targ_prv_name(F, F).
cpp_targ_value(type(T0), T) :- !, cpp_type(T0, T).
cpp_targ_value(A0, _) :- A0 = cast(T, int(0)), nonvar(T), T = ptr(_, _), nb_getval('$cpp_in_lib', no), nb_setval('$cpp_null_targ', yes), fail.   % a null pointer that is cast, whose value is the 0 of no literal (1.6.294): `A<(int *)0>' is a valid argument
cpp_targ_value('$tref'(E), A) :- !, ( cpp_ref_targ(E, A0) -> A = A0 ; cpp_targ_value(E, A) ).
cpp_targ_value(A0, A) :- cpp_ns_object_targ(A0, K), !, cpp_targ_value(id(K), A).   % a namespace's object or function whose name a file's type has (1.6.196): `w<n::E>()' over `long E[4]' beside `enum class E'
cpp_targ_value(A0, T) :- cpp_targ_tmpl_name(A0, T), !.   % `Tester::template Apply' with no arguments: a member alias template's NAME, a template template argument ([temp.arg.template]; 0.109), and a member class template's (1.6.214)
cpp_targ_value(base([], [typedef(scoped(Path, N))]), A) :- atom(N), cpp_scope_class(Path, C), \+ cpp_class_typedef(C, N, _), !,   % a NAME: `X<T>::value'; a template-id last, `C::template ap<T>', is a member alias template and a TYPE, taken below (0.93)   % X<T>::value read as a type: the class has no such type, so a value
    ( cpp_static_const(C, N, _) -> true ; cpp_static_member(C, N, _) -> true ; cpp_refuse(0, no_member_type(C, N)) ),   % ... unless it has no such MEMBER either: `typename _Up::category' on a class without one, which is the SFINAE that rejects the candidate
    cpp_targ_value(scoped(Path, N), A).
cpp_targ_value(base([], [typedef(scoped(Path, N))]), A) :- cpp_enumerator(Path, N, V), !, cpp_enum_targ(Path, N, V, A).   % A SCOPED ENUMERATOR AS A TEMPLATE ARGUMENT IS ITS VALUE (0.93): `__base<_Trait::_TriviallyAvailable, _Types...>' in libc++'s variant, `holder<Trait::two, 5>' -- read as a type and keyed by its spelling, `scopedTraittwo', the static it fed never folded
cpp_targ_value(scoped(Path, N), A) :- cpp_enumerator(Path, N, V), !, cpp_enum_targ(Path, N, V, A).
%% A SCOPED NAME THAT IS A TYPE OF ITS CLASS IS A TYPE ARGUMENT (0.100): in an EXPRESSION, `is_same<iterator_traits<int *>::
%% iterator_category, random_access_iterator_tag>::value', the reader gives the argument as the value form `scoped(Path, N)'
%% (it cannot know the member is a type), and walked as an expression it became the static member's name
%% `id('iterator_traits.int_p.iterator_category')' -- keyed so, `is_same' compared two spellings and answered 0, which is how
%% libc++ 18's `move_iterator::iterator_category' (an `_If' over that trait) came out wrong for vector::insert
cpp_targ_value(scoped(Path, N), T) :- atom(N), cpp_scope_class(Path, C), cpp_class_typedef(C, N, _), !, cpp_type(base([], [typedef(scoped(Path, N))]), T).
cpp_targ_value(base(_, [typedef(X)]), bool(V)) :- cpp_template_id(X, N, Args0), cpp_concept_known(N), !,   % a CONCEPT-ID as a template argument is its truth: `conditional_t<__primary_template<iterator_traits<...>>, ...>' (C++20's iterator_traits)
    cpp_targ_values(Args0, Args), ( cpp_concept_holds(N, Args) -> V = true ; V = false ).
cpp_targ_value(base(_, [typedef(X)]), A) :- cpp_member_vt_id(X, MN, Args0), !, cpp_targ_values(Args0, Args), cpp_instantiate_variable(MN, Args, A).   % ... and a member variable template's (1.6.196)
cpp_targ_value(base(_, [typedef(X)]), A) :- cpp_template_id(X, N, Args0), cpp_variable_template(N), !,   % `integral_constant<bool, __is_floating_point_impl<T>>': read as a type, it is a VARIABLE template's value
    cpp_targ_values(Args0, Args), cpp_instantiate_variable(N, Args, A).
%% `X::template f<U>()' in a template argument reads as a FUNCTION TYPE returning `X::f<U>' and taking nothing --
%% the reader cannot know that f is a member function template, where C++ knows it from the class. The class
%% does know: where it HAS such a member template, the argument is the CALL it means and its VALUE is asked
%% (libc++'s pair, `__enable_if_t<_CheckArgsDep::template __is_pair_constructible<_U1, _U2>(), int> = 0').
cpp_targ_value(fn(base([], [typedef(scoped(Path, tmpl(M, TArgs)))]), [], false), A) :- atom(M), cpp_scope_class(Path, C), '$cpp_mt'(C, M, _, _), !,
    cpp_targ_value(call(scoped(Path, tmpl(M, TArgs)), []), A).
cpp_targ_value(A0, A) :- ( A0 = id(N) -> true ; A0 = base(_, [typedef(N)]) ), atom(N), cpp_class_ctx(Cx), Cx \== none, \+ cpp_class_typedef(Cx, N, _, _), cpp_static_const(Cx, N, V), !, A = V.   % A STATIC CONST NAMED BARE AS A TEMPLATE ARGUMENT folds to its value, as it does in an expression (0.60): libc++'s find calls `std::__str_find<value_type, size_type, traits_type, npos>(...)', and read as a type the name keyed the instance and reached its body undeclared
%% A NAME CALLED WITH NO ARGUMENT, `rank()', READS AS A FUNCTION TYPE RETURNING `rank' in a template argument too: [temp.arg]/2
%% takes the type-id only where it IS one, and a name that a static member function of the class the argument is written in
%% hides -- its bases' and enclosing classes' -- or that a path names a static member function of, is none. The argument is the
%% CALL it means and its VALUE is asked (0.201): libc++'s mdspan writes `make_index_sequence<rank()>()' and `array<_OtherIndexType,
%% rank()>', and its layouts `array<index_type, extents_type::rank()>', where <type_traits>' class template `rank' made the
%% name a type and `__make_integer_seq' met a function type (`integer_seq_size').
cpp_targ_value(fn(base([], [typedef(N)]), [], false), A) :- atom(N), cpp_class_ctx(Cx), Cx \== none, \+ cpp_class_typedef(Cx, N, _), cpp_static_fn_called(Cx, N), !,
    cpp_targ_value(call(id(N), []), A).
cpp_targ_value(fn(base([], [typedef(scoped(Path, N))]), [], false), A) :- atom(N), catch(cpp_scope_class(Path, C), _, fail), \+ cpp_class_typedef(C, N, _), cpp_static_fn_owner(C, N, _), !,
    cpp_targ_value(call(scoped(Path, N), []), A).
cpp_targ_value(A0, A) :- cpp_is_type(A0), !, cpp_type_named(A0, A).   % an argument that is an instance is named and not asked complete (1.6.219; cpp_type_named/2)
cpp_targ_value(pack(X), pack(X)) :- !.
cpp_targ_value(A0, A) :- cpp_member_targ(A0, N), !, ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_expr(Cx, A0, A1), ( A1 = cast(memptr(C, Q, T), X), is_list(Q) -> A = cast(memptr(C, [mname(N)|Q], T), X) ; A = A1 ).
cpp_targ_value(A0, A0) :- A0 = cast(memptr(_, Q, _), _), is_list(Q), memberchk(mname(_), Q), !.
cpp_targ_value(A0, id(N)) :- ( A0 = id(Nk) ; A0 = base([], [typedef(Nk)]) ), atom(Nk), cpp_local_tpo(Nk, none, N), !.   % (1.6.283)
cpp_targ_value(A0, A) :- cpp_targ_prvalue(A0, A), !.   % (1.6.283)
cpp_targ_value(A0, A) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_expr(Cx, A0, A1),   % IN THE CLASS the argument is written in, as a decltype's expression is: libc++'s __value_func::swap declares `aligned_storage<sizeof(__buf_)>::type __tempbuf', and walked with no context `__buf_' was a name with no type and the bound did not fold
    ( A1 = bool(_) -> A = A1 ; cpp_watched_value(A1, V) -> cpp_typed_value(A1, V, A) ; \+ cpp_lvalue(A1), cpp_unfolded_said(A1, 0, targ_not_constant) ; A = A1 ).   % an object's name may be a reference parameter's, `QR<g>' over `template <int &R>', which reads nothing
     % one that is no constant expression is refused in clang++'s words (1.6.196): `T<f(0)>' that divides by zero built
%% THE ADDRESS OF A MEMBER AS A TEMPLATE ARGUMENT KEEPS THE MEMBER'S NAME (1.6.196; [temp.type]/2.6, Itanium 5.1.5.4): a pointer to a data
%% member is its offset, and `t<&U::p>' and `t<&U::q>' over a union's two members were one instance, `LM1Ui0E', one static local; the
%% name stands among the qualifiers of its type (`mname(N)'), which an expression's type leaves out (ccl_type_of/2) and the
%% mangler reads, `XadL_ZN1U1qEEE'; `M<&A::f>()' over a member function was refused, `not lowered yet: expr(tmpl(...))'
cpp_member_targ(addr(scoped(P, N)), N) :- P = [_|_], nb_getval('$cpp_in_lib', no), ( atom(N) -> true ; N = operator(_) ), catch(cpp_scope_class(P, C), _, fail), \+ catch(cpp_static_member(C, N, _), _, fail).
%% A VALUE ARGUMENT KEEPS ITS TYPE ([temp.arg.nontype]/1; 0.199): the folded constant is a literal of the argument's own
%% type -- `int', `unsigned', `long', `unsigned long', `char', `bool', and `long long' and `unsigned long long' as the casts
%% their literals are -- so that `template <auto N>' over `'a'' is a `char' in its instance and `X<'a'>' another class than
%% `X<97>'; a type no literal spells (an enumeration, `short', a character type but `char') and a value past 2^60 keep the
%% `int' they were. A parameter of a written type converts the argument to it where it is bound (cpp_vbinds_typed/3).
cpp_typed_value(A1, V, A) :- integer(V), catch(ccl_type_of(A1, T), _, fail), T \== unknown, ( cpp_value_lit(T, V, A0) -> true ; cpp_enum_value_lit(T, V, A0) ), !, A = A0.
cpp_typed_value(_, V, int(V)).
%% AN ENUMERATION'S VALUE AS A TEMPLATE ARGUMENT KEEPS ITS TYPE too (0.203; [temp.arg.nontype]/1): the cast of its value to the enum,
%% named by its tag, so that `X<Color::Red>' and `X<0>' of a placeholder are two classes, `decltype' of the value is the enumeration,
%% and the type information spells it (`1XIL5Color0EE'). It was its number, an int
cpp_enum_value_lit(T, V, cast(base([], [typedef(Tag)]), int(V))) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, [E]), compound(E), ( E = enum(Tag, _) ; E = enum_class(Tag, _) ), atom(Tag), Tag \== anon.
cpp_enum_targ(Path, N, V, A) :- integer(V), ( cpp_class_ctx(Cx) -> true ; Cx = none ), ( cpp_enum_path_tag(Cx, Path, Tag) -> true ; cpp_ns_enum_tag(Path, N, _, Tag) -> true ; cpp_hdr_enum_tag(Path, N, Tag) ), atom(Tag), !, A = cast(base([], [typedef(Tag)]), int(V)).
cpp_enum_targ(_, _, V, int(V)).
cpp_value_lit(T, V, A) :- catch(ccl_resolve_type(T, R), _, fail), R = base(_, Sp), \+ ( member(X, Sp), compound(X) ), cpp_canon_specs(Sp, Cs), cpp_value_lit_(Cs, V, A), !.
cpp_value_lit_(_, V, int(V)) :- \+ integer(V), !.
cpp_value_lit_([int], V, int(V)).
cpp_value_lit_([unsigned], V, uint(V)).
cpp_value_lit_([long], V, long(V)).
cpp_value_lit_([unsigned, long], V, ulong(V)).
cpp_value_lit_([long, long], V, cast(base([], [long, long]), long(V))).
cpp_value_lit_([unsigned, long, long], V, cast(base([], [unsigned, long, long]), ulong(V))).
cpp_value_lit_([char], V, chr(V)).
cpp_value_lit_([bool], V, bool(B)) :- ( V =:= 0 -> B = false ; B = true ).
cpp_value_lit_([wchar_t], V, wchr(V)).
cpp_value_lit_([char16_t], V, u16chr(V)).
cpp_value_lit_([char32_t], V, u32chr(V)).
cpp_value_lit_([char8_t], V, cast(base([], [char8_t]), chr(V))).
cpp_value_lit_(Cs, V, cast(base([], Cs), int(V))) :- memberchk(Cs, [[short], [unsigned, short], [signed, char], [unsigned, char], ['__int128'], [unsigned, '__int128']]).
cpp_enum_scope(Path) :- append(_, [E], Path), atom(E), ccl_tag(E, Ms), Ms \== none, ccl_is_enum_tag(Ms), \+ cpp_path_is_ns(Path).   % the enum's name last (the namespaces before it flatten away); its enumerators are global names
cpp_variable_template(N) :- atom(N), catch(cpp_template(N, _, declaration(_, _, _, [var(_, _, _)|_])), _, fail),
    \+ ( cpp_template(N, _, I), cpp_template_class_def(I) ), !.
cpp_member_vt_id(scoped(Path, tmpl(N, Args)), MN, Args) :- atom(N), cpp_member_vt(Path, N, MN).
cpp_member_vt_id(tmpl(N, Args), MN, Args) :- atom(N), cpp_nested_template(N, MN), cpp_variable_template(MN).
cpp_member_vt(Path, N, MN) :- catch(cpp_scope_class(Path, C), _, fail), atom(C), cpp_nested_template_of(C, N, MN), cpp_variable_template(MN), !.
%% every type the walk meets goes through here: a template-id becomes its instance's name
cpp_type(T0, T) :- \+ compound(T0), !, T = T0.
cpp_type(T0, _) :- nb_current('$cpp_amb_any', yes), cpp_amb_in(T0, SN), !, cpp_amb_refuse(SN).   % (1.6.282)
%% A SCOPED NAME AN EXPRESSION WALK TURNED INTO `id(N)' IS THE TYPEDEF N (0.93): a builtin trait's `type(...)' argument goes
%% through the expression walk, which makes `typename add_const<int>::type' the name `add_const.int.type' wrapped in `id',
%% and the type-call road unwrapped that by hand (cpp_type_call's caller) where `__is_same' and `__is_constructible' did not
%% -- so libc++ 18's is_copy_constructible, `__is_constructible(_Tp, __add_lvalue_reference_t<typename add_const<_Tp>::type>)',
%% compared a name with a type and answered 0 for every pointer. One door for every road.
cpp_type(base(Q, [typedef(id(N))]), T) :- !, cpp_type(base(Q, [typedef(N)]), T).
cpp_type(base(Q, [typedef(tmpl(N, Args))]), T) :- atom(N), cpp_nested_template(N, MN), !, cpp_type(base(Q, [typedef(tmpl(MN, Args))]), T).   % a MEMBER CLASS TEMPLATE named bare in its class (cpp_nested_template_put)
cpp_type(base(Q, [typedef(scoped(Path, tmpl(N, Args)))]), T) :- atom(N), cpp_scope_class(Path, C), cpp_nested_template_of(C, N, MN), !, ( atom(C) -> ( cpp_class_ctx(Cx) -> true ; cpp_body_ctx(Cx) ), cpp_check_access(Cx, C, N) ; true ), cpp_type(base(Q, [typedef(tmpl(MN, Args))]), T).   % ... or through its class
cpp_type(base(Q, [typedef(scoped(Path, tmpl(N, Args)))]), T) :-                            % C::template _Select<A, B>: the class's member ALIAS template, in the class's own words
    cpp_scope_class(Path, C0), cpp_member_alias_of(C0, N, C, TPs, T0), !,   % ... its own, or a BASE's (0.109): libc++'s `_ITER_CONCEPT' is `__iter_concept_cache<I>::type::template _Apply<I>', the tester's alias through two bases
    cpp_targ_values(Args, Args1), cpp_bind_targs(TPs, Args1, B), cpp_in_class(C, ( cpp_subst(T0, B, T1), cpp_type(T1, T2) )), cpp_merge_quals(Q, T2, T).
%% ... and a name QUALIFIED BY A NAMESPACE whose items were indexed apart (cpp_ns_quals), which is the only way
%% to tell `__function::__maybe_derive_from_unary_function<_Rp(_ArgTypes...)>' from the `std::' one of that name
cpp_type(base(Q, [typedef(scoped(Path, tmpl(N, Args)))]), T) :- atom(N), cpp_ns_key(Path, N, K), !, cpp_type(base(Q, [typedef(tmpl(K, Args))]), T).
cpp_type(base(Q, [typedef(scoped(Path, N))]), T) :- atom(N), cpp_ns_key(Path, N, K), !, cpp_type(base(Q, [typedef(K)]), T).
%% ... or, where two headers' reads declare the name in two namespaces and no read keyed it apart, by the qualifier's namespace's
%% items under a key of their own (0.218, cpp_cross_key/3): `__itoa::__traits<_Tp>' after <string>'s `__variant_detail::__traits'
cpp_type(base(Q, [typedef(scoped(Path, tmpl(N, Args)))]), T) :- atom(N), is_list(Path), cpp_cross_key(Path, N, K), !, cpp_type(base(Q, [typedef(tmpl(K, Args))]), T).
cpp_type(base(Q, [typedef(scoped(Path, N))]), T) :- atom(N), is_list(Path), cpp_cross_key(Path, N, K), !, cpp_type(base(Q, [typedef(K)]), T).
cpp_type(base(Q, [typedef(K)]), T) :- atom(K), cpp_hdr_keyed_typedef(K, T0), !, cpp_merge_quals(Q, T0, T1), cpp_type(T1, T).   % A HEADER'S KEYED TYPEDEF is its definition (0.201): `std::pmr::string', `pmr.string' (cpp_ns_typedef_quals/3)
cpp_type(base(Q, [typedef(tmpl(N, Args))]), T) :- atom(N), cpp_using_type_key(N, template, K), !, cpp_type(base(Q, [typedef(tmpl(K, Args))]), T).   % a header's keyed CLASS TEMPLATE named bare through a using of its namespace (0.161; below)
cpp_type(base(Q, [typedef(X)]), T) :- cpp_template_id(X, N, [C, A, B]), cpp_conditional_alias(N), catch(cpp_targ_value(C, CV), _, fail), cpp_truth(CV, Tr), !,   % THE ARM THE CONDITION TAKES, and only that one (0.136): `__writer_container<void>' in libc++'s `__writer_selector' is never completed
    ( Tr == true -> cpp_type(A, T0) ; cpp_type(B, T0) ), cpp_merge_quals(Q, T0, T).
cpp_type(base(Q, [typedef(X)]), base(Q, [int])) :- nb_current('$cpp_fns_walked', no), cpp_rc_on, cpp_template_id(X, N, _), cpp_tmpl_nowhere(N), !.   % A CLASS REGISTERED OVER A TEMPLATE THAT NOTHING DECLARES (1.6.214): the walk of its item says the word (cpp_rc_unk/5); the unit ended here, `template_without_body(vector)' with no line, and every other error of it was lost
cpp_type(base(Q, [typedef(X)]), T) :- cpp_template_id(X, N, Args), !,                       % the traces fire only under '$cpp_trace': a failure here is otherwise silent
    cpp_targs_faulty_of(X, N, Args), ( cpp_targ_values(Args, Args1) -> true ; cpp_trace(targ_values_failed(N)), fail ),
    ( cpp_instantiate_type_of(X, N, Args1, T0) -> true ; cpp_trace(instantiate_failed(N)), fail ),
    cpp_merge_quals(Q, T0, T).
cpp_type(base(Q, [typedef(scoped(Path, N))]), T) :- cpp_scope_class(Path, C), !,           % C::value_type, X<T>::type: the class's typedef (none: no type -- what SFINAE reads)
    ( atom(N), atom(C) -> ( cpp_class_ctx(Cx) -> true ; cpp_body_ctx(Cx) ), cpp_check_access(Cx, C, N) ; true ),   % A NESTED TYPE'S NAME has its access (0.127): `Outer::Secret' outside Outer, its members and its friends is refused
    (   cpp_class_typedef(C, N, T0, Def) -> cpp_ctype_resolve(Def, T0, T1), cpp_merge_quals(Q, T1, T), cpp_touch_nested(T1)
    ;   cpp_plain_member_type(C, N, T1) -> cpp_merge_quals(Q, T1, T)
    ;   cpp_no_member_type(C, N) ).
cpp_type(base(Q, [decltype(call(id('__builtin_source_location'), []))]), T) :- !, cpp_srcloc_ptr_type(T0), cpp_merge_quals(Q, T0, T).   % its type alone, no place made (0.166): libc++'s `using __bsl_ty = decltype(__builtin_source_location());'
cpp_type(base(Q, [decltype(paren(E))]), T) :- !, ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_unevaluated(cpp_expr(Cx, E, E1)),   % `decltype((x))' (0.197): by the operand's value category, an lvalue `T &' (cpp_decltype_paren/2)
    ( cpp_decltype_paren_src(E, E1, T01) -> cpp_merge_quals(Q, T01, T) ; cpp_trace(decltype_untyped(E1)), cpp_refuse(0, decltype_unknown) ).
cpp_type(base(Q, [typeof(X0)]), T) :- nb_getval('$cpp_in_lib', no), compound(X0), ( X0 = spelled(_, X) -> true ; X = X0 ), X \= unqual(_), \+ ccl_type_term(X), \+ \+ ( ck_sub_term(S, X), compound(S), S = call(_, _) ), !,   % GNU'S typeof OF A CALL (1.6.214): the call's own, walked as decltype's is, with no reference: `__typeof__(X(8).g()) y' was `not lowered yet: specs(...)'
    cpp_type(base([], [decltype(X)]), T0), ccl_unref(T0, T1), cpp_merge_quals(Q, T1, T).
cpp_type(base(Q, [decltype(E)]), T) :- cpp_decltype_declared(E, T0), !, cpp_merge_quals(Q, T0, T).   % AN UNPARENTHESIZED NAME'S DECLARED TYPE, before the desugaring folds a constant (0.199; cpp_decltype_declared/2)
cpp_type(base(Q, [decltype(E)]), T) :- !, ( cpp_class_ctx(Cx) -> true ; Cx = none ), ( cpp_std_move_call(E, X) -> cpp_quiet_walk(Cx, X, X1), E1 = move(X1) ; cpp_quiet_walk(Cx, E, E1) ),   % `decltype(std::move(x))' typed before the desugaring drops the move of a value without owners (0.112)   % IN THE CLASS whose member the decltype is, where C++ looks its names up: `using type = decltype(__find_base(static_cast<_Tp *>(nullptr)))' names a static member of that class, and walked with no context the call stayed as written and had no type
    ( cpp_uneval_gone(E1) -> cpp_no_path_member(E) ; true ), cpp_uneval_members(E1), ( cpp_decltype_of(E1, T0) -> cpp_dep_uneval(E1), cpp_decltype_off(T0, T01), cpp_merge_quals(Q, T01, T) ; cpp_trace(decltype_untyped(E1)), cpp_no_path_member(E), cpp_refuse(0, decltype_unknown) ).   % an object's alignment or place is never its type's (0.206, cpp_storage_off/2)
cpp_type(base(Q, [builtin_type(N, Args)]), T) :- !, cpp_builtin_type(N, Args, T0), cpp_merge_quals(Q, T0, T).
cpp_type(base(_, [typedef(scoped(Path, N))]), _) :- memberchk(nonclass(A), Path), !, ( nb_current('$cpp_reg_open', [_|_]) -> true ; cpp_no_prior(A) ), cpp_refuse(0, no_member_type(A, N)).   % a type has no member types (cpp_subst_path)
%% ... NOR HAS AN ENUMERATION (1.6.214; [temp.deduct.general]/8): `op::h(E1)' over `template <class X, class = typename X::type> int h(X)' beside `int h(int)' took
%% the template, with no word, and `typename X::type r(X)' was `not lowered yet: instance_refused('r.E',unknown_type(type))': the segment that an enumeration's name is
%% may name an enumerator, and a type never
cpp_type(base(_, [typedef(scoped([X], N))]), _) :- atom(X), atom(N), X \== global, cpp_enum_named(X), \+ cpp_ns_only([X]), !, cpp_refuse(0, no_member_type(X, N)).
cpp_type(base(Q, [typedef(scoped([global], N))]), T) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_class_ctx(C), atom(C), C \== none, cpp_class_typedef(C, N, _), \+ ccl_typedef_of(N, _), catch(ccl_tag(N, _), _, fail), !, ccl_resolve_type(base(Q, [typedef(N)]), T).   % `::In' in a class with an In of its own is the file's (1.6.214; [basic.lookup.qual.general]/4), by its record, since a later ask looks the bare name up in the class
cpp_type(base(Q, [typedef(scoped(Path, N))]), base(Q, [typedef(N)])) :- atom(N), ccl_typedef_of(N, D), cpp_self_typedef(N, D), !.   % ... AND A NAME WHOSE FLATTENED FORM IS ITS OWN DEFINITION IS LEFT ALONE, without the hook and without the trace (0.64's self-typedef, from the flattened side): libc++'s type_info writes `typedef __type_info_implementations::__impl __impl' over a NAMESPACE, and the namespace flattening makes that `typedef __impl __impl' -- asked once per member of the class, it printed 139,393 flattens and took the machine's memory
cpp_type(base(Q, [typedef(scoped(Path, N))]), T) :- atom(N), !,
    ( nb_current('$cpp_where', W) -> true ; W = top ), cpp_trace(flatten(Path, N, in(W))),   % std::string: the namespace flattens (a class the resolver missed flattens too -- the trace tells)
    ( nb_current('$cpp_in_lib', no), cpp_ns_only(Path), cpp_class_hides(N) -> cpp_in_class(none, cpp_type(base(Q, [typedef(N)]), T)) ; cpp_type(base(Q, [typedef(N)]), T) ).   % ... AND THE BARE NAME GOES THROUGH THE HOOK AGAIN: `std::string' is an alias of a template-id, and flattened and left there it reached the lowering as `basic_string<char>' itself
%% AN ELABORATED NAME ([dcl.type.elab]/1, [class.pre]/1; 1.6.72; cpp_elab_named/2) names the class as its bare name does: a
%% qualified name or a template-id, `struct n::Fo g;' and `class B<int> b;', is that name (`not lowered yet:
%% struct(scoped([n],'Fo'))' and `specs([class(tmpl('B',...),none)])'), a class's nested class named in the class, `class In
%% i;', its nested type (`no_member(i, ...)' at its use); clang++ builds each. The key `class' before a bare name is the
%% resolver's (ccl_resolve_base/3), so the type keeps the key that the program wrote, for the words
%% ... AND A QUALIFIED NAME OF A CLASS KEEPS ITS KEY AS A BARE ONE DOES (1.6.98): `struct n::S s' is `struct S' over the class's flat
%% name, so that clang++'s words keep the key, `no viable conversion from 'struct n::S' to 'unsigned int''; it was the class's
%% typedef, `'n::S''. A template-id goes on as the typedef
cpp_type(base(Q, [E]), T) :- cpp_elab_named(E, X), X = scoped(_, N), atom(N), E =.. [Tag, _, none], memberchk(Tag, [struct, class, union]),
    cpp_type(base(Q, [typedef(X)]), base(Q1, [typedef(K)])), atom(K), !, E1 =.. [Tag, K, none], T = base(Q1, [E1]).
cpp_type(base(Q, [E]), T) :- cpp_elab_named(E, X), \+ atom(X), !, cpp_type(base(Q, [typedef(X)]), T).
cpp_type(base(Q, [E]), T) :- cpp_elab_named(E, N), atom(N), cpp_class_ctx(C), cpp_class_typedef(C, N, _, _), !, cpp_type(base(Q, [typedef(N)]), T).
%% A NESTED TYPE NAMED AS A TYPE is registered on the first ask, whatever its kind: its tag must be in the table
%% before anything resolves a member of that type or lays its holder out, and a LAZY library instance never runs
%% the enclosing class's nested registrations. libc++'s `basic_string' names its own `__rep' as a template
%% argument, and that union's members name `__short' and `__long', two more of its nested types.
cpp_type(base(Q, [S]), base(Q, [S])) :- cpp_nested_tag(S, N), '$cpp_nested'(N, _, _, _, _), !, cpp_nested_named(N).
%% ... AND A CLASS TYPEDEF THAT ASKS FOR ITSELF WHILE IT IS BEING RESOLVED IS LEFT AS WRITTEN, a guard per
%% (class, name) as `cpp_fold_static' has one: libc++'s type_info writes `typedef __type_info_implementations::__impl
%% __impl' over a NAMESPACE, and the namespace flattening makes that `typedef __impl __impl' -- which asked for
%% itself without end (139,393 flattens, the machine's memory). The SHAPE is no test: `allocator_traits' writes
%% `typedef typename __base::pointer pointer', the same spelling through a scope that DOES resolve, and refusing
%% it by shape left every `pointer' parameter of the allocator traits raw at the lowering.
%% A NAME THAT IS A NESTED CLASS'S OWN takes the nested type with NO guard, and the class is made ready AFTER: the
%% guard below is set while its resolution runs, and making the nested class ready walks its methods, whose body
%% names the class by its short name again -- inside `Gen::promise_type', `std::coroutine_handle<promise_type>' met
%% the guard, stayed `promise_type' and keyed the instance by that free name
cpp_type(base(Q, [typedef(N)]), T) :- atom(N), cpp_class_ctx(C), cpp_class_typedef(C, N, T0, _), T0 = base(_, [S]), cpp_nested_tag(S, X), X \== N,
    '$cpp_nested'(X, _, _, _, _), !, cpp_merge_quals(Q, T0, T), cpp_nested_named(X).
cpp_type(base(Q, [typedef(N)]), T) :- atom(N), cpp_class_ctx(C), cpp_class_typedef(C, N, T0, Def), \+ cpp_self_typedef(N, T0),
    cpp_ctd_key(Def, N, K), \+ nb_current(K, yes), !, nb_setval(K, yes),
    (   catch(cpp_ctype_resolve(Def, T0, T1), E, ( nb_setval(K, no), throw(E) )) -> nb_setval(K, no)
    ;   nb_setval(K, no), fail ),
    cpp_merge_quals(Q, T1, T), cpp_touch_nested(T1).
%% A HEADER'S KEYED TYPE NAMED BARE WHERE A USING OF ITS NAMESPACE IS IN FORCE (0.161; [namespace.udir], [namespace.udecl]; cpp_using_key): `using
%% namespace std::ranges; less lt;' is ranges::less, which the flattening keyed `ranges.less' apart from std's class template `less' -- after
%% the class's own names, which no using hides, and only a key of the kind the name is used as: a class or an alias for a bare name, a
%% class or alias template for a template-id (cpp_using_type_key/3), so that `less<int>' stays std's
cpp_type(base(Q, [typedef(N)]), T) :- atom(N), cpp_using_type_key(N, class, K), !, cpp_type(base(Q, [typedef(K)]), T).
cpp_type(base(Q, [typedef(N)]), T) :- atom(N), ccl_typedef_of(N, base(_, [typedef(X)])), ( cpp_template_id(X, _, _) ; X = scoped(P, _), member(tmpl(_, _), P), \+ cpp_raw_type(base([], [typedef(X)])) ), !,   % `typedef integral_constant<bool, false> false_type', a LIBRARY header's alias -- or `typedef underlying_type<E>::type __memory_order_underlying_t' (0.117), a member type of an instance -- BUT NEVER A DEFINITION THAT NAMES A TEMPLATE PARAMETER (0.118; `cpp_raw_type'): the table holds block-local and class-scope typedefs too, `typedef typename iterator_traits<_Iter>::difference_type difference_type', and followed with its free name it instantiated `iterator_traits<_Iter>' for ever (rangesarray.cpp, 12 seconds at 0.116, 8.7 GB and no end at 0.117)
    ( catch(cpp_type(base([], [typedef(X)]), T1), error(not_lowered(W), _), ( cpp_trace(alias_refused(N, W)), fail )) -> cpp_merge_quals(Q, T1, T) ; T = base(Q, [typedef(N)]) ).   % of a template-id: the INSTANCE, not the name -- the passes rebuild the table from the summary, where the alias is raw, so a note behind the name does not survive to the lowering (the program's own typedef item is walked and does). Only an alias whose WHOLE definition is a template-id: a name like `type' is a class's, and the global table's entry for it is some other class's
%% ... AND AN ALIAS OF SUCH AN ALIAS (0.134): `typedef string __path_string;' in libc++'s <filesystem>, whose definition is the
%% bare name of a namespace-scope alias of a template-id (`typedef basic_string<char> string;'). The rule above takes only a
%% template-id as the definition -- a bare name like `type' is a class's, and the global table's entry for it some other
%% class's -- so `__path_string &' stayed a name, the lowering followed the table to the raw `basic_string<char>' and refused
%% every `std::filesystem::path' (`_PathCVT<char>::__append_range'). A chain of bare names is followed here only where it
%% ENDS in an alias of a template-id, and never through a name of the class being walked (the clause above asks first).
cpp_type(base(Q, [typedef(N)]), T) :- atom(N), ccl_typedef_of(N, base(Q0, [typedef(X)])), atom(X), X \== N, cpp_alias_chain(X, 4), !,
    cpp_merge_quals(Q0, base([], [typedef(X)]), T0), cpp_type(T0, T1), cpp_merge_quals(Q, T1, T).
%% AN ENUM'S UNDERLYING TYPE NAMED THROUGH A DEPENDENT TYPEDEF IS SETTLED WHERE THE ENUM IS FIRST NAMED (0.117): libc++ 18's
%% `enum class memory_order : __memory_order_underlying_t' over `typedef underlying_type<__legacy_memory_order>::type
%% __memory_order_underlying_t' -- the lowering reads the enum's base from the tag and cannot instantiate a class, so every
%% `-std=c++20' program that stored into a std::atomic met `typedef(scoped([tmpl(underlying_type, ...)], type))'. The base is resolved
%% here and the tag noted again. `stdatomic20.cpp'.
cpp_type(base(Q, [typedef(N)]), T) :- atom(N), cpp_enum_unsettled(N, Es, A, Tb1), !,
    ccl_note_tag(N, [enum_base(Tb1)|Es]), cpp_settle_typedef(A, Tb1),
    cpp_type(base(Q, [typedef(N)]), T).
cpp_type(base(Q, [vector(K, X0, E0)]), T) :- !, cpp_type(E0, E), cpp_array_bound(X0, X), ( ccl_resolve_base([vector(K, X, E)], Q, T1) -> T = T1 ; T = base(Q, [vector(K, X, E)]) ).   % A VECTOR TYPE (0.162): its element and count in the desugaring's words, then the inference's vec(K, N, E)
cpp_type(base(Q, [S0]), base(Q, [S])) :- compound(S0), S0 =.. [K, anon, Ms0], memberchk(K, [struct, union]), is_list(Ms0), nb_getval('$cpp_in_lib', no), member(member(T, _, _), Ms0), ( cpp_unfolded_bound(T, _) -> true ; cpp_term_mentions_functor(T, decltype) ), !, cpp_plain_members(Ms0, Ms), cpp_bound_refused(anon, Ms), S =.. [K, anon, Ms].   % an unnamed record's bounds by constexpr calls (1.6.214)
cpp_type(base(Q, S), base(Q, S)) :- !.
%% ... A TYPE THAT NO DECLARATION MAY FORM IS NONE ([dcl.ref]/1, /5, [dcl.array]/1, [dcl.mptr]/3, [temp.deduct]/11; 1.6.285): a reference to void, a pointer to a reference, an array of void, of references or of functions
%% and a pointer to a member of what is no class. A deduction that makes one fails: `template <class U> char f(U (*)[3]);' of void was the candidate, and `void_t<T &>' of void held
cpp_type(ptr(Q, T0), ptr(Q, T)) :- !, cpp_type_named(T0, T), ( ( T = ref(_, _) ; T = rref(_, _) ) -> ir_type_aka(T, S), cpp_refuse(0, fault(['cannot form a pointer to a reference of type \'', S, '\''])) ; true ).
cpp_type(ref(Q, T0), T) :- !, cpp_type_named(T0, T1), cpp_formed_ref(T1), cpp_collapse_ref(ref, Q, T1, T).
cpp_type(rref(Q, T0), T) :- !, cpp_type_named(T0, T1), cpp_formed_ref(T1), cpp_collapse_ref(rref, Q, T1, T).
cpp_type(arr(N0, T0), arr(N, T)) :- !, cpp_type(T0, T), cpp_formed_elem(T), cpp_array_bound(N0, N).      % the BOUND is an expression too: `char pad[sizeof(T) - datasize<T>]' needs its template instantiated and folded
cpp_type(fn(R0, Ps0, V0), fn(R, Ps, V)) :- !, cpp_type(R0, R), cpp_plain_params(Ps0, Ps), cpp_fn_nx_cond(V0, V).
%% A POINTER TO MEMBER keeps its shape through the passes, the class and the pointee resolved ([dcl.mptr]): the
%% deduction and the specialization patterns libc++ writes over it (`_Rp (_Cp::*)(_A1)', thirty of them in
%% __weak_result_type) read it as it stands, and only the LOWERING turns it into what it is here -- the address of
%% the method this compiler emits, whose first parameter is the object (cpp_memptr_call). A pointer to a DATA member
%% is an offset and nothing here writes one; a pointer to a VIRTUAL member would have to carry a table index, and
%% both are refused by name where they are used.
cpp_type(memptr(C0, _, _), _) :- nonvar(C0), C0 = nonclass(A), !, ir_type_aka(A, S), cpp_refuse(0, fault(['member pointer refers into non-class type \'', S, '\''])).   % (1.6.285)
cpp_type(memptr(C0, Q, T0), memptr(C, Q, T)) :- !,
    ( cpp_type(base([], [typedef(C0)]), base(_, [typedef(C1)])), atom(C1) -> C = C1 ; C = C0 ), cpp_type(T0, T).
cpp_type(T, T).
cpp_formed_ref(T) :- ( T = base(Q, [void]) -> ( memberchk(const, Q) -> S = 'const void' ; S = void ), cpp_refuse(0, fault(['cannot form a reference to \'', S, '\''])) ; true ).
cpp_formed_elem(T) :- ( T = base(_, [void]) -> cpp_refuse(0, fault(['array has incomplete element type \'void\''])) ; ( T = ref(_, _) ; T = rref(_, _) ) -> ir_type_aka(T, S), cpp_refuse(0, fault(['array of references of type \'', S, '\''])) ; T = fn(_, _, _) -> ir_type_aka(T, S), cpp_refuse(0, fault(['array of functions of type \'', S, '\''])) ; true ).
cpp_enum_named(X) :- catch(once(ccl_resolve_type(base([], [typedef(X)]), base(_, [S]))), _, fail), compound(S), ( S = enum(_, _) ; S = enum_class(_, _) ), !.
%% A CLASS TEMPLATE'S INSTANCE THAT IS NAMED BEHIND A POINTER OR A REFERENCE NEED NOT BE COMPLETE (1.6.172; [temp.inst]/2: the
%% instance is made where a complete type is asked, and a pointer's or a reference's target asks none): in the program's code a
%% refusal of the instance's body leaves its name, with no class behind it, as a class that is declared only has -- `struct H {
%% Inc<long> *n; };', a global `Inc<int> *gp;' and a parameter `Inc<char> *p' over `template <class T> struct Inc { typename T::type
%% x; };' were refused, `no_member_type(long, type)', where a block's pointer was taken already. The instance keeps its refusal
%% (cpp_inst_fault_note/3), and a use that asks it complete says it
cpp_type_named(T0, T) :- T0 = base(_, [typedef(X)]), cpp_template_id(X, _, _), nb_getval('$cpp_in_lib', no), !,
    ( nb_current('$cpp_named_only', Nd) -> true ; Nd = no ), ( nb_current('$cpp_named_ci', Nc) -> true ; Nc = [] ), ( nb_current('$cpp_ci', S), is_list(S), cpp_ci_over(S, S1) -> true ; S1 = [] ), nb_setval('$cpp_named_only', yes), nb_setval('$cpp_named_ci', S1),
    (   catch(cpp_type(T0, T1), E, true) -> cpp_named_end(Nd, Nc), ( var(E) -> T = T1 ; E = error(not_lowered(_), _), cpp_type_unmade(T0, T) -> true ; throw(E) ) ; cpp_named_end(Nd, Nc), fail ).
cpp_type_named(T0, T) :- cpp_type(T0, T).
cpp_named_end(Nd, Nc) :- nb_setval('$cpp_named_only', Nd), nb_setval('$cpp_named_ci', Nc).
cpp_type_unmade(T0, T) :- catch(cpp_type(T0, T), error(not_lowered(_), _), fail), T = base(_, [typedef(Nm)]), atom(Nm), catch('$cpp_inst_fault'(Nm, _), _, fail), nb_setval('$ir_fail_note', none).
%% ... AND A DECLARATION THAT DEFINES NO OBJECT ASKS NONE OF ITS TYPES COMPLETE (1.6.219; [dcl.fct]/12, [dcl.typedef]/1, [basic.def]/2): a prototype's result and parameters, an `extern'
%% object's type and what a typedef or an alias names. `Q<int> mk(Q<char>);', `extern Q<int> e;' and `using A = Q<int>;' over a template whose body is refused at those arguments
%% were the body's words where clang++ builds; such an instance stands by its name, and each other type is left as it is written
cpp_named_vars(_, [], []).
cpp_named_vars(Sto, [V0|Vs0], [V|Vs]) :- ( V0 = var(N, T0, I), nonvar(T0), cpp_named_only_decl(Sto, T0, I) -> cpp_named_part(T0, T), V = var(N, T, I) ; V = V0 ), cpp_named_vars(Sto, Vs0, Vs).
cpp_named_only_decl(typedef, _, _) :- !.
cpp_named_only_decl(_, fn(_, _, _), _) :- !.
cpp_named_only_decl(extern, _, none).
cpp_named_part(fn(R0, Ps0, V), fn(R, Ps, V)) :- !, cpp_named_part(R0, R), cpp_named_params(Ps0, Ps).
cpp_named_part(T0, T) :- ( T0 = base(_, [typedef(X)]), cpp_template_id(X, _, _), cpp_type_named(T0, T1), T1 = base(_, [typedef(Nm)]), atom(Nm), cpp_inst_waits(Nm) -> T = T1 ; T = T0 ).
cpp_named_params([], []).
cpp_named_params([P0|Ps0], [P|Ps]) :- ( P0 = param(T0, N, D) -> cpp_named_part(T0, T), P = param(T, N, D) ; P0 = param(T0, N) -> cpp_named_part(T0, T), P = param(T, N) ; P = P0 ), cpp_named_params(Ps0, Ps).
%% ... which an object's type, sizeof's and alignof's do (1.6.219; [temp.inst]/2): `T x;' and `sizeof(T)' of an instance's body, T the named instance, had no word
cpp_inst_wanted(T0) :- ( nb_getval('$cpp_in_lib', no), cpp_inst_waiting -> ( catch(cpp_type(T0, T1), _, fail) -> true ; T1 = T0 ), ( T1 = arr(_, T) -> true ; T = T1 ),
    ( T = base(_, [typedef(N)]), atom(N) -> cpp_rc_pend_say(N), ( catch('$cpp_inst_fault'(N, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail) -> cpp_inc_refuse(object, faulty(N)) ; true ) ; true ) ; true ).
cpp_inst_waiting :- ( catch('$cpp_inst_fault'(_, _), _, fail) -> true ; catch('$cpp_rc_pend'(_, _, _), _, fail) ), !.
cpp_inst_wanted_vars(Vs) :- ( nb_getval('$cpp_in_lib', no), cpp_inst_waiting -> forall(( member(var(_, T, _), Vs), nonvar(T), T \= fn(_, _, _) ), cpp_inst_wanted(T)) ; true ).
%% an instance whose words wait for a use that asks it complete
cpp_inst_waits(Nm) :- ( catch('$cpp_inst_fault'(Nm, _), _, fail) -> true ; catch('$cpp_rc_pend'(Cs, _, _), _, fail), memberchk(Nm, Cs) ), !.
%% the name of an elaborated class name that its class's definition does not follow (1.6.72)
cpp_elab_named(struct(N, none), N).
cpp_elab_named(class(N, none), N).
cpp_elab_named(union(N, none), N).
cpp_elab_named(enum(N, none), N).   % `enum n::E e' (1.6.89)
%% A FUNCTION TYPE'S CONDITIONAL NOEXCEPT (C++17, [except.spec]/2; 0.205): the reader's `nxif(E)' in its mark, evaluated where the
%% type is resolved -- an instance's, once its template's arguments are substituted -- the mark `noexcept' where it holds and
%% none where it does not, kept while it names a parameter not bound yet. It counted as noexcept whatever E was, so `template
%% <bool B> int callp(void (*f)() noexcept(B))' took no function that may throw for `callp<false>(tf)': no_matching_template
cpp_fn_nx_cond(V0, V) :- nonvar(V0), V0 = q(W, Qs0), select(nxif(E), Qs0, Qs1), !,
    (   ( cpp_class_ctx(Cx) -> true ; Cx = none ), catch(( cpp_unevaluated(cpp_expr(Cx, E, E1)), cpp_ce_bool(E1, B) ), _, fail)
    ->  ( B == true, \+ memberchk(noexcept, Qs1) -> append(Qs1, [noexcept], Qs) ; Qs = Qs1 ), ( Qs == [] -> V = W ; V = q(W, Qs) )
    ;   V = V0 ).
cpp_fn_nx_cond(V, V).
%% A CLASS'S TYPEDEF IS RESOLVED IN THE CLASS THAT DEFINES IT, and its alignment FOLDED THERE (0.205; cpp_fold_aligned/2, as a
%% member's): `using AT [[__gnu__::__aligned__(req)]] = T;' over the class's static `req' -- libc++ 21's atomic_ref's
%% `_Aligned_Tp' -- kept `taligned(id(req))', which no fold outside the class reads, and `alignof(R<P>::AT)' was T's own
cpp_ctype_resolve(Def, T0, T) :- cpp_in_class(Def, ( cpp_type(T0, T1), cpp_fold_aligned(T1, T) )).
%% a keyed header typedef's definition (0.201): indexed under its key alone, so a name that is no key costs one failed lookup
cpp_hdr_keyed_typedef(K, T0) :- catch(cpp_hdr_item(K, typedef(_, Vs)), _, fail), memberchk(var(K, T0, _), Vs), !.
cpp_member_alias_of(C, N, C, TPs, T0) :- '$cpp_mt'(C, N, TPs, typedef(_, [var(_, T0, _)|_])), !.
cpp_member_alias_of(C, N, C1, TPs, T0) :- cpp_base_scope(C, B), cpp_member_alias_of(B, N, C1, TPs, T0), !.
%% decltype OF A CALL IS THE FUNCTION'S DECLARED RESULT, its reference kept ([dcl.type.decltype]): `std::declval<T>()'
%% is `T &&', and the inference DECAYS every reference (a reference is a pointer bound once), so declval gave the
%% closure BY VALUE and its operator() found no object to be called on
cpp_decltype_of(id(G), T) :- atom(G), atom_concat('$glob.', _, G), !, ccl_type_of(id(G), T0), ccl_unref(T0, T).   % `decltype(n::t)' beside a local t: the object's declared type, not the unit's reference's (1.6.193, cpp_glob_alias/3)
cpp_decltype_of(call(id(G), []), T) :- atom(G), atom_concat('$globf.', N, G), !, ccl_gdeclared(N, T0), ( T0 = base(Q0, S) -> exclude(==(thread_local), Q0, Q), T = base(Q, S) ; T = T0 ).
cpp_decltype_of(S, ref([], AT)) :- cpp_string_literal(S, AT), !.   % `decltype("ab")' is `const char (&)[3]' ([dcl.type.decltype]/1.5: a literal is an lvalue; 0.167)
cpp_decltype_of(call(id(F), _), T) :- atom(F), ccl_declared(F, fn(R, _, _)), ( R = ref(_, _) ; R = rref(_, _) ), !, T = R.
cpp_decltype_of(stmt_expr(block(Is)), R) :- append(_, [expr(_, call(Fc, _))], Is), cpp_called_fn(Fc, Is, fn(R, _, _)), ( R = ref(_, _) ; R = rref(_, _) ), !.   % ... AND A CALL THROUGH A POINTER TO MEMBER FUNCTION is the member's declared result (0.93), which cpp_memptr_call makes a STATEMENT EXPRESSION since 0.100 (the `{ ptr, adj }' pair, a virtual member through the table): its last call is through a cast to the function's type or through a local of it, and a clause on the bare call matched nothing, so `std::invoke(pm, s) += 2' over `int &(S::*)()' wrote into a copy (0.112; memptrdecl.cpp)
cpp_decltype_of(stmt_expr(block(Is)), R) :- append(_, [expr(_, call(id(F), _))], Is), atom(F), ccl_declared(F, fn(R, _, _)), ( R = ref(_, _) ; R = rref(_, _) ), !.   % ... AND A CALL MADE IN A STATEMENT EXPRESSION, a lambda called where it is made (0.132)
cpp_decltype_of(move(X), rref([], T)) :- ccl_type_of(X, T0), T0 \== unknown, !, ccl_unref(T0, T).
cpp_decltype_of(id(N), T) :- atom(N), ccl_declared(N, T0), ( T0 = ref(_, _) ; T0 = rref(_, _) ), catch(cpp_type(T0, T1), error(not_lowered(_), _), fail), ( T1 = ref(_, _) ; T1 = rref(_, _) ), !, T = T1.   % `decltype(x)' of an UNPARENTHESIZED NAME is its DECLARED type, the reference kept ([dcl.type.decltype]/1.3; 0.121): `std::forward<decltype(__rhs_alt)>(__rhs_alt)' in libc++'s variant copy took the alternative by value, forwarded it as an rvalue and moved the source's string out
cpp_decltype_of(comma(_, B), T) :- cpp_decltype_paren(B, T), !.   % A COMMA IS OF ITS RIGHT OPERAND'S TYPE AND VALUE CATEGORY ([expr.comma]/1; 1.6.13): `decltype(g(), b)' and `decltype((g(), b))' are `int &', never b's declared type
cpp_decltype_of(E, rref([], T)) :- E = index(_, _), cpp_xvalue_object(E), cpp_exact_type(E, T), T \== unknown, !.   % an element of an xvalue's or a prvalue's array (1.6.283; [expr.sub]/2): `decltype(f().a[0])' was `int &'
cpp_decltype_of(E, ref([], T)) :- ( E = deref(_) ; E = index(_, _) ; E = assign(_, _, _) ; E = preinc(_) ; E = predec(_) ), cpp_exact_type(E, T), T \== unknown, !.   % (an assignment and a prefix step are lvalues too, [expr.ass]/1 and [expr.pre.incr]/1; 1.6.13) AN LVALUE EXPRESSION IS `T &' ([dcl.type.decltype]): `using __reference = decltype(*__first)' is `const string &' for a `const string *', and read as the plain `string' the range insert's `forward<__reference>' handed an RVALUE on -- the MOVE constructor took each element out of the caller's range
%% decltype OF A CONDITIONAL over two glvalues of one value category is a reference to their common type, the
%% qualifiers of both ([expr.cond]/4; 0.109), and decltype OF A CALL through a function reference or pointer is its
%% declared result: libc++'s common_reference is `decltype(false ? declval<X (&)()>()() : declval<Y (&)()>()())'. A
%% conditional with ONE THROW ARM is the other arm, its type and its value category ([expr.cond]/2.1; 1.6.14): `decltype(z ?
%% z : throw 1)' is `int &', where it was the prvalue's `int' and a store through the name went to a copy
cpp_decltype_of(cond(_, A, B), T) :- ( ccl_throw_arm(A), \+ ccl_throw_arm(B) -> X = B ; ccl_throw_arm(B), \+ ccl_throw_arm(A) -> X = A ), !, cpp_decltype_paren(X, T).
cpp_decltype_of(cond(_, A, B), T) :- cpp_decltype_paren(A, TA), cpp_decltype_paren(B, TB), cpp_cond_glvalue(TA, TB, T), !.
cpp_decltype_of(call(F, _), R) :- \+ F = id(_), ( cpp_decltype_of(F, FT) -> true ; ccl_type_of(F, FT) ), cpp_fn_result(FT, R), ( R = ref(_, _) ; R = rref(_, _) ), !.
cpp_decltype_of(id(N), T) :- atom(N), cpp_nx_fn_name(N), ccl_declared(N, T0), ccl_resolve_type(T0, fn(R, Ps, V)), !, cpp_fn_nx_on(V, V1), T = fn(R, Ps, V1).   % A NOEXCEPT FUNCTION'S TYPE IS `R(Ps) noexcept' (C++17, [except.spec]/2; 0.198): the name keeps the mark the reader takes off the declared type (ccl_own_fn_nx)
cpp_decltype_of(addr(id(N)), ptr([], T)) :- atom(N), cpp_nx_fn_name(N), cpp_decltype_of(id(N), T), T = fn(_, _, _), !.   % ... and its address a pointer to one
cpp_decltype_of(ccast(_, T0, _), T) :- ( T0 = ref(_, _) ; T0 = rref(_, _) ), !, T = T0.   % a cast to a reference (1.6.214): `decltype(static_cast<const int &>(i))' was `const int'
cpp_decltype_of(E, T) :- ( E = addr(_) -> cpp_exact_type(E, T) ; ccl_type_of(E, T) ), T \== unknown.
%% DECLTYPE OF AN UNPARENTHESIZED NAME IS THE DECLARED TYPE OF THE ENTITY IT NAMES ([dcl.type.decltype]/1.3; 0.199),
%% asked before the desugaring folds a constant to its value: `decltype(P::v)' of `static constexpr auto v = 5;' and
%% `decltype(g)' of a namespace-scope `constexpr auto g = 5;' are `const int', where the literal each folds to is an `int',
%% and `decltype(h)' of `const auto h = 'z';' is `const char'. A local or a parameter first, then a static member of the
%% class being walked (its bases' and its enclosing classes' included) or one named through its class, then a variable at
%% namespace scope that no member of the class hides. A function, `this', a name still `auto', a storage word (`static',
%% `extern', `thread_local') and an object's own alignment (`aligned(E)', the entity's, never the type's) are left out.
cpp_decltype_declared(id(N), T) :- atom(N), catch('$cpp_gbind'(N, T0), _, fail), \+ cpp_local(N), catch(cpp_type(T0, T1), _, fail), !, cpp_storage_off(T1, T).   % ... at namespace scope (1.6.214)
cpp_decltype_declared(id(N), T) :- atom(N), ccl_locals(Fs), once(( member(F, Fs), memberchk(N-_, F) )), memberchk('$bn'(N)-rt(T0), F), catch(cpp_type(T0, T1), _, fail), !, cpp_decltype_off(T1, T).   % A STRUCTURED BINDING'S NAME, its referenced type (1.6.186, cpp_binding_rt/4)
cpp_decltype_declared(id(N), T) :- atom(N), N \== this, ccl_fr_find('$ccl_scope', N, T0), !, cpp_decltype_entity(T0, T).
cpp_decltype_declared(id(N), T) :- atom(N), ccl_func_name(N), cpp_fsig_literal(N, S), cpp_string_literal(S, T), !.   % THE FUNCTION'S OWN NAME, a variable of an array type (1.6.218; [dcl.fct.def.general]/8): `decltype(__func__)' is `const char[5]', where the literal's was `const char (&)[5]'
cpp_decltype_declared(id(N), T) :- atom(N), N \== this, cpp_decltype_class(C), catch(cpp_static_owner(C, N, O), _, fail), !, cpp_decltype_static(O, N, T).
cpp_decltype_declared(id(N), T) :- atom(N), N \== this, cpp_decltype_class(C), cpp_outer_named(C, N, EC, _), !, cpp_member_declared(EC, N, T0), cpp_decltype_off(T0, T).   % a data member of the class around a nested one (1.6.214): it was the file's object of the name
cpp_decltype_declared(id(N), T) :- atom(N), N \== this, \+ ( cpp_decltype_class(C), catch(cpp_has_member(C, N), _, fail) ), ccl_gdeclared(N, T0), !, cpp_decltype_entity(T0, T).
cpp_decltype_declared(scoped(Path, N), T) :- atom(N), Path \== [], catch(cpp_scope_class(Path, C), _, fail), atom(C), catch(cpp_static_owner(C, N, O), _, fail), !, cpp_decltype_static(O, N, T).
cpp_decltype_declared(scoped(Path, N), T) :- atom(N), nb_getval('$cpp_in_lib', no), cpp_plain_scoped(Path, N, T0), !, cpp_storage_off(T0, T).   % ... a plain struct's (1.6.214)
cpp_decltype_declared(tmpl(N, Args0), T) :- atom(N), cpp_variable_template(N), catch(cpp_vt_declared(N, Args0, T), _, fail), !.   % A VARIABLE TEMPLATE'S ID: its specialization's declared type (0.199), `decltype(w<'b'>)' of `template <auto N> constexpr auto w = N;' `const char'
cpp_decltype_declared(scoped(Path, tmpl(N0, Args0)), T) :- atom(N0), \+ catch(cpp_scope_class(Path, _), _, fail), ( cpp_ns_key(Path, N0, K), cpp_variable_template(K) -> N = K ; cpp_variable_template(N0), N = N0 ), catch(cpp_vt_declared(N, Args0, T), _, fail), !.
cpp_decltype_declared(scoped(Path, N), T) :- atom(N), Path \== [], catch(cpp_scope_class(Path, C), _, fail), atom(C), cpp_member_declared(C, N, T0), !, cpp_decltype_off(T0, T).   % A NON-STATIC DATA MEMBER NAMED THROUGH ITS CLASS, an unevaluated operand's ([expr.prim.id.general]/4; 0.206): `decltype(S::m)' was decltype_unknown
cpp_decltype_declared(member(E, N), T) :- atom(N), catch(cpp_class_of_type_of(E, C), _, fail), cpp_member_declared(C, N, T0), !, cpp_decltype_off(T0, T).   % AN UNPARENTHESIZED CLASS MEMBER ACCESS ([dcl.type.decltype]/1.3; 0.206): the member's declared type, the object's constness and the member's alignment none of it
cpp_decltype_declared(arrow(E, N), T) :- atom(N), catch(ccl_type_of(E, PT), _, fail), PT \== unknown, catch(ccl_resolve_type(PT, ptr(_, P)), _, fail), cpp_class_of_type(P, C), cpp_member_declared(C, N, T0), !, cpp_decltype_off(T0, T).
cpp_decltype_class(C) :- ( cpp_class_ctx(C0) -> true ; cpp_body_ctx(C0) ), atom(C0), C0 \== none, !, C = C0.
cpp_vt_declared(N, Args0, T) :- cpp_targ_values(Args0, Args), cpp_class_template(N, TPs, declaration(_, _, _, [var(_, VT, Init)])), cpp_bind_targs(TPs, Args, B), cpp_full_args(TPs, B, FullArgs),
    ( cpp_pick_spec(N, FullArgs, SB, declaration(_, _, _, [var(_, SVT, SInit)])) -> VT1 = SVT, I0 = SInit, VB = SB ; VT1 = VT, I0 = Init, VB = B ),
    cpp_subst(I0, VB, I1), cpp_unevaluated(cpp_expr(none, I1, I2)), cpp_vt_type(VT1, VB, I2, T), !.
cpp_decltype_entity(T0, T) :- \+ cpp_has_auto(T0), \+ catch(ccl_resolve_type(T0, fn(_, _, _)), _, fail), catch(cpp_type(T0, T1), error(not_lowered(_), _), fail), \+ cpp_has_auto(T1), cpp_decltype_off(T1, T).
cpp_decltype_static(O, N, T) :- atomic_list_concat([O, '.', N], SN0), ( ccl_gdeclared(SN0, T0), \+ cpp_has_auto(T0) -> true ; cpp_static_member(O, N, SN), ccl_gdeclared(SN, T0), \+ cpp_has_auto(T0) -> true ; cpp_class_l(O, cls(_, _, Ss, _, _)), memberchk(N-T0, Ss), \+ cpp_has_auto(T0) ), !,
    catch(cpp_in_class(O, cpp_type(T0, T1)), error(not_lowered(_), _), fail), \+ cpp_has_auto(T1), cpp_decltype_off(T1, T).
%% a data member's declared type, in its class's words: the class's own, then its bases' (0.206)
cpp_member_declared(C, N, T) :- cpp_class_l(C, cls(_, Data, _, _, _)), memberchk(member(T0, N, _), Data), !, \+ cpp_has_auto(T0), catch(cpp_in_class(C, cpp_type(T0, T)), error(not_lowered(_), _), fail).
cpp_member_declared(C, N, T) :- cpp_class_l(C, cls(B, _, _, _, _)), B \== none, cpp_member_declared(B, N, T), !.
cpp_member_declared(C, N, T) :- '$cpp_base_slot'(C, B, _), cpp_member_declared(B, N, T), !.
cpp_storage_off(base(Q0, S), base(Q, S)) :- !, cpp_storage_words_off(Q0, Q).
cpp_storage_off(ptr(Q0, T0), ptr(Q, T)) :- !, cpp_storage_words_off(Q0, Q), cpp_storage_off(T0, T).   % a pointer object's own alignment too (0.206)
cpp_storage_off(memptr(C, Q0, T), memptr(C, Q, T)) :- !, cpp_storage_words_off(Q0, Q).   % (1.6.285)
cpp_storage_off(arr(N, T0), arr(N, T)) :- !, cpp_storage_off(T0, T).
cpp_storage_off(ref(Q0, T0), ref(Q, T)) :- !, cpp_storage_words_off(Q0, Q), cpp_storage_off(T0, T).
cpp_storage_off(rref(Q0, T0), rref(Q, T)) :- !, cpp_storage_words_off(Q0, Q), cpp_storage_off(T0, T).
cpp_storage_off(T, T).
cpp_storage_words_off([], []).
cpp_storage_words_off([W|Ws], Ws1) :- ( nonvar(W), ( memberchk(W, [static, extern, thread_local, register, inline, packed]) ; W = aligned(_) ; W = ualign(_) ; W = gattr(G), ( G = deprecated(_, _) ; G = fattr(_) ) ) -> cpp_storage_words_off(Ws, Ws1) ; Ws1 = [W|Ws2], cpp_storage_words_off(Ws, Ws2) ).   % a member's GCC `packed' and its place below its alignment too (0.206)
%% ... AND THE ATTRIBUTES OF THE FUNCTION OR THE OBJECT THAT IS NAMED, which the read keeps among its type's words, are no part of decltype's type (1.6.218; [dcl.type.decltype]/1): `decltype(++i)' of an iterator whose operator is
%% always_inline was another type than the iterator's, so that std::incrementable and with it ranges::forward_range were false over libc++ under -fexperimental-library. An address space and a calling convention are the type's
cpp_decltype_off(T0, T) :- cpp_storage_off(T0, T1), cpp_attrs_off(T1, T).
cpp_attrs_off(T0, T) :- ( T0 = base(Q0, S) -> T = base(Q, S) ; T0 =.. [F, Q0, X0], memberchk(F, [ptr, ref, rref]) -> cpp_attrs_off(X0, X), T =.. [F, Q, X] ; fail ), is_list(Q0), !, findall(W, ( member(W, Q0), \+ ( nonvar(W), W = gattr(G), \+ ( G = as(_) ; G = cc(_) ; G == ncsr ) ) ), Q).
cpp_attrs_off(T, T).
cpp_nx_fn_name(N) :- ( ccl_nothrow(N) ; ccl_lib_nothrow(N) ), !.
%% A NOEXCEPT FUNCTION'S NAME OR ADDRESS DEDUCES A POINTER TO A NOEXCEPT FUNCTION (C++17, [except.spec]/2, [dcl.spec.auto]; 0.205):
%% `auto r = &nf;' and `auto s = nf;' as decltype(&nf) has it -- the table's type of the name keeps the plain mark (ccl_own_fn_nx),
%% and `noexcept(r())' was 0
cpp_nx_init_type(I0, IT0, IT) :- cpp_nx_named_fn(I0, N), cpp_nx_fn_name(N), catch(ccl_resolve_type(IT0, R), _, fail),
    ( R = ptr(Q, F0), catch(ccl_resolve_type(F0, fn(Rt, Ps, V)), _, fail) -> cpp_fn_nx_on(V, V1), IT = ptr(Q, fn(Rt, Ps, V1))
    ; R = fn(Rt, Ps, V) -> cpp_fn_nx_on(V, V1), IT = fn(Rt, Ps, V1) ), !.
cpp_nx_init_type(_, IT, IT).
cpp_nx_named_fn(addr(E), N) :- !, cpp_nx_named_fn(E, N).
cpp_nx_named_fn(id(N), N) :- atom(N), \+ cpp_local(N).
cpp_nx_named_fn(scoped(_, N), N) :- atom(N).
cpp_fn_nx_on(q(V, Qs), q(V, Qs1)) :- !, ( memberchk(noexcept, Qs) -> Qs1 = Qs ; append(Qs, [noexcept], Qs1) ).
cpp_fn_nx_on(V, q(V, [noexcept])).
cpp_fn_nx_off(V0, V) :- nonvar(V0), V0 = q(W, Qs), memberchk(noexcept, Qs), !, delete(Qs, noexcept, Qs1), ( Qs1 == [] -> V = W ; V = q(W, Qs1) ).
cpp_fn_nx_off(V, V).
cpp_called_fn(cast(ptr(_, F), _), _, F) :- F = fn(_, _, _), !.
cpp_called_fn(id(Fn), Is, F) :- member(declaration(_, _, _, Vs), Is), memberchk(var(Fn, ptr(_, F), _), Vs), F = fn(_, _, _), !.
cpp_std_move_call(call(scoped(P, move), [X]), X) :- ( P == [std] ; P == [std, inline('__1')] ; P == [global, std] ), !.   % `decltype(std::move(x))' is `T &&' ([dcl.type.decltype], an xvalue; 0.112): std::move is desugared to the move node, which the inference types as the value -- libc++'s `__move_t<_Iter>' came out by value, and `__iter_move' returned a COPY of every element std::move shifts
cpp_nested_tag(typedef(N), N) :- atom(N).
cpp_nested_tag(union(N, _), N) :- atom(N).
%% A TYPEDEF THAT IS ITS OWN DEFINITION IS LEFT ALONE, never followed: an instance keyed by a FREE name gives its
%% class `typedef value_type value_type' (libc++'s `initializer_list<_Ep>' with `_Ep' unresolved), and resolving
%% that name in that class asked for itself without end -- no refusal, no trace, just terms until the machine gave
%% out. cocolog reclaims nothing along the way, so a loop here is the whole memory (the finding below).
cpp_self_typedef(N, base(_, [typedef(N)])).
cpp_ctd_key(Def, N, K) :- ( atom(Def) -> D = Def ; D = '$c' ), atomic_list_concat(['$cpp_ctd:', D, '.', N], K).   % never a raw type_error out of atomic_list_concat, as cpp_mangle guards
%% A NESTED CLASS KNOWN BY ITS NAME ALONE -- forward-declared in its holder, defined out of it (`class locale::id')
%% -- is LOADED when its name resolves as a type, so its struct exists where the lowering meets the type; the
%% name road never asked for the class, and `locale::id' reached the lowering as a tag nothing had noted
cpp_touch_nested(base(_, [typedef(N)])) :- atom(N), '$cpp_nested'(N, _, _, _, _), \+ '$cpp_cls'(N, _), !, ( catch(cpp_class_l(N, _), _, fail) -> true ; true ).
cpp_touch_nested(_).   % value_type inside its class: class scope before namespace scope, as C++ looks names up; a base's typedef in the base's words
%% REFERENCE COLLAPSING: `T &' with T a reference is that reference's kind's lvalue form, `T &&' with T an lvalue
%% reference is an lvalue reference, `T &&' with T an rvalue reference an rvalue one -- what a forwarding reference
%% deduced as `X &' (above) means once substituted
cpp_collapse_ref(_, _, ref(Q2, U), ref(Q2, U)) :- !.
cpp_collapse_ref(ref, _, rref(Q2, U), ref(Q2, U)) :- !.
cpp_collapse_ref(rref, _, rref(Q2, U), rref(Q2, U)) :- !.
cpp_collapse_ref(K, Q, T, R) :- R =.. [K, Q, T].
cpp_array_bound(none, N) :- !, N = none.
cpp_array_bound(int(K), int(K)) :- !.
cpp_array_bound(E0, N) :- ( cpp_class_ctx(C) -> true ; C = none ),
    ( catch(cpp_expr(C, E0, E1), error(not_lowered(_), _), fail) -> true ; E1 = E0 ),
    ( cpp_const_int(E1, V), integer(V) -> N = int(V) ; cpp_bound_class(E1) ; N = E1 ).   % through the constexpr evaluator too (0.99): `int arr[sq(3)]' with sq the program's own constexpr function was a VLA
%% ... a class's value that nothing converts to an integer (1.6.214), in clang++'s words
cpp_bound_class(E) :- nb_getval('$cpp_in_lib', no), catch(( ccl_type_of(E, T), T \== unknown, ccl_resolve_type(T, R) ), _, fail), R = base(_, [S]), compound(S), ( S = struct(_, _) ; S = union(_, _) ), \+ cpp_scalar_conv(E, _),
    ( T = base(_, Ss) -> T1 = base([], Ss) ; T1 = T ), catch(ir_type_aka(T1, A), _, fail), atom(A), ( nb_current('$cpp_line', L), integer(L) -> true ; L = 0 ), !,
    cpp_refuse(L, fault(['value of type \'', A, '\' is not implicitly convertible to \'__size_t\' (aka \'unsigned long\')'])).
%% A PLAIN UNION'S MEMBER TYPE (1.6.132; [class.nest]/1): a union of data members alone stays C's union (1.6.131), and a named
%% class that its member's declaration defines is the file's tag of that name, as C has it; `V::In' names that tag -- `union V {
%% struct In { int a, b; } in; long l; }; V::In x;' was `not lowered yet: no_member_type('V','In')'
cpp_plain_member_type(C, N, base([], [S])) :- atom(C), atom(N), \+ cpp_class_known(C), catch(ccl_tag(C, Ms), _, fail), is_list(Ms),
    member(member(MT, _, _), Ms), cpp_plain_member_defines(MT, N, S), !.
cpp_plain_member_defines(base(_, [D]), N, S) :- compound(D), ( D = struct(N, B), S = struct(N, none) ; D = union(N, B), S = union(N, none) ), B \== none, !.
cpp_plain_member_defines(arr(_, T), N, S) :- !, cpp_plain_member_defines(T, N, S).
cpp_plain_member_defines(ptr(_, T), N, S) :- cpp_plain_member_defines(T, N, S).
%% the chain of bare names an alias may be, ending in an alias of a template-id (above, 0.134)
cpp_alias_chain(X, D) :- D > 0, ccl_typedef_of(X, base(_, [typedef(Y)])), ( cpp_template_id(Y, _, _) -> true ; atom(Y), Y \== X, D1 is D - 1, cpp_alias_chain(Y, D1) ), !.
%% the tag is asked with its members UNBOUND: a bound pattern reaches memberchk on a miss, which then finds an OLDER, unsettled note of the same tag
cpp_enum_unsettled(N, Es, A, Tb1) :- ccl_tag(N, Ms), Ms = [enum_base(base(_, [typedef(A)]))|Es], atom(A),
    ccl_typedef_of(A, D), cpp_dependent_typedef(D),
    catch(cpp_type(D, Tb1), error(not_lowered(_), _), fail), Tb1 \= base(_, [typedef(scoped(_, _))]), \+ cpp_dependent_typedef(Tb1).
%% ... A MEMBER TYPE OF AN INSTANCE (libc++ 18's `underlying_type<E>::type') OR A TEMPLATE-ID OF AN ALIAS TEMPLATE (0.126; libc++ 21's `__underlying_type_t<__legacy_memory_order>',
%% itself `__underlying_type(_Tp)'): either one is a name the lowering cannot resolve to a type
cpp_dependent_typedef(base(_, [typedef(scoped([_|_], M))])) :- atom(M), !.
cpp_dependent_typedef(base(_, [typedef(X)])) :- cpp_template_id(X, _, _).
%% the passes build the table again from the output's items, so the settled typedef is OUTPUT too: the lowering reads the enum's base through it
cpp_settle_typedef(A, Tb1) :- Vs = [var(A, Tb1, none)], ccl_note_typedefs(Vs), assertz('$cpp_out'('', typedef(0, Vs))).
%% ... EACH MEMBER THAT THE OPERAND NAMES IS ONE OF ITS CLASS, WHERE THE OPERAND'S TYPE IS KNOWN WITHOUT IT TOO (1.6.214; [temp.deduct.general]/8, [class.member.lookup]): `decltype(p->k, 1)' and
%% `decltype(void(p->size()))' over a class with no such member took the candidate, WITH NO WORD, since a comma's left operand and a cast to void are asked no type
cpp_uneval_members(E) :- cpp_uneval_gone(E), !, cpp_refuse(0, decltype_unknown).
cpp_uneval_members(_).
cpp_uneval_gone(E) :- nb_getval('$cpp_in_lib', no), compound(E), \+ E = member(_, _), \+ E = arrow(_, _), ck_sub_term(X, E), compound(X), ( cpp_member_gone(X) -> true ; cpp_value_gone(X) ), !.   % (a requirement's expression too, cpp_requirement_holds/1)
%% ... an assignment to a class that no operator= and no constructor of it takes, a class's value cast to a scalar that it converts to none, and `->' over a class with no operator of it: an operator's is a call by now
cpp_value_gone(assign('=', L, R)) :- cpp_operand_rec(L, C), \+ C = [], cpp_operand_typed(R, T), !, \+ cpp_rec_tag(T, _), \+ catch(cpp_converting_ctor(C, R), _, true).
cpp_value_gone(E) :- ( E = ccast(static, T0, X) ; E = cast(T0, X) ), cpp_operand_rec(X, _), catch(( cpp_type(T0, T1), ccl_resolve_type(T1, T) ), _, fail), ( ccl_is_arith(T) -> true ; T = ptr(_, _) ), \+ catch(cpp_scalar_conv(X, _), _, true).
%% ... a value of type void where an operator, a call or a conversion takes one ([basic.fundamental]/11; 1.6.285): `t.a() != t.b()' over `void b()' held
cpp_value_gone(E) :- ( E = bin(_, A, B), ( X = A ; X = B ) ; E =.. [F, X], memberchk(F, [neg, pos, not, bitnot, preinc, predec, postinc, postdec, deref]) ; E = index(A, B), ( X = A ; X = B ) ; E = assign(_, _, X) ; E = cond(X, _, _) ; E = call(_, As), is_list(As), member(X, As)
      ; ( E = cast(T0, X) ; E = ccast(_, T0, X) ), catch(ccl_resolve_type(T0, T1), _, fail), T1 \= base(_, [void]) ), nonvar(X), catch(ccl_type_of(X, T), _, fail), ccl_void_typed(T), !.
cpp_value_gone(arrow(X, N)) :- atom(N), cpp_operand_rec(X, _).
cpp_value_gone(scoped(P, N)) :- atom(N), is_list(P), P \== [], ( P = [nonclass(_)] -> true ; catch(cpp_scope_class(P, C), _, fail), atom(C), catch(cpp_class_l(C, _), _, fail), \+ catch(cpp_has_member(C, N), _, true) ), \+ ( catch(ccl_type_of(scoped(P, N), T), _, fail), T \== unknown ).
cpp_value_gone(id(K)) :- atom(K), sub_atom(K, _, _, _, '.'), !, \+ ( catch(ccl_type_of(id(K), T), _, fail), T \== unknown ), atomic_list_concat(Ss, '.', K), append(Cs, [_], Ss), atomic_list_concat(Cs, '.', C), catch(cpp_class_l(C, _), _, fail).   % (a constructor's name, `It.It.0', is none, 1.6.294: a constraint over `T{}' of a class with a default member initializer was unmet where a member function's type asked it)
 %   % a class's name that it has not, as the walk leaves it, `B.k'
cpp_operand_typed(X, T) :- catch(ccl_type_of(X, T0), _, fail), T0 \== unknown, ccl_unref(T0, T).
cpp_operand_rec(X, C) :- cpp_operand_typed(X, T), T = base(_, _), cpp_rec_tag(T, C), atom(C).
cpp_member_gone(X) :- ( X = member(O, N) -> true ; X = arrow(O, N) ), atom(N), catch(( ccl_type_of(O, T0), T0 \== unknown, ccl_unref(T0, T1), ( X = member(_, _) -> T = T1 ; ccl_resolve_type(T1, ptr(_, T)) ), cpp_rec_tag(T, C) ), _, fail), atom(C),
    ( cpp_class_known(C) -> catch(cpp_class_l(C, _), _, fail), \+ catch(cpp_has_member(C, N), _, true) ; catch(ccl_tag(C, Ms), _, fail), is_list(Ms) ), \+ ( catch(ccl_type_of(X, T2), _, fail), T2 \== unknown ), !.
cpp_types([], []).
cpp_types([T0|Ts], [T|Us]) :- cpp_type(T0, T), cpp_types(Ts, Us).
%% A CALL'S EXPLICIT TEMPLATE ARGUMENTS ARE TEMPLATE ARGUMENTS, not types: libc++'s sort writes
%% `std::__introsort<_AlgPolicy, _Comp &, _Iter, __use_branchless_sort<_Comp, _Iter> >(...)', whose last
%% argument is a VARIABLE TEMPLATE's id -- typed as a class it refused `instance_without_body'. 0.63
%% evaluates an explicit argument where it BINDS (cpp_bind_explicit); this is the pre-pass that mangled it
%% first. Only the two shapes cpp_type gets wrong are diverted, so nothing that types today types differently.
cpp_call_targs([], []).
cpp_call_targs([A0|As], [A|Bs]) :- cpp_targ_tmpl_name(A0, A), !, cpp_call_targs(As, Bs).
cpp_call_targs([A0|As], [A|Bs]) :- cpp_targ_id(A0, N), ( cpp_variable_template(N) ; cpp_concept_known(N) ), !,
    cpp_targ_value(A0, A), cpp_call_targs(As, Bs).
cpp_call_targs([A0|As], [id(K)|Bs]) :- cpp_ns_object_targ(A0, K), !, cpp_call_targs(As, Bs).
cpp_call_targs([A0|As], [A|Bs]) :- cpp_type(A0, A), cpp_call_targs(As, Bs).
%% a member template's name through its class, no arguments after it: an alias's (0.109), a class template's (1.6.214), `One<A<char>::All>' and `g<O<int>::In>()'
cpp_targ_tmpl_name(A0, T) :- ( A0 = base(_, [typedef(scoped(Path, N))]) ; A0 = scoped(Path, N) ), atom(N), Path \== [],
    ( catch(cpp_scope_class(Path, C0), _, fail), cpp_member_alias_of(C0, N, C, _, _) -> T = tname(mt(C, N)) ; cpp_member_class_tmpl(Path, N, MN), T = tname(MN) ), !.
cpp_ns_object_targ(base([], [typedef(scoped(Path, N))]), K) :- atom(N), is_list(Path), Path \== [], catch(cpp_ns_only(Path), _, fail), catch(cpp_ns_key(Path, N, K), _, fail), K \== N, catch(ccl_gdeclared(K, _), _, fail), \+ catch(ccl_typedef_of(K, _), _, fail), !.
cpp_targ_id(base(_, [typedef(X)]), N) :- cpp_template_id(X, N, _).
cpp_template_id(tmpl(N, Args), N, Args).
cpp_template_id(scoped(_, tmpl(N, Args)), N, Args).                      % a namespace flattens here too
%% the walk of an instance sees no local of the function that met it: the scopes are set aside
%% a breadcrumb for the trace: what the desugaring is working on, so a silent resolution says where it happened.
%% Scoped, so it names the innermost work and not merely the last thing entered.
%% ... AND THE BREADCRUMB IS A STACK, not one frame: `cpp_where' kept only the innermost, so a trace inside an
%% instantiation reported the ask naming ITSELF (0.65's lesson, which cost that step an afternoon and this one
%% another). The stack is bounded at six frames and is kept ONLY while `'$cpp_trace'' is on, so an ordinary build
%% pays nothing for it -- `nb_setval' copies what it stores and the breadcrumb is entered at every statement.
cpp_where(W, Goal) :- ( nb_current('$cpp_where', W0) -> true ; W0 = top ),
    cpp_wpush(W, St0), nb_setval('$cpp_where', W),
    ( catch(Goal, E, (cpp_wpop(W0, St0), throw(E))) -> cpp_wpop(W0, St0) ; cpp_wpop(W0, St0), fail ).
cpp_wpush(W, St0) :- ( nb_current('$cpp_trace', yes)
    ->  cpp_wstack(St0), cpp_wtake(8, [W|St0], St1), nb_setval('$cpp_wstack', St1) ; St0 = off ).
cpp_wpop(W0, St0) :- nb_setval('$cpp_where', W0), ( St0 == off -> true ; nb_setval('$cpp_wstack', St0) ).
cpp_wstack(St) :- ( nb_current('$cpp_wstack', St0) -> St = St0 ; St = [] ).
cpp_wtake(0, _, []) :- !.
cpp_wtake(_, [], []) :- !.
cpp_wtake(N, [X|Xs], [X|Ys]) :- N1 is N - 1, cpp_wtake(N1, Xs, Ys).
cpp_isolated(Goal) :- cpp_with_obj_const(none, cpp_with_obj_cat(none, cpp_with_obj_expr(none, cpp_line_kept(cpp_isolated_(Goal))))).   % NOR THE CALLER'S OBJECT (0.115), below; its expression too (0.117)
cpp_isolated_(Goal) :- nb_getval('$ccl_scope', S), nb_setval('$ccl_scope', []), ccl_global('$cpp_caller', Cl, none), nb_setval('$cpp_caller', none), cpp_lconsts_now(LC), nb_setval('$cpp_lconsts', []),
    ( catch(cpp_assign_ask(yes, Goal), E, (cpp_isolated_back(S, Cl, LC), throw(E))) -> cpp_isolated_back(S, Cl, LC) ; cpp_isolated_back(S, Cl, LC), fail ).   % ON A THROW TOO: SFINAE throws and catches by design, and a lost scope left the CALLER's own locals untyped
%% ... NOR THE WALK'S LOCAL CONSTANTS (0.258): an instance's body made while a function is walked read that function's `const int K = 5;'
%% where its own K is the file's, as the evaluator's body did until 0.257; a closure and a local class get theirs back where their
%% members are walked (cpp_in_class/2, '$cpp_encl_consts')
cpp_isolated_back(S, Cl, LC) :- nb_setval('$ccl_scope', S), nb_setval('$cpp_caller', Cl), nb_setval('$cpp_lconsts', LC).
%% ... AND AN ISOLATED WALK HAS NO CALLER (0.112): an instance or a member emitted while an outer overload set is scored
%% (cpp_as_callee) kept that scoring's caller, so cpp_arg_type read the walk's own arguments in the outer caller's
%% words -- `m.push_back({})' over a vector of vectors made vector<int>'s default constructor, whose default member
%% initializer `__compressed_pair<pointer, allocator_type>(nullptr, __default_init_tag())' was typed in `main' and
%% instantiated `__compressed_pair_elem<pointer, 0>' on the free name
%% ... AND NOT THE CALLER'S OBJECT EITHER (0.115): the constness and the value category of the object a member call is
%% made on (`'$cpp_obj_const'', `'$cpp_obj_cat'') are set for that call's choice, and an emission made during the
%% choice walked its body under them -- a non-const member was no candidate on a const object (0.113), so inside
%% `__copy_loop<_AlgPolicy>::operator() const', emitted while its const temporary's call was chosen, `*__result =
%% *__first' found no `back_insert_iterator::operator=' and stored a char into the iterator (std::print, a
%% user formatter's format_to). `isolatedobj.cpp'.
%% ... AND THE CALLER'S LINE COMES BACK (0.164): `'$cpp_line'', the line a refusal is reported at (cpp_stmt/3 sets it), is
%% the caller's statement's again when an isolated walk ends, however it ends. An instance's body walked in the middle of
%% the caller's statement left its own last line there, a line of another file: `std::format("{} {}", 1)' was refused
%% at line 370, a line of libc++'s header, where clang++ names the program's line 6.
cpp_line_kept(Goal) :- ( nb_current('$cpp_line', L) -> true ; L = 0 ),
    ( catch(Goal, E, ( nb_setval('$cpp_line', L), throw(E) )) -> nb_setval('$cpp_line', L) ; nb_setval('$cpp_line', L), fail ).
%% A FRAME PUSHED FOR A WALK IS GONE WHEN THE WALK ENDS, HOWEVER IT ENDS (0.133): the scope is a global, which neither a
%% throw nor a failure restores, and a block, a statement expression or a deduction pushed its frame and popped it only
%% on success. A refusal inside one, caught by a candidate check or by `cpp_lvalue_deep' (SFINAE), left the frame
%% open: libc++ 21's `visit_format_arg' holds a block `{ ... __h{...}; return std::invoke(..., handle{__h}); }', the
%% typing of that return walked the desugared temporary again and refused `no_constructor(handle, 0)', and the frame of
%% its statement expression stayed -- so the instance `visit_format_arg<...>', declared a moment later, went into that
%% frame instead of the file scope and was gone when it closed: its call had no type, and the retargeted format
%% context's lambda refused `lambda_result_type' (every std::format of a range). The scope comes back as it was.
cpp_in_frame(Goal) :- nb_getval('$ccl_scope', S0), cpp_lconsts_now(LC0), ccl_scope_push,   % ... and its local constants leave with it (0.195, cpp_note_const)
    ( catch(Goal, E, ( cpp_frame_back(S0, LC0), throw(E) )) -> cpp_frame_back(S0, LC0) ; cpp_frame_back(S0, LC0), fail ).
cpp_frame_back(S0, LC0) :- nb_setval('$ccl_scope', S0), nb_setval('$cpp_lconsts', LC0).
cpp_lconsts_now(LC) :- ( nb_current('$cpp_lconsts', LC0) -> LC = LC0 ; LC = [] ).
cpp_walk_constant(N) :- cpp_lconsts_now(LC), member(K-_, LC), nonvar(K), memberchk(K, [N, '$lagg'(N), '$cvf'(N)]), !.   % a constant of the function around a closure or a local class (1.6.219)
cpp_add_instance_items(Items) :- cpp_ask_anew, cpp_linkonce(Items, Items1), forall(member(I, Items1), ( cpp_item_key(I, K), assertz('$cpp_out'(K, I)) )),
    ( nb_getval('$cpp_in_lib', yes) -> forall(member(function(_, _, _, Name, _, _, _), Items1), assertz('$cpp_libfn'(Name))) ; true ),
    ( nb_current('$cpp_evonly_mode', yes) -> forall(( member(function(_, _, _, Name, _, _, _), Items1), atom(Name), \+ '$cpp_evonly'(Name) ), assertz('$cpp_evonly'(Name))) ; true ).   % the evaluator's own (0.258, cpp_eval_only/1)
%% THE EMITTED ITEMS BY NAME (0.165): '$cpp_out'(Key, Item), a function under its name and any other item under '', so
%% that the evaluator finds a function by the first argument (cpp_eval_fn/3, cpp_const_fold/2) -- the table was found by
%% its item's functor alone, and each ask scanned every function the walk had emitted -- 14.5 % of a std::visit build's
%% run at 0.163, and since 0.164 the evaluator asks a name of every identifier it cannot place (cpp_eval_function/1). The
%% program's own desugared functions are keyed alike, '$cpp_ownfn'(Name, Function).
cpp_item_key(function(_, _, _, N, _, _, _), K) :- !, K = N.
cpp_item_key(_, '').
%% what a header or a template gives every unit alike links once: linkonce_odr
cpp_linkonce([], []).
cpp_linkonce([function(L, Sto, R, N, Ps, V, B)|Is], [function(L, linkonce, R, N, Ps, V, B)|Js]) :- ( Sto == none, ccl_fopt(visinl, hidden), atom(N) -> ccl_set_add('$cpp_noinline', N) ; true ), ( Sto == none ; Sto == inline ), !, cpp_linkonce(Is, Js).   % an `inline' template's instance too (0.121): libc++'s `__invoke' instances were plain definitions, never dropped, and the one over std::variant's overload set called a function that is only declared
cpp_linkonce([I|Is], [I|Js]) :- cpp_linkonce(Is, Js).
%% a class template at its arguments: registered and desugared like a class written out, once
%% the budget: a program's instantiations and header loads are hundreds; libc++'s closure, pulled in whole, is
%% tens of thousands and took the machine's memory once -- past the budget the compile stops with a diagnostic
%% THE BUDGET IS 6000 (0.133; 3000 since 0.44): range formatting over libc++ 18 (`fmtrange.cpp') makes 3105 instances and
%% header loads and stopped at the old limit. An instance costs little memory since cocolog's collector (1.8.36) and the light
%% class records (0.120) -- 775 MB at 3105 -- and the memory and time caps stop a runaway too; the limit is a guard, twice the
%% largest need measured.
cpp_spend(What) :- nb_getval('$cpp_budget', K), K1 is K + 1, nb_setval('$cpp_budget', K1), ( K1 > 6000 -> cpp_refuse(0, instantiation_budget(K1, What)) ; true ),
    cpp_trace_mem(spend(K1, What)).
cpp_trace(T) :- cpp_trace_mem(T).
cpp_trace_mem(T) :- ( nb_getval('$cpp_trace', yes) -> cpp_mem(M), write(T-M), nl, flush_output ; true ).   % with the heap and the store in KB (cocolog 1.2.13's statistics/2, the honest instrument)
cpp_mem(kb(G, S)) :- ( catch(( statistics(globalused, G0), statistics(store_used, S0) ), _, fail) -> G is G0 // 1024, S is S0 // 1024 ; G = 0, S = 0 ).
cpp_deeper(What) :- nb_getval('$cpp_depth', D), D1 is D + 1, nb_setval('$cpp_depth', D1),
    (   nb_getval('$cpp_in_lib', no) -> ( ( nb_current('$cpp_deep_stop', yes) -> true ; cpp_deep_known(What) ) -> cpp_deep_throw ; nb_getval('$cpp_making', M), cpp_open_insts(M, K), cpp_depth_limit(Lm), ( K > Lm + 1 -> cpp_depth_fatal(class) ; true ) )
    ;   D1 > 1024 -> cpp_refuse(0, instantiation_depth(D1, What)) ; true ).
%% A TEMPLATE THAT NAMES ITSELF WITHOUT END IS CLANG'S FATAL ERROR AT 1024 OPEN INSTANCES (1.6.285; [implimits], [temp.inst]/16; Sema::InstantiatingTemplate): `recursive template instantiation
%% exceeded maximum depth of 1024', the first five and the last five of what asked it, and `use -ftemplate-depth=N to increase recursive template instantiation depth'. The refusal was a
%% candidate's to swallow, so each open instance tried its other roads down again, and the build had no end. Once the depth is met the templates of its innermost instances make no more
%% ('$cpp_deep'/1): each ask of one throws at once, to the unit's end. '$cpp_fatal' is raw(Contexts), the innermost first, then f(Kind, Error) with their words (cpp_deep_fix/0): `now', where clang
%% stops, a class's, a constexpr function's and one's whose result is deduced -- after a class's ('$cpp_deep_stop') no class is made and no base asked --; `end', the other functions', which clang makes at the unit's end
cpp_depth_limit(N) :- ( ccl_fopt(tdepth, N0) -> N = N0 ; N = 1024 ).
cpp_open_insts(M, K) :- length(M, K0), ( nb_current('$cpp_ci', Cs), is_list(Cs), Cs = [_|_] -> length(Cs, K1), ( last(Cs, fi(_)) -> K is K0 + K1 - 1 ; K is K0 + K1 ) ; K = K0 ).
cpp_deep_known(K) :- catch('$cpp_deep'(K0), _, fail), K0 == K, !.
cpp_deep_throw :- nb_setval('$cpp_deep_hit', yes), throw(error(not_lowered(template_depth), where(file, line(0)))).
cpp_depth_fatal(Nw) :- ( nb_current('$cpp_fatal', X), X \== none -> true
    ;   ( nb_current('$cpp_ci', Cs0), is_list(Cs0) -> findall(C, ( member(C, Cs0), C = c(_, _, _) ), Cs) ; Cs = [] ), nb_getval('$cpp_making', Ms), findall(fn(M), ( member(M, Ms), atom(M), catch('$cpp_inst_at'(M, _, _), _, fail) ), Fs), append(Cs, Fs, Xs), nb_setval('$cpp_fatal', raw(Xs)), ( Nw == class -> nb_setval('$cpp_deep_stop', yes) ; true ),
        length(P40, 40), ( append(P40, _, Cs) -> Pre = P40 ; Pre = Cs ), forall(member(c(N, _, _), Pre), ( cpp_deep_known(N) -> true ; assertz('$cpp_deep'(N)) )) ),
    forall(retract('$cpp_deep_cand'(K)), ( cpp_deep_known(K) -> true ; assertz('$cpp_deep'(K)) )), cpp_deep_throw.
%% ... a function's instance, by the template that it is of, once what asked it is noted
cpp_fn_deep(Key, M0) :- nb_getval('$cpp_in_lib', no), !,
    ( cpp_deep_known(Key) -> cpp_deep_throw ; cpp_open_insts(M0, K0), K is K0 + 1, cpp_depth_limit(Lm), K > Lm - 40 -> ( catch('$cpp_deep_cand'(Key), _, fail) -> true ; assertz('$cpp_deep_cand'(Key)) ), ( K > Lm + 1 -> cpp_depth_fatal(function) ; true ) ; true ).
cpp_fn_deep(_, _).
%% ... the words of the contexts, made while the run's facts are there: the first is the instance that is not made, whose line is the error's, and the others are open
cpp_deep_fix :- nb_current('$cpp_fatal', raw([X0|Xs])), !, ( nb_current('$dr_bt_limit', Lm) -> true ; Lm = 10 ), length(Xs, K), cpp_depth_limit(DL), ( nb_current('$ccl_src_file', F) -> true ; F = '' ),
    ( X0 = c(_, _, _), Xs = [X1|_] -> Hd = [X0, X1] ; Hd = [X0] ), ( cpp_deep_items(Hd, F, Hs), Hs = [i(_, L, _)|_] -> true ; X0 = fn(N0), catch('$cpp_inst_at'(N0, L, _), _, fail) -> true ; L = 0 ),
    (   Lm =\= 0, K > Lm -> A is (Lm + 1) // 2, B is Lm // 2, A2 is A + 2, length(As, A2), ( append(As, _, Xs) -> true ; As = Xs ), length(Bs, B), append(_, Bs, Xs), cpp_deep_items(As, F, I0), length(I1, A), ( append(I1, [i(Fk, Lk, _)|_], I0) -> true ; I1 = I0, Fk = F, Lk = 0 ), cpp_deep_items(Bs, F, I2),
        N is K - Lm, ( N =:= 1 -> PS = '' ; PS = s ), append(I1, [i(Fk, Lk, ['(skipping ', N, ' context', PS, ' in backtrace; use -ftemplate-backtrace-limit=0 to see all)'])|I2], Is)
    ;   cpp_deep_items(Xs, F, Is) ),
    ( Xs = [fn(Nm)|_], X0 = fn(_), \+ cpp_deep_at_once(Nm) -> Kd = end ; Kd = now ), nb_setval('$cpp_fatal', f(Kd, error(not_lowered(template_depth(DL, Is)), where(file, line(L))))).
cpp_deep_fix.
cpp_deep_items([], _, Is) :- !, Is = [].
cpp_deep_items([fn(N)|Xs], F, Is) :- !, ( catch(ir_inst_chain(N, 1, [X|_]), _, fail), dr_inst_items([X], F, I) -> true ; I = [] ), cpp_deep_items(Xs, F, Is1), append(I, Is1, Is).
cpp_deep_items(Xs, F, Is) :- append(Cs, R, Xs), ( R = [] ; R = [fn(_)|_] ), !, dr_ci_items(Cs, F, I), cpp_deep_items(R, F, Is1), append(I, Is1, Is).
cpp_deep_at_once(Nm) :- catch('$cpp_inst_bad'(Nm, F, _, _, _), _, fail), atom(F), catch('$cpp_tmpl'(F, _, function(_, Sto, Ret, _, _, _, _)), _, fail), ( cpp_has_auto(Ret) ; ck_sub_term(W, Sto-Ret), ( W == constexpr ; W == consteval ) ), !.
%% ... the error of a statement that asked one: the fatal one itself, once, where clang stops there, and none else
cpp_deep_err(E, E1) :- E \== silent, \+ E = error(not_lowered(template_depth(_, _)), _), ( nb_current('$cpp_deep_hit', yes) -> true ; ck_sub_term(X, E), X == template_depth ), !, nb_setval('$cpp_deep_hit', no), cpp_deep_fix, ( nb_current('$cpp_fatal', f(now, Ef)), \+ cpp_deep_said -> E1 = Ef ; E1 = silent ).
cpp_deep_err(E, E).
cpp_deep_said :- member(G, ['$cpp_rc_errs', '$cpp_rc_outs']), nb_current(G, Es), is_list(Es), member(r(_, error(not_lowered(template_depth(_, _)), _), _, _), Es), !.   % (a statement that the recovery walks again drops what it kept)
cpp_deep_begin :- nb_setval('$cpp_deep_fresh', no), nb_setval('$cpp_deep_stop', no), nb_setval('$cpp_fatal', none), nb_setval('$cpp_deep_hit', no), cpp_reset('$cpp_deep'/1), cpp_reset('$cpp_deep_cand'/1).
cpp_shallower :- nb_getval('$cpp_depth', D), D1 is D - 1, nb_setval('$cpp_depth', D1).
%% the program's class instances that are being made, the innermost first, each with the line that asked it (1.6.214; '$cpp_ci'): the notes of a false
%% static assertion of a member (dr_assert_note/3)
cpp_instantiate_class(N, Args, Name) :- nb_getval('$cpp_in_lib', no), \+ ( '$cpp_iname'(N, A, _), A == Args ), !, ( nb_current('$cpp_ci', S0), is_list(S0) -> true ; S0 = [] ), cpp_ci_over(S0, S1), ( nb_current('$cpp_line', L), integer(L), L > 0 -> true ; nb_current('$cpp_item_line', L), integer(L) -> true ; L = 0 ), nb_setval('$cpp_ci', [c(N, Args, L)|S1]),
    ( catch(cpp_where(class(N), cpp_instantiate_class__(N, Args, Name)), E, ( nb_setval('$cpp_ci', S0), throw(E) )) -> nb_setval('$cpp_ci', S0) ; nb_setval('$cpp_ci', S0), fail ).
cpp_instantiate_class(N, Args, Name) :- cpp_where(class(N), cpp_instantiate_class__(N, Args, Name)).
%% ... and the function's instance whose body asks the outermost (1.6.219; Sema::PrintInstantiationStack): `A<T> x;' in a template's body had no `in instantiation of
%% function template specialization 'h<char>' requested here' after the class's own note
cpp_ci_over([], [fi(P)]) :- nb_current('$cpp_making', M), is_list(M), member(P, M), atom(P), catch('$cpp_inst_at'(P, _, _), _, fail), !.
cpp_ci_over(S, S).
cpp_instantiate_class__(N, Args, Name) :-
    cpp_deeper(N), ( catch(cpp_instantiate_class_(N, Args, Name), E0, (cpp_shallower, cpp_inst_fault_at(N, Args, E0, E), cpp_inst_fault_note(N, Args, E), throw(E))) -> cpp_shallower ; cpp_shallower, fail ).
%% AN INSTANCE WHOSE BODY WAS REFUSED KEEPS ITS REFUSAL (1.6.101): its name stays ('$cpp_iname'), and a later ask answers it with no
%% class behind it, so a class whose base it is was `base_not_registered' (cpp_slots/5) where the first ask stood under a catch that
%% fails -- `struct U : T<P> {}' over a T whose member is marked override where P has no virtual of the name, which the choice of a
%% primary virtual base asks first (cpp_vprim_select/3). The refusal is noted, '$cpp_inst_fault'(Name, Error), the first one, and a
%% base's name gives it (cpp_base_fault/1)
cpp_inst_fault_note(N, Args, E) :- E = error(not_lowered(_), _), '$cpp_iname'(N, A, Nm), A == Args, \+ catch('$cpp_inst_fault'(Nm, _), _, fail), !,
    assertz('$cpp_inst_fault'(Nm, E)), ( nb_current('$ir_fail_note', Nt), Nt = insts(_, _, _) -> assertz('$cpp_inst_fault_nt'(Nm, Nt)) ; true ).
cpp_inst_fault_note(_, _, _).
%% ... AT THE LINE OF THE TEMPLATE'S MEMBER THAT ASKS THE TYPE (1.6.172): `typename T::type x;' over a T that is no class is the
%% program's fault at the member's line, as clang++ says it, `type 'long' cannot be used prior to '::' because it has no
%% members'; the refusal had the line of the statement that named the instance, or none. The innermost instance's member, the
%% first that names the member type, by the lines that the reader noted ('$ccl_mlines')
cpp_inst_fault_at(N, Args, E0, E) :- ( cpp_inst_fault_placed(E0) -> E = E0 ; cpp_inst_fault_place(N, E0, E), nb_setval('$cpp_inst_fault_fixed', E) ), !,
    ( '$cpp_iname'(N, A, Inm), A == Args, \+ catch('$cpp_inst_fault_at'(Inm), _, fail) -> assertz('$cpp_inst_fault_at'(Inm)) ; true ).   % each instance on the way out is marked: its kept fault has its place
cpp_inst_fault_at(_, _, E, E).
cpp_inst_fault_placed(E) :- nb_current('$cpp_inst_fault_fixed', Fx), Fx == E, !.
cpp_inst_fault_place(N, error(not_lowered(W), where(F, line(_))), error(not_lowered(W), where(F, line(ML)))) :- W = no_member_type(T, Nm), T = base(_, Sp), Sp \= [typedef(_)], atom(Nm), nb_getval('$cpp_in_lib', no),
    cpp_template_member_asks(N, Nm, ML).
cpp_template_member_asks(N, Nm, ML) :- catch(cpp_template(N, _, Item), _, fail), Item =.. [_, L|_], integer(L), nb_current('$ccl_mlines', Ls),
    findall(X, ( member(m(_, T0, X), Ls), X >= L, cpp_asks_member_type(T0, Nm) ), Xs), Xs \== [], min_list(Xs, ML).
cpp_asks_member_type(T, Nm) :- compound(T), ( T = scoped(_, X), X == Nm -> true ; T =.. [_|As], member(A, As), cpp_asks_member_type(A, Nm) ), !.
%% A TYPEDEF AND AN ALIAS NAME A TYPE AND MAKE NONE ([dcl.typedef]/1, [temp.alias]; 1.6.214): `using T = Cx; M<T> r; M<Cx> s = r;' over the program's class, struct, enumeration or
%% instance, or a pointer to one, at file scope and in a block, made two classes, `no viable conversion from 'M.T' to 'M<Cx>''; so did `using T = decltype(a * b); M<T> r; return r;'
%% for a result that is `M<Cx>'. A scalar's typedef is cpp_targ_canon/2's; what a library's body names by its own typedefs stays as it is
cpp_unaliased_all([], []).
cpp_unaliased_all([A0|As0], [A|As]) :- ( cpp_unaliased(A0, A1) -> A = A1 ; A = A0 ), cpp_unaliased_all(As0, As).
cpp_unaliased(base(Q, [typedef(X)]), T) :- atom(X), cpp_alias_end(X, 8, T0), !, ( Q == [] -> T = T0 ; T0 = base(Q0, S) -> append(Q0, Q, Q1), sort(Q1, Q2), T = base(Q2, S) ; T0 = ptr(Q0, P), append(Q0, Q, Q1), sort(Q1, Q2), T = ptr(Q2, P) ).
cpp_unaliased(ptr(Q, T0), ptr(Q, T)) :- cpp_unaliased(T0, T).
cpp_unaliased(ref(Q, T0), ref(Q, T)) :- cpp_unaliased(T0, T).
cpp_unaliased(rref(Q, T0), rref(Q, T)) :- cpp_unaliased(T0, T).
cpp_unaliased(arr(B, T0), arr(B, T)) :- cpp_unaliased(T0, T).
cpp_unaliased(pack(L0), pack(L)) :- is_list(L0), cpp_unaliased_all(L0, L).
cpp_alias_end(X, K, T) :- K > 0, ( nb_getval('$cpp_in_lib', no) -> true ; sub_atom(X, _, _, _, '.blktd_') ), \+ catch('$cpp_inst'(X, _), _, fail), \+ catch(cpp_class_l(X, _), _, fail), catch(ccl_typedef_of(X, T0), _, fail), cpp_alias_step(T0, X, K, T).
cpp_alias_step(base(Q, [typedef(Y)]), X, K, T) :- atom(Y), Y \== X, !, K1 is K - 1, ( cpp_alias_end(Y, K1, T1) -> ( Q == [] -> T = T1 ; T1 = base(Q0, S), append(Q0, Q, Q1), sort(Q1, Q2), T = base(Q2, S) ) ; ( catch('$cpp_inst'(Y, _), _, fail) ; catch(cpp_class_l(Y, _), _, fail) ; catch(ccl_tag(Y, _), _, fail) ; catch(ccl_typedef_of(Y, UT), _, fail), cpp_unnamed_tag(UT) ), T = base(Q, [typedef(Y)]) ), !.
cpp_alias_step(base(Q, [S]), X, _, base(Q, [typedef(Y)])) :- compound(S), S =.. [F, Y, _], memberchk(F, [struct, union, enum, enum_class]), atom(Y), Y \== X, \+ sub_atom(Y, 0, _, _, anon), ( catch(ccl_typedef_of(Y, _), _, fail) -> true ; catch(ccl_tag(Y, _), _, fail) ), !.
cpp_alias_step(ptr(Q, P0), _, _, ptr(Q, P)) :- ( cpp_unaliased(P0, P1) -> P = P1 ; P = P0 ).
%% A CLASS OF THE PROGRAM THAT HAS NO MEMBER TYPE OF THE NAME, IN THE PROGRAM'S CODE (1.6.214; [basic.lookup.qual.general]/1): `S::kk v;' and a parameter, a result,
%% a member and a local of it are clang++'s `no type named 'kk' in 'S'' at their line, where the unit's one word was `not lowered yet: no_member_type(S, kk)' at no line
%% ... an instance that its own faults left unmade, where a quiet question met them first: its fault is the word (1.6.276), `no type named 'type' in 'N'' at the typedef with its note, for
%% `V<N>::t' of `typedef typename T::type t;', which was `no type named 't' in 'V<N>''
cpp_no_member_type(C, _) :- nb_getval('$cpp_in_lib', no), atom(C), nb_current('$cpp_inst_fault_said', said(E, Nt)), Nt = insts(Cs, _, _), catch('$cpp_inst'(C, inst(TN, As)), _, fail), \+ catch('$cpp_cls'(C, _), _, fail), memberchk(c(TN, As, _), Cs), !, nb_setval('$ir_fail_note', Nt), throw(E).
cpp_no_member_type(C, N) :- nb_getval('$cpp_in_lib', no), atom(C), atom(N), \+ cpp_lib_class(C), !, dr_class_spelled(C, S), cpp_refuse_stmt(no_type_in_class(N, S)).
cpp_no_member_type(C, N) :- cpp_refuse(0, no_member_type(C, N)).
%% AN INSTANCE ASKED FOR AGAIN ANSWERS ITS NAME AND NOTHING ELSE. A clause retrieval COPIES the term it answers
%% (the finding below, for globals; a fact's body is no different), and a template's item is its whole class --
%% hundreds of members for one of libc++'s containers. Every ask fetched that item to compute a name it had
%% computed before: `std::string s; s += "x";' asks for `allocator_traits<allocator<char>>' 267 times and for
%% `__allocator_traits_base' 283, and the desugaring took 2.9 GB where the read took 48 MB. Args are compared with
%% `==', never unified, so an unbound argument matches nothing.
cpp_instantiate_class_(N, Args, Name) :- '$cpp_iname'(N, A, Name0), A == Args, !, Name = Name0, cpp_rc_pend_say(Name).
cpp_instantiate_class_(N, Args, Name) :- cpp_unaliased_all(Args, Args1), Args1 \== Args, !, cpp_instantiate_class_(N, Args1, Name), assertz('$cpp_iname'(N, Args, Name)).   % an alias names the type and is none of its own (cpp_unaliased/2)
cpp_instantiate_class_(N, Args, Name) :-
    ( member(A, Args), cpp_free_arg(A) -> cpp_wstack(W), ( nb_current('$cpp_class_ctx', Cx) -> true ; Cx = none ), ( nb_current('$cpp_making', Mk) -> true ; Mk = none ), cpp_trace(free_name_instance(N, A, ctx(Cx), making(Mk), from(W))) ; true ),   % an instance asked on a name the tables do not know is TRACED with its breadcrumb (0.49's, 0.60's and 0.64's defect, from the other side); refusing it took an instance name still being registered for a free name (`__tree<__value_type<int, int>>'), 37 fixtures RED
    ( member(A, Args), cpp_free_reserved(A, FN) -> cpp_refuse(0, template_argument_free(FN)) ; true ),   % never over a library template's own parameter (below)
    ( member(A, Args), cpp_unexpanded_pack(A) -> cpp_refuse(0, pack_unexpanded_argument(N)) ; true ),   % nor over a pack expansion that no binding expanded (0.205, cpp_unexpanded_pack/1)
    ( cpp_class_template(N, Args, TPs, Item) -> true ; cpp_refuse(0, template_without_body(N)) ),
    ( cpp_bind_targs(TPs, Args, B) -> true ; cpp_trace(bind_failed(N)), fail ),
    cpp_constraints_of('class template', N, TPs, B),
    ( cpp_class_instance_name(N, TPs, B, Name) -> ( nb_current('$cpp_where', W1) -> true ; W1 = top ), cpp_trace(want(Name, in(W1))) ; cpp_trace(name_failed(N)), fail ),
    ( nb_getval('$cpp_in_lib', no), catch('$cpp_spec'(N, [_|_], _, _), _, fail), \+ catch('$cpp_lib'(N), _, fail), \+ cpp_instance_done(Name) -> b_setval('$cpp_tie_args', as(Args)), ( cpp_full_args(TPs, B, FullA), cpp_pick_spec(N, FullA, _, _) -> true ; true ), b_setval('$cpp_tie_args', none) ; true ),   % (an ambiguity is said where the instance is asked, 1.6.291)
    assertz('$cpp_iname'(N, Args, Name)),
    ( '$cpp_nested_tmpl'(EC, _, N) -> cpp_encloses(Name, EC) ; true ),   % an instance of a MEMBER class template is enclosed by the class that holds the template
    (   cpp_instance_done(Name) -> true
    ;   \+ \+ ( cpp_spend(instance(Name)), cpp_full_args(TPs, B, FullArgs), cpp_instance_note(Name, inst(N, FullArgs)),
                Self = N-base([], [typedef(Name)]),                                                                % the injected class name: inside its body, `vector' is this instance
                ( '$cpp_nested_tmpl'(_, Short, N), Short \== N -> Selves = [Self, Short-base([], [typedef(Name)])] ; Selves = [Self] ),   % ... and a MEMBER class template's SHORT name too (0.112): `friend bool operator==(const iterator_t<_Base> &, const __sentinel &)' inside take_while_view's `__sentinel<_Const>' named `V.S' to nobody, and the friend reached the lowering as typedef('__sentinel')
                (   cpp_pick_spec(N, FullArgs, SB, SItem), cpp_template_defined(SItem) -> cpp_of_spec_note(Name, SB), append(Selves, SB, SB1), cpp_subst(SItem, SB1, Item1), cpp_registering(Name, ( cpp_faults_wait(N, Name, FullArgs, SItem, SB) -> cpp_instance_body(N, Name, FullArgs, Item1) ; cpp_instance_faults(N, SItem, SB, Item1), cpp_instance_body(N, Name, FullArgs, Item1) ))   % a specialization only where it HAS a body: a forward-declared one is not the definition
                ;   cpp_template_defined(Item), \+ cpp_spec_declared_only(N, FullArgs, Name) -> append(Selves, B, B1), cpp_subst(Item, B1, Item1), cpp_registering(Name, ( cpp_faults_wait(N, Name, FullArgs, Item, B) -> cpp_instance_body(N, Name, FullArgs, Item1) ; cpp_instance_faults(N, Item, B, Item1), cpp_instance_body(N, Name, FullArgs, Item1) ))
                ;   cpp_incomplete_instance(N, Name) ) ) ).
%% AN EXPLICIT SPECIALIZATION OF THE PROGRAM THAT IS ONLY DECLARED IS AN INCOMPLETE CLASS (1.6.285; [temp.expl.spec]/8), and not the primary's instance: `template <> struct A<0>;' under
%% `template <int N> struct A { A<N - 1> m; };' was made of the primary, without end
cpp_spec_declared_only(N, Args, Name) :- nb_getval('$cpp_in_lib', no), cpp_lib_origin(N, no), cpp_pick_spec(N, Args, _, I), cpp_pick_spec_(N, Args, TPs), I = declare(L, base(_, [S])), compound(S), S =.. [_|Xs], last(Xs, none), !, ( integer(L), \+ '$cpp_spec_decl'(Name, _) -> ( TPs == [] -> K = full(L) ; K = partial(L) ), assertz('$cpp_spec_decl'(Name, K)) ; true ).
cpp_pick_spec_(N, Args, TPs) :- findall(TPs1, ( '$cpp_spec'(N, TPs1, Pat, _), cpp_spec_pattern(N, Pat, Args, TPs1, Pat1), cpp_match_pattern(Pat1, Args, TPs1, [], _) ), Ls), ( memberchk([], Ls) -> TPs = [] ; Ls = [TPs|_] ).
%% A FREE RESERVED NAME IS NO TEMPLATE ARGUMENT (0.136): `_Rep', `_Tp' -- an underscore and a capital, a name only the
%% implementation writes ([lex.name]/3) -- that no table holds is a library template's own parameter met outside its
%% template, never a type. Instantiated, `duration<_Rep, _Period>' (the chrono formatter's walk) made ratio's
%% `__static_gcd' over `_Period::num' and its unfolded remainders, an instance chain without end. Refused, the road that
%% asked takes the refusal as any substitution failure. A program's own name is never reserved.
cpp_free_reserved(A, N) :- cpp_free_arg(A), A = base(_, [typedef(N)]), atom(N), sub_atom(N, 0, 1, _, '_'), sub_atom(N, 1, 1, _, C), char_code(C, K), K >= 0'A, K =< 0'Z,
    \+ ( '$cpp_hdr'(N, _) ; '$cpp_hdr_ast'(N, _) ), !.   % ... AND NO HEADER INDEXES IT (0.137): `_FilesystemClock' is a class of <filesystem> not loaded yet
%% A PACK EXPANSION THAT NO BINDING EXPANDED IS NO TEMPLATE ARGUMENT (0.205): an argument list is substituted before an
%% instance is asked for, so a `pack(X)' or a waiting `pack_zip(Bound, X)' left in it names a pack of no instance --
%% `tuple<_Tp...>' met where a candidate's check typed a call outside the template that writes it. Made, the instance
%% emitted `std::forward' over `pack(_Tp)', which the lowering refused (a program's own `get' called as a tuple's
%% constructor argument over libc++ 21); refused, the candidate that asked is no candidate, as any substitution failure.
cpp_unexpanded_pack(pack(_)).
cpp_unexpanded_pack(pack_zip(_, _)).
%% A CLASS TEMPLATE DECLARED AND NEVER DEFINED is an INCOMPLETE TYPE, which C++ lets a template argument name:
%% libc++ dispatches its algorithms on `__specialized_algorithm<_Algorithm::__fill_n, __single_iterator<_It>>',
%% and `__single_iterator' is declared only -- a tag, never an object. The instance is its NAME and its arguments,
%% which is what a specialization's pattern matches on; asking it for a member finds no class and refuses there.
cpp_incomplete_instance(N, Name) :- '$cpp_tmplh'(N, _, K, _), K \== other, \+ '$cpp_spec_decl'(Name, _), !, cpp_refuse(0, template_without_body(N)).   % a body registered elsewhere and not taken: the old diagnostic
cpp_incomplete_instance(_, Name) :- cpp_trace(incomplete(Name)).
%% ... AND THE PROGRAM'S USE OF SUCH AN INSTANCE AS A COMPLETE TYPE IS CLANG++'S `implicit instantiation of undefined template 'TF<int>'' with the template's
%% place (1.6.214; [temp.inst]/2, [basic.types.general]/5), whatever wanted it: an object, a parameter, a result, a member, a base, a member access, a step, `sizeof'
%% and `new'. Each was a word of its own, the most of them `not lowered yet'. The library's templates keep their road
cpp_undef_inst(C) :- atom(C), \+ nb_current('$cpp_in_lib', yes), \+ '$cpp_deferred'(C, _, _, _),   % (one that waits for its argument's class is no undefined one, 1.6.285)
    catch('$cpp_inst'(C, inst(N, _)), _, fail), cpp_incomplete_class(C), atom(N), cpp_lib_origin(N, no),
    (   '$cpp_spec_decl'(C, K) -> K = partial(_)   % ... a specialization that is only declared, a partial one (1.6.285)
    ;   '$cpp_tmplh'(N, _, other, _), \+ '$cpp_tmplh'(N, _, class, _), \+ catch('$cpp_inst_fault'(C, _), _, fail) ), !.
%% ... an explicit specialization that is only declared, incomplete as a class is
cpp_spec_undefined(C) :- atom(C), catch('$cpp_spec_decl'(C, full(_)), _, fail), \+ catch('$cpp_cls'(C, _), _, fail), !.
cpp_undef_words(C, fault(['implicit instantiation of undefined template \'', A, '\''])) :- '$cpp_inst'(C, inst(N, _)), dr_class_spelled(C, A), ( sub_atom(N, _, 1, _, '.') -> atomic_list_concat(Ss, '.', N), last(Ss, B) ; B = N ),
    ( '$cpp_spec_decl'(C, partial(L)) -> P = line(L) ; P = tmpl_last(B) ), nb_setval('$ir_fail_note', gnotes([n(P, ['template is declared here'])])).
%% ... each use of an expression of a class that is not complete, a class that the program declares alone too (clang++'s `member access into incomplete type 'I'')
cpp_inc_use(U, X, V) :- ( nb_getval('$cpp_in_lib', no), catch(cpp_inc_use_of(V, X, C), _, fail) -> cpp_inc_refuse(U, C) ; true ).
cpp_inc_type(U, T0) :- ( nb_getval('$cpp_in_lib', no), ( T0 = base(_, _) -> true ; catch(ccl_resolve_type(T0, base(_, _)), _, fail) ), ( catch(cpp_type(T0, T), _, fail) -> true ; T = T0 ), catch(cpp_inc_class(T, C), _, fail) -> cpp_inc_refuse(U, C) ; true ).
%% ... a handler's type, itself, through a reference or through a pointer, and a thrown one's
cpp_inc_handler(U, T) :- ( T = ref(_, T1) ; T = rref(_, T1) ), !, cpp_inc_type(U-reference, T1).
cpp_inc_handler(U, T) :- catch(ccl_resolve_type(T, ptr(_, T1)), _, fail), !, cpp_inc_type(U-pointer, T1).
cpp_inc_handler(U, T) :- cpp_inc_type(U-object, T).
%% ... and a scope's name, `I::z' and `TF<int>::z'
%% ... a path that names a namespace names no class ([basic.lookup.qual]/1): `n::g(2)' of `namespace n { struct n { int k; }; int g(int); }' was `incomplete type 'n''
cpp_inc_scope(P) :- is_list(P), nb_getval('$cpp_in_lib', no), \+ ( delete(P, global, P1), catch('$cpp_ns_path'(Q), _, fail), append(_, P1, Q) ), last(P, N), ( atom(N) -> ir_cpp_class_spelled(N) ; N = tmpl(_, _) ), ( P = [N] -> S = N ; append(P0, [N], P), S = scoped(P0, N) ), cpp_inc_type(scope, base([], [typedef(S)])).
cpp_inc_use_of(V, X, C) :- ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T1), ( V == pointee -> ccl_resolve_type(T1, R), ( R = ptr(_, T) ; R = arr(_, T) ) ; T = T1 ), !, cpp_inc_class(T, C).
cpp_inc_class(T0, fwd(N)) :- cpp_bef_type(T0, N, _), !.
cpp_inc_class(T0, C) :- ( T0 = base(_, [typedef(_)]) -> T = T0 ; catch(ccl_resolve_type(T0, T), _, fail) ), T = base(_, [S]), ( S = typedef(N) ; S = struct(N, none) ; S = union(N, none) ; S = class(N, none) ), atom(N), N \== anon, cpp_rc_pend_say(N),   % (its words that waited for a use that asks it complete)
   
    ( catch('$cpp_inst_fault'(N, _), _, fail), \+ catch(cpp_class_l(N, _), _, fail) -> C = faulty(N) ; cpp_undef_inst(N) -> C = undef(N) ; cpp_spec_undefined(N) -> C = fwd(N) ; ir_cpp_incomplete_name(N), \+ catch(ccl_tag(N, _), _, fail), \+ cpp_new_nested(T), C = fwd(N) ), !.
cpp_inc_operands(A, B) :- ( nb_getval('$cpp_in_lib', no), ( catch(cpp_inc_use_of(value, A, C), _, fail) ; catch(cpp_inc_use_of(value, B, C), _, fail) ) -> ( C = fwd(_), catch(( ccl_type_of(A, TA0), ccl_type_of(B, TB0), ccl_unref(TA0, TA), ccl_unref(TB0, TB), ir_type_aka(TA, WA), ir_type_aka(TB, WB) ), _, fail) -> cpp_refuse_stmt(binary_operands(WA, WB)) ; cpp_inc_refuse(operand, C) ) ; true ).
cpp_inc_refuse(_, undef(C)) :- !, cpp_undef_words(C, W), cpp_refuse_stmt(W).
cpp_inc_refuse(_, faulty(C)) :- !, cpp_refuse_stmt(typedef(C)).   % ... an instance whose body was refused: its own faults (ir_rc_note/1)
cpp_inc_refuse(U, fwd(N)) :- ( U = result(F) -> cpp_fn_said(F, F1), U1 = result(F1) ; U1 = U ), ( catch(ir_inc_type(base([], [typedef(N)]), I), _, fail) -> true ; dr_class_spelled(N, S), I = n(S, class_key, S) ), cpp_refuse_stmt(incomplete_use(U1, I)).
%% ... a function by the program's name, where its symbol stands for it
cpp_fn_said(F, F1) :- ( catch('$cpp_ita'(F1, _, F), _, fail) -> true ; atom_concat('_Z', _, F), catch(cpp_callee_place(F, fn(F1, _)), _, fail) -> true ; F1 = F ).
%% AN INSTANCE WHOSE BASE IS STILL BEING REGISTERED WAITS FOR IT (0.117): naming `__list_node<int, void *>' as the pointee of a typedef
%% instantiates it, and its base `__list_node_base<int, void *>' is the class whose registration asked for that typedef -- C++ asks no
%% definition of a pointee, and this refused base_not_registered. The registration is deferred ('$cpp_deferred') and runs when the class
%% is first looked up (cpp_class/2), by which time the base is registered. `std::list' (`__list_imp', `__list_node_base'). `stdlist.cpp'.
cpp_instance_body(N, Name, FullArgs, Item1) :-
    (   cpp_instance_class(Item1, _, _, Bases, _), cpp_base_in_progress(Bases) -> assertz('$cpp_deferred'(Name, N, FullArgs, Item1)), cpp_trace(deferred(Name))
    ;   cpp_sig_waits(N, FullArgs) -> assertz('$cpp_deferred'(Name, N, FullArgs, Item1)), cpp_trace(deferred_sig(Name))
    ;   cpp_args_wait(N, FullArgs) -> assertz('$cpp_deferred'(Name, N, FullArgs, Item1)), cpp_trace(deferred_arg(Name))
    ;   cpp_with_sigdecl(none, cpp_instance_body_(N, Name, FullArgs, Item1)) ).   % a registration of its own: the signatures being declared outside it are not its
%% A MEMBER ARRAY OF A NEGATIVE SIZE IS THE INSTANCE'S OWN FAULT (1.6.172; [temp.inst]/2, [dcl.array]/1): `template <int N> struct A {
%% int v[N]; };' made over -1 is refused where its body is made, at the member's line, in the check's words of the record that the
%% instance would be, `'v' declared as an array with a negative size' -- and so an instance that only a pointer names, `A<-1> *p;',
%% is clang++'s program, its body never made (cpp_type_named/2), where the check refused the record that the walk had emitted; one of the faults below since 1.6.214
%% AN INSTANCE'S MEMBERS AND BASES OF TYPES THAT THE TEMPLATE'S ARGUMENTS MAKE NO MEMBER'S AND NO BASE'S (1.6.214; [temp.inst]/3, [temp.res.general]/6, [class.mem.general]/3,
%% [class.derived.general]/2, [dcl.ref]/1 and /5, [dcl.array]/1, [dcl.fct]/8 and /11): `T a;' over void, over a class that is not complete, an abstract one or a function type,
%% `T &r' over void, an array of references or of functions, `T f(T);' over an array or over void, `struct A : T' over an int or a union, `T::v' of a class with no v -- each is
%% clang++'s at the member's line with `in instantiation of template class 'A<void>' requested here', and most of them built or were a word of another rule at the asking line. The
%% faults of what depends on no argument are the template's own. Asked before the instance is registered, all of them, the notes with the first
cpp_instance_faults(N, Item0, B, Item1) :- nb_getval('$cpp_in_lib', no), cpp_lib_origin(N, no), cpp_instance_class(Item0, L, _, Bs0, Ms0), cpp_instance_class(Item1, _, _, Bs1, Ms1),
    findall(f(ML, W), ( nth1(I, Bs0, B0), nth1(I, Bs1, B1), cpp_inst_base_fault(B0, B, B1, W), ML = L ; length(Ms0, K), length(Ms1, K), cpp_struct_types(Ms1, TB), nth1(I, Ms1, M1z), nth1(I, Ms0, M0), M0 \=@= M1z, cpp_inst_own_typed(M1z, TB, M1), cpp_inst_member_line(L, M0, Ms0, ML), ( cpp_inst_mutable(M0, Ms0, M1, W) -> true ; cpp_at_line(ML, cpp_inst_member_fault(M1, Ms1, W9)), ( W9 = spec_field(_, X9), M0 = member(T9, _, _) -> cpp_unfolded(T9, B, T8), W = spec_field(T8, X9) ; W = W9 ) )
        ; cpp_inst_override_fault(Bs0, Bs1, Ms1, ML, W) ), Fs), Fs = [f(ML1, W1)|_], !,
    ( nb_current('$cpp_ci', Cs), is_list(Cs) -> true ; Cs = [] ), cpp_inst_fault_words(W1, W2, Nt),
    ( Fs = [_] -> W3 = W2 ; findall(ML2-W4, ( member(f(ML2, W0), Fs), cpp_inst_fault_words(W0, W4, _) ), Xs), W3 = faults(Xs) ), E = error(not_lowered(W3), where(file, line(ML1))), nb_setval('$cpp_inst_fault_fixed', E), nb_setval('$cpp_inst_fault_said', said(E, insts(Cs, Nt, W3))), nb_setval('$ir_fail_note', insts(Cs, Nt, W3)), throw(E).
cpp_instance_faults(_, _, _, _).
%% ... a member whose type begins with a type of its own class, `std::unordered_map<K, typename L::iterator> m;' over `using L = std::list<K>;' (1.6.294): the class is not registered yet, and the map of a bare
%% `iterator' was `not lowered yet: no_member_type(iterator,value_type)', and the usual LRU cache was refused
cpp_inst_own_typed(M0, B, M) :- ( B \== [], ck_sub_term(X, M0), compound(X), X = scoped([P|_], _), atom(P), memberchk(P-_, B) -> cpp_subst(M0, B, M) ; M = M0 ).
%% ... a type under the bindings, nothing folded, as clang writes a member's: `A<1 - 1>'
cpp_unfolded(T, _, T) :- \+ compound(T), !.
cpp_unfolded(id(P), B, V) :- atom(P), memberchk(P-V, B), !.
cpp_unfolded(base(Q, [typedef(P)]), B, T) :- atom(P), memberchk(P-T0, B), !, ( Q == [] -> T = T0 ; cpp_merge_quals(Q, T0, T) ).
cpp_unfolded(T, B, T1) :- T =.. [F|As], findall(X, ( member(A, As), cpp_unfolded(A, B, X) ), Bs), T1 =.. [F|Bs].
%% ... the fault's words, with the note of an undefined template's place, or of a specialization that is only declared (1.6.285)
cpp_inst_fault_words(undef(C), W, Nt) :- !, cpp_undef_words(C, W), nb_current('$ir_fail_note', Nt).
cpp_inst_fault_words(spec_field(T, X), incomplete_field(A), gnotes([n(line(L), ['forward declaration of \'', XS, '\''])])) :- !, dr_class_spelled(X, XS), once('$cpp_spec_decl'(X, full(L))), ( T = base(_, [typedef(Y)]), compound(Y), catch(cpp_unsat_path(Y, A), _, fail) -> true ; A = XS ).
cpp_inst_fault_words(W, W, none).
%% ... of an instance that a pointer or a reference alone names, a member marked override or final whose base, which an argument gives, has no virtual function of the name
%% (1.6.214): `D<NV> *p = nullptr;' over `template <class X> struct D : X { int f() override; };' is clang++'s program, whose body is never made; the class's own walk refused it
cpp_inst_override_fault(Bs0, Bs1, Ms1, ML, W) :- nb_current('$cpp_named_only', yes), Bs0 \=@= Bs1, member(method(ML, Sp, _, M, _, _, _), Ms1), atom(M), integer(ML), is_list(Sp),
    ( member(base(_, B0), Bs1), cpp_base_known(B0, B1), '$cpp_final_fn'(A, M), cpp_derives(B1, A) -> W = overrides_final(M) ; \+ ( member(B, Bs1), \+ cpp_inst_base_lacks(B, M) ) ),
    ( nonvar(W) -> true ; memberchk(override, Sp) -> ( memberchk(virtual, Sp) -> W = override_none(M) ; W = override_nonvirtual ) ; memberchk(final, Sp), \+ memberchk(virtual, Sp), W = final_nonvirtual ).
cpp_inst_base_lacks(base(_, B0), M) :- ( cpp_base_known(B0, B) -> \+ cpp_virtual_slot(B, M, _, _, []) ; atom(B0), catch(ccl_tag(B0, Ms), _, fail), is_list(Ms), \+ ( member(X, Ms), \+ X = member(_, _, _) ) ).   % a plain struct, no class until a base makes it one
cpp_inst_member_line(L, member(T, N, _), _, ML) :- !, cpp_member_line(L, N, T, ML).
cpp_inst_member_line(L, default_init(N, _), Ms, ML) :- memberchk(member(T, N, _), Ms), !, cpp_member_line(L, N, T, ML).
cpp_inst_member_line(L, M, _, ML) :- M =.. [F, L1|_], ( memberchk(F, [method, ctor, typedef]), integer(L1), L1 > 0 -> ML = L1 ; ML = L ).
%% ... a base's: B0 as the template writes it, B1 with the bindings put in, B the bindings, which leave a parameter's name where its type is no class
cpp_inst_base_fault(base(_, Q0), B, base(_, Q1), W) :- ( atom(Q0), Q1 == Q0 -> memberchk(Q0-T0, B), compound(T0) ; Q0 \=@= Q1, T0 = base([], [typedef(Q1)]) ), cpp_inst_made(T0, T, W0),
    ( nonvar(W0) -> W = W0 ; cpp_inst_no_base(T, W) ), !.
cpp_inst_base_fault(base(_, Q0), _, base(_, Q1), _) :- Q0 \=@= Q1, cpp_inst_held_fault(base([], [typedef(Q1)])).   % (thrown, 1.6.219)
%% a type of the instance made, or the word of what makes it none
%% ... one over the class that is being made is asked where that has its typedefs: `Args<Ctx> args;' in `Ctx' of an `Args' that reads `typename X::char_type' was `no type named 'char_type' in 'Ctx<int, char>''
cpp_inst_made(T0, _, _) :- cpp_inst_own_arg(T0), !, fail.
cpp_inst_made(T0, T, W) :- catch(cpp_type(T0, T), error(not_lowered(W0), P0), true), ( nonvar(W0) -> ( cpp_inst_fault_placed(error(not_lowered(W0), P0)) -> throw(error(not_lowered(W0), P0)) ;   % (an instance's own that the type names, at its own line, 1.6.276)
        W0 = no_type_in_class(_, _) -> W = W0 ; W0 = no_member_type(T1, _), compound(T1), cpp_inst_prior(T1, W) ) ; true ), !.
cpp_inst_own_arg(T) :- nb_current('$cpp_reg_open', Cs), Cs = [_|_], ck_sub_term(S, T), compound(S), ( S = tmpl(_, As), ck_sub_term(X, As) ; S = scoped(P, _), is_list(P), member(X, P) ), nonvar(X), cpp_inst_own_is(X, S, Cs), !.
%% ... the class by its name, by its template-id and, in a path, by its injected name (1.6.282): `int lt(typename Mup<K>::type a);' in Mup itself was `no type named 'type' in 'Mup<int>'' of a valid program, since 1.6.276 asks a function's
%% types by a path, and `typedef typename Tr<Box<T>>::pointer pointer;' in Box the same
cpp_inst_own_is(X, S, Cs) :- member(C, Cs), ( X == C -> true ; ( X = tmpl(N1, Bs), is_list(Bs) ; atom(X), S = scoped(_, _), N1 = X, Bs = [] ), catch('$cpp_inst'(C, inst(N, As)), _, fail), N == N1, cpp_inst_same_args(As, Bs) ), !.
cpp_inst_same_args(As, Bs) :- length(As, K), length(Bs, J), J =< K, \+ ( nth1(I, Bs, B), nth1(I, As, A), A \== B, \+ catch(cpp_same_type(A, B), _, fail), \+ catch(cpp_same_value(A, B), _, fail) ).
cpp_inst_prior(T, fault(['type \'', A, '\' cannot be used prior to \'::\' because it has no members'])) :- ir_type_aka(T, A).
cpp_inst_no_base(T, W) :- catch(cpp_inc_class(T, C), _, fail), !, ( C = undef(_) -> W = C ; C = fwd(X), ( cpp_spec_undefined(X) -> dr_class_spelled(X, A) ; A = X ), W = incomplete_base(A) ).
cpp_inst_no_base(T, final_base(X)) :- catch(cpp_class_of_type(T, X), _, fail), !, '$cpp_final'(X).
cpp_inst_no_base(T, fault([W])) :- catch(ccl_resolve_type(T, R), _, fail), ( ( ccl_is_arith(R) ; memberchk(R, [ptr(_, _), ref(_, _), rref(_, _), arr(_, _), fn(_, _, _), base(_, [void])]) ) -> W = 'base specifier must name a class' ; R = base(_, [union(_, _)]), W = 'unions cannot be base classes' ).
%% ... a member's, `mutable T a;' over a reference or a const type ([dcl.stc]/9) and the rest
cpp_inst_mutable(member(_, N, _), Ms0, member(T, _, _), W) :- memberchk(mutable(N), Ms0), ( ( T = ref(_, _) ; T = rref(_, _) ) -> W = fault(['\'mutable\' cannot be applied to references']) ; cpp_type_const(T), W = mutable_const ).
cpp_inst_member_fault(member(T0, N, Bits), Ms, W) :- atom(N), ( T0 = base(Q, _), is_list(Q), memberchk(static, Q) -> K = static ; K = field ),
    (   cpp_neg_bound_type(T0) -> W = neg_array(N)
    ;   cpp_inst_type_fault(T0, N, W0) -> W = W0
    ;   T0 = arr(X0, _), cpp_inst_expr_fault(X0, W0) -> W = W0
    ;   cpp_inst_scoped_fault(T0, W0) -> W = W0
    ;   \+ T0 = ptr(_, _), \+ T0 = ref(_, _), \+ T0 = rref(_, _), cpp_inst_made(T0, T, W0), ( nonvar(W0) -> W = W0 ; cpp_inst_no_field(K, T, N, Bits, W), \+ ( W = incomplete_field(X), cpp_inst_nests(Ms, X) ) )
    ;   K == field, cpp_inst_held_fault(T0) ), !.
cpp_inst_member_fault(method(_, _, R, _, Ps, _, _), _, W) :- ( cpp_inst_result_fault(R, W) -> true ; cpp_inst_params_fault(Ps, W) -> true ; cpp_inst_scoped_fault(R, W) -> true ; member(P, Ps), cpp_param_type_of(P, T), cpp_inst_scoped_fault(T, W) ), !.
cpp_inst_member_fault(ctor(_, _, Ps, _, _), _, W) :- cpp_inst_params_fault(Ps, W), !.
cpp_inst_member_fault(typedef(_, Vs), _, W) :- is_list(Vs), member(var(N, T, _), Vs), ( cpp_inst_type_fault(T, N, W) -> true ; cpp_inst_scoped_fault(T, W) ), !.
cpp_inst_member_fault(nested(base(_, [E])), _, W) :- compound(E), ( E = enum(_, Es) ; E = enum_class(_, Es) ), is_list(Es), member(enumerator(_, X), Es), cpp_inst_expr_fault(X, W), !.
cpp_inst_member_fault(default_init(N, X), Ms, W) :- memberchk(member(base(Q, _), N, _), Ms), is_list(Q), memberchk(static, Q), cpp_inst_expr_fault(X, W), !.
cpp_inst_member_fault(M, _, fault(['requested alignment is not a power of 2'])) :- ( M = align_as(E) ; M = member(T, _, _), cpp_inst_quals(T, Q), member(aligned(E), Q) ), catch(ccl_const_eval(E, V), _, fail), integer(V), ( V < 0 ; V /\ (V - 1) =\= 0 ), !.   % ([dcl.align]/2; 1.6.196): `template <int N> struct T { alignas(N) int a; };' over 5 and `struct alignas(N) T'; a function template's local is the lowering's (ir_align_inst/1)
cpp_inst_quals(base(Q, _), Q) :- !.
cpp_inst_quals(ptr(_, T), Q) :- !, cpp_inst_quals(T, Q).
cpp_inst_quals(arr(_, T), Q) :- cpp_inst_quals(T, Q).
%% ... and a member of another instance's type whose own body is refused: that instance's fault, `struct Out { Inc<U> in; }; Out<char> o;' over `typename T::type x;' in Inc, which
%% built (1.6.219), with the notes of both
cpp_inst_held_fault(T0) :- \+ cpp_inst_own_arg(T0), ( T0 = arr(_, T1) -> true ; T1 = T0 ), T1 = base(_, [typedef(X)]), ( atom(X) -> Nm = X ; cpp_template_id(X, _, _), catch(cpp_type(T1, base(_, [typedef(Nm)])), _, fail), atom(Nm) ), catch('$cpp_inst_fault'(Nm, E), _, fail),
    \+ catch(cpp_class_l(Nm, _), _, fail), '$cpp_iname'(N, A, Nm), E = error(not_lowered(W), _), !, ( nb_current('$cpp_ci', Cs), Cs = [c(_, _, L)|_] -> true ; Cs = [], L = 0 ),
    ( catch('$cpp_inst_fault_nt'(Nm, insts(Cs0, Nt, _)), _, fail) -> true ; Cs0 = [], Nt = none ), ( cpp_rc_pend_ci(Nm, Cs0, Cs1) -> true ; Cs1 = [c(N, A, L)|Cs] ), nb_setval('$cpp_inst_fault_fixed', E), nb_setval('$ir_fail_note', insts(Cs1, Nt, W)), throw(E).
%% ... a class that the instance itself defines, `struct Node { K k; }; Node ns[N];', which is registered after this is asked
cpp_inst_nests(Ms, X) :- member(M, Ms), cpp_nested_name(M, X0, B), X0 == X, is_list(B), !.   % (one with functions or default initializers too, `struct Cell { K k{}; }; Cell c[N];', which was `field has incomplete type 'Cell'')
%% ... a type that an argument's member names, `typename T::x *p;'
cpp_inst_scoped_fault(T, W) :- ck_sub_term(S, T), compound(S), S = typedef(scoped(P, X)), cpp_inst_made(base([], [S]), _, W), nonvar(W), \+ cpp_inst_member_tmpl(P, X), !.
cpp_inst_member_tmpl(P, X) :- atom(X), catch(cpp_scope_class(P, C), _, fail), ( cpp_member_alias_of(C, X, _, _, _) -> true ; cpp_member_class_tmpl(P, X, _) ).   % a template's name for a template template parameter is no type: `use<T1::Apply, I>' (1.6.214)
%% ... a type that no declarator makes, the innermost first
cpp_inst_type_fault(T, _, _) :- var(T), !, fail.
cpp_inst_type_fault(ptr(_, T), N, W) :- !, ( cpp_inst_type_fault(T, N, W) -> true ; ( T = ref(_, _) ; T = rref(_, _) ), cpp_inst_declared(N, ' declared as a pointer to a reference of type \'', T, W) ).
cpp_inst_type_fault(ref(_, T), N, W) :- !, cpp_inst_ref_fault(T, N, W).
cpp_inst_type_fault(rref(_, T), N, W) :- !, cpp_inst_ref_fault(T, N, W).
cpp_inst_type_fault(arr(_, T), N, W) :- ( cpp_inst_type_fault(T, N, W) -> true ; ( T = ref(_, _) ; T = rref(_, _) ) -> cpp_inst_declared(N, ' declared as array of references of type \'', T, W) ; T = fn(_, _, _) -> cpp_inst_declared(N, ' declared as array of functions of type \'', T, W)
    ; T = base(_, [void]), ir_type_aka(T, A), W = fault(['array has incomplete element type \'', A, '\'']) ), !.
cpp_inst_type_fault(fn(R, Ps, _), _, W) :- is_list(Ps), ( cpp_inst_result_fault(R, W) -> true ; cpp_inst_params_fault(Ps, W) ), !.
cpp_inst_ref_fault(T, N, W) :- ( cpp_inst_type_fault(T, N, W) -> true ; T = base(_, [void]), ir_type_aka(T, A), W = fault(['cannot form a reference to \'', A, '\'']) ).
cpp_inst_declared(N, K, T, fault(['\'', N, '\'', K, A, '\''])) :- atom(N), ir_type_aka(T, A).
cpp_inst_result_fault(R, fault(['function cannot return ', K, ' type \'', A, '\''])) :- ( R = arr(_, _) -> K = array ; R = fn(_, _, _), K = function ), ir_type_aka(R, A).
cpp_inst_params_fault(Ps, fault(['argument may not have \'', A, '\' type'])) :- is_list(Ps), member(P, Ps), compound(P), arg(1, P, T), T = base(_, [void]), \+ ( Ps = [_], T = base([], _), arg(2, P, anon), fail ), ir_type_aka(T, A), !.
%% ... an object of a type that none has
cpp_inst_no_field(K, T, _, _, W) :- T = base(_, [void]), !, ir_type_aka(T, A), ( K == static -> W = fault(['variable has incomplete type \'', A, '\'']) ; W = fault(['field has incomplete type \'', A, '\'']) ).
cpp_inst_no_field(field, T, _, _, fault(['data member instantiated with function type \'', A, '\''])) :- T = fn(_, _, _), !, ir_type_aka(T, A).
cpp_inst_no_field(field, T0, _, _, W) :- ( T0 = arr(_, T) -> true ; T = T0 ), catch(cpp_inc_class(T, C), _, fail), !, ( C = undef(_) -> W = C ; C = fwd(X), ( cpp_spec_undefined(X) -> W = spec_field(T, X) ; W = incomplete_field(X) ) ).
cpp_inst_no_field(field, T, _, _, abstract_field(C)) :- cpp_abstract_var(T, abstract_var(C)), !.
cpp_inst_no_field(field, T, N, Bits, fault(['bit-field \'', N, '\' has non-integral type \'', A, '\''])) :- \+ atom(Bits), catch(ccl_resolve_type(T, R), _, fail), ( ccl_is_float(R) ; R = ptr(_, _) ; R = ref(_, _) ; cpp_class_of_type(T, _) ; cpp_record_type(T) ), !, ir_type_aka(T, A).
%% ... and an expression that names a member of an argument which has none
cpp_inst_expr_fault(X, W) :- cpp_outside_req(S, X), compound(S), S = scoped(P, V), atom(V), is_list(P), ( P = [nonclass(T)] -> cpp_inst_prior(T, W) ; catch(cpp_scope_class(P, C), _, fail), cpp_scoped_none(C, V, Ws), W = fault(Ws) ), !.
cpp_outside_req(S, S).
cpp_outside_req(S, X) :- compound(X), X \= requires_expr(_, _), X =.. [_|As], member(A, As), cpp_outside_req(S, A).   % what a requirement names is false where it is not there (1.6.219): `static constexpr bool v = requires { typename T::type; };'
cpp_neg_bound_type(arr(B, E)) :- ( catch(ccl_const_eval(B, V), _, fail), integer(V), V < 0 -> true ; cpp_neg_bound_type(E) ).
%% A SIGNATURE NAMES A CLASS AND DOES NOT COMPLETE IT (0.136; [temp.inst]/2: a class template specialization is instantiated
%% where a complete type is needed, and a function's declaration needs none of its parameter and result types). The
%% instances are made where they are named here, so while an instance declares its member functions ('$cpp_sigdecl', the
%% template whose instance is declaring, `none' inside any other registration) a further instance of THE SAME template
%% waits ('$cpp_deferred', run at its first lookup by cpp_class/2): libc++'s `__val_expr<_ValExpr>' declares
%% `__val_expr<__slice_expr<_ValExpr>> operator[](slice) const' and three more such, and each instance declared the next
%% until the depth cap refused `instantiation_depth(121, '__slice_expr')' -- every `std::valarray'. Only an instance that
%% GROWS waits, its first argument holding the declaring one's first argument as a proper part: transform_view's
%% `__iterator<false>' names `__iterator<true>' in its converting constructor, and that one made to wait was read by a
%% road that never looks it up (`not lowered yet: auto('$end_391')', a range-for over `filter | transform | take'). Another
%% template's instance is made as before, since what a registration asks is not known here.
cpp_sig_waits(N, [A|_]) :- nb_current('$cpp_sigdecl', s(T, [C|_])), T == N, cpp_proper_part(C, A), !.
cpp_proper_part(X, T) :- cpp_part_args(T, As), member(A, As), ( A == X -> true ; cpp_proper_part(X, A) ), !.
cpp_part_args(T, As) :- atom(T), '$cpp_iname'(_, As, T), !.   % an instance named by its name: its arguments
cpp_part_args(T, As) :- compound(T), T =.. [_|As].
cpp_with_sigdecl(C, Goal) :- ( atom(C), '$cpp_inst'(C, inst(T0x, CA)) -> T = s(T0x, CA) ; T = none ), ( nb_current('$cpp_sigdecl', T0) -> true ; T0 = none ),
    nb_setval('$cpp_sigdecl', T),
    ( catch(Goal, E, ( nb_setval('$cpp_sigdecl', T0), throw(E) )) -> nb_setval('$cpp_sigdecl', T0) ; nb_setval('$cpp_sigdecl', T0), fail ).
cpp_base_in_progress(_) :- nb_current('$cpp_deep_stop', yes), cpp_deep_throw.
cpp_base_in_progress(Bases) :- member(B, Bases), cpp_base_name_of(B, X),
    (   atom(X), '$cpp_inst'(X, _), \+ '$cpp_cls'(X, _), \+ cpp_deferred_made(X)
    ;   cpp_template_id(X, TN, TArgs), catch(cpp_targ_values(TArgs, As), _, fail), '$cpp_iname'(TN, A, Name0), A == As, '$cpp_inst'(Name0, _), \+ '$cpp_cls'(Name0, _), \+ cpp_deferred_made(Name0) ), !.
%% ... but one that waited itself, whose own bases are there now, is made here (1.6.265): <ios> names `basic_ostream<char> *' while std::ios is registered, so the class waited, and after a
%% `void g(std::istream &);' a `std::stringstream s;' was `base_not_registered', its base std::iostream waiting for std::ostream that nothing asked
cpp_deferred_made(N) :- '$cpp_deferred'(N, _, _, _), cpp_run_deferred(N), '$cpp_cls'(N, _), !.
%% AN INSTANCE WITH A MEMBER OF A CLASS THAT IS DEFINED FURTHER DOWN HAS ITS IMPLICIT MEMBERS ONCE THE CLASS IS THERE (1.6.267; [temp.inst]/2, [class.dtor]/4, [class.default.ctor]/4): `class Tok; struct Pr {
%% std::list<std::pair<int, Tok>> st; ... };' before Tok's definition names std::pair<int, Tok>, which C++ makes where a complete type is needed; made here at once, it had no destructor, since Tok had none
%% yet, and `std::pair<int, Tok> d = st.front();' after it was `undeclared('pair.int.Tok.dtor.0')'. And so an instance with a member of such an instance
cpp_note_early(L, N) :- forall(cpp_early_inst(N, C), assertz('$cpp_early'(C, N, L))).
cpp_early_inst(N) :- cpp_early_inst(N, _), !.
cpp_early_inst(N, C) :- '$cpp_fwd_def'(_), !, cpp_class_l(N, cls(_, Data, _, _, _)), member(member(T, _, _), Data), cpp_early_class(T, C).
cpp_early_class(arr(_, T), C) :- !, cpp_early_class(T, C).
cpp_early_class(base(_, [typedef(C)]), C) :- atom(C), ( '$cpp_fwd_def'(C), \+ '$cpp_cls'(C, _) -> true ; '$cpp_early'(_, C, _) -> true ).
%% ... AND AN INSTANCE OF THE PROGRAM'S TEMPLATE THAT A SIGNATURE, A POINTER OR A REFERENCE NAMES over such a class is registered where a class is first asked of it
%% (1.6.267; [temp.inst]/2): `class Ch; struct Str { Vec<Ch> split(int) const; };' before Ch's definition, over `typedef typename T::SCT ES;' in Vec, was `no type named 'SCT' in 'Ch''
cpp_args_wait(N, As) :- '$cpp_fwd_def'(_), !, member(base(_, [typedef(X)]), As), atom(X), ( '$cpp_fwd_def'(X), \+ '$cpp_cls'(X, _) -> true ; '$cpp_deferred'(X, _, _, _) ), cpp_lib_origin(N, no), !.
cpp_faults_wait(N, Name, As, Item, B) :- cpp_args_wait(N, As), assertz('$cpp_late_faults'(Name, Item, B)).   % its faults are asked as it is registered
cpp_early_done(C) :- forall(retract('$cpp_early'(C, N, L)), ( cpp_early_members(L, N), cpp_early_done(N) )).
cpp_early_members(L, C) :- \+ cpp_early_inst(C), cpp_class_l(C, cls(Base, _, _, Defaults, _)), !,
    ( cpp_implicit_ctor_needed(C), cpp_in_class(C, cpp_inst_dctor(L, C, Base, Defaults, Fs1)) -> cpp_mangle(C, C, [], ICName), cpp_instance_note(ICName, C), assertz('$cpp_implicit_ctor'(ICName)) ; Fs1 = [] ),
    ( cpp_implicit_dtor_needed(C), cpp_in_class(C, cpp_implicit_dtor(L, C, Fs2)) -> cpp_nx_note_dtor(C, Fs2) ; Fs2 = [] ), append(Fs1, Fs2, Fs), cpp_add_instance_items(Fs).
cpp_early_members(_, _).   % (another of its members' classes is still to come)
cpp_run_deferred(C) :- retract('$cpp_deferred'(C, N, FullArgs, Item1)), !,
    (   cpp_instance_class(Item1, _, _, Bases, _), cpp_base_in_progress(Bases) -> assertz('$cpp_deferred'(C, N, FullArgs, Item1)), fail
    ;   '$cpp_late_faults'(C, Item0, B), cpp_args_wait(N, FullArgs) -> ( catch(( cpp_instance_faults(N, Item0, B, Item1), \+ \+ cpp_instance_body_(N, C, FullArgs, Item1) ), error(not_lowered(_), _), fail) -> true ; assertz('$cpp_deferred'(C, N, FullArgs, Item1)), fail )   % asked before its argument's class is there: a layout that needs it not, or it waits on
    ;   cpp_trace(deferred_run(C)), ( retract('$cpp_late_faults'(C, Item0, B)) -> cpp_instance_faults(N, Item0, B, Item1) ; true ), \+ \+ cpp_instance_body_(N, C, FullArgs, Item1) ).
cpp_holds_self(Name, Ms) :- is_list(Ms), ( catch('$cpp_inst'(Name, inst(N, Fs)), _, fail) -> true ; N = none, Fs = [] ), member(member(T, _, _), Ms), ck_sub_term(X, T), nonvar(X), X = tmpl(_, As), ( cpp_term_mentions(As, Name) -> true ; ck_sub_term(Y, As), nonvar(Y), Y = tmpl(N0, Bs), N0 == N, is_list(Bs), append(Bs1, _, Fs), Bs1 == Bs ), !.
cpp_instance_body_(N, Name, FullArgs, Item1) :- cpp_registering(Name, cpp_instance_body__(N, Name, FullArgs, Item1)).   % a friend that waits for the class waits for the whole instance (1.6.214)
cpp_instance_body__(N, Name, FullArgs, Item1) :-
    ( cpp_instance_class(Item1, L, K, Bases, Ms0) -> true ; cpp_refuse(0, instance_without_body(N)) ), cpp_lib_origin(N, Lib),
    ( K == union -> ( '$cpp_union'(Name) -> true ; assertz('$cpp_union'(Name)) ) ; true ),                          % A UNION TEMPLATE'S INSTANCE is a union class: its members share storage (0.121)
    cpp_promote_plain_bases(Bases),                                                       % a plain struct bound to a base-clause parameter is a class from here (below)
    ( Lib == no -> ( nb_current('$cpp_ci', Cs), Cs = [_|_], \+ '$cpp_ci_of'(Name, _) -> assertz('$cpp_ci_of'(Name, Cs)) ; true ), cpp_member_specs_check(L, Name, Bases, Ms0) ; true ),   % the program's template's instance: its members' specifiers over its bases, as a class's (1.6.98)
    ( cpp_nonabi_bases(Bases) -> nb_setval('$cpp_nonabi', yes) ; nb_setval('$cpp_nonabi', no) ),   % the layout is not the ABI's (below): no member of it is the shipped library's
    cpp_member_defs(N, Name, FullArgs, Ms0, Ms),                                          % the members DEFINED out of the class: their bodies, substituted with this instance's arguments
    nb_setval('$cpp_nonabi', no),
    ( Lib == no, \+ catch(ccl_tag(Name, _), _, fail), cpp_holds_self(Name, Ms) -> ccl_note_tag(Name, none) ; true ),   % A CLASS THAT HOLDS A CONTAINER OF ITSELF IS A CLASS WHILE IT IS MADE (1.6.294; [class.mem.general]/6, [temp.inst]/2): `template <class T> struct Node { T val; std::vector<Node> kids; };' was `not lowered yet: typedef('Node.int-')', the vector being made over a name that no table held, where a struct that is no template's has its tag from the read
    ( Lib == yes -> cpp_lazy_instance(yes, Name) ; cpp_lazy_instance(prog, Name) ),       % a LIBRARY template's instance is lazy, as a library class already is: its members come as they are used -- and the PROGRAM's (0.127), its members checked
    ( Lib \== yes, member(A, FullArgs), cpp_incomplete_arg(A) -> cpp_trace(crtp_lazy(Name)) ; true ),   % ... and so is one over a class STILL BEING REGISTERED (the CRTP, 0.110): its members name the derived class's, which exist once it is complete -- C++ instantiates a member function where it is used ([temp.inst]/4)
    (   cpp_as_lib(Lib, ( cpp_isolated(( cpp_register_class(K, L, Name, Bases, Ms),
                                        ( cpp_item(declare(L, base([], [class(K, Name, Bases, Ms)])), Items) -> true ; cpp_refuse(L, instance_not_emitted(Name)) ) )),
                          cpp_add_instance_items(Items), cpp_isolated(cpp_rc_member_asserts(Name, Ms)) ))   % its static assertions once it is complete (0.221)
    ->  cpp_note_early(L, Name) ; cpp_refuse(0, instance_not_emitted(Name)) ).
%% ---- A CLASS TEMPLATE'S MEMBER DEFINED OUT OF ITS CLASS ---------------------------------------------
%% `template <class _Tp, class _Allocator> void __vector_layout<_Tp, _Allocator>::__set_bound_using_pointer(
%%  pointer __p) noexcept { ... }' is how libc++ writes half of a container's members: the class's own member
%% is a DECLARATION. Such an item was dropped at registration, so an instance took its body from nowhere --
%% a bodyless function, a `declare' in the IR, and the linker saying the symbol is undefined. Every one of them
%% is kept by its CLASS's name ('$cpp_mdef'(Class, MemberKey, TParams, Pattern, Member)), and an instance takes
%% the definition whose pattern matches its arguments and whose parameters key alike -- a MEMBER TEMPLATE among
%% them (`template <class _Tp> template <class... _Args> ... vector<_Tp>::emplace_back(_Args &&...)'), whose own
%% parameters shadow the class's and wait for the call.
cpp_mdef_item(function(L, Sto, Ret, scoped(Path, M), Ps, V, Body), C, Pat, method(L, Qs, Ret, M, Ps, V, Body)) :-
    Body \== none, \+ cpp_mdef_nested_path(Path), cpp_mdef_class(Path, C, Pat), cpp_mdef_name(M), cpp_sto_quals(Sto, Qs).   % a nested class's member is below (1.6.102)
cpp_mdef_item(template(L, TPs, I), C, Pat, template(L, TPs, M)) :- cpp_mdef_item(I, C, Pat, M).
%% A STATIC DATA MEMBER OF A CLASS TEMPLATE DEFINED OUT OF ITS CLASS (0.117): `template <class _V, ..., _D _BlockSize> const _D
%% __deque_iterator<_V, ..., _BlockSize>::__block_size = _BlockSize;' while the class declares `static const difference_type
%% __block_size;' -- kept by the class's name, and the instance takes the initializer as the member's own default (cpp_static_defs), so it
%% folds as one written in the class does. Unmerged, `deque<int>::begin()' read an undefined symbol.
cpp_mdef_item(declaration(_, _, _, [var(scoped(Path, N), T, Init)]), C, Pat, static_def(N, Init)) :-
    atom(N), Init \== none, \+ T = fn(_, _, _), cpp_mdef_class(Path, C, Pat), Pat \== none.
%% ... AND THE MEMBERS OF A NESTED CLASS DEFINED OUT OF ITS ENCLOSING CLASS TEMPLATE, `template <...> basic_ostream<
%% _CharT, _Traits>::sentry::sentry(basic_ostream &)': kept by the enclosing class's name under the key
%% nested_member(sentry, ...), bound by its template-id's pattern as any member's is, and merged into the nested
%% class's own members when the instance's are (cpp_nested_defs) -- so the nested class registers with its bodies.
%% ... AT ANY DEPTH, A STATIC DATA MEMBER AMONG THEM (1.6.214; [class.nest]/2): `template <class T> A<T>::B::C::C() : y(2) {}' and `int A<T>::B::s = 7;' reached no
%% instance, an undefined symbol at the link, or a zero with no word
cpp_mdef_item(function(L, Sto, Ret, scoped(Path, M), Ps, V, Body), C, Pat, W) :-
    Body \== none, cpp_mdef_deep(Path, C, Pat, Ns), cpp_mdef_name(M), cpp_sto_quals(Sto, Qs), cpp_nest_wrap(Ns, method(L, Qs, Ret, M, Ps, V, Body), W), !.
cpp_mdef_item(ctor_def(L, scoped(Path, N), Qs0, Ps, Inits, Body), C, Pat, W) :- atom(N), Body \== none, cpp_mdef_deep(Path, C, Pat, Ns), !, cpp_take_pattern(Qs0, _, Qs), append(Ns, [N], Ns1), cpp_nest_wrap(Ns1, ctor(L, Qs, Ps, Inits, Body), W).
cpp_mdef_item(dtor_def(L, scoped(Path, N), Qs0, Body), C, Pat, W) :- atom(N), Body \== none, cpp_mdef_deep(Path, C, Pat, Ns), !, cpp_take_pattern(Qs0, _, Qs), append(Ns, [N], Ns1), cpp_nest_wrap(Ns1, dtor(L, Qs, Body), W).
cpp_mdef_item(declaration(_, _, _, [var(scoped(Path, N), T, Init)]), C, Pat, W) :- atom(N), \+ T = fn(_, _, _), nb_getval('$cpp_in_lib', no), cpp_mdef_deep(Path, C, Pat, Ns), !, cpp_nest_wrap(Ns, static_def(N, Init), W).
cpp_mdef_item(ctor_def(L, scoped(Path, N), Qs0, Ps, Inits, Body), C, Pat, ctor(L, Qs, Ps, Inits, Body)) :- atom(N), Body \== none, memberchk(pattern(_), Qs0), cpp_mdef_nested_of(Path, N, C), !, cpp_take_pattern(Qs0, Pat, Qs).   % (1.6.214)
cpp_mdef_item(dtor_def(L, scoped(Path, N), Qs0, Body), C, Pat, dtor(L, Qs, Body)) :- atom(N), Body \== none, memberchk(pattern(_), Qs0), cpp_mdef_nested_of(Path, N, C), !, cpp_take_pattern(Qs0, Pat, Qs).
cpp_mdef_item(ctor_def(L, scoped(Path, N), Qs0, Ps, Inits, Body), C, Pat, in_nested(N, ctor(L, Qs, Ps, Inits, Body))) :- atom(N), Body \== none, \+ cpp_mdef_nested_path(Path), cpp_mdef_class(Path, C, Pat), cpp_take_pattern(Qs0, _, Qs).
cpp_mdef_item(dtor_def(L, scoped(Path, N), Qs0, Body), C, Pat, in_nested(N, dtor(L, Qs, Body))) :- atom(N), Body \== none, \+ cpp_mdef_nested_path(Path), cpp_mdef_class(Path, C, Pat), cpp_take_pattern(Qs0, _, Qs).
cpp_mdef_item(ctor_def(L, C, Qs0, Ps, Inits, Body), C, Pat, ctor(L, Qs, Ps, Inits, Body)) :- atom(C), Body \== none, cpp_take_pattern(Qs0, Pat, Qs).
cpp_mdef_item(dtor_def(L, C, Qs0, Body), C, Pat, dtor(L, Qs, Body)) :- atom(C), Body \== none, cpp_take_pattern(Qs0, Pat, Qs).
%% ... AND A NESTED CLASS DEFINED OUT OF ITS CLASS TEMPLATE: `template <class _CharT, class _Traits> class
%% basic_ostream<_CharT, _Traits>::sentry { ... }', the class declaring only `class sentry;' -- kept by the class's
%% name like a member's body, and merged into the instance's forward declaration (cpp_member_def), which the
%% nested-class machinery then registers as any nested class. Unindexed, the body never reached the instance, and
%% every `sentry __s(*this)' in the stream's members was initialized as a plain value.
cpp_mdef_item(declare(L, base(Q, [class(K, scoped(Path, Nested), Bases, Ms)])), C, Pat, nested(base(Q, [class(K, Nested, Bases, Ms)]))) :-
    atom(Nested), Ms \== none, cpp_mdef_class(Path, C, Pat), ( atom(L) -> true ; true ).
%% the reader keeps `const' after an out-of-class definition's parameters as `const(Sto)' in the storage slot
%% (0.79): the member it defines is the const overload, and its this is `const C *'
cpp_sto_quals(Sto, Qs) :- cpp_sto_quals(Sto, Qs0, S0), ( S0 == none -> Qs = Qs0 ; Qs = [S0|Qs0] ).
cpp_sto_quals(const(S), [const|Qs], S0) :- !, cpp_sto_quals(S, Qs, S0).
cpp_sto_quals(refq(K, S), [refq(K)|Qs], S0) :- !, cpp_sto_quals(S, Qs, S0).   % ITS REF-QUALIFIER (1.6.146): the member it defines is the `&' or the `&&' overload, `A.lv.0.r' (cpp_mangle_q/5)
cpp_sto_quals(vol(S), [volatile|Qs], S0) :- !, cpp_sto_quals(S, Qs, S0).   % ITS VOLATILE (1.6.152): the member it defines is the volatile overload, `A.cv.0.c.v'
cpp_sto_quals(hidden(S), [hidden|Qs], S0) :- !, cpp_sto_quals(S, Qs, S0).   % `__visibility__("hidden")' on the definition (0.112): never the shipped library's
cpp_sto_quals(mreq(R, S), [requires(R)|Qs], S0) :- !, cpp_sto_quals(S, Qs, S0).   % its trailing requires-clause (0.205), the reader's mreq(R, Sto): the declaration it defines has the same (cpp_mdef_match/9)
cpp_sto_quals(S, [], S).
%% the class's template-id of an out-of-class constructor or destructor travels as the qualifier pattern(Args) (the reader, 0.117)
cpp_take_pattern(Qs0, Pat, Qs) :- ( memberchk(pattern(P), Qs0) -> Pat = P, ccl_delete_one(Qs0, pattern(P), Qs) ; Pat = none, Qs = Qs0 ).
%% A MEMBER CLASS TEMPLATE'S MEMBER DEFINED OUT OF IT ([temp.mem.class]/1; 1.6.214): `template <class T> int Out::In<T>::g() { ... }' of a plain
%% class is kept by the member template's own name, `Out.In' (cpp_mdef_class/3, cpp_mdef_nested_of/3), and `template <class A> template
%% <class T> int Tq<A>::In<T>::g() { ... }' of a class template with both lists of parameters, '$cpp_mdefn'(Holder, Name, HolderParams, HolderPattern,
%% Params, Pattern, Member), which each instance of the holder takes under its own member template's name (cpp_nested_mdefs/3). Each
%% was kept by the bare `In', which no instance has, an undefined symbol at the link
cpp_mdef_class(Path, C, Pat) :- append(Front, [tmpl(N, Pat)], Path), Front = [_|_], atom(N), cpp_mdef_nested_of(Front, N, C), !.
cpp_mdef_class(Path, C, Pat) :- ccl_last(Path, S), ( S = tmpl(C, Pat) -> true ; atom(S), C = S, Pat = none ).
%% A PATH THAT NAMES A NESTED CLASS OF A CLASS TEMPLATE'S, `A<T>::B' (1.6.102): a member defined out of its class there is the nested
%% class's (in_nested, above); the first clause took `B' for the class, with no pattern, and `template <class T> T A<T>::B::f() const'
%% reached no instance -- a link that named `A<int>::B::f'
cpp_mdef_nested_path(Path) :- cpp_mdef_deep(Path, _, _, _).
cpp_mdef_deep(Path, C, Pat, [N|Ns]) :- append(Fr, [tmpl(C0, Pat), N|Ns], Path), \+ ( member(X, [N|Ns]), \+ atom(X) ), !, ( Fr = [_|_], atom(C0), cpp_mdef_nested_of(Fr, C0, C1) -> C = C1 ; C = C0 ).   % (of a member class template's, by that template's own name, 1.6.290: `template <class T> int path::In<T>::D::q()' was an undefined symbol)
cpp_nest_wrap([], M, M).
cpp_nest_wrap([N|Ns], M0, in_nested(N, M)) :- cpp_nest_wrap(Ns, M0, M).
cpp_mdef_nested_of(Front, N, C) :- nb_getval('$cpp_in_lib', no), \+ ( member(S, Front), \+ atom(S) ), catch(cpp_scope_class(Front, E), _, fail), '$cpp_nested_tmpl'(E, N, C), !.
cpp_mdefn_item(template(_, TPs, I), H, N, HPat, TPs, Pat, M) :- TPs = [_|_],
    (   I = ctor_def(L, scoped(Fr, N), Qs0, Ps, Is, B), Pth = none, cpp_take_pattern(Qs0, Pat, Qs), M = ctor(L, Qs, Ps, Is, B)
    ;   I = dtor_def(L, scoped(Fr, N), Qs0, B), Pth = none, cpp_take_pattern(Qs0, Pat, Qs), M = dtor(L, Qs, B)
    ;   ( I = function(L, _, _, scoped(Pth, _), _, _, _) ; I = declaration(L, _, _, [var(scoped(Pth, _), _, _)]) ), append(Fr, [tmpl(N, Pat)|Ds1], Pth), \+ ( member(X1, Ds1), \+ atom(X1) ), ( cpp_mdef_item(I, _, _, M) -> true ; cpp_static_noinit_item(I, _, _, M) )   % (or of a class nested in it, 1.6.290)
    ;   I = template(L, TPs3, I3), I3 = function(_, _, _, scoped(Pth, _), _, _, _), append(Fr, [tmpl(N, Pat)], Pth), cpp_mdef_item(I3, _, _, M3), M = template(L, TPs3, M3) ),   % (a function template of the member class template, 1.6.282)
    atom(N), Pat = [_|_], ccl_last(Fr, tmpl(H0, HPat)), ( append(Fr0, [_], Fr), Fr0 \== [], atom(H0), cpp_mdef_nested_of(Fr0, H0, H1) -> H = H1 ; H = H0 ), !.   % (a holder that is a member template itself, by its class's name, 1.6.282)
cpp_nested_mdefs(C, N, MN) :- atom(N), '$cpp_iname'(H, HArgs, C), !,
    findall(d(TPs, Pat, M1), ( '$cpp_mdefn'(H, N, HTPs, HPat, TPs, Pat, M), cpp_mdef_bind(HPat, HArgs, HTPs, B), cpp_subst(M, B, M1) ), Ds), forall(member(d(TPs, Pat, M1), Ds), cpp_nested_mdef(M1, C, N, MN, TPs, Pat)).
cpp_nested_mdefs(_, _, _).
cpp_nested_mdef(spec(L, K, Bs, Ms), C, N, MN, TPs, Pat) :- !, ( Pat == none -> retractall('$cpp_tmpl'(MN, _, _)), retractall('$cpp_tmplh'(MN, _, _, _)), cpp_template_put(MN, TPs, declare(L, base([], [class(K, MN, Bs, Ms)]))) ; cpp_nested_template_put(C, L, TPs, K, tmpl(N, Pat), Bs, Ms) ).
cpp_nested_mdef(deep(N3, TPs3, P3, M), _, _, MN, TPs, Pat) :- !, assertz('$cpp_mdefn'(MN, N3, TPs, Pat, TPs3, P3, M)).
cpp_nested_mdef(mfspec(F, As, M), _, _, MN, _, Pat) :- !, assertz('$cpp_mfspec'(MN, F, Pat, As, M)).
cpp_nested_mdef(M, _, _, MN, TPs, Pat) :- cpp_mdef_put(MN, TPs, Pat, M).
%% A MEMBER THREE TEMPLATES DEEP ([temp.mem]/1, [temp.expl.spec]/16; 1.6.285): `template <> template <> template <> struct O<int>::M<int>::I<int> { ... };', a partial specialization of I there, its members defined out of
%% it, and a member function template's specialization. Its first two lists name the outer instance's member template, which holds the rest for its own instances (cpp_nested_mdef/6); each was passed over with
%% no word, or was the link's undefined symbol
cpp_deep_item(TPs, template(_, TPs2, I0), H, N, HPat, TPs2, Pat, D) :-
    (   I0 = template(_, TPs3, I), cpp_deep_class(I, Pth, X, S), cpp_deep_two(Pth, H, HPat, N, Pat) -> ( X = tmpl(N3, P3) -> true ; X = N3, P3 = none ), atom(N3), D = deep(N3, TPs3, P3, S)
    ;   I0 = template(_, TPs3, I1), ( I1 = template(L4, TPs4, I) -> true ; I = I1, L4 = none ), cpp_deep_path(I, Pth0), append(Pth, [tmpl(N3, P3)], Pth0), cpp_deep_two(Pth, H, HPat, N, Pat) -> cpp_deep_member(I, M0), ( L4 == none -> M = M0 ; M = template(L4, TPs4, M0) ), D = deep(N3, TPs3, P3, M)
    ;   I0 = template(L3, TPs3, I), I \= template(_, _, _), cpp_deep_path(I, Pth), cpp_deep_two(Pth, H, HPat, N, Pat), ( TPs3 == [] -> cpp_mfspec_scoped(I, _, F, As, MI), As \== none, D = mfspec(F, As, MI) ; TPs == [], cpp_deep_member(I, M), D = template(L3, TPs3, M) ) -> true
    ;   TPs == [], TPs2 == [], cpp_deep_path(I0, Pth), cpp_deep_two(Pth, H, HPat, N, Pat), cpp_deep_member(I0, D) ), !.
cpp_deep_class(declare(L, base(_, [S])), Pth, X, spec(L, K, Bs, Ms)) :- ( S = class(K, scoped(Pth, X), Bs, Ms) ; S = struct(scoped(Pth, X), Ms), K = struct, Bs = [] ), Ms \== none, !.
cpp_deep_two(Pth, H, HPat, N, Pat) :- append(Fr0, [tmpl(H0, HPat), tmpl(N, Pat)], Pth), atom(H0), atom(N), !, ( Fr0 \== [], cpp_mdef_nested_of(Fr0, H0, H1) -> H = H1 ; H = H0 ).
cpp_deep_path(function(_, _, _, scoped(Pth, _), _, _, _), Pth).
cpp_deep_path(declaration(_, _, _, [var(scoped(Pth, _), _, _)]), Pth).
cpp_deep_path(ctor_def(_, scoped(Fr, N), Qs, _, _, _), Pth) :- memberchk(pattern(P), Qs), append(Fr, [tmpl(N, P)], Pth).
cpp_deep_path(dtor_def(_, scoped(Fr, N), Qs, _), Pth) :- memberchk(pattern(P), Qs), append(Fr, [tmpl(N, P)], Pth).
cpp_deep_fulls(template(_, TPs, I), J) :- !, TPs == [], cpp_deep_fulls(I, J).
cpp_deep_fulls(I, I).
cpp_deep_member(ctor_def(L, _, Qs0, Ps, Is, B), ctor(L, Qs, Ps, Is, B)) :- !, cpp_take_pattern(Qs0, _, Qs).
cpp_deep_member(dtor_def(L, _, Qs0, B), dtor(L, Qs, B)) :- !, cpp_take_pattern(Qs0, _, Qs).
cpp_deep_member(I, M) :- ( cpp_mdef_item(I, _, _, M) -> true ; cpp_static_noinit_item(I, _, _, M) ), !.
cpp_mdef_name(M) :- ( atom(M) -> true ; M = operator(_) ).
%% a member of a full specialization defined out of its class: the class's template, its arguments and the member (1.6.214)
cpp_spec_member(I, C, Pat, Member) :- functor(I, F, _), memberchk(F, [function, ctor_def, dtor_def, declaration]), ( cpp_mdef_item(I, C, Pat0, Member) ; cpp_static_noinit_item(I, C, Pat0, Member) ), Pat0 = [_|_], !, cpp_spec_member_pat(C, Pat0, Pat).
%% ... a head whose parameters the class's arguments name not is the member's own (1.6.288; [temp.expl.spec]/5): `template <> struct Q<char> { template <class U> int h(U); };' and
%% `template <class U> int Q<char>::h(U) { ... }', which was `unknown type name 'U''
cpp_mdef_full(Pat, TPs, Member) :- Pat = [_|_], \+ Member = static_def(_, _), cpp_tmpl_params(TPs, Ps), Ps \== [], \+ cpp_tmpl_mentions(Pat, Ps).
cpp_mdef_put(C, TPs, Pat, Member) :- cpp_member_shape(Member, K, _, _), assertz('$cpp_mdef'(C, K, TPs, Pat, Member)).
%% a member's key, its parameters and its body, the member template's own wrapper looked through
%% A MEMBER TEMPLATE DEFINED OUT OF CLASS MAY NAME ITS OWN PARAMETERS DIFFERENTLY from the declaration ([temp.mem]: the
%% names are the template's own; 0.99): libc++ 18 declares `template <class _Iterator> void __construct_at_end_with_size(
%% _Iterator, size_type)' and defines it over `_ForwardIterator', so the keys never met, the instance stayed a declaration
%% and the link named it -- the definition's parameters are renamed to the declaration's, position for position
cpp_align_tparams(template(_, TPsA, _), template(L, TPsB, M), template(L, TPsA1, M1)) :- length(TPsA, N), length(TPsB, N), cpp_tparam_renames(TPsB, TPsA, B), B \== [], !, cpp_subst(M, B, M1), cpp_rename_tparams(TPsB, TPsA, TPsA1).
cpp_align_tparams(_, Item, Item).
cpp_tparam_renames([], [], []).
cpp_tparam_renames([tparam(K, PB, _)|Bs], [tparam(K, PA, _)|As], Rs) :- atom(PB), atom(PA), PB \== PA, PA \== anon, !,   % an UNNAMED declaration parameter takes the definition's name (0.113): `template <bool> class It;' defined `template <bool Const> class C<F>::It', whose `!Const' was renamed to nobody's `anon'
    ( K == type -> R = PB-base([], [typedef(PA)]) ; R = PB-id(PA) ), Rs = [R|Rs1], cpp_tparam_renames(Bs, As, Rs1).
cpp_tparam_renames([_|Bs], [_|As], Rs) :- cpp_tparam_renames(Bs, As, Rs).
cpp_rename_tparams([], [], []).
cpp_rename_tparams([tparam(K, PB, D)|Bs], [tparam(_, PA, _)|As], [tparam(K, PA1, D)|Rs]) :- ( atom(PB), atom(PA), PA \== anon -> PA1 = PA ; PA1 = PB ), cpp_rename_tparams(Bs, As, Rs).
cpp_rename_tparams([X|Bs], [_|As], [X|Rs]) :- cpp_rename_tparams(Bs, As, Rs).
cpp_member_shape(template(_, _, M), K, Ps, B) :- !, cpp_member_shape(M, K, Ps, B).
cpp_member_shape(method(_, _, _, M, Ps, _, B), M, Ps, B).
cpp_member_shape(ctor(_, _, Ps, _, B), '$ctor', Ps, B).
cpp_member_shape(dtor(_, _, B), '$dtor', [], B).
cpp_member_shape(static_def(N, I), static_def(N), [], I).
cpp_member_shape(in_nested(N, M), nested_member(N, K), Ps, B) :- !, cpp_member_shape(M, K, Ps, B).   % a nested class's member defined out of the enclosing class
cpp_member_shape(nested(base(_, [class(_, N, _, Ms)])), nested(N), [], Ms).       % a nested class, defined ...
cpp_member_shape(nested(base(_, [class(N, none)])), nested(N), [], none).         % ... or only declared inside its holder
cpp_member_shape(nested(base(_, [struct(N, Ms)])), nested(N), [], Ms).
cpp_member_defs(N, _, _, Ms, Ms) :- \+ '$cpp_mdef'(N, _, _, _, _), !.
cpp_member_defs(N, Name, Args, Ms0, Ms) :- cpp_mdef_types(Ms0, [], Map), nb_setval('$cpp_mdef_types', Map), findall(M, ( member(M0, Ms0), cpp_member_def(N, Name, Args, M0, M) ), Ms1),
    cpp_static_defs(N, Name, Args, Ms1, Ms).
%% A SPECIALIZATION'S MEMBERS ARE ITS OWN (1.6.288; [temp.expl.spec]/5, [temp.spec.partial.member]/1): the definitions of the primary's members are none of theirs. `template <> class promise<void> { promise(); };',
%% whose constructor the shipped library defines, took `template <class R> promise<R>::promise() : s(new __assoc_state<R>)': an assoc_state<void>, refused or a load of a void
cpp_of_spec_note(Name, SB) :- ( SB == [] -> K = full ; K = partial ), ( '$cpp_of_spec'(Name, _) -> true ; assertz('$cpp_of_spec'(Name, K)) ).
cpp_mdef_of(Name, TPs, Pat) :- ( '$cpp_of_spec'(Name, K) -> ( TPs == [] -> true ; K == partial, cpp_special_pattern(Pat) ) ; true ).
%% the initializers of the class's STATIC members defined out of it, as defaults of the members (the reader writes default_init(N, E) for one written in the class)
cpp_static_defs(N, Name, Args, Ms0, Ms) :- cpp_static_spec_over(N, Args, Ms0, Ms1),
    findall(K-default_init(SN, Init), ( '$cpp_mdef'(N, static_def(SN), TPs, Pat, Item), cpp_mdef_of(Name, TPs, Pat), ( TPs == [] -> K = 0 ; K = 1 ), \+ cpp_mdecl_static(N, SN, Args, TPs), cpp_static_def_init(Item, SN, Init0), Init0 \== none,
                                       member(member(MT, SN, _), Ms1), cpp_static_type(MT, _), \+ memberchk(default_init(SN, _), Ms1),
                                       cpp_mdef_bind(Pat, Args, TPs, B), cpp_subst(Init0, [N-base([], [typedef(Name)])|B], Init2), cpp_own_sizeofs(N, Ms1, Init2, Init) ), Ds0), cpp_static_spec_first(Ds0, Ds),
    findall(SN, ( '$cpp_mdef'(N, static_def(SN), TPs, Pat, Item), cpp_mdef_of(Name, TPs, Pat), cpp_static_def_init(Item, SN, none), \+ cpp_mdecl_static(N, SN, Args, TPs), cpp_mdef_bind(Pat, Args, TPs, _) ), Bare),
    cpp_static_noinit_defs(Bare, Ms1, Ms2), append(Ms2, Ds, Ms3),
    findall(dmi_line(SN, DL), ( member(default_init(SN, _), Ds), catch('$cpp_sdef_line'(N, SN, DL), _, fail) ), DLs), forall(member(dmi_line(SN, _), DLs), assertz('$cpp_sdef_out'(Name, SN))), append(Ms3, DLs, Ms).   % the program's definition's line, for its words (1.6.196, cpp_static_inst_note/4)
%% ... its sizes of the class's data members, by the instance's own (1.6.288; [expr.prim.id.general]/4): `template <class T> int Q<T *>::z = sizeof(v);' after another specialization of Q was `use of
%% undeclared identifier 'this'' (the reader has the members of the class that it read last alone)
cpp_own_sizeofs(N, Ms, E, E1) :- cpp_lib_origin(N, no), ck_sub_term(X, E), nonvar(X), X = sizeof(_), findall(M-T, ( member(member(T, M, _), Ms), atom(M) ), S), S \== [], !, cpp_own_sizeofs_(E, S, E1).
cpp_own_sizeofs(_, _, E, E).
cpp_own_sizeofs_(E, _, E) :- \+ compound(E), !.
cpp_own_sizeofs_(sizeof(X), S, sizeof(Y)) :- !, cpp_own_ids(X, S, Y).
cpp_own_sizeofs_(E, S, E1) :- E =.. [F|As], findall(B, ( member(A, As), cpp_own_sizeofs_(A, S, B) ), Bs), E1 =.. [F|Bs].
%% ... an explicit specialization's before the template's own, wherever it stands (1.6.219; [temp.expl.spec]/7): `template <> int A<char>::s = 5; template <class X> int A<X>::s = 6;' gave
%% A<char>'s the 6, with no word
cpp_static_spec_first(Ds0, Ds) :- keysort(Ds0, Ds1), findall(D, ( append(Bs, [_-D|_], Ds1), D = default_init(SN, _), \+ member(_-default_init(SN, _), Bs) ), Ds).
%% ... AND OVER THE VALUE THAT THE MEMBER HAS IN ITS CLASS (1.6.238; [temp.expl.spec]/1): `static constexpr int n = 1;' in W<T> and `template <> constexpr int W<char>::n = 15;' kept W<char>'s
%% n at 1, with no word
cpp_static_spec_over(N, Args, Ms0, Ms) :- findall(SN, ( '$cpp_mdef'(N, static_def(SN), [], Pat, Item), memberchk(default_init(SN, _), Ms0), cpp_static_def_init(Item, SN, I), I \== none, cpp_mdef_bind(Pat, Args, [], _) ), SNs),
    ( SNs == [] -> Ms = Ms0 ; findall(M, ( member(M, Ms0), \+ ( M = default_init(SN1, _), memberchk(SN1, SNs) ) ), Ms) ).
cpp_static_def_init(template(_, _, I), SN, Init) :- !, cpp_static_def_init(I, SN, Init).
cpp_static_def_init(static_def(SN, Init), SN, Init).
%% THE PROGRAM'S STATIC DATA MEMBER OF A CLASS TEMPLATE DEFINED OUT OF IT WITH NO INITIALIZER (0.218; [temp.inst]/3, [dcl.init]/7):
%% `template <class T> std::vector<T> R<T>::items;' -- kept by the class's name as static_def(N, none), and each instance
%% defines the member as an inline one with no initializer is defined, linkonce and default-initialized: the member's type
%% takes `inline' beside `static' (ccl_static_inline_qual/2), which the class's registration notes (cpp_static_inline_take/3).
%% It was kept nowhere, and `R<int>::items' was an undefined symbol at the link. A library header's (`template <...>
%% locale::id num_get<...>::id;') stays the class's declaration: libc++ instantiates its own (`extern template class')
cpp_static_noinit_item(declaration(_, _, _, [var(scoped(Path, N), T, none)]), C, Pat, static_def(N, none)) :-
    atom(N), \+ T = fn(_, _, _), cpp_mdef_class(Path, C, Pat), Pat \== none.
cpp_static_noinit_defs([], Ms, Ms) :- !.
cpp_static_noinit_defs(Bare, Ms0, Ms) :-
    findall(M, ( member(M0, Ms0), ( M0 = member(T0, SN, W), memberchk(SN, Bare), \+ memberchk(default_init(SN, _), Ms0), ccl_static_inline_qual(T0, T) -> M = member(T, SN, W) ; M = M0 ) ), Ms).
%% the class's own typedefs AS ITS MEMBER LIST HAS THEM, substituted with the instance's arguments: the merge runs before
%% the instance is registered, so the registry knows none of them yet, and the kinds are compared against these
cpp_mdef_types(Ms, Map0, Map) :- findall(A-T, ( member(typedef(_, Vs), Ms), member(var(A, T, _), Vs) ), Own), append(Own, Map0, Map).
cpp_member_def(N, Name, Args, M0, M) :- cpp_member_def_key(N, Name, Args, plain, M0, M1), cpp_nested_defs(N, Name, Args, [], M1, M).
cpp_member_def_key(N, Name, Args, Where, M0, M) :-
    (   '$cpp_mdecl'(N, _, _, _, _), cpp_mdecl_fits(N, Name, Args, Where, M0), \+ cpp_mdef_match(special, N, Name, Args, Where, M0, _, _, _) -> cpp_bodiless(M0, M)   % its explicit specialization is declared and another unit defines it (1.6.214)
    ;   cpp_mdef_match(agree, N, Name, Args, Where, M0, Ps, Ps1, M1) -> cpp_mdef_take(Name, M0, Ps, Ps1, M1, M)
    ;   cpp_mdef_match(any, N, Name, Args, Where, M0, Ps, Ps1, M1) -> cpp_mdef_take(Name, M0, Ps, Ps1, M1, M)
    ;   cpp_lib_origin(N, no), cpp_mdef_match(types, N, Name, Args, Where, M0, Ps, Ps1, M1) -> cpp_mdef_take(Name, M0, Ps, Ps1, M1, M)   % ... one whose parameters are the same types by other words (cpp_same_ptypes/3), of the program's template: a library's says its own words, and asking it costs 0.2 s of the 3.6 s of a build over <sstream> (1.6.209)
    ;   M = M0 ).
cpp_mdecl_fits(N, Name, Args, Where, M0) :- cpp_member_shape(M0, K, Ps, _), cpp_mdef_key(Where, K, Key), cpp_member_const(M0, CK), cpp_params_key(Ps, PK),
    '$cpp_mdecl'(N, Key, Pat, Ps0, CK), cpp_mdef_bind(Pat, Args, [], B), cpp_subst(Ps0, [N-base([], [typedef(Name)])|B], Ps1), cpp_params_key(Ps1, PK), !.
cpp_mdecl_static(N, SN, Args, TPs) :- TPs \== [], '$cpp_mdecl'(N, static_def(SN), Pat, _, _), cpp_mdef_bind(Pat, Args, [], _), !.
cpp_bodiless(template(L, TPs, M0), template(L, TPs, M)) :- !, cpp_bodiless(M0, M).
cpp_bodiless(method(L, Qs, R, M, Ps, V, _), method(L, Qs, R, M, Ps, V, none)) :- !.
cpp_bodiless(M, M).
%% THE DEFINITION WHOSE TEMPLATE PARAMETERS AGREE WITH THE DECLARATION'S IS PREFERRED (0.100): two member templates of one
%% name and one parameter list, told apart by a SFINAE default alone -- libc++ 18's `__split_buffer::__construct_at_end'
%% over `__has_exactly_input_iterator_category' and over `__has_forward_iterator_category', both `(_It, _It)', and
%% `vector::insert(const_iterator, _It, _It)' twice -- key alike, and the first definition found served BOTH declarations:
%% the second's kinds then matched no default and refused cannot_deduce($anon2), so `vector::insert' had no
%% `__construct_at_end' at all. The kinds are compared IN THE CLASS'S WORDS (cpp_tparams_alike): libc++ writes the
%% declaration's guard over `value_type' and the definition's over `_Tp', one type under two spellings. A definition
%% that agrees with none still falls to the key alone, as before.
cpp_mdef_match(Mode, N, Name, Args, Where, M0, Ps, Ps1, M1) :-
    cpp_member_shape(M0, K, Ps, B0), cpp_mdef_key(Where, K, Key), ( B0 == none -> true ; '$cpp_mdef'(N, Key, [], [_|_], _) -> true ), cpp_params_own(tmpl, Ps, PsO), cpp_params_key(PsO, PK), cpp_mdef_lookup(N, K, Key, TPs, Pat, Item0), ( B0 == none, Mode \== special -> true ; TPs == [], Pat = [_|_] ),   % ... AN EXPLICIT SPECIALIZATION OF A MEMBER THAT HAS ITS BODY IN THE CLASS IS THE MEMBER OF ITS INSTANCE ([temp.expl.spec]/1; 1.6.214): `template <> int Name<long>::id() { return 7; }' was passed over with no word and the generic body ran
    cpp_mdef_of(Name, TPs, Pat), cpp_mdef_inner(Item0, Item1), cpp_align_tparams(M0, Item1, Item), cpp_mdef_bind(Pat, Args, TPs, B),
    cpp_subst(Item, [N-base([], [typedef(Name)])|B], M1a), cpp_member_shape(M1a, K1, Ps1, B1), cpp_same_member_key(Name, K, K1, M1a, M1), B1 \== none, ( Mode == types -> cpp_same_tptypes(N, Name, Args, Ps, Ps1) ; cpp_params_key(Ps1, PK) ), cpp_member_const(M0, CK), cpp_member_const(M1, CK),   % ... of the same constness: `find(const _Key &)' and `find(const _Key &) const' are two members, each with its own body out of class
    cpp_member_req(M0, RQ), cpp_member_req(M1, RQ),                      % ... and the same trailing requires-clause (0.205, below)
    ( M0 = template(_, _, _), nb_getval('$cpp_in_lib', no), cpp_lib_origin(N, no) -> cpp_member_hreq(M0, HQ0), cpp_member_hreq(M1, HQ1), HQ1 =@= HQ0 ; true ),   % ... and the same constraint of its head (1.6.285): `template <C U> int g(U);' beside `template <class U> int g(U);' had the first's body, both
    ( cpp_extern_shipped(N, Args, Where, K, PK, Item), \+ ( M0 = ctor(_, Qs0, _, _, _), is_list(Qs0), memberchk(hidden, Qs0) ) -> cpp_note_shipped_def(Name, K, PK, M1), fail ; true ),   % (a constructor that its class declares hidden is not, 1.6.290: `basic_ostream(basic_ostream &&)', whose definition out of the class has no mark)
      % ... unless the shipped library DEFINES it (below): the member stays declared, and is called by its symbol -- its definition kept for the constant evaluator alone (0.257)
    ( Mode == agree -> cpp_tparams_agree(Name, M0, M1) ; true ).
%% A SHIPPED MEMBER'S DEFINITION, KEPT FOR THE CONSTANT EVALUATOR (0.257): the instance's member as its definition writes it, keyed by
%% the instance, the member and its parameters -- never merged, so the program still calls the library's symbol; a constant
%% evaluation desugars it where it calls the symbol (cpp_eval_shipped_fn/5). basic_string<char>'s `__init(const char *, size_t)',
%% which `std::string s = "hello"' calls, had no body the evaluator could run
cpp_note_shipped_def(C, K, PK, M) :- retractall('$cpp_shipped_def'(C, K, PK, _)), assertz('$cpp_shipped_def'(C, K, PK, M)).
%% A DEFINITION OUT OF THE CLASS IS THE DECLARATION WHOSE TRAILING REQUIRES-CLAUSE IS ITS OWN (0.205; [class.mfct]/2, [temp.over.link]/7:
%% two declarations with requires-clauses that are not equivalent declare two functions): `int g() requires (sizeof(T) > 1); int g()
%% requires (sizeof(T) == 1);' key alike, and the first definition met served both declarations -- `kc.g()' of a `K<char>' ran the
%% other's body, a silent wrong answer. The reader keeps the definition's clause (mreq(R, Sto), cpp_sto_quals/3); the two are compared
%% substituted, a lambda's lines set aside, and a member with none matches one with none, as before
cpp_member_req(M, R) :- cpp_member_req_quals(M, Qs), memberchk(requires(R0), Qs), !, cpp_unlined(R0, R).
cpp_member_req(_, none).
cpp_member_hreq(template(_, TPs, _), R) :- memberchk(requires(R0), TPs), !, cpp_unlined(R0, R).
cpp_member_hreq(_, none).
cpp_member_req_quals(template(_, _, M), Qs) :- !, cpp_member_req_quals(M, Qs).
cpp_member_req_quals(in_nested(_, M), Qs) :- !, cpp_member_req_quals(M, Qs).
cpp_member_req_quals(method(_, Qs, _, _, _, _, _), Qs) :- is_list(Qs).
cpp_member_req_quals(ctor(_, Qs, _, _, _), Qs) :- is_list(Qs).
cpp_member_req_quals(dtor(_, Qs, _), Qs) :- is_list(Qs).
%% ONE MEMBER UNDER TWO SPELLINGS (0.136): a conversion function's name holds its type, and a definition out of the class may
%% spell a class typedef through the class (`valarray<__val_expr::__result_type>' for `valarray<__result_type>'): the two
%% are one member when they agree with the class's own qualifier dropped, under the DECLARATION's name; any other key is compared as it stands
cpp_same_member_key(_, K, K1, M, M) :- K = K1, !.
cpp_same_member_key(Name, operator(conv(T0)), operator(conv(T1)), M1a, M1) :- cpp_unqualify_own(Name, T1, T1u), T0 = T1u, !,   % the class is not registered yet where its definitions are merged: its own qualifier is dropped
    cpp_member_named(M1a, operator(conv(T0)), M1).
cpp_unqualify_own(Name, typedef(scoped([P], N)), typedef(N)) :- P == Name, atom(N), !.
cpp_unqualify_own(Name, T, U) :- compound(T), !, T =.. [F|As], cpp_unqualify_own_l(Name, As, Bs), U =.. [F|Bs].
cpp_unqualify_own(_, T, T).
cpp_unqualify_own_l(_, [], []).
cpp_unqualify_own_l(Name, [A|As], [B|Bs]) :- cpp_unqualify_own(Name, A, B), cpp_unqualify_own_l(Name, As, Bs).
cpp_member_named(template(L, TPs, M0), K, template(L, TPs, M)) :- !, cpp_member_named(M0, K, M).
cpp_member_named(method(L, Qs, R, _, Ps, V, B), K, method(L, Qs, R, K, Ps, V, B)).
cpp_mdef_take(Name, M0, Ps, Ps1, M1, M) :- cpp_keep_defaults(Ps, Ps1, Ps2), cpp_member_params(M1, Ps2, M2), cpp_keep_tdefaults(Name, M0, M2, M3), cpp_keep_explicit(M0, M3, M).   % the DEFINITION's body with the DECLARATION's default arguments
%% ... AND THE DECLARATION'S `explicit' (0.200; [dcl.fct.spec]/4: `explicit' stands on a constructor's or a conversion function's
%% declaration in its class, never on a definition out of it): the merged member had the definition's qualifiers alone, and
%% libc++ 18's `explicit vector(size_type)', defined out of its class, converted an `int' (`is_convertible_v<int, std::vector<int>>'
%% and `is_assignable_v<std::vector<int> &, int>' were 1)
cpp_keep_explicit(M0, M1, M) :- cpp_member_quals(M0, Q0), findall(X, ( member(X, Q0), cpp_explicit_word(X) ), Xs), Xs \== [], !, cpp_member_quals_add(M1, Xs, M).
cpp_keep_explicit(_, M, M).
cpp_explicit_word(X) :- X == explicit, !.
cpp_explicit_word(X) :- compound(X), X = explicit(_), !.
%% ... AND ITS `static', `virtual', `override' AND `final' (0.201; [class.static]/1, [class.virtual]/2: each stands on the
%% declaration in the class alone): merged without them, a static member function of a class template defined out of it
%% took a `this' -- <regex>'s regex_traits called itself through the wrong road until the stack ran out -- and a virtual
%% one defined out of its class template had no slot, a call through a base's reference reaching the base's function
cpp_explicit_word(X) :- memberchk(X, [static, virtual, override, final]).
%% ... AND ITS `noexcept' AND `noexcept(E)' (0.206; [except.spec]/5: the declarations of a function have one exception
%% specification): merged without them, the noexcept operator read the definition's qualifiers alone, and libc++'s
%% `basic_string::swap' and `vector::swap', declared `noexcept' in their class templates and defined out of them, could
%% throw -- `std::is_nothrow_swappable_v<std::string>' was 0
cpp_explicit_word(X) :- X == noexcept, !.
cpp_explicit_word(X) :- compound(X), X = noexcept(_), !.
cpp_member_quals(template(_, _, M), Q) :- !, cpp_member_quals(M, Q).
cpp_member_quals(ctor(_, Q, _, _, _), Q) :- !, is_list(Q).
cpp_member_quals(method(_, Q, _, _, _, _, _), Q) :- is_list(Q).
cpp_member_quals_add(template(L, TPs, M0), Xs, template(L, TPs, M)) :- !, cpp_member_quals_add(M0, Xs, M).
cpp_member_quals_add(ctor(L, Q, Ps, I, B), Xs, ctor(L, Q1, Ps, I, B)) :- is_list(Q), !, cpp_quals_with(Xs, Q, Q1).
cpp_member_quals_add(method(L, Q, R, N, Ps, V, B), Xs, method(L, Q1, R, N, Ps, V, B)) :- is_list(Q), !, cpp_quals_with(Xs, Q, Q1).
cpp_member_quals_add(M, _, M).
cpp_quals_with([], Q, Q).
cpp_quals_with([X|Xs], Q0, Q) :- ( memberchk(X, Q0) -> Q1 = Q0 ; Q1 = [X|Q0] ), cpp_quals_with(Xs, Q1, Q).
cpp_tparams_agree(Name, template(_, TPs0, _), template(_, TPs1, _)) :- !, cpp_tparams_alike(Name, TPs0, TPs1).
cpp_tparams_agree(_, M0, M1) :- M0 \= template(_, _, _), M1 \= template(_, _, _).
cpp_tparams_alike(_, TPs0, TPs1) :- cpp_same_tparams(TPs0, TPs1), !.
cpp_tparams_alike(Name, TPs0, TPs1) :- cpp_norm_tparams(Name, TPs0, A), cpp_norm_tparams(Name, TPs1, B), cpp_same_tparams(A, B).
cpp_norm_tparams(_, [], []).
cpp_norm_tparams(Name, [tparam(K, P, D)|Ps], [tparam(K1, P, D)|Qs]) :- !, cpp_norm_kind(Name, K, K1), cpp_norm_tparams(Name, Ps, Qs).
cpp_norm_tparams(Name, [P|Ps], [P|Qs]) :- cpp_norm_tparams(Name, Ps, Qs).
%% a kind's type expression with the class's own typedef names resolved in the class (`value_type' is `int' in vector<int>);
%% what does not resolve, or refuses, stays as written
cpp_norm_kind(Name, K, K1) :- ( catch(cpp_norm_term(Name, K, K2), _, fail) -> K1 = K2 ; K1 = K ).
cpp_norm_term(_, T, T) :- \+ compound(T), !.
cpp_norm_term(_, base(Q, [typedef(A)]), T) :- atom(A), nb_current('$cpp_mdef_types', Map), memberchk(A-T1, Map), !, cpp_merge_quals(Q, T1, T).   % the member list's own (cpp_mdef_types)
cpp_norm_term(Name, base(Q, [typedef(A)]), T) :- atom(A), cpp_class_typedef(Name, A, T0, Def), cpp_in_class(Def, cpp_type(T0, T1)), !, cpp_merge_quals(Q, T1, T).
cpp_norm_term(Name, T0, T) :- T0 =.. [F|As], cpp_norm_list(Name, As, Bs), T =.. [F|Bs].
cpp_norm_list(_, [], []).
cpp_norm_list(Name, [A|As], [B|Bs]) :- cpp_norm_term(Name, A, B), cpp_norm_list(Name, As, Bs).
%% ... AND THE DECLARATION'S TEMPLATE-PARAMETER DEFAULTS, for a member template (0.73's rule for a free template's
%% redeclaration, here): libc++ declares `template <class _ForwardIterator, __enable_if_t<..., int> = 0> void
%% __init(_ForwardIterator, _ForwardIterator);' in the class and defines it out of class without the `= 0', and taken
%% whole the definition refused cannot_deduce(anon) -- getline's append of a buffer's span goes through it. Lent where
%% the two lists are alike in the class's words, or of one SHAPE (kind for kind, 0.100): C++ has the definition's
%% list match the declaration's, and the defaults stand on the declaration alone
cpp_keep_tdefaults(Name, template(_, TPs0, _), template(L, TPs1, X), template(L, TPs2, X)) :- ( cpp_tparams_alike(Name, TPs0, TPs1) ; cpp_tparams_shape(TPs0, TPs1) ), !, cpp_merge_defaults(x, TPs1, [x-tmpl(TPs0, x)], TPs2).
cpp_keep_tdefaults(_, _, M, M).
cpp_tparams_shape([], []).
cpp_tparams_shape([tparam(K0, P, _)|Ps], [tparam(K1, P, _)|Qs]) :- functor(K0, F, A), functor(K1, F, A), cpp_tparams_shape(Ps, Qs).
cpp_tparams_shape([requires(_)|Ps], Qs) :- !, cpp_tparams_shape(Ps, Qs).
cpp_tparams_shape([ttp(_, _)|Ps], Qs) :- !, cpp_tparams_shape(Ps, Qs).
cpp_tparams_shape(Ps, [requires(_)|Qs]) :- !, cpp_tparams_shape(Ps, Qs).
cpp_tparams_shape(Ps, [ttp(_, _)|Qs]) :- !, cpp_tparams_shape(Ps, Qs).
cpp_member_const(template(_, _, M), K) :- !, cpp_member_const(M, K).
cpp_member_const(method(_, Qs, _, _, _, _, _), K) :- !, ( memberchk(const, Qs) -> K = const ; K = nonconst ).
cpp_member_const(_, nonconst).
%% AN EXTERN TEMPLATE'S INSTANCE IS SHIPPED: `extern template class basic_istream<char>;' in a library header says the
%% library's binary holds that instance -- every member of it that libc++ does not hide from its ABI -- and clang
%% calls those members rather than instantiating them (`cin >> n' is `_ZNSt3__113basic_istreamIcNS_11char_traitsIcEEE
%% rsERi' in clang's own object; the num_get machinery behind it is never compiled by a program). Here the same: the
%% instance's out-of-class definitions are NOT merged into its members (cpp_member_def_key), so they stay declared,
%% and a declared member of a library class is called by its Itanium name (cpp_shipped_member, 0.73). WHICH members:
%% libc++ marks the hidden ones `_LIBCPP_HIDE_FROM_ABI', which the preprocessor here spells as visibility hidden plus
%% always_inline -- and every such out-of-class definition of the stream classes is written `inline', every exported
%% one without it (measured on the flattened <iostream>: 41 + 29 + 16 definitions, not one exception) -- so the
%% `inline' the reader keeps (cpp_mdef_item's Qs) is the mark, no attribute needed. A member in the class body stays
%% compiled as before (libc++ writes those hidden without exception). The other spelling, `extern template void
%% basic_string<char>::__init(const value_type *, size_type);', names ONE member of an instance (libc++'s string
%% lists its exported members so), keyed by its name and its parameters as written.
cpp_note_extern(declare(_, base(_, [class(tmpl(N, Args), none)]))) :- atom(N), !, assertz('$cpp_extern'(N, Args, all)).
cpp_note_extern(declaration(_, _, _, [var(scoped(Path, M), fn(_, Ps, _), none)])) :- ccl_last(Path, tmpl(N, Args)), atom(N), cpp_mdef_name(M), !,
    cpp_params_key(Ps, K), assertz('$cpp_extern'(N, Args, member(M, K))).
cpp_note_extern(_).
cpp_extern_shipped(N, Args, Where, K, PK, Item) :-
    '$cpp_extern'(N, EArgs, Scope), cpp_extern_args(N, EArgs, Args), ( Scope == all -> true ; Where == plain, Scope == member(K, PK) ),
    cpp_mdef_function(Item), \+ cpp_mdef_inline(Item), \+ nb_current('$cpp_nonabi', yes), !.
%% ... BUT NOT A MEMBER OF A CLASS WHOSE LAYOUT IS NOT THE ABI'S (0.117). The shipped member reads the object's own data where
%% clang laid it, and a class derived from one with a virtual base is laid here with that base whole at its end -- libc++ 18's
%% `basic_ofstream<char>::open(const char *, openmode)' (exported, not hidden) wrote `__sb_' at offset 8, where the program's
%% `std::ofstream' keeps it at 160, and `is_open()' answered false before the next write crashed. Such a member is compiled from
%% its definition in the header, as an `inline' one is. The members of the class that HOLDS the virtual base (`basic_ostream')
%% and of a class with none stay shipped: their layout is the ABI's.
cpp_nonabi_bases(Bases) :-
    findall(BN, ( member(base(_, B0), Bases), catch(cpp_base_name(B0, BN), _, fail) ), BNs),
    member(BN, BNs), cpp_vbases_of(BN, [_|_]), \+ cpp_holder_bases(BNs), !.   % ... unless the class HOLDS the virtual base itself, a diamond's or a single path's (cpp_diamond_paths, cpp_path_holder; 0.163): its layout is the ABI's, and its members stay shipped
cpp_holder_bases(BNs) :- cpp_holder_paths(BNs, _, _).   % every base that holds virtual bases holds them through its `.nv' form (0.171: several)
%% ... a member FUNCTION, never a nested class's definition (the stream's sentry, merged as any nested class), and never a
%% MEMBER TEMPLATE (a second template wrapper: no explicit instantiation covers one)
cpp_mdef_function(template(_, _, M)) :- !, M \= template(_, _, _), cpp_mdef_function(M).
cpp_mdef_function(in_nested(_, M)) :- !, cpp_mdef_function(M).
cpp_mdef_function(method(_, _, _, _, _, _, _)).
cpp_mdef_function(ctor(_, _, _, _, _)).
cpp_mdef_function(dtor(_, _, _)).
%% THE EXTERN DECLARATION'S ARGUMENTS ARE THE INSTANCE'S WHOLE LIST, its template's defaults filling the rest ([temp.explicit]/2; 0.201):
%% `extern template class basic_string<char>;' is `basic_string<char, char_traits<char>, allocator<char>>', and compared by its first
%% argument alone it covered `std::pmr::string', whose `__init' and `append' were called by symbols no library defines (a link error).
%% The full list is made once per declaration ('$cpp_extern_full'/3); one the template cannot make keeps the first arguments' test.
cpp_extern_args(N, EArgs, Args) :- length(EArgs, LE), length(Args, LA), LE < LA, !,
    ( '$cpp_extern_full'(N, EArgs, Full) -> true ; catch(cpp_extern_full(N, EArgs, Full0), _, fail) -> Full = Full0, assertz('$cpp_extern_full'(N, EArgs, Full)) ; Full = EArgs ),
    cpp_extern_args(Full, Args).
cpp_extern_args(_, EArgs, Args) :- cpp_extern_args(EArgs, Args).
cpp_extern_full(N, EArgs, Full) :- cpp_class_template(N, TPs, _), cpp_targ_values(EArgs, EArgs1), cpp_bind_targs(TPs, EArgs1, B), cpp_full_args(TPs, B, Full), !.
cpp_extern_args([], _).                                                          % the arguments compared in order, each by its key
cpp_extern_args([E|Es], [A|As]) :- cpp_type_key(E, EK), cpp_type_key(A, AK), EK == AK, cpp_extern_args(Es, As).
cpp_mdef_inline(template(_, _, M)) :- !, cpp_mdef_inline(M).
cpp_mdef_inline(in_nested(_, M)) :- !, cpp_mdef_inline(M).
cpp_mdef_inline(method(_, Qs, _, _, _, _, _)) :- ( memberchk(inline, Qs) -> true ; memberchk(hidden, Qs) ).   % `inline' (libc++ 21's mark) or hidden visibility (libc++ 18's, 0.112)
cpp_mdef_inline(ctor(_, Qs, _, _, _)) :- ( memberchk(inline, Qs) -> true ; memberchk(hidden, Qs) ).   % ... a constructor or destructor too since the reader keeps the prefix of one defined out of its class (reader 112, 0.117): libc++ 18's `inline basic_ofstream<...>::basic_ofstream(const char *, ios_base::openmode)'
cpp_mdef_inline(dtor(_, Qs, _)) :- ( memberchk(inline, Qs) -> true ; memberchk(hidden, Qs) ).
%% a conversion function's key holds its type, which the declaration has SUBSTITUTED (cpp_subst_mname) and the definition, kept by its
%% template, has not: every definition of a conversion function is a candidate, and the substituted names must agree
cpp_mdef_lookup(N, operator(conv(_)), operator(conv(_)), TPs, Pat, Item) :- !, '$cpp_mdef'(N, operator(conv(_)), TPs, Pat, Item).
cpp_mdef_lookup(N, _, Key, TPs, Pat, Item) :- ( '$cpp_mdef'(N, Key, TPs, Pat, Item), TPs == [], cpp_special_pattern(Pat) ; '$cpp_mdef'(N, Key, TPs, Pat, Item), TPs \== [], cpp_special_pattern(Pat) ; '$cpp_mdef'(N, Key, TPs, Pat, Item), \+ cpp_special_pattern(Pat) ).
%% A SPECIALIZATION'S DEFINITION OF A MEMBER COMES BEFORE THE PRIMARY'S (0.117): `template <size_t _Size> __bitset<1, _Size>::flip()' and the
%% primary's `__bitset<_N_words, _Size>::flip()' both match `__bitset<1, 16>', and the first registered, the primary's, served the
%% specialization -- whose `__first_' is one word, not an array. A pattern with anything but distinct parameters in it is a specialization's.
cpp_special_pattern(Pat) :- is_list(Pat), Pat \== [], \+ cpp_identity_pattern(Pat, []).
cpp_identity_pattern([], _).
cpp_identity_pattern([A|As], Seen) :- ( A = base([], [typedef(P)]) ; A = id(P) ; A = pack(base([], [typedef(P)])) ; A = pack(id(P)) ), atom(P), \+ memberchk(P, Seen), cpp_identity_pattern(As, [P|Seen]).
cpp_mdef_key(plain, K, K).
cpp_mdef_key(nested([]), K, K).
cpp_mdef_key(nested([N|Ns]), K, nested_member(N, K1)) :- cpp_mdef_key(nested(Ns), K, K1).
cpp_mdef_inner(in_nested(_, Item0), Item) :- !, cpp_mdef_inner(Item0, Item).
cpp_mdef_inner(template(L, TPs, in_nested(_, Item0)), template(L, TPs, Item)) :- !, cpp_mdef_inner(Item0, Item).
cpp_mdef_inner(Item, Item).
%% a nested class's members, once the class itself is whole: each bodyless one takes its definition from the
%% enclosing class's records, keyed nested_member(Nested, K)
cpp_nested_defs(N, Name, Args, Pre, nested(base(Q, [class(K, Nested, Bases, NMs0)])), nested(base(Q, [class(K, Nested, Bases, NMs)]))) :-
    is_list(NMs0), atom(Nested), append(Pre, [Nested], Pth), cpp_mdef_key(nested(Pth), _, Key), '$cpp_mdef'(N, Key, _, _, _), !,
    ( nb_current('$cpp_mdef_types', Map0) -> true ; Map0 = [] ), cpp_mdef_types(NMs0, Map0, Map), nb_setval('$cpp_mdef_types', Map),
    findall(M, ( member(M0, NMs0), cpp_member_def_key(N, Name, Args, nested(Pth), M0, M1), cpp_nested_defs(N, Name, Args, Pth, M1, M) ), NMs1), nb_setval('$cpp_mdef_types', Map0),
    findall(O-default_init(SN, Init), ( cpp_mdef_key(nested(Pth), static_def(SN), SK), '$cpp_mdef'(N, SK, TPs, Pat, Item), ( TPs == [] -> O = 0 ; O = 1 ), cpp_mdef_inner(Item, static_def(_, Init0)), Init0 \== none, member(member(MT, SN, _), NMs1), cpp_static_type(MT, _), \+ memberchk(default_init(SN, _), NMs1),
        cpp_mdef_bind(Pat, Args, TPs, B), cpp_subst(Init0, [N-base([], [typedef(Name)])|B], Init) ), Ds0), cpp_static_spec_first(Ds0, Ds), append(NMs1, Ds, NMs).
%% ... a nested struct of data members alone, which the reader gives as C's (1.6.219): `struct N { static int z; };' of a class template with `template <class X> int A<X>::N::z = 6;' was an
%% undefined symbol at the link
cpp_nested_defs(N, Name, Args, Pre, nested(base(Q, [struct(Nested, NMs0)])), M) :- nb_getval('$cpp_in_lib', no), is_list(NMs0), atom(Nested), append(Pre, [Nested], Pth), cpp_mdef_key(nested(Pth), _, Key), '$cpp_mdef'(N, Key, _, _, _), !,
    cpp_nested_defs(N, Name, Args, Pre, nested(base(Q, [class(struct, Nested, [], NMs0)])), M).
cpp_nested_defs(_, _, _, _, M, M).
%% A DEFAULT ARGUMENT BELONGS TO THE DECLARATION, and C++ forbids repeating it on an out-of-class definition -- so
%% taking the definition whole threw the defaults away, and libc++'s `__grow_by_without_replace(a, b, c, d, 0)',
%% five arguments to six parameters, found no member of that arity at all.
cpp_keep_defaults([], Ps, Ps) :- !.
cpp_keep_defaults(_, [], []) :- !.
cpp_keep_defaults([param(_, _, D)|Ps0], [param(T, N)|Ps1], [param(T, N, D)|Ps2]) :- !, cpp_keep_defaults(Ps0, Ps1, Ps2).
cpp_keep_defaults([_|Ps0], [P|Ps1], [P|Ps2]) :- cpp_keep_defaults(Ps0, Ps1, Ps2).
cpp_member_params(template(L, TPs, M0), Ps, template(L, TPs, M)) :- !, cpp_member_params(M0, Ps, M).
cpp_member_params(method(L, Q, R, M, _, V, B), Ps, method(L, Q, R, M, Ps, V, B)) :- !.
cpp_member_params(ctor(L, Q, _, I, B), Ps, ctor(L, Q, Ps, I, B)) :- !.
cpp_member_params(M, _, M).
cpp_mdef_bind(none, Args, TPs, B) :- !, cpp_bind_targs(TPs, Args, B).       % a constructor's and a destructor's: the reader gives the class's bare name, so the parameters bind in order
cpp_mdef_bind(Pat, Args, TPs, B) :- cpp_match_pattern(Pat, Args, TPs, [], B).
cpp_instance_class(declare(L, base(_, [class(K, _, Bases, Ms)])), L, K, Bases, Ms) :- Ms \== none.
cpp_instance_class(declare(L, base(_, [struct(_, Ms)])), L, struct, [], Ms) :- Ms \== none.
cpp_instance_class(declare(L, base(_, [union(_, Ms)])), L, union, [], Ms) :- Ms \== none.
%% the arguments in the parameters' order, a pack's spliced: what a specialization's pattern is matched against
cpp_full_args([], _, []).
cpp_full_args([requires(_)|TPs], B, As) :- !, cpp_full_args(TPs, B, As).
cpp_full_args([ttp(_, _)|TPs], B, As) :- !, cpp_full_args(TPs, B, As).
cpp_full_args([tparam(_, P, _)|TPs], B, As) :- memberchk(P-A, B), ( cpp_pack_list(A, L) -> append(L, As1, As) ; As = [A|As1] ), cpp_full_args(TPs, B, As1).
%% the specialization whose pattern matches, the most specialized of those that do (X is more specialized than Y when
%% X's pattern, taken as arguments, matches Y's)
cpp_pick_spec(N, Args, SB, Item) :-
    findall(m(TPs, Pat1, It), ( '$cpp_spec'(N, TPs, Pat, It), cpp_spec_pattern(N, Pat, Args, TPs, Pat1) ), Cands), Cands \== [],
    findall(m(TPs, Pat, It, B), ( member(m(TPs, Pat, It), Cands), cpp_match_pattern(Pat, Args, TPs, [], B),
                                  catch(cpp_constraints_hold(N, TPs, B), error(not_lowered(_), _), fail) ), Ms00), Ms00 \== [],   % A CONSTRAINED PARTIAL SPECIALIZATION is a candidate only where its constraints hold ([temp.spec.partial.match]; 0.109): libc++'s `indirectly_readable_traits<_Ip> requires is_array_v<_Ip>' took every iterator, its value_type the iterator itself
    cpp_by_constraints(Ms00, Ms0),   % ... and of two with one pattern the MORE CONSTRAINED is tried first ([temp.constr.order], by the count of its conjuncts)
    %% A DEFINITION BEFORE A FORWARD DECLARATION of the same specialization: libc++ declares `struct char_traits<char>;'
    %% early and defines it later, both matching `[char]' and equally specialized, so the empty one won and every
    %% `traits_type::copy' was a call to nothing. A declared-only specialization still stands where none is defined
    %% (an incomplete type a template argument may name).
    ( findall(M, ( member(M, Ms0), M = m(_, _, I2, _), cpp_template_class_def(I2) ), [D|Ds]) -> Ms1 = [D|Ds] ; Ms1 = Ms0 ), ( Ms1 = [_, _|_], nb_getval('$cpp_in_lib', no), findall(M, ( member(M, Ms1), \+ cpp_ttp_filled(M) ), [D2|Ds2]) -> Ms = [D2|Ds2] ; Ms = Ms1 ),
    cpp_most_special(Ms, Ms, M1), M1 = m(TPs1, _, Item, SB0), cpp_spec_tied(N, Args, Ms, M1),
    cpp_vbinds_typed(TPs1, SB0, SB).   % ITS VALUE PARAMETERS OF THEIR TYPES (0.205; [temp.arg.nontype]/1, as the primary's are since 0.199): `S<T[N]>' over `int[7]' with `size_t N' binds `7ul', where the bound was an `int' and `decltype(S<int[7]>::n)' of `static constexpr auto n = N;' no `const size_t'
%% ... and one whose template-id the template's own defaults filled is behind one that names every argument (1.6.300): `X<TT<T, U>>' takes a `P<int>' of two parameters beside `X<TT<T>>'
cpp_ttp_filled(m(TPs, Pat, _, B)) :- ck_sub_term(X, Pat), compound(X), X = tmpl(TT, Sub), atom(TT), is_list(Sub), memberchk(tparam(template, TT, _), TPs), memberchk(TT-tname(N1), B), cpp_class_template(N1, XAll, _), cpp_targs_params(XAll, XPs), \+ ( member(tparam(K, _, _), XPs), cpp_pack_kind(K) ), length(XPs, L1), length(Sub, L2), L2 < L1, \+ last(Sub, pack(_)), !.
%% ... TWO OF WHICH NONE IS MORE SPECIALIZED ARE AMBIGUOUS ([temp.spec.partial.match]/1; 1.6.291): `S<int, int>' over `S<T, int>' and `S<int, U>' was the first declared, with no word. Asked of the program's own templates whose
%% patterns have no name that the arguments do not give, no alias and no constraint
cpp_spec_tied(N, Args, Ms, M) :- Ms = [_, _|_], nb_getval('$cpp_in_lib', no), \+ catch('$cpp_lib'(N), _, fail), cpp_spec_plain(M), member(Y, Ms), Y \== M, cpp_spec_plain(Y), \+ cpp_spec_better(M, Y), \+ cpp_spec_better(Y, M), \+ cpp_spec_again(M, Y), !,   % (two that each match the other are a tie as two that match not, 1.6.300: `X<const U, T>' of `<class T, class U>' beside `X<const T, W>')
   
    findall(n(L, ['partial specialization matches [with ', BS, ']']), ( member(m(TPs, _, It, B), Ms), arg(1, It, L), integer(L), cpp_del_binds(TPs, B, _, BS) ), Ns), ( cpp_variable_template(N) -> T = N ; ( nb_current('$cpp_tie_args', as(Args1)) -> true ; Args1 = Args ), findall(T1, ( member(A, Args1), cpp_rc_targ_text(A, T1) ), Ts), atomic_list_concat(Ts, ', ', TT), atomic_list_concat([N, '<', TT, '>'], T) ),
    cpp_refuse_prog(with_notes(fault(['ambiguous partial specializations of \'', T, '\'']), Ns)).
cpp_spec_tied(_, _, _, _).
%% ... one specialization declared twice, the parameters' names apart
cpp_spec_again(m(TPs1, P1, _, _), m(TPs2, P2, _, _)) :- length(P1, K), length(P2, K), catch(( cpp_rename_params(TPs2, TPs1, B), ( B == [] -> P3 = P2 ; cpp_subst(P2, B, P3) ) ), _, fail), P3 == P1, !.
cpp_spec_plain(m(TPs, Pat, _, _)) :- \+ memberchk(requires(_), TPs), \+ ( ck_sub_term(X, Pat), compound(X), ( functor(X, F, _), memberchk(F, [scoped, decltype, bin, call, cond, sizeof_type, neg, not]) ; X = tmpl(A, _), atom(A), \+ memberchk(tparam(_, A, _), TPs), \+ catch(cpp_class_template(A, _, _), _, fail) ) ).
%% A PARTIAL SPECIALIZATION'S ARGUMENT LIST IS FILLED FROM THE PRIMARY'S DEFAULTS ([temp.spec.partial]): libc++
%% writes `template <class _Tp, class _Up, class = void> inline const bool __is_trivially_equality_comparable_impl
%% = false;' and specializes it `<_Tp, _Tp>' -- TWO arguments where the primary takes three -- so the pattern's
%% length never matched and `__is_trivially_equality_comparable_v<int, int>' was FALSE for everything, which sent
%% `std::find' to the overload guarded by its negation, whose body calls __find again: a stack overflow on
%% `std::find(v.begin(), v.end(), 5)'.
cpp_spec_pattern(N, Pat, Args, STPs, Pat1) :-
    length(Pat, LP), length(Args, LA),
    (   LP >= LA -> Pat1 = Pat
    ;   K is LA - LP,
        cpp_template(N, TPs0, _), cpp_plain_tparams(TPs0, TPs), length(TPs, LT), LT >= LA,
        cpp_nth_tail(LP, TPs, Rest), cpp_default_args(K, Rest, Extra0), cpp_spec_extra(Extra0, Rest, TPs, Pat, STPs, Extra)
    ->  append(Pat, Extra, Pat1)
    ;   Pat1 = Pat ).
%% ... EACH DEFAULT OVER THE PATTERN'S OWN ARGUMENTS (1.6.214; [temp.param]/14, [temp.class.spec]): `template <class T, class U = T, int N = sizeof(T)> struct
%% A' specialized `template <> struct A<char>' is A<char, char, 1>, and `template <class T> struct A<T *>' A<T *, T *, sizeof(T *)>; the defaults stood in
%% the primary's words, so no such specialization was ever chosen, with no word. A value over the specialization's own parameters waits for them
cpp_spec_extra(Ds, _, _, _, _, Ds) :- \+ ( member(D, Ds), compound(D) ), !.
cpp_spec_extra(Ds, Rest, TPs, Pat, STPs, Es) :- findall(P-A, ( nth1(I, TPs, tparam(_, P, _)), atom(P), nth1(I, Pat, A) ), B), cpp_spec_extra_(Ds, Rest, B, STPs, Es).
cpp_spec_extra_([], _, _, _, []).
cpp_spec_extra_([D|Ds], [tparam(_, P, _)|Rest], B, STPs, [E|Es]) :- cpp_subst(D, B, D1),
    ( \+ ( member(tparam(_, S, _), STPs), atom(S), cpp_term_mentions(D1, S) ), catch(cpp_type_or_value(D1, E0), error(not_lowered(_), _), fail) -> E = E0 ; E = D1 ),
    ( atom(P) -> B1 = [P-E|B] ; B1 = B ), cpp_spec_extra_(Ds, Rest, B1, STPs, Es).
cpp_plain_tparams([], []).
cpp_plain_tparams([requires(_)|Ts], Us) :- !, cpp_plain_tparams(Ts, Us).
cpp_plain_tparams([ttp(_, _)|Ts], Us) :- !, cpp_plain_tparams(Ts, Us).
cpp_plain_tparams([T|Ts], [T|Us]) :- cpp_plain_tparams(Ts, Us).
cpp_nth_tail(0, L, L) :- !.
cpp_nth_tail(K, [_|L], R) :- K > 0, K1 is K - 1, cpp_nth_tail(K1, L, R).
cpp_default_args(0, _, []) :- !.
cpp_default_args(K, [tparam(_, _, D)|Ts], [D|Ds]) :- D \== none, K1 is K - 1, cpp_default_args(K1, Ts, Ds).
cpp_by_constraints(Ms, Sorted) :- findall(K-I, ( nth1(I, Ms, M), M = m(TPs, _, _, _), cpp_constraint_count(TPs, C), K is -C ), KIs), msort(KIs, S0), findall(M, ( member(_-I, S0), nth1(I, Ms, M) ), Sorted).   % stable: equals keep their declaration order
cpp_constraint_count(TPs, C) :- findall(A, ( member(requires(R), TPs), cpp_conjunct(R, A) ), As), length(As, C).
cpp_conjunct(bin('&&', A, B), X) :- !, ( cpp_conjunct(A, X) ; cpp_conjunct(B, X) ).
cpp_conjunct(X, X).
cpp_most_special([M|_], All, M) :- \+ ( member(Y, All), Y \== M, cpp_spec_better(Y, M) ), !.   % `once': the comparison is a TEST (the shape 0.95 found exponential in the function ordering below)
cpp_most_special([_|Ms], All, M) :- cpp_most_special(Ms, All, M).
%% Y IS MORE SPECIALIZED THAN M where M's pattern deduces from Y's and not the other way; ON A TIE THE ONE WITH NO TRAILING PACK
%% EXPANSION WHERE THE OTHER ENDS IN ONE (0.201; [temp.deduct.type]/9: partial ordering ignores the pack expansion the shorter
%% list has no argument for, so both deduce; CWG 1432's tie-breaker, as clang and gcc order them): libc++'s
%% `__scoped_allocator_storage<_OuterAlloc>' over `<_OuterAlloc, _InnerAllocs...>' -- the first declared stood, and
%% `scoped_allocator_adaptor<allocator<string>>' was built on a storage with an inner adaptor of no allocator
cpp_spec_better(Y, M) :- once(cpp_more_special(Y, M)), ( \+ cpp_more_special(M, Y) -> true ; cpp_pack_tie(Y, M) -> true ; nb_getval('$cpp_in_lib', no), arg(1, Y, TPsY), memberchk(requires(_), TPsY), arg(1, M, TPsM), catch(cpp_more_constrained(c(TPsY, []), c(TPsM, [])), _, fail) ).
cpp_pack_tie(m(_, PY, _, _), m(_, PM, _, _)) :- last(PM, LM), LM = pack(_), \+ ( last(PY, LY), LY = pack(_) ).
cpp_more_special(m(TPsX, PatX, _, _), m(TPsY, PatY, _, _)) :- cpp_pattern_as_args(PatX, TPsX, ArgsX), cpp_match_pattern(PatY, ArgsX, TPsY, [], _).
cpp_pattern_as_args([], _, []).
cpp_pattern_as_args([pack(_)|Ps], TPs, As) :- !, cpp_pattern_as_args(Ps, TPs, As).
cpp_pattern_as_args([P|Ps], TPs, [P|As]) :- cpp_pattern_as_args(Ps, TPs, As).
%% two passes, as the standard deduces: the deducible elements bind the parameters, then every NON-DEDUCED element
%% -- an alias template's template-id, a name qualified by a parameter (`typename T::x'), a decltype -- is
%% substituted, resolved and compared with its argument; a refusal in that resolution is no match, which is the
%% SFINAE of the detection idiom: `__detector<_Default, __void_t<_Op<_Args...>>, _Op, _Args...>' is chosen only
%% where `_Op<_Args...>' has a type
cpp_match_pattern(Ps, As, TPs, B0, B) :- cpp_match_deducible(Ps, As, TPs, B0, B00, Later), cpp_match_value_types(TPs, B00, B1), cpp_match_later(Later, TPs, B1), B = B1.
%% ... AND A TYPE PARAMETER THAT ONLY A VALUE PARAMETER'S TYPE NAMES IS DEDUCED FROM THE VALUE'S TYPE ([temp.deduct.type]/14; 1.6.214): `template <auto Key> struct KeyLess;
%% template <class T, class K, K T::*Key> struct KeyLess<Key>' over `&Emp::id' was chosen with no T, `unknown type name 'T'' in its body
cpp_match_value_types(TPs, B0, B) :- member(tparam(type, P, _), TPs), atom(P), \+ memberchk(P-_, B0), !, cpp_match_value_types_(TPs, TPs, B0, B).
cpp_match_value_types(_, B, B).
cpp_match_value_types_([], _, B, B).
cpp_match_value_types_([tparam(K, V, _)|Rs], TPs, B0, B) :- compound(K), K \= vpack(_), atom(V), memberchk(V-A, B0), member(tparam(type, P, _), TPs), atom(P), \+ memberchk(P-_, B0), cpp_names_in(K, P), !,
    catch(( cpp_value_type_of(A, T), cpp_match(K, T, TPs, B0, B1) ), error(not_lowered(_), _), fail), memberchk(P-_, B1), !, ( K = memptr(_, _, _) -> true ; T \= memptr(_, _, _) ), cpp_match_value_types_(Rs, TPs, B1, B).
cpp_match_value_types_([_|Rs], TPs, B0, B) :- cpp_match_value_types_(Rs, TPs, B0, B).
cpp_value_type_of(cast(T, _), T) :- !.
cpp_value_type_of(bool(_), base([], [bool])) :- !.
cpp_value_type_of(A, T) :- ccl_type_of(A, T0), T0 \== unknown, ccl_unref(T0, T).
cpp_match_deducible([], [], _, B, B, []).
cpp_match_deducible([pack(base(_, [typedef(P)]))], Args, TPs, B0, [P-pack(Args)|B0], []) :- memberchk(tparam(pack, P, _), TPs), !.
cpp_match_deducible([pack(id(P))], Args, TPs, B0, [P-pack(Args)|B0], []) :- memberchk(tparam(vpack(_), P, _), TPs), !.
cpp_match_deducible([pack(X)], Args, TPs, B0, B, []) :- cpp_match_packed(spec, X, Args, TPs, B0, B), !.   % (1.6.214)
cpp_match_deducible([P|Ps], [A|As], TPs, B0, B, Later) :-
    (   cpp_alias_through(P, TPs, P2) -> cpp_match_one(P2, A, TPs, B0, B1), Later = Later1   % AN ALIAS OF A CLASS TEMPLATE-ID IS TRANSPARENT ([temp.alias]/2): `__tuple_impl<__index_sequence<_Indx...>, _Tp...>' deduces _Indx through __integer_sequence<size_t, _Indx...> -- held non-deduced, the pattern never bound it and the tuple's base stayed the declared-only primary, an incomplete type
    ;   cpp_alias_to_param(P, TPs, P2) -> cpp_match_one(P2, A, TPs, B0, B1), Later = [P-A|Later1]
    ;   cpp_non_deduced(P, TPs) -> B1 = B0, Later = [P-A|Later1]
    ;   cpp_match_one(P, A, TPs, B0, B1), Later = Later1 ),
    cpp_match_deducible(Ps, As, TPs, B1, B, Later1).
%% ... AND AN ALIAS OF ITS OWN PARAMETER IS WHAT IT IS GIVEN ([temp.alias]/2; 1.6.218): libc++'s `tuple_size<__enable_if_tuple_size_imp<const _Tp, __enable_if_t<...>, decltype(tuple_size<_Tp>::value)>>'
%% is the specialization over `const _Tp', which deduces _Tp; the whole alias is asked again under the bindings, so that its other arguments' failures are no match. Held non-deduced it matched
%% nothing, and tuple_size_v<const std::tuple<int, int>> was no constant once `tuple<_Tp...>' no longer took a const tuple
cpp_alias_to_param(base(Q, [typedef(X)]), TPs, T2) :-
    cpp_template_id(X, N, UArgs), atom(N), \+ memberchk(tparam(template, N, _), TPs), cpp_alias_template(N),
    cpp_class_template(N, ATs, typedef(_, [var(_, base(Q0, [typedef(P)]), _)])), atom(P), memberchk(tparam(type, P, _), ATs), cpp_alias_binds(ATs, UArgs, B), memberchk(P-T1, B),
    cpp_is_type(T1), \+ cpp_non_deduced(T1, TPs), ( T1 = base(Q1, S) -> append([Q, Q0, Q1], Q3), sort(Q3, Q2), T2 = base(Q2, S) ; Q == [], Q0 == [], T2 = T1 ), !.
cpp_alias_through(base(Q, [typedef(X)]), TPs, base(Q, [typedef(X2)])) :-
    cpp_template_id(X, N, UArgs), atom(N), \+ memberchk(tparam(template, N, _), TPs), cpp_alias_template(N),
    cpp_alias_pattern(N, UArgs, X2), cpp_template_id(X2, N2, _), atom(N2), \+ cpp_alias_template(N2), !.   % ... to a CLASS template's id; an alias of an alias (`__index_sequence_for') stays non-deduced
%% A VECTOR ALIAS TEMPLATE IS TRANSPARENT TOO (0.162): libc++ 21's `template <class _Tp, size_t _Np> using __simd_vector
%% __attribute__((__ext_vector_type__(_Np))) = _Tp;' deduces its element and its lane count from a vector (cpp_match_one/5)
cpp_alias_through(base(Q, [typedef(X)]), TPs, base(Q, [vector(K, X2, E2)])) :-
    cpp_template_id(X, N, UArgs), atom(N), \+ memberchk(tparam(template, N, _), TPs), cpp_alias_template(N), cpp_vector_alias(N, UArgs, K, X2, E2), !.
cpp_non_deduced(base(_, [typedef(tmpl(N, _))]), TPs) :- atom(N), \+ memberchk(tparam(template, N, _), TPs), cpp_alias_template(N), !.
cpp_non_deduced(base(_, [typedef(scoped(_, tmpl(N, _)))]), TPs) :- atom(N), \+ memberchk(tparam(template, N, _), TPs), cpp_alias_template(N), !.
cpp_non_deduced(base(_, [typedef(scoped(Path, _))]), TPs) :- cpp_path_dependent(Path, TPs), !.   % a qualified name whose nested-name-specifier names a parameter ANYWHERE, inside a template-id segment included ([temp.deduct.type]/5.1): libc++ 18's `basic_format_context<typename __retarget_buffer<_CharT>::__iterator, _CharT>' was resolved in the first pass with _CharT free, and the buffer's constraint refused every format context (test/cpp/run/ndpath.cpp)
cpp_non_deduced(base(_, [decltype(_)]), _).
cpp_non_deduced(P, TPs) :- \+ cpp_is_type(P), P \= id(_), P \= pack(_), member(tparam(_, Q, _), TPs), atom(Q), cpp_names_in(P, Q), !.   % A VALUE PATTERN NAMING A PARAMETER is evaluated once the others bind it, as C++ has it ([temp.deduct.type]/5): `sizeof(__default_three_way_comparator<_LHS, _RHS>) >= 0' compared raw folded to true for every pair of types
cpp_match_later([], _, _).
cpp_match_later([P-A|Ls], TPs, B) :- cpp_subst(P, B, P1),
    ( \+ ( member(tparam(_, Q, _), TPs), cpp_names_in(P1, Q) ) -> true ; cpp_trace(later_free(P1)), fail ),   % a parameter still free in it: no match
    (   cpp_is_type(P1)
    ->  ( catch(cpp_type(P1, T), error(not_lowered(W), _), ( cpp_trace(later_refused(W)), fail )) -> true ; cpp_trace(later_failed(P1)), fail ),
        ( cpp_same_type(T, A) -> true ; cpp_trace(later_differs(T, A)), fail )
    ;   ( catch(cpp_targ_value(P1, V), error(not_lowered(W), _), ( cpp_trace(later_refused(W)), fail )) -> true ; cpp_trace(later_failed(P1)), fail ),   % a value: evaluated under the bindings, a refusal in it no match (SFINAE)
        ( cpp_same_value(V, A) -> true ; cpp_trace(later_differs(V, A)), fail ) ),
    cpp_match_later(Ls, TPs, B).
cpp_match_one(base(Q, [typedef(P)]), A, TPs, B0, B) :- memberchk(tparam(type, P, _), TPs), !,
    cpp_pattern_quals(Q, A, A1),                                                     % `numeric_limits<const _Tp>' matches only a CONST argument, and binds _Tp to it WITHOUT the const -- the qualifiers were ignored, so it matched everything and the class derived from itself
    ( memberchk(P-A0, B0) -> cpp_same_type(A0, A1), B = B0 ; B = [P-A1|B0] ).
cpp_match_one(base(_, [typedef(P)]), tname(X), TPs, B0, B) :- memberchk(tparam(template, P, _), TPs), !, \+ cpp_ttp_refuses(P, X, TPs), ( memberchk(P-A0, B0) -> A0 == tname(X), B = B0 ; B = [P-tname(X)|B0] ).
cpp_match_one(base(_, [typedef(X)]), tname(X), _, B, B) :- !.
cpp_match_one(id(P), A, TPs, B0, B) :- memberchk(tparam(K, P, _), TPs), \+ memberchk(K, [type, pack, template]), !, ( memberchk(P-A0, B0) -> cpp_same_value(A0, A), B = B0 ; B = [P-A|B0] ).
cpp_match_one(base(Q, [typedef(tmpl(N, Sub))]), A, TPs, B0, B) :- !, cpp_spec_cv_same_type(Q, A), cpp_match_tmpl(N, Sub, A, TPs, B0, B).
cpp_match_one(base(Q, [typedef(scoped(_, tmpl(N, Sub)))]), A, TPs, B0, B) :- !, cpp_spec_cv_same_type(Q, A), cpp_match_tmpl(N, Sub, A, TPs, B0, B).
cpp_match_one(ptr(Q, X), A, TPs, B0, B) :- !, ccl_resolve_type(A, A1), A1 = ptr(QA, Y), cpp_spec_cv_same(Q, QA), cpp_match_one(X, Y, TPs, B0, B).   % ... AND ITS OWN QUALIFIERS (1.6.196; [temp.deduct.type]/8): `X<U *>' took `X<int *const>', whose specialization is `X<const U>' or the primary
cpp_match_one(ref(_, X), A, TPs, B0, B) :- !, A = ref(_, Y), cpp_match_one(X, Y, TPs, B0, B).
cpp_match_one(rref(_, X), A, TPs, B0, B) :- !, A = rref(_, Y), cpp_match_one(X, Y, TPs, B0, B).
cpp_match_one(arr(K, X), A, TPs, B0, B) :- !, ccl_resolve_type(A, A1), A1 = arr(KA, Y), cpp_match_bound_one(K, KA, TPs, B0, B1), cpp_match_one(X, Y, TPs, B1, B).   % ... AND ITS BOUND (0.167): `formatter<_CharT[_Size], _CharT>' over `char[2]' binds `_Size = 2', which libc++'s character-array formatter reads; `T[]' takes no bounded array, `T[N]' no unbounded one
cpp_match_one(memptr(CP, QP, X), A, TPs, B0, B) :- !, ccl_resolve_type(A, memptr(CA, QA, Y)), cpp_spec_cv_same(QP, QA),   % `_Rp (_Cp::*)(_A1)': __weak_result_type specializes over every member-function shape
    cpp_match_one(base([], [typedef(CP)]), base([], [typedef(CA)]), TPs, B0, B1), cpp_match_one(X, Y, TPs, B1, B).
%% A FUNCTION TYPE as a pattern, `_Rp(_ArgTypes...)' ([temp.deduct.type]/8: the return type and the parameter
%% types are deduced elements of their own) -- which is the whole of how <functional> is written: std::function,
%% __value_func, __policy_func, __func and __alloc_func are each a primary template declared and never defined
%% beside one partial specialization over a function type, and without this clause every one of them fell to the
%% primary and the instance was an incomplete type. A trailing parameter pack takes every parameter type left.
cpp_match_one(fn(R, Ps, V), A, TPs, B0, B) :- !, ccl_resolve_type(A, A1), A1 = fn(RA, PsA, VA), cpp_match_fn_mark(V, VA, TPs, B0, B00),
    cpp_match_one(R, RA, TPs, B00, B1), cpp_match_fparams(Ps, PsA, TPs, B1, B).
cpp_match_one(base(_, [typedef(scoped(Path, N))]), A, _, B, B) :- atom(N), \+ cpp_is_type(A), catch(cpp_enumerator(Path, N, V), _, fail), !, cpp_same_value(int(V), A).   % A SCOPED ENUMERATOR READ AS A TYPE (0.133): the reader takes `range_format::map' for a type, its last name a known template (std::map), and libc++ 21's `__range_default_formatter<range_format::map, _Rp, _CharT>' never matched `format_kind<map<...>>', 1 -- std::format of a map met the primary, declared and not defined
cpp_match_one(base(_, [vector(K, X, E)]), A, TPs, B0, B) :- !, ccl_resolve_type(A, base(_, [vec(K, N, AE)])), cpp_vector_count(K, N, AE, V),   % a vector's element and lane count (0.162)
    cpp_match_one(X, int(V), TPs, B0, B1), cpp_match_one(E, AE, TPs, B1, B).
cpp_match_one(P, A, _, B, B) :- cpp_is_type(P), !, cpp_same_type(P, A).
cpp_match_one(P, A, _, B, B) :- cpp_same_value(P, A).
%% ... a template-id's too: `Te<0, Tu<H, T...>>' took `Te<0, const Tu<int>>', whose specialization is `Te<N, const T>', libc++'s tuple_element of a const tuple
cpp_spec_cv_same_type(Q, A) :- ( A = base(QA, _) -> cpp_spec_cv_same(Q, QA) ; true ).
cpp_spec_cv_same(Q, QA) :- forall(member(W, [const, volatile]), ( memberchk(W, Q) -> memberchk(W, QA) ; \+ memberchk(W, QA) )).
%% a function type's mark matches the argument's, AND ITS `noexcept(i)' DEDUCES i ([temp.deduct.type]/8, P0012; 0.205): true
%% where the argument's type is noexcept, false where it is not, the rest of the marks alike -- `template <bool B> int
%% callp(void (*)() noexcept(B))' called with a function's name was no_matching_template, B deduced from nothing
cpp_match_fn_mark(V, VA, _, B, B) :- V = VA, !.
cpp_match_fn_mark(V, VA, TPs, B0, B) :- nonvar(V), V = q(W, Qs), select(nxif(id(P)), Qs, Qs1), atom(P),
    memberchk(tparam(K, P, _), TPs), \+ memberchk(K, [type, pack, template]), !,
    ( nonvar(VA), VA = q(WA, QsA0) -> true ; WA = VA, QsA0 = [] ),
    ( select(noexcept, QsA0, QsA) -> A = bool(true) ; QsA = QsA0, A = bool(false) ), W = WA, Qs1 = QsA,
    ( memberchk(P-A0, B0) -> cpp_same_value(A0, A), B = B0 ; B = [P-A|B0] ).
%% an array pattern's bound against the argument's (0.167): an unbounded pattern takes only an unbounded array, a value
%% parameter binds the folded bound, any other bound compares as a value
cpp_match_bound_one(none, KA, _, B, B) :- !, KA == none.
cpp_match_bound_one(_, none, _, _, _) :- !, fail.
cpp_match_bound_one(id(P), KA, TPs, B0, B) :- memberchk(tparam(K, P, _), TPs), \+ memberchk(K, [type, pack, template]), !,
    ( catch(once(ccl_const_eval(KA, V)), _, fail), integer(V) -> A = int(V) ; A = KA ), ( memberchk(P-A0, B0) -> cpp_same_value(A0, A), B = B0 ; B = [P-A|B0] ).
cpp_match_bound_one(K, KA, _, B, B) :- ( catch(once(ccl_const_eval(K, V1)), _, fail), catch(once(ccl_const_eval(KA, V2)), _, fail) -> V1 =:= V2 ; true ).
cpp_pattern_quals([], A, A) :- !.
cpp_pattern_quals(Q, base(Q0, S), base(Q1, S)) :- forall(member(X, Q), memberchk(X, Q0)), findall(Y, ( member(Y, Q0), \+ memberchk(Y, Q) ), Q1).
cpp_pattern_quals(Q, arr(N, E), arr(N, E1)) :- cpp_pattern_quals(Q, E, E1).   % an array's are its elements' ([basic.type.qualifier]/3)
cpp_pattern_quals(Q, ptr(Q0, X), ptr(Q1, X)) :- forall(member(W, Q), memberchk(W, Q0)), subtract(Q0, Q, Q1).   % `const U' over `int *const' (1.6.196)
cpp_pattern_quals(Q, memptr(C, Q0, X), memptr(C, Q1, X)) :- forall(member(W, Q), memberchk(W, Q0)), subtract(Q0, Q, Q1).   % (1.6.285)
cpp_match_tmpl(N, Sub, A, TPs, B0, B) :- memberchk(tparam(template, N, _), TPs), !,               % `_Sp<_Tp, _Args...>': the template deduced too (tname)
    cpp_instance_of(A, N1, SubArgs), \+ cpp_ttp_refuses(N, N1, TPs), ( memberchk(N-tname(N0), B0) -> N0 == N1, B1 = B0 ; B1 = [N-tname(N1)|B0] ), ( nb_getval('$cpp_in_lib', no) -> \+ cpp_ttp_strict(N, N1, TPs), cpp_fill_pattern(N1, Sub, SubArgs, Sub1) ; Sub1 = Sub ), cpp_match_pattern(Sub1, SubArgs, TPs, B1, B).   % (its template's own defaults after the written ones, `X<TT<T>>' of a `P<int>' of two parameters, 1.6.300)
cpp_match_tmpl(N, Sub, A, TPs, B0, B) :- cpp_instance_of(A, N, SubArgs), cpp_fill_pattern(N, Sub, SubArgs, Sub1), cpp_match_pattern(Sub1, SubArgs, TPs, B0, B).
%% ... and a parameter that is no pack does not stand for a pack in a specialization's pattern, as clang++ has it: `X<TT<T>>' of a `template <class> class TT' takes no instance of a `template <class... Ts> struct Tu'
cpp_ttp_strict(N, N1, TPs) :- memberchk(ttp(N, In), TPs), is_list(In), cpp_class_template(N1, XAll, _), cpp_targs_params(In, IPs), cpp_targs_params(XAll, XPs), cpp_ttp_strict_lists(IPs, XPs), !.
cpp_ttp_strict_lists(IPs, XPs) :- nth0(I, XPs, tparam(K, _, _)), cpp_pack_kind(K), nth0(J, IPs, tparam(K1, _, _)), J >= I, \+ cpp_pack_kind(K1), !.
%% A TEMPLATE-ID IN A PATTERN NAMES THE SPECIALIZATION WITH ITS DEFAULTS ([temp.arg]/2): `basic_string<_CharT>' is
%% `basic_string<_CharT, char_traits<_CharT>, allocator<_CharT>>', so the pattern is filled from the primary's
%% defaults, substituted with the pattern's own elements, before it meets an instance's full argument list --
%% libc++'s `__format::__enable_insertable<basic_string<_CharT>>' matched no string, a back_insert_iterator over
%% one was no container's and std::format wrote into a `__writer_container<void>' (test/cpp/run/tmpldefaults.cpp)
cpp_fill_pattern(N, Sub, Args, Sub1) :- length(Sub, LS), length(Args, LA), LS < LA, \+ memberchk(pack(_), Sub),
    catch(cpp_template(N, TPs0, _), _, fail), cpp_plain_tparams(TPs0, TPs), length(TPs, LT), LT >= LA,
    cpp_fill_pattern_(TPs, Sub, LA, [], Sub1), !.
cpp_fill_pattern(_, Sub, _, Sub).
cpp_fill_pattern_(_, _, 0, _, []) :- !.
cpp_fill_pattern_([tparam(_, P, _)|Ts], [E|Es], K, B, [E|Fs]) :- !, K1 is K - 1, cpp_fill_pattern_(Ts, Es, K1, [P-E|B], Fs).
cpp_fill_pattern_([tparam(_, P, D)|Ts], [], K, B, [E|Fs]) :- D \== none, cpp_subst(D, B, E), K1 is K - 1, cpp_fill_pattern_(Ts, [], K1, [P-E|B], Fs).
cpp_match_fparams([], [], _, B, B).
cpp_match_fparams([param(pack(base(_, [typedef(P)])), _)], As, TPs, B0, [P-pack(Ts)|B0]) :-
    memberchk(tparam(pack, P, _), TPs), !, cpp_param_types(As, Ts).
cpp_match_fparams([param(pack(Pat), _)], As, TPs, B0, B) :- cpp_param_types(As, Ts), catch(cpp_match_packed(targs, Pat, Ts, TPs, B0, B), error(not_lowered(_), _), fail), !.   % `R(Bx<A>...)' (1.6.214)
cpp_match_fparams([param(P, _)|Ps], [param(A, _)|As], TPs, B0, B) :- cpp_match_one(P, A, TPs, B0, B1), cpp_match_fparams(Ps, As, TPs, B1, B).
%% an argument that is an instance of N: its arguments as they were bound
cpp_instance_of(base(_, [S]), N, Args) :- cpp_tag_name(S, Name), atom(Name), '$cpp_inst'(Name, inst(N, Args)), !.   % AN INSTANCE RESOLVED TO ITS STRUCT SPEC IS THE INSTANCE STILL (0.93): libc++ 18's `__make_tuple_types' asks `__make_tuple_types_flat<__remove_cv_t<__libcpp_remove_reference_t<_Tp>>, ...>', and the builtin hands the tuple's instance back as `struct('tuple.int_r', Ms)' -- against which the pattern `_Tuple<_Types...>' matched nothing, so the instance was incomplete and `__apply_quals' a template without a body
cpp_instance_of(base(_, [typedef(Name)]), N, Args) :- atom(Name), '$cpp_inst'(Name, inst(N, Args)), !.
cpp_instance_of(base(_, [typedef(X)]), N, Args) :- cpp_template_id(X, N, Args0), cpp_targ_values(Args0, Args).
cpp_instance_of(base(_, [typedef(X)]), N, Args) :- atom(X), \+ '$cpp_inst'(X, _), catch(ccl_typedef_of(X, T), _, fail), \+ T = base(_, [typedef(X)]), cpp_instance_of(T, N, Args).   % ... AND AN ALIAS OF ONE IS IT (1.6.68): `using VS = std::variant<int, long>;' at file scope, and `std::variant_size<VS>::value' matched no specialization, `use of undeclared identifier 'value''
cpp_same_type(A, B) :- cpp_type(A, A1), cpp_type(B, B1), ccl_resolve_type(A1, A2), ccl_resolve_type(B1, B2), ( cpp_unnamed_tag(A2), cpp_unnamed_tag(B2) -> cpp_unnamed_name(A1, U1), cpp_unnamed_name(B1, U2), U1 == U2, cpp_same_quals(A2, B2) ; cpp_class_of_type(A2, C1), cpp_class_of_type(B2, C2) -> C1 == C2, cpp_same_quals(A2, B2) ; A2 == B2 -> true ; cpp_type_key(A2, K), cpp_type_key(B2, K2), K == K2 -> true ; cpp_same_compound(A2, B2) ).   % ... and two other types by the KEY an instance is named by (0.109): `is_same_v<common_reference_t<int &, const int &>, const int &>' was false where `same<...>' took one instance   % two class types are the same by CLASS: a struct spec resolved by one road carries its members one way and by another another, and `is_same<__remove_const_ref_t<const piecewise_construct_t &>, piecewise_construct_t>' was false
%% ... and two tags of no name are told apart by the typedefs that name them ([dcl.typedef]/4; 1.6.214): `template <> struct Tr<P2>' over `typedef struct { int a, b; } P2;' was `Tr<Lvl>',
%% Lvl another such typedef's, an enumeration's even, and `is_same' of two such structs was true, with no word
cpp_unnamed_tag(base(_, [S])) :- compound(S), S =.. [F, Tag|_], memberchk(F, [struct, union, enum, enum_class]), atom(Tag), sub_atom(Tag, 0, _, _, anon), !.
cpp_unnamed_name(T, N) :- T = base(_, [typedef(X)]), atom(X), catch(ccl_typedef_of(X, T1), _, fail), !, ( T1 = base(_, [typedef(Y)]), Y \== X -> cpp_unnamed_name(T1, N) ; N = X ).
cpp_unnamed_name(T, T).
%% ... and a reference, a pointer or an array is the same as one of its shape whose referent is the same type
%% (0.112): the resolution does not reach under a reference, so `const uint32_t &' and `const unsigned &' keyed apart and
%% `is_same_v<common_reference_t<const unsigned &, uint32_t &>, const unsigned &>' was false
cpp_same_compound(ref(Q1, X), ref(Q2, Y)) :- !, msort(Q1, S), msort(Q2, S), cpp_same_type(X, Y).
cpp_same_compound(rref(Q1, X), rref(Q2, Y)) :- !, msort(Q1, S), msort(Q2, S), cpp_same_type(X, Y).
cpp_same_compound(ptr(Q1, X), ptr(Q2, Y)) :- !, msort(Q1, S), msort(Q2, S), cpp_same_type(X, Y).
cpp_same_compound(arr(N1, X), arr(N2, Y)) :- ( N1 == N2 -> true ; ccl_const_eval(N1, V), ccl_const_eval(N2, V) ), cpp_same_type(X, Y).
cpp_same_quals(base(Q1, _), base(Q2, _)) :- !, sort(Q1, S1), sort(Q2, S2), S1 == S2.
cpp_same_quals(memptr(_, Q1, _), memptr(_, Q2, _)) :- !, \+ ( member(X, [const, volatile]), ( memberchk(X, Q1) -> \+ memberchk(X, Q2) ; memberchk(X, Q2) ) ).   % (1.6.285)
cpp_same_quals(_, _).
cpp_same_value(A, B) :- cpp_value_of(A, VA), cpp_value_of(B, VB),
    ( VA == VB -> true ; number(VA), number(VB) -> VA =:= VB ; catch(ccl_w_cmp(VA, VB, =), _, fail) ).   % a value past 2^60 is big(Atom) -- decimal when computed, hex when written so -- and no number to compare: `span<_Tp, dynamic_extent>' is `span<_Tp, 18446744073709551615>' (0.117)
%% ... the value of a pattern element or an argument: the one evaluator's, else the template argument's own road (cpp_targ_value) -- `dynamic_extent' is `inline constexpr size_t
%% dynamic_extent = numeric_limits<size_t>::max()', a name whose value only a constexpr call gives
cpp_value_of(E, V) :- ( ccl_const_eval(E, V0) -> V = V0 ; E = bool(X) -> ( X == true -> V = 1 ; V = 0 )
    ; nonvar(E), E = cast(ET, X), cpp_enum_type(ET) -> cpp_value_of(X, V)   % an enumeration's typed value (0.203): its number
    ; catch(cpp_targ_value(E, A), error(not_lowered(_), _), fail), ( A = int(V0) -> V = V0 ; A = bool(X) -> ( X == true -> V = 1 ; V = 0 ) ; A = cast(ET, X), cpp_enum_type(ET) -> cpp_value_of(X, V) ) ).   % a scoped enumerator's value is its enum's typed value (0.203)
%% a variable template's instance: the initializer under the bindings, a constant where it folds
cpp_instantiate_variable(N, Args, E) :- ground(Args), '$cpp_vtm'(N, A0, E0), A0 == Args, !, E = E0.   % A VARIABLE TEMPLATE'S VALUE IS REMEMBERED (0.112): one instance per arguments -- `is_convertible_v' was evaluated 1031 times over libc++'s ranges, 35 instances in all
%% ... AN ARGUMENT THAT NOTHING DECLARES YET, A TEMPLATE'S OWN TYPEDEF ASKED AT ITS DEFINITION, MAKES NO OBJECT AND SAYS NO WORD (1.6.214; [temp.dep.type]): `using pointer = typename Traits<T>::type; int m[sz<pointer>];'
%% of a class template is walked by the rules of a definition before any instance, and `template <class T> constexpr int sz = sizeof(T);' over the name `pointer' alone was no constant there, so an object of the
%% program, whose initializer the lowering refused: `not lowered yet: global_init(sizeof_type(...))', valid C++
cpp_instantiate_variable(N, Args, E) :- member(A, Args), cpp_raw_type(A), cpp_lib_origin(N, no), !, ( nb_current('$cpp_warns', Ws) -> true ; Ws = [] ),
    ( catch(cpp_vt_in_class(N, cpp_instantiate_variable_(N, Args, raw, E)), X, true) -> true ; X = error(not_lowered(variable_template_not_constant(N)), _) ), nb_setval('$cpp_warns', Ws), ( nonvar(X) -> throw(X) ; true ).
cpp_instantiate_variable(N, Args, E) :- cpp_vt_open(Vt), ( catch(cpp_vt_in_class(N, cpp_instantiate_variable_(N, Args, no, E)), X, ( nb_setval('$cpp_vt_now', Vt), throw(X) )) -> nb_setval('$cpp_vt_now', Vt) ; nb_setval('$cpp_vt_now', Vt), fail ), ( ground(Args) -> assertz('$cpp_vtm'(N, Args, E)) ; true ).
%% ... a variable template's instance is being made: a requirement in its initializer that does not hold is false, no error of the program (1.6.219, cpp_req_hard/3)
cpp_vt_open(Vt) :- ( nb_current('$cpp_vt_now', Vt) -> true ; Vt = no ), nb_setval('$cpp_vt_now', yes).
cpp_instantiate_variable_(N, Args, Obj, E) :-
    ( cpp_class_template(N, TPs9, declaration(L9, Sto9, DB9, [var(V9, VT9, Init9)])) -> true ; cpp_refuse(0, template_without_body(N)) ),
    (   Sto9 == extern, Init9 == none, '$cpp_tmpl'(N, TPs, declaration(L0, Sto0, DB0, [var(_, VT, Init)])), \+ ( Sto0 == extern, Init == none ) -> true   % the definition after an `extern' declaration (1.6.285): the object was another unit's, and read as zero
    ;   d(TPs, L0, Sto0, DB0, VT, Init) = d(TPs9, L9, Sto9, DB9, VT9, Init9), V9 = V9 ),
    cpp_bind_targs(TPs, Args, B), cpp_full_args(TPs, B, FullArgs),
    ( cpp_pick_spec(N, FullArgs, SB, declaration(L1, Sto1, DB1, [var(_, SVT, SInit)])) -> cpp_subst(SInit, SB, I1), VB = SB, VT1 = SVT, L = L1, DB = DB1, ( SB == [], Sto1 == none -> Sto = none ; Sto1 == static -> Sto = static ; Sto = inline )
    ; cpp_subst(Init, B, I1), VB = B, VT1 = VT, L = L0, DB = DB0, ( Init == none, Sto0 == static, catch('$cpp_nested_tmpl'(_, _, N), _, fail) -> Sto = extern ; Sto0 == static, \+ catch('$cpp_nested_tmpl'(_, _, N), _, fail) -> Sto = static ; Sto = inline ) ),
    ( Obj == raw -> cpp_vt_made(N, Args, Obj, TPs, B, v(VT1, VB, I1, L, Sto, DB), E) ; cpp_vt_making(N, TPs, B, L, VT1, cpp_vt_made(N, Args, Obj, TPs, B, v(VT1, VB, I1, L, Sto, DB), E)) ).
cpp_vt_made(N, Args, Obj, TPs, B, v(VT1, VB, I1, L, Sto, DB), E) :-
    (   Obj \== raw, cpp_vt_object_type(N, VT1, VB, I1, Obj, OT) -> cpp_vt_object(N, TPs, B, d(L, Sto, DB, OT, I1), E)
    ;   catch(cpp_vt_value(N, Args, VT1, VB, I1, E), Ex, true), ( var(Ex) -> true ; Ex = error(not_lowered(variable_template_not_constant(_)), _), Obj \== raw, cpp_vt_object_type(N, VT1, VB, I1, yes, OT) -> cpp_vt_object(N, TPs, B, d(L, Sto, DB, OT, I1), E) ; throw(Ex) ) ).   % ... and a constant one that has no value of its own, `constexpr Q qv{N};' over a constructor
%% ... A VARIABLE TEMPLATE'S INSTANCE IS A CONTEXT OF WHAT ITS INITIALIZER ASKS (1.6.285; Sema::InstantiateVariableDefinition): an error of the initializer stands at the template's line, with
%% `in instantiation of variable template specialization 'v<S>' requested here' and what asked it, and one that names itself without end is counted (cpp_fn_deep/2)
cpp_vt_making(N, TPs, B, L, VT, G) :- nb_getval('$cpp_in_lib', no), cpp_lib_origin(N, no), integer(L), L > 0, catch(cpp_instance_name(N, TPs, B, Nm), _, fail), atom(Nm), nb_getval('$cpp_making', M0), \+ memberchk(Nm, M0), !,
    cpp_inst_asked(Nm, M0), ( catch('$cpp_vt_inst'(Nm, _, _, _), _, fail) -> true ; assertz('$cpp_vt_inst'(Nm, N, TPs, B)) ), ( catch('$cpp_static_inst'(Nm, _), _, fail) -> true ; ( cpp_vt_const(VT) -> K = now ; K = late ), assertz('$cpp_static_inst'(Nm, K)) ), nb_setval('$cpp_making', [Nm|M0]),
    ( catch(( cpp_fn_deep(vt(N), M0), cpp_at_line(L, G) ), E, ( nb_setval('$cpp_making', M0), ( cpp_inst_erred(E, Nm) -> true ; true ), throw(E) )) -> nb_setval('$cpp_making', M0) ; nb_setval('$cpp_making', M0), fail ).
cpp_vt_making(_, _, _, _, _, G) :- call(G).
cpp_vt_value(N, Args, VT1, VB, I1, E) :-
    cpp_expr(none, I1, I2), cpp_trace(vartmpl(N, Args, I2)), ( I2 = bool(_) -> E = I2 ; ccl_const_eval(I2, V) -> cpp_vt_typed_value(VT1, VB, I2, V, E) ; cpp_eval_constant(I2, V) -> cpp_vt_typed_value(VT1, VB, I2, V, E) ; cpp_object_value(I2) -> E = I2 ; cpp_braced_object(I2, VT1, VB, E0) -> E = E0 ; cpp_vt_floating(VT1, VB, I2, E0) -> E = E0 ; nb_getval('$cpp_in_lib', no), catch(cpp_ce_value(I2, V), _, fail), integer(V) -> cpp_vt_typed_value(VT1, VB, I2, V, E) ; cpp_trace(vartmpl_not_constant(I2)),   % (a member's call over a constant, 1.6.285)
        cpp_refuse(0, variable_template_not_constant(N)) ).
%% A VARIABLE TEMPLATE'S INSTANCE THAT IS NO CONSTANT IS AN OBJECT (1.6.196; [temp.pre]/1, [temp.inst]): `template <class T> T gv = T(5);' and `gv<int> = 7;', `++cnt<3>',
%% `&cnt<3>' were `not lowered yet: lvalue(int(5))', and `gv<int>' read after a write through another name its initializer. It is an inline
%% object of the program by clang++'s symbol, `_Z2gvIiE', made where it is first named; a full specialization's a definition of its own. The program's
%% templates alone: a library's are values
cpp_vt_object_type(N, VT1, B, I, K, T) :- cpp_lib_origin(N, no), cpp_subst(VT1, B, VT2), cpp_storage_off(VT2, VT3),
    ( cpp_has_auto(VT3) -> ( cpp_vt_type(VT1, B, I, T) -> true ; catch(cpp_unevaluated(cpp_expr(none, I, I9)), _, fail), cpp_vt_type(VT1, B, I9, T), \+ ( cpp_class_of_type(T, CT), atom(CT), sub_atom(CT, 0, _, _, 'lambda.') ) )   % (an auto one's by its walked initializer, a template's call or a lambda called in place, 1.6.294: `template <class T> constexpr auto lut = [] { std::array<T, 4> a{}; ... return a; }();')
    ; cpp_type(VT3, T0), cpp_size_by_init(T0, I, T) ), \+ T = fn(_, _, _),
    ( K == yes -> true ; \+ cpp_vt_const(T) -> true ; cpp_class_of_type(T, C), cpp_has_ctors(C) ), !.   % an array of constants is an object too, `arr<4>[1]', and one that a constructor makes
%% ... AND A CONSTANT ONE WHOSE ADDRESS IS TAKEN: `&pi<double>', which was the address of its value's temporary
cpp_vt_address(X, E) :- nb_getval('$cpp_in_lib', no), ( X = tmpl(N, As) ; X = scoped(P, tmpl(N, As)) ), atom(N),
    ( X = tmpl(_, _) -> ( cpp_nested_template(N, K) -> true ; K = N ) ; cpp_member_vt(P, N, K) -> true ; cpp_ns_key(P, N, K) -> true ; K = N ), cpp_variable_template(K), cpp_lib_origin(K, no),
    cpp_targ_values(As, Args), cpp_vt_in_class(K, cpp_instantiate_variable_(K, Args, yes, E)), E = id(_), !.
cpp_vt_const(base(Q, _)) :- ( memberchk(const, Q) ; memberchk(constexpr, Q) ), !.
cpp_vt_const(ptr(Q, _)) :- ( memberchk(const, Q) ; memberchk(constexpr, Q) ), !.
cpp_vt_const(memptr(_, Q, _)) :- ( memberchk(const, Q) ; memberchk(constexpr, Q) ), !.   % (1.6.285)
cpp_vt_const(ref(_, _)).
cpp_vt_const(rref(_, X)) :- ( nb_getval('$cpp_in_lib', yes) -> true ; cpp_type_const(X) ).   % (a temporary that the instance names is an object, 1.6.282)
%% ... the declaration's base of an instance, whose `constexpr' lets a constant expression read it
cpp_vt_base(DB, T, B) :- ( ( T = ptr(_, X) ; T = arr(_, X) ) -> cpp_vt_base(DB, X, B) ; DB = base(DQ, _), memberchk(constexpr, DQ), T = base(Q, S) -> B = base([constexpr|Q], S) ; B = T ).
cpp_vt_object(N, TPs, B, d(L, Sto0, DB, T, I), id(Name)) :- cpp_instance_name(N, TPs, B, Name),
    (   cpp_instance_done(Name) -> true
    ;   cpp_instance_note(Name, N), ccl_gdeclare([Name-T]), ( catch(cpp_vt_symbol(N, Sto0, TPs, B, Sym), _, fail) -> ( Sym == internal -> Sto = static ; Sto = Sto0, cpp_ita_sym_put(Name, Sym) ) ; Sto = Sto0 ),
        \+ \+ cpp_as_lib(no, cpp_isolated(cpp_vt_in_class(N, ( cpp_vt_base(DB, T, TB), cpp_item(declaration(L, Sto, TB, [var(Name, T, I)]), Items), cpp_add_instance_items(Items) )))) ).
cpp_vt_symbol(N, Sto, TPs, B, Sym) :- cpp_ita_tparams(TPs, 0, _), cpp_ita_bound_args(TPs, B, Args),
    ( '$cpp_nested_tmpl'(C, M, N) -> cpp_ita_prog_class(C, _, Path, Chain) ; cpp_plain_ns_name(N, M, Path), Chain = [] ),
    (   memberchk('$anon', Path) -> Sym = internal
    ;   ( Path == [], Chain == [] -> C1 = '', T1 = '', Subs1 = [], A = '_Z', Z = 'E' ; cpp_ita_ns(Path, '', '', [], C0, T0, Subs0), cpp_ita_chain(Chain, C0, T0, Subs0, C1, T1, Subs1), A = '_ZN', Z = 'EE' ),
        ccl_byte_length(M, K0), ( Sto == static -> atom_concat('L', K0, K) ; K = K0 ), atomic_list_concat([C1, K, M], C2), cpp_ita_level(C2, T1, K, M, Subs1, T2, Subs2), cpp_ita_fn_targs(TPs, Args, Subs2, AText, _), atomic_list_concat([A, T2, 'I', AText, Z], Sym) ).
%% a member variable template's instance in its class's scope (cpp_nested_vt_put/6)
cpp_vt_in_class(N, G) :- ( atom(N), sub_atom(N, _, _, _, '.'), catch('$cpp_nested_tmpl'(C, _, N), _, fail) -> cpp_in_class(C, G) ; G ).
%% A VARIABLE TEMPLATE'S VALUE OF ITS DECLARED TYPE (0.199): `template <auto N> constexpr auto w = N;' over 'b' a char,
%% `tuple_size_v<T>' a size_t; the value was an int whatever the variable's type
cpp_vt_typed_value(VT0, B, I2, V, E) :- integer(V), catch(( cpp_vt_type(VT0, B, I2, T), ( cpp_value_lit(T, V, E0) -> true ; cpp_enum_value_lit(T, V, E0) ) ), _, fail), !, E = E0.
cpp_vt_typed_value(_, _, _, V, int(V)).
%% the declared type substituted, a placeholder the initializer's type (its top-level qualifiers off) under the declaration's own
cpp_vt_type(VT0, B, I2, T) :- cpp_subst(VT0, B, VT1), cpp_storage_off(VT1, VT2),
    (   VT2 = base(Q0, [auto]) -> ( memberchk(decltype_auto, Q0) -> Q = [] ; Q = Q0 ), ccl_type_of(I2, IT), IT \== unknown, ccl_resolve_type(IT, R),
        ( R = base(_, Sp) -> R1 = base([], Sp) ; R = ptr(_, PE) -> R1 = ptr([], PE) ; R1 = R ), ccl_add_quals(Q, R1, T)
    ;   ( VT2 = ref(QR, base(Q0, [auto])) -> K = l ; VT2 = rref(QR, base(Q0, [auto])), K = r ) -> cpp_expr(none, I2, I3), cpp_arg_type(I3, IT0), IT0 \== unknown, ccl_unref(IT0, IT1), ( Q0 == [] -> X = IT1 ; ccl_add_quals(Q0, IT1, X) ),   % a reference's, `template <int I> auto &nth = o[I];' (1.6.282)
        ( K == r, \+ cpp_lvalue(I3) -> T = rref(QR, X) ; T = ref(QR, X) )
    ;   \+ cpp_has_auto(VT2), cpp_type(VT2, T) ).
%% A FLOATING VALUE (0.201): <numbers>' `template <floating_point _Tp> inline constexpr _Tp pi_v<_Tp> = 3.141592653589793238462643383279502884L;'
%% -- the evaluator holds no floating value, so the instance is its initializer converted to the variable's type, a constant the lowering folds
%% (ir_fp_value/2, as a floating static's, cpp_static_floating/4); `std::numbers::pi' was refused `variable_template_not_constant(pi_v)'
cpp_vt_floating(VT0, B, I2, cast(T, I2)) :- catch(( cpp_vt_type(VT0, B, I2, T), ir_fp_global(T, _), ir_fp_value(cast(T, I2), _) ), _, fail), !.
%% A VALUE THAT IS A LAMBDA CALLED IN PLACE (0.133): libc++ 21 writes `template <class _Rp> constexpr range_format
%% format_kind = [] { ... }();' and its specialization for an input range the same way, a lambda whose body chooses by
%% `if constexpr' -- the constraint of the range formatter, so `std::format("{}", v)' of a vector met the primary
%% `formatter', which has no `parse'. Desugared, the value is a statement expression: the closure, a temporary, then
%% the call of its `operator()' over the temporary's address -- which the evaluator runs, as it runs a constexpr
%% function's body (`cpp_eval_reduce' on `stmt_expr'), with a budget of its own when it is the outermost fold.
cpp_eval_constant(E, V) :- E = stmt_expr(_), cpp_fold_depth(D), ( D == 0 -> nb_setval('$cpp_eval_steps', 0) ; true ),
    catch(( cpp_eval_reduce(E, [], R), cpp_eval_value(R, V0) ), error(not_lowered(_), _), fail), cpp_eval_scalar(V0), !, V = V0.
%% ... AND A BRACED INITIALIZER OF THE DECLARED CLASS TYPE (0.121): libc++ 18's `template <size_t _Idx> inline constexpr in_place_index_t<_Idx>
%% in_place_index{};' is the object of an empty class written as `T v{}', the initializer a bare `init([])' whose type is the declaration's:
%% the class's object, a compound literal of the declared type (an empty or trivially constructible class; any other class is run-time).
cpp_braced_object(init([]), VT0, B, compound_lit(T, init([]))) :-
    cpp_subst(VT0, B, VT1), catch(cpp_type(VT1, T), error(not_lowered(_), _), fail), cpp_class_of_type(T, C), cpp_trivial_default(C).
%% A VARIABLE TEMPLATE WHOSE VALUE IS AN OBJECT OF CLASS TYPE answers that value (0.113; [temp.pre]/1, a variable
%% template's specialization is a variable): libc++ 18 writes `template <size_t _Np> inline constexpr auto elements =
%% __elements::__fn<_Np>{};' and `inline constexpr auto keys = elements<0>;', the customization point objects of
%% views::keys and views::values, and an object that is no constant was refused. The value is a COPY of the
%% initializer, a compound literal of the class with no temporaries in it: the same object wherever its address is
%% not asked for, which a constexpr object of an empty class never has. `vtobject.cpp'.
cpp_object_value(compound_lit(T, init(_))) :- cpp_class_of_type(T, _).
%% a function template at a call: its type arguments explicit, then deduced from the arguments' types, then defaulted.
%% The candidates are every DEFINITION of the name, in declaration order (a prototype is a declaration item, not a
%% function); one whose signature does not hold -- the arity, a deduction, a default, a value parameter's type, a
%% class-typed parameter's argument, the constraints -- is no candidate (SFINAE), and of those that hold the MOST
%% SPECIALIZED wins: X is more specialized than Y when Y's parameter types deduce from X's, taken as arguments with X's
%% own parameters opaque (`swap(vector<T, A> &, ...)' over `swap(T &, T &)'); the first declared among equals.
%% ... THOSE THAT CLANG'S `enable_if' LEAVES (1.6.196, cpp_enif_cands/3): a template's conditions over the arguments that were bound,
%% the ones of more conditions first, which is the choice among two as special
cpp_enif_holding(Hs0, As, Hs) :- member(h(_, _, F0, _, _), Hs0), arg(5, F0, Ps0), is_list(Ps0), ccl_enif_of(Ps0, _), !,   % function/7 and method/7 alike
    findall(N-H, ( member(H, Hs0), H = h(_, _, F1, B, _), arg(5, F1, Ps), ( ccl_enif_of(Ps, _) -> cpp_enif_bound(Ps, B, Ps1), ccl_enif_of(Ps1, Es), length(Es, K), N is -K, ccl_enif_holds(Es, Ps1, As) ; N = 0 ) ), NHs), keysort(NHs, NHs1), findall(H, member(_-H, NHs1), Hs).
cpp_enif_holding(Hs, _, Hs).
%% ... and none left is clang++'s `no matching function', each candidate disabled by its words where they all are
cpp_enif_none(F, NC, Hs0, As) :- Hs0 \== [], length(Hs0, N), ( N =:= NC -> findall(c(L, disabled(M)), ( member(h(_, _, F1, B, _), Hs0), arg(1, F1, L), arg(5, F1, Ps), cpp_enif_bound(Ps, B, Ps1), ccl_enif_of(Ps1, Es), ccl_enif_miss(Es, Ps1, As, M) ), Ws), nb_setval('$ir_fail_note', mcands(Ws)) ; true ), cpp_refuse_prog(no_matching_call(F)).
cpp_enif_bound(Ps0, B, Ps) :- ccl_enif_of(Ps0, Cs0), findall(c(E, M, L), ( member(c(E0, M, L), Cs0), cpp_subst(E0, B, E) ), Cs), ccl_enif_off(Ps0, Ps1), findall(P, ( member(P0, Ps1), P0 =.. [K, T0|Xs], cpp_subst(T0, B, T), P =.. [K, T|Xs] ), Ps2),
    append(Ps3, [Pz], Ps2), Pz =.. [K1, Tz|Ys], Tz =.. [F, Q|Zs], T1 =.. [F, [gattr(enif(Cs))|Q]|Zs], Py =.. [K1, T1|Ys], append(Ps3, [Py], Ps).
%% the line of the body's statement that holds a fold of the operator over a pack alone, whose empty expansion has no value (1.6.214)
cpp_fold_line(B, Op, L) :- ck_sub_term(S, B), compound(S), ( S = return(L, E) ; S = expr(L, E) ; S = declaration(L, _, _, E) ; S = if(L, E, _, _) ; S = while(L, E, _) ), integer(L), ck_sub_term(X, E), compound(X), ( X = fold(Op, _, D), D == dots ; X = fold(Op, D, _), D == dots ), !.
cpp_instantiate_function(F, Explicit, As, Name) :- cpp_where(fn(F), cpp_instantiate_function__(F, Explicit, As, Name)).
cpp_instantiate_function__(F, Explicit, As, Name) :-
    ( nb_getval('$cpp_trace', yes) -> findall(A-T, ( member(A, As), ( ccl_type_of(A, T0), T0 \== unknown -> T = T0 ; T = unknown ) ), ATs), cpp_trace(call_types(F, ATs)) ; true ),
    cpp_fn_candidates(F, Cands00), cpp_libq_cands(F, Cands00, Cands01), cpp_lib_unq_cands(F, As, Cands01, Cands),     % assertz: declaration order; the merged set kept per name (0.97); the program's own hidden as cpp_fn_hidden/3 hides them (0.233)
    length(Cands, NC), ( nb_current('$cpp_first_refusal', Outer) -> true ; Outer = none ), nb_setval('$cpp_first_refusal', none),
    (   Explicit == [], nb_current('$cpp_ics_held', F0-Hh), F0 == F -> nb_setval('$cpp_ics_held', none), Hs0 = [Hh], FirstW = none, nb_setval('$cpp_first_refusal', Outer)   % the one that the conversion sequences chose (1.6.295, cpp_ics_go/4)
    ;   catch(cpp_holding_set(F, Explicit, As, Cands, NC, Hs0), E, ( nb_setval('$cpp_first_refusal', Outer), throw(E) ))
    ->  nb_getval('$cpp_first_refusal', FirstW), nb_setval('$cpp_first_refusal', Outer)   % THE ENCLOSING CALL'S FIRST REFUSAL BACK (0.112): a candidate check makes calls of its own, each resetting the one global, and the reason reported for `std::invoke' was a nested `__sfinae_test_impl''s
    ;   nb_setval('$cpp_first_refusal', Outer), fail ),
    cpp_enif_holding(Hs0, As, Hs),
    (   Hs == [], Hs0 \== [] -> cpp_enif_none(F, NC, Hs0, As)
    ;   Hs == [] -> ( FirstW == none -> cpp_refuse(0, no_matching_template(F)) ; cpp_refuse(0, FirstW) )   % none fit: the first one's reason
    ;   cpp_ics_left(Hs, As, Hs1), cpp_defined_first(Hs1, Hs2), cpp_most_special_fn(Hs2, Hs2, H0), cpp_tmpl_tied(F, H0, Hs), ( nb_getval('$cpp_in_lib', no) -> cpp_ics_array_lists(t(H0), As) ; true ), H0 = h(K, TPs, function(L, Sto, Ret, _, Ps, V, Body), B, _), ( Body = '$deleted'(_) -> cpp_del_tmpl(F, L, TPs, B, As) ; true ), cpp_deleted_body_check(Body, function, F),
        cpp_instance_fn(NC, F, K, TPs, B, FN),
        (   Body == none, cpp_ita_fn_instance(F, TPs, B, Ret, Ps, V, Name0) -> Name = Name0   % declared here, DEFINED in the shipped library: its own C++ symbol
        ;   cpp_instance_name(FN, TPs, B, Name) ),
        catch(cpp_instantiate_function_(F, TPs, B, L, Sto, Ret, Ps, V, Body, Name), error(not_lowered(W), H),
              ( W = empty_fold(Op), cpp_fold_line(Body, Op, FL) -> assertz('$cpp_inst_err'(W-FL, Name)), throw(error(not_lowered(W), where(file, line(FL)))) ; ( W = instance_refused(_, _) ; W = deleted_call(_, _, _) ) -> ( nb_current('$cpp_del_spec', sp(Name, SL)) -> nb_setval('$cpp_del_spec', none), cpp_del_tmpl(F, SL, TPs, B, As) ; true ), throw(error(not_lowered(W), H)) ; throw(error(not_lowered(instance_refused(Name, W)), H)) )) ).   % A CANDIDATE HELD, and its body refused: the refusal is THAT, named -- a deleted specialization chosen is the call's own (0.258)
%% ... TWO THAT NOTHING ORDERS ARE AN AMBIGUOUS CALL ([over.match.best]/2, [temp.func.order]; 1.6.214): `q(a)' over `template <class T> int q(T)' and
%% `q(const T &)', `r(x)' over `r(T &)' and `r(T)' and `u(1, 2)' over `u(T, int)' and `u(int, T)' called the first declared, with no word. Asked of the program's
%% templates of type parameters alone, with no default and no constraint, whose parameters for these arguments are of the same types, one a reference or not
cpp_tmpl_tied(F, H, Hs) :- ( atom(F), \+ catch('$cpp_lib'(F), _, fail) -> cpp_tmpl_tied(fn([F]), [], H, Hs) ; true ).
%% ... a class's member and its constructor by the same rule, of one list of qualifiers
cpp_tmpl_tied(Who, As, H0, Hs0) :-
    (   Hs0 = [_, _|_], nb_getval('$cpp_in_lib', no), cpp_tie_fn(H0, H), cpp_tie_plain(H, _), H = h(_, _, _, _, Cv-_), findall(X, ( member(X0, Hs0), cpp_tie_fn(X0, X), X = h(_, _, _, _, Cv-_) ), Hs1), cpp_defined_first(Hs1, Hs), member(Y, Hs), Y \== H, cpp_tie_plain(Y, _), cpp_tie_types(H, Y), \+ cpp_tie_orders(H, Y)
    ->  ( Who = fn([F]) -> Pl = fn(F, L), Wd = function ; Who = joined(_, NHs) -> Pl = fn(G, L), Wd = function ; arg(1, Who, C), Pl = in(C, L), ( Who = ctor(_, _) -> Wd = constructor ; Wd = function ) ),
        findall(n(Pl, Ws), ( member(X, Hs), ( X == H -> true ; cpp_tie_plain(X, _), cpp_tie_types(H, X), once(( ( Z = H ; member(Z, Hs), Z \== H, Z \== X, cpp_tie_types(H, Z), \+ cpp_tie_orders(H, Z) ), \+ cpp_tie_orders(Z, X) )) ), X = h(_, _, function(L, _, _, _, _, _, _), _, _), ( Who = joined(_, _) -> once(( member(G-X1, NHs), X1 == X )) ; true ),
            cpp_tmpl_with(X, BS), Ws = ['candidate ', Wd, ' [with ', BS, ']'] ), Ns),
        cpp_tied_word(Who, As, W1), cpp_noted(W1, Ns, W0), cpp_refuse_prog(W0)
    ;   true ).
cpp_tmpl_with(h(_, TPs, _, B, _), BS) :- findall(W, ( member(tparam(_, P, _), TPs), memberchk(P-T, B), cpp_with_text(T, S), atomic_list_concat([P, ' = ', S], W) ), Bs), atomic_list_concat(Bs, ', ', BS).
cpp_with_text(pack(Ts), S) :- !, is_list(Ts), findall(S1, ( member(T, Ts), cpp_with_text(T, S1) ), Ss), atomic_list_concat(Ss, ', ', S0), atomic_list_concat(['<', S0, '>'], S).   % a pack's, `T = <int, char>' (1.6.295)
cpp_with_text(T0, S) :- ( T0 = ref(_, T), F = ' &' ; T0 = rref(_, T), F = ' &&' ; T = T0, F = '' ), catch(cpp_class_of_type(T, C), _, fail), atom(C), catch(cpp_closure_spelled(C, S0), _, fail), !, ( T = base(Q, _), is_list(Q), memberchk(const, Q) -> atomic_list_concat(['const ', S0, F], S) ; atom_concat(S0, F, S) ).
cpp_with_text(T, S) :- ( cpp_is_type(T) -> ir_type_text(T, S) ; ccl_const_eval(T, S) ).
cpp_tie_fn(h(Z, TPs, F, B, Cv), h(Z, TPs, G, B, Cv)) :- ( F = function(_, _, _, _, _, _, _) -> G = F ; F = method(L, Q, R, M, Ps, V, Bd) -> G = function(L, Q, R, M, Ps, V, Bd) ; F = ctor(L, Q, Ps, _, Bd), G = function(L, Q, none, ctor, Ps, false, Bd) ).
cpp_tie_plain(h(_, TPs, function(_, _, _, _, Ps, Va, _), B, _), Ps) :- TPs = [_|_], memberchk(Va, [false, true]),   % (an ellipsis that no argument reaches orders nothing, 1.6.223: `g(1)' over `g(T)' and `g(T, ...)')
    \+ ( member(P, TPs), \+ ( P = requires(_) -> true ; P = tparam(K, N, none), \+ memberchk(K, [pack, template]), memberchk(N-_, B), \+ ( memberchk(requires(_), TPs), sub_atom(N, 0, _, _, '$') ) ) ), \+ ( member(P, Ps), \+ P = param(_, _) ), \+ ( ck_sub_term(X, Ps), compound(X), functor(X, G, _), memberchk(G, [scoped, tmpl, pack, decltype, gattr]) ).
cpp_tie_types(h(_, _, function(_, SQ, _, _, Ps, _, _), B, _), h(_, _, function(_, SQ2, _, _, Qs, _, _), B2, _)) :- ( is_list(SQ) -> SQ == SQ2 ; true ), length(Ps, K), length(Qs, K), \+ ( nth1(I, Ps, P), nth1(I, Qs, Q), cpp_param_type_of(P, T0), cpp_param_type_of(Q, U0), cpp_subst(T0, B, T1), cpp_subst(U0, B2, U1), cpp_tie_collapsed(T1, T), cpp_tie_collapsed(U1, U), \+ cpp_tie_type(T, U) ).
cpp_tie_collapsed(T0, T) :- ( T0 = rref(_, X), nonvar(X), X = ref(_, _) -> T = X ; T = T0 ).   % `T &&' over an lvalue (1.6.247)
cpp_tie_type(T, U) :- cpp_same_type(T, U), !.
cpp_tie_type(ref(_, T), U) :- \+ U = ref(_, _), \+ U = rref(_, _), cpp_rc_unqual_top(T, T1), cpp_rc_unqual_top(U, U1), cpp_same_type(T1, U1), !.
cpp_tie_type(ref(_, A), ptr(_, E)) :- ccl_resolve_type(A, arr(_, X)), !, cpp_same_type(X, E).   % an array and the pointer to its element, each an exact match (1.6.214; [over.ics.scs]): `t(ar)' over `t(T *)' and `t(T (&)[N])'
cpp_tie_type(T, ref(Q, U)) :- \+ T = ref(_, _), \+ T = rref(_, _), cpp_tie_type(ref(Q, U), T).
cpp_tie_type(rref(_, T), U) :- \+ U = ref(_, _), \+ U = rref(_, _), cpp_rc_unqual_top(T, T1), cpp_rc_unqual_top(U, U1), cpp_same_type(T1, U1), !.   % ... a value's beside a `T &&' (1.6.247): `f(1)' over `f(T)' and `f(T &&)' took the first
cpp_tie_type(T, rref(Q, U)) :- \+ T = ref(_, _), \+ T = rref(_, _), cpp_tie_type(rref(Q, U), T).
cpp_tie_orders(X, Y) :- ( once(cpp_fn_more_special(X, Y)) -> \+ cpp_fn_more_special(Y, X) ; once(cpp_fn_more_special(Y, X)) ), !.
cpp_tie_orders(X, Y) :- ( cpp_fn_beats(X, Y) -> true ; cpp_fn_beats(Y, X) ).   % ... or one more constrained than the other (1.6.214); neither, over two constraints that do not subsume each other, is a tie
%% ... and not a chance for the plain overloads of the name (cpp_call's template road, cpp_free_operator_call): the
%% getline<char, ...> that held and whose body refused `auto &' fell through to C's getline(char **, size_t *, FILE *),
%% three arguments alike, and the stream and the string went to it as pointers
%% A FUNCTION TEMPLATE'S REDECLARATION TAKES THE DEFAULTS OF ITS FIRST DECLARATION: C++ lets a default template
%% argument stand on the first declaration only, so libc++ writes `template <class _Tp, __enable_if_t<..., int> =
%% 0>' on the prototype and `template <class _Tp, __enable_if_t<..., int>>' on the definition below it -- and the
%% definition refused cannot_deduce(anon) while the prototype held and was emitted as a declare: `__to_chars_integral',
%% the last symbol between `std::cout << "hello"' and a binary. The other declarations of the name with the same
%% parameter list lend theirs, as a class template's declarations do (cpp_merge_defaults, 0.44).
%% THE CANDIDATE SET OF A NAME IS MADE ONCE (0.97): `std::get' has 96 definitions in libc++ 18's <tuple>, <utility> and
%% their closure, and every one of `stdtuple''s 188 calls of it rebuilt the merged set -- each candidate's parameter key
%% computed against every other's, 9216 key resolutions a call, 0.36 s before the first candidate was even tried. The
%% set is kept per name and remade only where the count of the name's templates has moved (a header loaded since).
cpp_fn_candidates(F, Cands) :- cpp_hdr_join(F), aggregate_all(count, '$cpp_tmplh'(F, _, _, _), N0), ( nb_current('$cpp_run_gen', G) -> true ; G = 0 ), N = N0-G, atom_concat('$cpp_fncands:', F, K),   % THE SET IS ITS RUN'S (1.6.165): the count alone held it across the files of one command, and the second file's `template<class U> static int sf(U)' ran the first file's body -- `11 21' where two commands and clang++ give `11 22' ('$cpp_run_gen', cpp_register_units/1)
    (   nb_current(K, cands(N, Cands0)) -> Cands = Cands0
    ;   findall(TPs-Fn, ( '$cpp_tmpl'(F, TPs, Item), cpp_fn_item(Item, Fn) ), Cands0), cpp_dedupe_candidates(Cands0, Cands1), cpp_fn_merge_defaults(F, Cands1, Cands), nb_setval(K, cands(N, Cands)) ).
%% ONE FUNCTION TEMPLATE DECLARED TWICE IS ONE CANDIDATE (0.126): a header's items come from every summary that flattened it, and `<format>' and `<string>' each hold libc++
%% 21's `back_inserter', so a program that read both had it TWICE under one name. Two copies are alike in everything but the line numbers of their statements, and the
%% second is tried after the first: when the first candidate's check refuses and leaves its instance half made (`back_insert_iterator<void>', whose
%% `operator=(const typename _Container::value_type &)' cannot be declared), the second is answered the instance's name, holds, and emits a constructor of a class that
%% was never made -- `not lowered yet: typedef(back_insert_iterator.void)'. Alike means: the same template head, storage, result, name, parameters and variadic mark
%% and the same body once the line of each statement is set aside (`cpp_unlined/2', over the statement forms that carry one); a declaration is alike to a declaration
%% only (it lends its defaults to the definition, below). A form the list lacks compares unequal and keeps both. `formatton.cpp' (libc++ 21).
cpp_dedupe_candidates([], []).
cpp_dedupe_candidates([C|Cs], [C|Rs]) :- cpp_drop_copies(Cs, C, Cs1), cpp_dedupe_candidates(Cs1, Rs).
cpp_drop_copies([], _, []).
cpp_drop_copies([D|Ds], C, Rs) :- ( cpp_same_candidate(C, D) -> Rs = Rs1 ; Rs = [D|Rs1] ), cpp_drop_copies(Ds, C, Rs1).
cpp_same_candidate(TPs-function(_, S, R, N, Ps, V, B1), TPs2-function(_, S2, R2, N2, Ps2, V2, B2)) :- TPs == TPs2, S == S2, R == R2, N == N2, Ps == Ps2, V == V2, cpp_same_body(B1, B2).
cpp_same_body(B, B) :- B == none, !.
cpp_same_body(B1, B2) :- B1 \== none, B2 \== none, cpp_unlined(B1, U1), cpp_unlined(B2, U2), U1 == U2.
cpp_unlined(T, T) :- \+ compound(T), !.
cpp_unlined(T, U) :- T =.. [F, L|As], integer(L), cpp_line_functor(F), !, cpp_unlined_list(As, Us), U =.. [F, 0|Us].
cpp_unlined(T, U) :- T =.. [F|As], cpp_unlined_list(As, Us), U =.. [F|Us].
cpp_unlined_list([], []).
cpp_unlined_list([A|As], [U|Us]) :- cpp_unlined(A, U), cpp_unlined_list(As, Us).
cpp_line_functor(F) :- memberchk(F, [assume, break, case, continue, declaration, declare, default, defer, do, expr, for, for_each, goto, if, ifce, label, return, static_assert, switch, try, typedef, using, while, if_constexpr, if_consteval, co_return, bindings, function, method, ctor, dtor, template, include, directive, extern_c, namespace]).
cpp_fn_merge_defaults(F, Cands, Merged) :-
    findall(k(K, TPs, Fn), ( member(TPs-Fn, Cands), Fn = function(_, _, _, _, Ps, _, _), cpp_params_key(Ps, K) ), Keyed),   % each key once
    findall(TPs1-Fn, ( member(k(K, TPs0, Fn0), Keyed), cpp_fn_lend_defaults(F, K, TPs0, Fn0, Keyed, TPs1), cpp_fn_lend_params(TPs0, Fn0, Keyed, Fn) ), Merged).
%% ... AND THE DEFAULTS OF ITS FUNCTION PARAMETERS ([dcl.fct.default]/4; 1.6.196): `template <class T> T f(T a, T b = 5); template <class T> T f(T a, T b) { ... }' called `f(1)' took the declaration, which
%% has no body, and the link had no `int f<int>(int, int)'; the declaration's template parameters renamed to the definition's (`template <class U> U f(U x, U y) { ... }')
cpp_fn_lend_params(TPs0, function(L, S, R, N, Ps0, V, B), Keyed, function(L, S, R, N, Ps, V, B)) :- B \== none, is_list(Ps0), length(Ps0, NP), length(TPs0, NT),
    member(Own, [yes, no]), member(k(_, TPs2, function(_, _, R2, _, Ps2, V2, none)), Keyed), is_list(Ps2), member(param(_, _, _), Ps2), length(Ps2, NP), length(TPs2, NT), V2 == V,   % (the declaration of its own result first, 1.6.214)
    catch(( cpp_rename_params(TPs2, TPs0, Rn), ( Rn == [] -> Ps3 = Ps2, R3 = R2 ; cpp_subst(Ps2, Rn, Ps3), cpp_subst(R2, Rn, R3) ) ), _, fail), ( Own == no -> true ; R3 == R ), cpp_params_alike(Ps3, Ps0), !, cpp_params_join(Ps0, Ps3, Ps).
cpp_fn_lend_params(_, Fn, _, Fn).
cpp_params_alike([], []).
cpp_params_alike([P|Ps], [Q|Qs]) :- cpp_param_t(P, T1), cpp_param_t(Q, T2), T1 == T2, cpp_params_alike(Ps, Qs).
%% (1.6.214: two templates that differ in their result alone, `typename EnIf<(sizeof(T) > 4), int>::type f(T)' and its opposite, are two: a definition takes the defaults of the declaration of its own
%% result where one stands, and the first declared lent its own to both, WRONG WITH NO WORD; [temp.over.link]/6)
cpp_fn_lend_defaults(F, K, TPs0, Fn0, Keyed, TPs) :- Fn0 = function(_, _, R0, _, _, _, _),
    findall(r(R, F-tmpl(TPs2, x)), ( member(k(K, TPs2, function(_, _, R, _, _, _, _)), Keyed), TPs2 \== TPs0, cpp_same_tparams(TPs0, TPs2) ), Rs), findall(T, member(r(R0, T), Rs), Ts0),
    ( Ts0 == [] -> findall(T, member(r(_, T), Rs), Ts) ; Ts = Ts0 ),
    ( Ts == [] -> TPs = TPs0 ; cpp_merge_defaults(F, TPs0, Ts, TPs) ).
%% ... a REDECLARATION only: the same template parameters, kind for kind and name for name (another overload over
%% the same value parameters lends nothing -- its defaults mean something else)
cpp_same_tparams([], []).
cpp_same_tparams([tparam(K, P, _)|Ps], [tparam(K, P, _)|Qs]) :- cpp_same_tparams(Ps, Qs).
cpp_same_tparams([requires(_)|Ps], Qs) :- !, cpp_same_tparams(Ps, Qs).
cpp_same_tparams([ttp(_, _)|Ps], Qs) :- !, cpp_same_tparams(Ps, Qs).
cpp_same_tparams(Ps, [requires(_)|Qs]) :- !, cpp_same_tparams(Ps, Qs).
cpp_same_tparams(Ps, [ttp(_, _)|Qs]) :- !, cpp_same_tparams(Ps, Qs).
%% a function template's item: its definition, or a DECLARATION with no body -- `template <class T> T &&declval();'
%% is never called, and a decltype wants only its return type
cpp_fn_item(function(L, Sto, Ret, N, Ps, V, Body), function(L, Sto, Ret, N, Ps, V, Body)).
cpp_fn_item(declaration(L, Sto, _, [var(N, fn(Ret, Ps, V), none)]), function(L, Sto, Ret, N, Ps, V, none)) :- atom(N).
cpp_fn_item(declaration(L, Sto, _, [var(operator(Op), fn(Ret, Ps, V), none)]), function(L, Sto, Ret, operator(Op), Ps, V, none)).   % ... an operator's too (0.126)
%% A FUNCTION TEMPLATE'S NAME AS AN ARGUMENT has no type of its own: C++ deduces its template arguments from the
%% TARGET, the function type a function-pointer parameter names ([temp.deduct.funcaddr]) -- `cout << std::endl' hands
%% `endl' to `operator<<(basic_ostream &(*)(basic_ostream &))', and the instance is endl<char, char_traits<char>>.
%% Typed by the inference as the template's RAW signature (a function template is declared under it, 0.49), the
%% argument's `basic_ostream<_CharT, _Traits>' was instantiated on the free names -- and `_Traits' met a stray block
%% typedef of another template's body -- 412 s to the memory cap. The name is `tmplfn(F)' to cpp_arg_type; a candidate's
%% function-pointer parameter DEDUCES it (cpp_target_deduces: the template's parameter types against the target's,
%% reference for reference, then its result, the defaults and the constraints; the first candidate of the name that
%% holds) and scores it exact; any other parameter takes it not at all; and where the candidate is chosen
%% (cpp_ref_args_) the argument becomes the instance's name, emitted as any instance is (cpp_deduce_target).
cpp_fn_template_ref(id(F), F) :- atom(F), \+ cpp_local(F), cpp_fn_template(F), \+ cpp_member_hides(F), \+ cpp_using_object(F), !.
cpp_fn_template_ref(scoped(Path, F), K) :- atom(F), \+ cpp_enum_scope(Path), \+ cpp_scope_class(Path, _), ( nb_getval('$cpp_in_lib', no), cpp_ns_key(Path, F, K0) -> K = K0 ; K = F ), cpp_fn_template(K), !.
cpp_fn_template(F) :- \+ \+ ( cpp_template(F, _, Item), cpp_fn_item(Item, _) ).
cpp_fn_target(PT0, FnT) :- cpp_type_or_self(PT0, PT), ccl_resolve_type(PT, R), ( R = ptr(_, T) ; R = ref(_, T) ; R = rref(_, T) ; ( R = ref(_, X) ; R = rref(_, X) ), ccl_resolve_type(X, ptr(_, T)) ; R = fn(_, _, _), T = R ),   % ... a reference to a pointer to one too, `int (*const &f)(long)' (1.6.214)
    ccl_resolve_type(T, FnT), FnT = fn(_, _, _), !.
cpp_target_deduces(F, FnT) :- \+ \+ cpp_target_bindings(F, FnT, _, _, _, _).
%% THE NAME THAT AN INSTANCE'S KEYS FOLLOW: the template's, with its place among the candidates where it has more than one, `over.c2.int'. ONE THAT A PLAIN OVERLOAD'S
%% PARAMETERS GIVE TOO (1.6.214): over<int>(int *) beside `int over(int)' and `int over(const char *)' was `over.int' as the overload is, one name of two functions, which
%% LLVM refused as defined twice, and a class's value for `over(int)' was held to the instance's parameter, `no conversion from 'Conv' to 'int''
cpp_instance_fn(NC, F, K, TPs, B, FN) :- ( NC =:= 1, \+ cpp_instance_clash(F, TPs, B) -> FN = F ; atomic_list_concat([F, '.c', K], FN) ).
cpp_instance_clash(F, TPs, B) :- atom(F), \+ catch('$cpp_lib'(F), _, fail), '$cpp_fn'(F, K, _, _, own(_)), atomic_list_concat([F, '.', K], N), cpp_instance_name(F, TPs, B, Name), Name == N, !.
cpp_deduce_target(F, FnT, Name) :- cpp_where(fn(F), cpp_deduce_target_(F, FnT, Name)).
cpp_deduce_target_(F, FnT, _) :- nb_getval('$cpp_in_lib', no), cpp_target_picks(F, FnT, _, Ts), Ts = [_, _|_], \+ cpp_target_best(Ts, _), !,
    findall(n(fn(F, L), ['candidate function [with ', BS, ']']), ( member(t(_, TPs, h(Fn, B)), Ts), arg(1, Fn, L), cpp_tmpl_with(h(0, TPs, Fn, B, 0), BS) ), Ns), cpp_noted(overload_ambiguous(F), Ns, W), cpp_refuse_prog(W).
cpp_deduce_target_(F, FnT, Name) :-
    cpp_target_bindings(F, FnT, NC, K0, TPs0, H0), cpp_defined_twin(F, K0, TPs0, H0, K, TPs, h(function(L, Sto, Ret, _, Ps0, V0, Body), B)),
    cpp_instance_fn(NC, F, K, TPs, B, FN),
    (   Body == none, cpp_ita_fn_instance(F, TPs, B, Ret, Ps0, V0, Name0) -> Name = Name0   % the shipped library's symbol, as at the call road: an instance with no body ANYWHERE defines nothing under a name of ours
    ;   cpp_instance_name(FN, TPs, B, Name) ),
    cpp_instantiate_function_(F, TPs, B, L, Sto, Ret, Ps0, V0, Body, Name), cpp_target_auto(F, FnT, Ret, L, Name).
%% ... whose deduced result is another than the target's (1.6.300)
cpp_target_auto(F, FnT, Ret, L, Name) :- ( nb_getval('$cpp_in_lib', no), cpp_has_auto(Ret), FnT = fn(R, _, _), catch(ccl_declared(Name, FT), _, fail), FT = fn(R1, _, _), \+ cpp_has_auto(R1), \+ cpp_same_type(R, R1) -> ir_type_aka(FT, S1), ir_type_aka(FnT, S2), cpp_noted(overload_address(F, S2), [n(fn(F, L), ['candidate template ignored: could not match ''', S1, ''' against ''', S2, ''''])], W), cpp_refuse_prog(W) ; true ).
%% THE INSTANCE AN EXPLICIT TEMPLATE-ID NAMES (0.117): the candidates in declaration order, the first whose explicit arguments bind,
%% whose defaults fill the rest, whose parameters are ALL bound and whose constraints hold -- no arguments, no target type
cpp_fn_template_id(tmpl(F0, TArgs), F, TArgs) :- atom(F0), \+ cpp_local(F0), cpp_using_key(F0, F), cpp_fn_template(F), !.   % a header's keyed function template, named through a using of its namespace (0.161): `&abs<long long, ratio<1>>' under `using namespace std::chrono;'
cpp_fn_template_id(tmpl(F, TArgs), F, TArgs) :- atom(F), cpp_fn_template(F), !.
cpp_fn_template_id(tmpl(F0, TArgs), F, TArgs) :- cpp_uj_keys(F0, Ks), member(F, Ks), cpp_fn_template(F), cpp_fn_candidates(F, Cs), \+ \+ ( cpp_call_targs(TArgs, TArgs1), cpp_explicit_candidate(Cs, 1, F, TArgs1, _, _, _) ), !.   % ... of two using-declarations' templates, the one that takes the arguments (1.6.214)
cpp_fn_template_id(scoped(Path, tmpl(F0, TArgs)), F, TArgs) :- atom(F0), \+ cpp_scope_class(Path, _), ( cpp_ns_key(Path, F0, K) -> F = K ; F = F0 ), cpp_fn_template(F), !.
cpp_explicit_instance(F, Explicit, Name) :- cpp_where(fn(F), cpp_explicit_instance_(F, Explicit, Name)).
cpp_explicit_instance_(F, Explicit, Name) :-
    cpp_fn_candidates(F, Cands), length(Cands, NC),
    (   cpp_explicit_candidate(Cands, 1, F, Explicit, K0, TPs0, H0) -> cpp_defined_twin(F, K0, TPs0, H0, K, TPs, h(function(L, Sto, Ret, _, Ps, V, Body), B))
    ;   cpp_refuse(0, no_matching_template(F)) ),
    cpp_instance_fn(NC, F, K, TPs, B, FN),
    (   Body == none, cpp_ita_fn_instance(F, TPs, B, Ret, Ps, V, Name0) -> Name = Name0
    ;   cpp_instance_name(FN, TPs, B, Name) ),
    cpp_instantiate_function_(F, TPs, B, L, Sto, Ret, Ps, V, Body, Name).
%% A DECLARATION'S CANDIDATE IS ITS DEFINITION'S (1.6.148; [temp.over.link]/6): `template <class T> T twice(T);' in a header and its
%% definition below it are one template, and an explicit template-id or a pointer's target took the declaration first, whose
%% instance is the shipped library's -- `&twice<int>' and `template int twice<int>(int);' made nothing; the definition of the
%% same head and signature stands in its place, by its own place among the candidates, as a call's does (cpp_defined_first/2)
cpp_defined_twin(F, K0, TPs0, H0, K, TPs, H) :- H0 = h(function(_, _, R0, _, Ps0, V0, none), B), cpp_fn_candidates(F, Cands),
    findall(Ts0, ( member(P, Ps0), cpp_param_type_of(P, Ts0) ), PTs0),
    nth1(K1, Cands, TPs1-Fn1), Fn1 = function(_, _, R1, _, Ps1, V1, Body1), Body1 \== none, V1 == V0, TPs1 =@= TPs0, R1 =@= R0,
    findall(Ts1, ( member(P1, Ps1), cpp_param_type_of(P1, Ts1) ), PTs1), PTs1 =@= PTs0, !, K = K1, TPs = TPs1, H = h(Fn1, B).
cpp_defined_twin(_, K, TPs, H, K, TPs, H).
cpp_explicit_candidate([TPs-Fn|Cs], K, F, Explicit, K1, TPs1, H) :-
    (   catch(( cpp_bind_explicit(TPs, Explicit, B0), cpp_bind_defaults(TPs, B0, B),
                \+ ( member(tparam(_, P, _), TPs), \+ memberchk(P-_, B) ), cpp_constraints_hold(F, TPs, B) ),
              error(not_lowered(_), _), fail)
    ->  K1 = K, TPs1 = TPs, H = h(Fn, B)
    ;   K2 is K + 1, cpp_explicit_candidate(Cs, K2, F, Explicit, K1, TPs1, H) ).
cpp_target_bindings(F, FnT, NC, K, TPs, H) :- nb_getval('$cpp_in_lib', no), !, cpp_target_picks(F, FnT, NC, Ts), ( cpp_target_best(Ts, t(K0, TPs0, H0)) -> true ; Ts = [t(K0, TPs0, H0)|_] ), K = K0, TPs = TPs0, H = H0.
cpp_target_bindings(F, fn(R, Ps, V), NC, K, TPs, H) :-
    cpp_fn_candidates(F, Cands),
    length(Cands, NC), cpp_target_candidate(Cands, 1, F, R, Ps, V, K, TPs, H).
%% ... OF SEVERAL TEMPLATES THAT GIVE THE TARGET'S TYPE THE MORE SPECIALIZED ONE ([over.over]/4, [temp.func.order]/3, by the whole function types; 1.6.300): `int (*p)(int *) = f;' over `f(T)' and `f(T *)' took the
%% first declared, with no word, and called the other template's function. The type is the target's own once the arguments are in ([temp.deduct.funcaddr]/1): `h(T, int)' beside `h(T, long)' for an
%% `int (*)(char, long)' was the first and then `cannot initialize'
cpp_target_picks(F, fn(R, Ps, V), NC, Ts) :- cpp_fn_candidates(F, Cands), length(Cands, NC), findall(t(K, TPs, h(Fn, B)), ( nth1(K, Cands, TPs-Fn), once(cpp_target_holds(F, TPs, Fn, R, Ps, V, B)) ), Ts0), Ts0 \== [], cpp_target_once(Ts0, [], Ts).
cpp_target_holds(F, TPs, function(_, _, Ret, _, Ps0, V, _), R, Ps, V, B) :- catch(( cpp_match_target_all(Ps0, Ps, TPs, [], B0), cpp_match_target(Ret, R, TPs, B0, B1), cpp_target_ret_same(Ret, R, TPs, B1), cpp_bind_defaults(TPs, B1, B), cpp_target_exact(Ps0, Ps, B), ( cpp_has_auto(Ret) -> true ; cpp_target_same(Ret, R, B) ) ), error(not_lowered(_), _), fail), ( F == none -> true ; catch(cpp_constraints_hold(F, TPs, B), error(not_lowered(_), _), fail) ).
cpp_target_exact([P|Ps], [Q|Qs], B) :- cpp_param_type_of(P, T), T \= pack(_), !, cpp_param_type_of(Q, U), cpp_target_same(T, U, B), cpp_target_exact(Ps, Qs, B).
cpp_target_exact(_, _, _).
cpp_target_same(T0, U0, B) :- ( catch(( cpp_subst(T0, B, T1), cpp_type(T1, T2), cpp_type_or_self(U0, U2) ), _, fail) -> cpp_rc_unqual_top(T2, T), cpp_rc_unqual_top(U2, U), cpp_same_type(T, U) ; true ).
%% ... a template's declarations are one
cpp_target_once([], _, []).
cpp_target_once([X|Xs], Seen, Ys) :- X = t(_, TPs, h(Fn, _)), ( member(t(_, TPs2, h(Fn2, _)), Seen), cpp_fn_params_alike(h(0, TPs, Fn, [], 0), h(0, TPs2, Fn2, [], 0)), cpp_target_reqs(TPs, Fn, C1), cpp_target_reqs(TPs2, Fn2, C2), C1 =@= C2 -> Ys = Ys1 ; Ys = [X|Ys1] ), cpp_target_once(Xs, [X|Seen], Ys1).
cpp_target_reqs(TPs, Fn, Cs) :- arg(2, Fn, Qs), findall(R, ( member(requires(R), TPs) ; is_list(Qs), member(requires(R), Qs) ), Cs).
cpp_target_best([X], X) :- !.
cpp_target_best(Xs, X) :- findall(Y, ( member(Y, Xs), \+ ( member(Z, Xs), Z \== Y, \+ cpp_target_more(Y, Z) ) ), [X]).
cpp_target_more(t(_, TPs1, h(F1, _)), t(_, TPs2, h(F2, _))) :- H1 = h(0, TPs1, F1, [], 0), H2 = h(0, TPs2, F2, [], 0), ( cpp_fn_beats(H1, H2) -> true ; \+ cpp_fn_beats(H2, H1), cpp_fn_params_alike(H1, H2), cpp_target_as(TPs1, F1, TPs2, F2), \+ cpp_target_as(TPs2, F2, TPs1, F1) ).
%% ... of two whose parameters are alike the one whose result is the more special: the second's type deduced from the first's, each parameter of which is a type of its own
cpp_target_as(TPs1, function(_, _, R1, _, Ps1, V1, _), TPs2, F2) :- once(( cpp_opaque_bindings(TPs1, B1), cpp_subst(Ps1, B1, Ps3), cpp_subst(R1, B1, R3) )), once(cpp_target_holds(none, TPs2, F2, R3, Ps3, V1, _)).
cpp_target_candidate([TPs-Fn|Cs], K, F, R, Ps, V, K1, TPs1, H) :-
    Fn = function(_, _, Ret, _, Ps0, V0, _),
    (   V0 == V,
        catch(( cpp_match_target_all(Ps0, Ps, TPs, [], B0), cpp_match_target(Ret, R, TPs, B0, B1), cpp_target_ret_same(Ret, R, TPs, B1), cpp_bind_defaults(TPs, B1, B), cpp_constraints_hold(F, TPs, B) ),
              error(not_lowered(_), _), fail)
    ->  K1 = K, TPs1 = TPs, H = h(Fn, B)
    ;   K2 is K + 1, cpp_target_candidate(Cs, K2, F, R, Ps, V, K1, TPs1, H) ).
%% ... A TRAILING FUNCTION PARAMETER PACK TAKES THE REST (1.6.172; [temp.deduct.type]/10): `template int cnt(int, char, long);' over
%% `template <class... Ts> int cnt(Ts...)' binds Ts to the three types, each matched against the pack's pattern; the declarator's
%% list and the template's were asked the same length, and the explicit instantiation was refused
cpp_match_target_all(Ps0, Ps, TPs, B0, B) :- append(Pre, [param(pack(T), _)], Ps0), member(ttp(P, _), TPs), cpp_names_outside(T, P), !, length(Pre, K), length(PsPre, K), append(PsPre, Rest, Ps),   % a pack of templates (1.6.214)
    cpp_match_target_params(Pre, PsPre, TPs, B0, B1), findall(QT, ( member(Q, Rest), cpp_param_type_of(Q, QT) ), QTs), cpp_match_packed(targs, T, QTs, TPs, B1, B).
cpp_match_target_all(Ps0, Ps, TPs, B0, B) :- append(Pre, [param(pack(T), _)], Ps0), cpp_pack_param_in(T, TPs, P), !, length(Pre, K), length(PsPre, K), append(PsPre, Rest, Ps),
    cpp_match_target_params(Pre, PsPre, TPs, B0, B1), \+ memberchk(P-_, B1),
    findall(X, ( member(Q, Rest), cpp_param_type_of(Q, QT), cpp_match_target(T, QT, [tparam(type, P, none)], [], Bq), memberchk(P-X, Bq) ), Xs), length(Rest, NR), length(Xs, NR), B = [P-pack(Xs)|B1].
cpp_match_target_all(Ps0, Ps, TPs, B0, B) :- length(Ps0, N), length(Ps, N), cpp_match_target_params(Ps0, Ps, TPs, B0, B).
cpp_match_target_params([], [], _, B, B).
cpp_match_target_params([P|Ps], [Q|Qs], TPs, B0, B) :- cpp_param_type_of(P, PT), cpp_param_type_of(Q, QT), cpp_match_target(PT, QT, TPs, B0, B1), cpp_match_target_params(Ps, Qs, TPs, B1, B).
%% ... a result that is a parameter of the template's own is the type that the parameters gave it (1.6.214; [temp.deduct.funcaddr]/1): `double (*p)(int) = h;'
%% over `template <class T> T h(T)' built, h<int> called through a pointer to a function that gives a double
cpp_target_ret_same(Ret, R, TPs, _) :- nb_getval('$cpp_in_lib', no), \+ cpp_has_auto(Ret), \+ ( member(tparam(_, P, _), TPs), atom(P), \+ \+ ( ck_sub_term(Q, Ret), Q == P ) ), catch(cpp_type(Ret, T), _, fail), \+ cpp_same_type(T, R), !, fail.   % ... and one that names none is itself
cpp_target_ret_same(Ret, R, _, B) :- ( Ret = base([], [typedef(P)]), memberchk(P-X, B), nonvar(X), catch(( ccl_resolve_type(X, X1), ccl_resolve_type(R, R1) ), _, fail), X1 \= pack(_), \+ cpp_same_type(X1, R1) -> fail ; true ).
%% ... a parameter of the template's own name alone is the reference that the target has, and `T &&' an lvalue one's ([temp.deduct.type]/10; 1.6.300): `int (*p)(int &) = f;' over `f(T)' and `f(T &&)' was `does not match required type'
cpp_match_target(PT, QT, TPs, B0, B) :- nb_getval('$cpp_in_lib', no), ( PT = base(_, [typedef(P)]) ; PT = rref(_, base([], [typedef(P)])), QT \= rref(_, _) ), atom(P), memberchk(tparam(type, P, _), TPs), ( memberchk(QT, [ref(_, Y), rref(_, Y)]) -> QT1 = QT ; once(ccl_resolve_type(QT, QT1)), memberchk(QT1, [ref(_, Y), rref(_, Y)]) ), ( PT = rref(_, _) -> QT1 = ref(_, _) ; true ), !,
    ( memberchk(P-X0, B0) -> cpp_same_type(X0, QT1), B = B0 ; B = [P-QT1|B0] ).
%% ... and under a reference it is the whole type, its const and an array with it: `f(T &)' for an `int (*)(const int &)' and for an `int (*)(int (&)[3])'
cpp_match_target(PT, QT, TPs, B0, B) :- nb_getval('$cpp_in_lib', no), ( PT = ref(_, X) -> QK = ref(_, Y) ; PT = rref(_, X), QK = rref(_, Y) ), X = base(Q, [typedef(P)]), atom(P), memberchk(tparam(type, P, _), TPs), !,
    ( QT = QK -> true ; once(ccl_resolve_type(QT, QK)) ), cpp_target_shed(Q, Y, Z), ( memberchk(P-X0, B0) -> cpp_same_type(X0, Z), B = B0 ; B = [P-Z|B0] ).
cpp_match_target(ref(_, X), QT, TPs, B0, B) :- !, ( QT = ref(_, Y) -> true ; ccl_resolve_type(QT, ref(_, Y)) ), cpp_match(X, Y, TPs, B0, B).      % reference for reference: a target is matched exactly
cpp_match_target(rref(_, X), QT, TPs, B0, B) :- !, ( QT = rref(_, Y) -> true ; ccl_resolve_type(QT, rref(_, Y)) ), cpp_match(X, Y, TPs, B0, B).
cpp_match_target(PT, QT, TPs, B0, B) :- \+ QT = ref(_, _), \+ QT = rref(_, _), cpp_match(PT, QT, TPs, B0, B).
cpp_target_shed([], T, T) :- !.
cpp_target_shed(Q, arr(N, E), arr(N, E1)) :- !, cpp_target_shed(Q, E, E1).
cpp_target_shed(Q, T0, T) :- ( T0 = base(QA, S), subset(Q, QA) -> subtract(QA, Q, QB), T = base(QB, S) ; T0 = ptr(QA, S), is_list(QA), subset(Q, QA) -> subtract(QA, Q, QB), T = ptr(QB, S) ; once(ccl_resolve_type(T0, T1)), T1 \== T0, cpp_target_shed(Q, T1, T) ).
%% THE HOLDING SET IS REMEMBERED PER CALL SHAPE (0.97): the same call of a function template -- the name, its explicit
%% arguments, each argument's expression and TYPE (its value category with it), the class context, and the count of
%% the name's templates, since a header loaded since may add a candidate -- has the same holding candidates, their
%% bindings and their conversions, and `stdtuple' asks `get' 188 times in 33 shapes. An argument the inference cannot
%% type is not a key (the desugaring would type it, differently per place), and that call is checked as before.
cpp_holding_set(F, Explicit, As, Cands, NC, Hs) :-
    (   cpp_call_shape(F, Explicit, As, NC, Key)
    ->  (   nb_current(Key, hs(Hs0, W)) -> Hs = Hs0, nb_setval('$cpp_first_refusal', W), cpp_trace(candidates_remembered(F))
        ;   cpp_holding_candidates(Cands, 1, F, Explicit, As, Hs), nb_getval('$cpp_first_refusal', W), nb_setval(Key, hs(Hs, W)) )
    ;   cpp_holding_candidates(Cands, 1, F, Explicit, As, Hs) ).
cpp_call_shape(F, Explicit, As, NC, Key) :-
    findall(V, ( member(E, Explicit), ( E = id(_), cpp_settled_value(E) -> V = E ; catch(cpp_targ_value(E, V0), _, fail) -> V = V0 ; V = E ) ), EVs), cpp_targs_settled(EVs),   % BY VALUE: `get<__indx>' names a const local whose value is another in every instantiation (stdbind's placeholders)
    findall(A-T-K, ( member(A, As), ccl_type_of(A, T), T \== unknown, cpp_shape_const(A, K) ), ATs), length(As, NA), length(ATs, NA),
    ( nb_current('$cpp_class_ctx', Ctx) -> true ; Ctx = none ), ( nb_current('$cpp_run_gen', G) -> true ; G = 0 ),   % ... and the run (1.6.165): a command's second file took the first file's candidates of the same call's shape, their bodies with them
    term_to_atom(k(F, EVs, ATs, NC, Ctx, G), KA), atom_concat('$cpp_hs:', KA, Key).
%% ... AND A MEMBER'S OBJECT'S CONST (1.6.214; [basic.type.qualifier]/5): the type of `f' in `ap(f)' is the member's own, and the
%% same words in a const member function and in one that is not are two calls. The second took the first one's candidate: `int
%% a() const { return ap(f); } int b() { return ap(f); }' over `template <class X> int ap(X &x) { return x(); }' called ap<const F>
%% twice, `2 2' where clang++ answers `2 1'. shapeconst.cpp
cpp_shape_const(A, K) :- ( A = member(_, _) ; A = arrow(_, _) ), !, ( cpp_obj_const(A, K0) -> K = K0 ; K = none ).
cpp_shape_const(A, K) :- nb_getval('$cpp_in_lib', no), cpp_const_place_type(A, K), !.   % ... and a place's in it, `q(&z)' (cpp_const_place_type/2)
cpp_shape_const(_, none).
cpp_holding_candidates([], _, _, _, _, []).
cpp_holding_candidates([TPs-Fn|Cs], K, F, Explicit, As, Hs) :-
    Fn = function(_, _, Ret, _, Ps, Var, _), nb_setval('$cpp_last_refusal', failed), cpp_conv_enter(Saved),
    (   cpp_candidate_check(( cpp_signature_holds(F, TPs, Ps, Var, Explicit, As, B), cpp_result_holds(Ret, TPs, B, Ps) ), error(not_lowered(W), _), cpp_note_refusal(W), B, ground(As-Explicit))   % SFINAE: a signature that does not hold is no candidate
    ->  cpp_conversions(Conv), cpp_conv_leave(Saved), cpp_trace(candidate(F, K, holds(Conv))), Hs = [h(K, TPs, Fn, B, Conv)|Hs1]
    ;   cpp_conv_leave(Saved), nb_getval('$cpp_last_refusal', W1), cpp_trace(candidate(F, K, refused(W1))), Hs = Hs1 ),
    K1 is K + 1, cpp_holding_candidates(Cs, K1, F, Explicit, As, Hs1).
%% A CANDIDATE'S CHECK RUNS INSIDE `\+ \+' where the call's arguments are ground (0.109): what it makes that lasts --
%% the instances, the facts, the globals -- survives the scope, and its intermediates, the deductions and the
%% substitutions of every candidate tried, are reclaimed (cocolog reclaims on backtracking and by nothing else, the
%% finding). Only the bindings come out, through a global. Measured on libc++'s ranges, where the checks after a
%% remembered candidate set were most of a 7.5 GB heap.
cpp_candidate_check(Goal, Ball, Recovery, B, Ground) :- call(Ground), !,
    \+ \+ ( ( catch(Goal, Ball, Recovery) -> nb_setval('$cpp_cand_out', ok(B)) ; nb_setval('$cpp_cand_out', no) ) ),
    nb_getval('$cpp_cand_out', R), nb_setval('$cpp_cand_out', no), R = ok(B).
cpp_candidate_check(Goal, Ball, Recovery, _, _) :- catch(Goal, Ball, Recovery).
%% THE RESULT TYPE IS PART OF THE SIGNATURE, C++'s immediate context: `typename __sfinae_underlying_type<_Tp>::__promoted_type
%% __convert_to_integral(_Tp)' is NO CANDIDATE for a _Tp that is no enum, since the trait's specialization for a non-enum has
%% no such member -- and libc++ writes the overload that way on purpose. Only a DEPENDENT QUALIFIED NAME is resolved here
%% (`typename X<T>::y'), the one shape written to fail: an auto or a decltype result is deduced later, from the body, and a
%% plain type or a template-id costs an instantiation a refused candidate need not make.
cpp_result_holds(Ret, TPs, B, Ps) :- ( catch(cpp_param_packs(Ps, B, B1), _, fail) -> true ; B1 = B ), cpp_subst(Ret, B1, Ret1), \+ cpp_ill_result(Ret1), ( cpp_sfinae_result(Ret1), cpp_all_bound(TPs, [Ret1], B) -> cpp_callee_scope(Ret1, Ps, cpp_with_params(Ps, B, cpp_type(Ret1, _))) ; true ).   % ... the result substituted under the PARAMETER PACKS' bindings as the parameters are (0.127): `-> decltype((ts + ...))' folded over the pack's elements
%% ... THE NAMES OF A TRAILING RESULT ARE THE TEMPLATE'S OWN SCOPE'S, NEVER THE CALLER'S LOCALS ([basic.lookup.unqual], [temp.dep.candidate]; 1.6.294): `[f, x](auto... r) -> decltype(f(x, r...))' asked in a
%% function whose own parameter is `f', the closure itself, had no end, the usual `curry'; and a caller's local of a file object's name gave the result another type
cpp_callee_scope(Ret, Ps, Goal) :- ( cpp_callee_hides(Ret, Ps) -> nb_getval('$ccl_scope', S), nb_setval('$ccl_scope', []),
        ( catch(Goal, E, ( nb_setval('$ccl_scope', S), throw(E) )) -> nb_setval('$ccl_scope', S) ; nb_setval('$ccl_scope', S), fail )
    ;   call(Goal) ).
%% ... a closure's sees the locals of the function that makes it, which it names with no capture in an unevaluated operand ([expr.prim.id.unqual]/4): the scope stays where such a one is named
cpp_callee_hides(Ret, Ps) :- findall(N, ( ck_sub_term(X, Ret), compound(X), X = id(N), atom(N), \+ ( member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ) ), cpp_local(N) ), Ns), Ns = [_|_],
    \+ ( cpp_class_ctx(C), atom(C), sub_atom(C, 0, 7, _, 'lambda.'), member(N1, Ns), \+ catch(cpp_data_member(C, N1, _), _, fail) ).
%% ... AND A RESULT THAT NO DECLARATION MAY FORM IS NO CANDIDATE'S (1.6.288; [temp.deduct]/11): `template <class T> T &&declval_(int)' beside `T declval_(long)' over void was the first's, and since 1.6.285
%% `cannot form a reference to 'void'': every std::declval<void>() was refused, `std::convertible_to<void, void>' was false, and std::print and std::ranges::for_each over a lambda of no result were refused
cpp_ill_result(ref(_, T)) :- T = base(_, [void]).
cpp_ill_result(rref(_, T)) :- T = base(_, [void]).
cpp_ill_result(ptr(_, T)) :- ( T = ref(_, _) ; T = rref(_, _) ), !.
%% A TRAILING RETURN TYPE NAMES THE PARAMETERS ([dcl.fct]/2: `auto f(T a) -> decltype(a + 1)'), so they are declared,
%% substituted, while it is resolved -- in the immediate context (the candidate check) and where the member is emitted
%% (cpp_method_ret); a decltype result is part of the SFINAE, as a template-id result is (0.100)
cpp_with_params(Ps, B, Goal) :-
    cpp_param_packs(Ps, B, B1), cpp_subst(Ps, B1, Ps1), ( catch(cpp_plain_params(Ps1, Ps2), _, fail) -> true ; Ps2 = [] ),
    cpp_in_frame(( ( catch(ccl_declare_params(Ps2), _, true) -> true ; true ),
                   ( cpp_class_ctx(C), C \== none, \+ memberchk(param(_, this), Ps2) -> ccl_declare(this, ptr([], base([], [typedef(C)]))) ; true ),   % and `this' in a member's: `decltype(Op()(std::get<Idx>(bound_)...))' names a data member
                   Goal )).   % ... and only where every name in it is BOUND ([temp.deduct]/2: the deduced arguments are substituted): `__invoke_result_t<_Args...>', the result of libc++'s C++23 `std::__invoke', resolved with the pack still free instantiated `__invoke_result_impl<void, _Fn>' on that name, whose `type' no specialization gives
%% THE WORDS OF A TEMPLATE'S OWN TEXT AT ITS DEFINITION (1.6.196; clang's Sema checks what depends on no template parameter where it parses the
%% template, and again in each instance): `template <class T> int f(T) { signed char c = 300; ... }' says the conversion's word at the
%% definition, with no note, whether an instance is made or not. The words were the instances' alone. Each function template of the
%% program's text, each member function of its class templates and each member template that has a body is a function of its own once the
%% unit is desugared, `tdef.K', from which each statement that depends on a parameter is gone (cpp_tdef_ss/4) -- a name of a dependent type, of a
%% dependent value and of a class template's member depends, and so does what names it; a local of plain type loses a dependent initializer; a
%% condition that depends is the function's own `__tdef_b' and a value that a `switch' asks its `__tdef_i' --, and the lowering lowers it
%% for its words alone after the unit's text is written (ir_tdefs/0). What a dependent expression says of its own form is kept aside,
%% x(Line, How, Expression): an operator's precedence and an assignment as a condition. A lambda, a static local and a
%% local class are not walked
cpp_tdefs(Units) :- nb_setval('$cpp_tdefs', []), nb_setval('$cpp_tdef_now', none), findall(d(Ns, L, Ps, R, Body, Dep, Kd), ( member(unit(Is), Units), cpp_tdef_in(Is, [], Units, Ns, L, Ps, R, Body, Dep, Kd) ), Ds), Ds \== [], !, findall(En, ( member(d(_, _, _, _, Bd, _, _), Ds), ck_sub_term(Er, Bd), nonvar(Er), Er = enumerator(En, _) ), Ens), nb_setval('$cpp_tdef_ens', Ens),
    findall(W, ( member(unit(Is1), Units), cpp_tdef_who(Is1, [], W) ), Ws), nb_setval('$cpp_tdef_whos', Ws),
    ( nb_current('$ir_goon', Go) -> true ; Go = no ), nb_setval('$ir_goon', no), ( catch(cpp_tdefs_(Ds, 1), _, fail) -> true ; true ), nb_setval('$ir_goon', Go), nb_setval('$cpp_tdef_now', none), nb_getval('$cpp_tdefs', Fs), reverse(Fs, Fs1), findall(I, '$cpp_out'(_, I), Os), cpp_reset('$cpp_out'/2), nb_setval('$cpp_tdefs', Fs1), nb_setval('$cpp_tdef_items', Os).   % what their bodies made new is declared for them alone
cpp_tdefs(_).
%% whose text stands at a line, L-w(Function, Classes), for the access that the text has (cpp_tdef_may_access/1): the function's own name and the classes around it,
%% those of an out-of-class definition's path too
cpp_tdef_who(Is, Cs, W) :- member(I, Is), cpp_tdef_who_(I, Cs, W).
cpp_tdef_who_(namespace(_, _, Js), Cs, W) :- is_list(Js), cpp_tdef_who(Js, Cs, W).
cpp_tdef_who_(template(_, _, I), Cs, W) :- cpp_tdef_who_(I, Cs, W).
cpp_tdef_who_(function(L, _, _, N, _, _, block(_)), Cs, L-w(F, Cs1)) :- cpp_tdef_who_path(N, Cs, F, Cs1).
cpp_tdef_who_(declaration(L, _, _, [var(N, _, _)]), Cs, L-w(F, Cs1)) :- cpp_tdef_who_path(N, Cs, F, Cs1).
cpp_tdef_who_(method(L, _, _, M, _, _, block(_)), Cs, L-w(M, Cs)).
cpp_tdef_who_(ctor(L, _, _, _, block(_)), Cs, L-w(none, Cs)).
cpp_tdef_who_(dtor(L, _, block(_)), Cs, L-w(none, Cs)).
cpp_tdef_who_(dmi_line(_, L), Cs, L-w(none, Cs)).
cpp_tdef_who_(nested(base(_, Ss)), Cs, W) :- member(S, Ss), ( S = class(_, C, _, Ms) ; S = struct(C, Ms) ), is_list(Ms), cpp_tdef_who(Ms, [C|Cs], W).
cpp_tdef_who_(declare(_, B), Cs, W) :- cpp_tdef_who_(nested(B), Cs, W).
cpp_tdef_who_path(scoped(P, F), Cs, F, Cs1) :- !, findall(C, ( member(S, P), ( S = tmpl(C, _) -> true ; C = S ), atom(C) ), Cs0), append(Cs0, Cs, Cs1).
cpp_tdef_who_path(N, Cs, N, Cs).
cpp_tdefs_([], _).
cpp_tdefs_([D|Ds], K) :- ( catch(cpp_tdef_redefs(D), _, fail) -> true ; nb_setval('$ck_redef_dep', none) ), cpp_tdef_each(D, K, 60), K1 is K + 1, cpp_tdefs_(Ds, K1).
%% ... A NAME THAT THE TEXT DECLARES AGAIN IN ONE SCOPE (1.6.214; [basic.scope.scope]/4, [temp.res.general]/6): `T w; double w;' and a local of a parameter's name were built where the types
%% differ or depend, in a function template, in a class template's member and in a lambda there. The words name the two types where neither depends on a template parameter
cpp_tdef_redefs(d(_, _, Ps, _, Body, Dep0, _)) :- findall(V, ( ck_sub_term(Y, Body), compound(Y), Y = typedef(_, Vs), is_list(Vs), member(V, Vs) ), Ts), partition(cpp_tdef_dep_var(Dep0), Ts, Ds, Ts1), findall(N, member(var(N, _, _), Ds), Ys),
    findall(C, ( ck_sub_term(S, Body), compound(S), ( S = struct(C, Ms) ; S = union(C, Ms) ; S = class(_, C, _, Ms) ; S = enum(C, Ms) ; S = enum_class(C, Ms) ), is_list(Ms) ), Cs), append([Ys, Cs, Dep0], Dep),   % a type that a template's body defines depends
    findall(N-T, ( member(P, Ps), arg(1, P, T), arg(2, P, N), atom(N), N \== anon ), PTs), nb_setval('$ck_redef_dep', Dep), ( Body = block(Is), catch(cpp_scoped_typedefs(Ts1, findall(E, ck_redef_items(Is, PTs, E), Es0)), _, fail) -> true ; Es0 = [] ), list_to_set(Es0, Es1), keysort(Es1, Es),
    forall(member(L-W, Es), ( nb_setval('$ir_fail_note', none), nb_setval('$ck_line', L), nb_setval('$ck_fn', tdef), catch(ck_form_fail(W), E, true), ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_setval('$ir_fail_note', none), ( nonvar(E) -> nb_getval('$cpp_tdefs', Fs), nb_setval('$cpp_tdefs', [e(E, Nt, L)|Fs]) ; true ) )), nb_setval('$ck_redef_dep', none).
cpp_tdef_dep_var(Dep, var(_, T, _)) :- cpp_tdef_dep(T, Dep).
%% ... EACH FAULT OF THE TEXT (1.6.214): the part of the statement that is refused is made one that depends, `__tdef_d', and the text is asked again without it, until none is
%% refused; the first alone was said, and the words of the text's other statements were lost
cpp_tdef_each(D, K, N) :- cpp_tdef_try(D, K, E), ( var(E) -> true ; ( catch(cpp_tdef_fault(D, E), _, fail) -> true ; true ), N > 0, D = d(Ns, L, Ps, R, Body, Dep, Kd), cpp_tdef_line(E, L, L1), cpp_tdef_at(Body, L1, L2), nb_getval('$cpp_tdefs', Fs),
      Dep1 = ['__tdef_d'|Dep], cpp_tdef_cut(Body, L2, Body1), D1 = d(Ns, L, Ps, R, Body1, Dep1, Kd), cpp_tdef_try(D1, K, E1), nb_setval('$cpp_tdefs', Fs), \+ ( nonvar(E1), E1 =@= E )
    -> N1 is N - 1, cpp_tdef_each(D1, K, N1) ; true ).
cpp_tdef_try(D, K, E) :- ( nb_current('$cpp_warns', Ws0) -> true ; Ws0 = [] ), nb_setval('$cpp_tdef_er', none), ( catch(cpp_tdef_one(D, K), E0, ( nb_setval('$cpp_tdef_er', E0), fail )) -> true ; nb_setval('$cpp_warns', Ws0) ), nb_getval('$cpp_tdef_er', E1), ( E1 == none -> true ; E = E1 ).
cpp_tdef_line(E, FL, L) :- ( E = error(_, where(_, line(L0))), integer(L0), L0 > 0 -> L = L0 ; nb_current('$cpp_line', CL), integer(CL), CL > 0 -> L = CL ; L = FL ).
%% ... the last line at or before it where a statement begins
cpp_tdef_at(Body, L, L1) :- findall(L0, ( cpp_tdef_stmt(S, Body), arg(1, S, L0), integer(L0), L0 =< L ), Ls), Ls \== [], max_list(Ls, L1).
cpp_tdef_stmt(S, S) :- compound(S), functor(S, F, _), memberchk(F, [expr, '$tdef_part', return, declaration, if, if_constexpr, while, do, for, for_each, switch, case]).
cpp_tdef_stmt(S, X) :- compound(X), ( X = [H|T] -> ( cpp_tdef_stmt(S, H) ; cpp_tdef_stmt(S, T) ) ; functor(X, F, _), memberchk(F, [block, if, if_constexpr, while, do, for, for_each, switch, case, default, label, try, catch]), X =.. [_|As], member(A, As), cpp_tdef_stmt(S, A) ).
%% ... a body with one part of a statement of the line made one that depends, the parts in their order
cpp_tdef_cut(X, L, Y) :- compound(X), ( X = [H|T] -> ( cpp_tdef_cut(H, L, H1), Y = [H1|T] ; cpp_tdef_cut(T, L, T1), Y = [H|T1] ) ; cpp_tdef_cut_(X, L, Y) ).
cpp_tdef_cut_(expr(L, E), L, expr(L, id('__tdef_d'))) :- E \== id('__tdef_d').
cpp_tdef_cut_(return(L, E), L, return(L, id('__tdef_d'))) :- E \== id('__tdef_d').
cpp_tdef_cut_('$tdef_part'(L, E), L, expr(L, id('__tdef_d'))) :- E \== id('__tdef_d').
cpp_tdef_cut_(declaration(L, Sto, B, Vs), L, declaration(L, Sto, B, Vs1)) :- cpp_tdef_cut_vars(Vs, Vs1).
cpp_tdef_cut_(if(L, C, A, B), L0, if(L, C1, A1, B1)) :- cpp_tdef_cut_3(L, L0, C, A, B, C1, A1, B1).
cpp_tdef_cut_(if_constexpr(L, C, A, B), L0, if_constexpr(L, C1, A1, B1)) :- cpp_tdef_cut_3(L, L0, C, A, B, C1, A1, B1).
cpp_tdef_cut_(while(L, C, A), L0, while(L, C1, A1)) :- cpp_tdef_cut_3(L, L0, C, A, none, C1, A1, _).
cpp_tdef_cut_(switch(L, C, A), L0, switch(L, C1, A1)) :- cpp_tdef_cut_3(L, L0, C, A, none, C1, A1, _).
cpp_tdef_cut_(case(L, C, A), L0, case(L, C1, A1)) :- cpp_tdef_cut_3(L, L0, C, A, none, C1, A1, _).
cpp_tdef_cut_(for_each(L, V, C, A), L0, for_each(L, V, C1, A1)) :- cpp_tdef_cut_3(L, L0, C, A, none, C1, A1, _).
cpp_tdef_cut_(do(L, A, C), L0, do(L, A1, C1)) :- ( cpp_tdef_cut(A, L0, A1), C1 = C ; L >= 0, C \== id('__tdef_d'), A1 = A, C1 = id('__tdef_d') ).
cpp_tdef_cut_(for(L, I, C, St, A), L0, for(L, I1, C1, St1, A1)) :- ( L == L0, ( I = decl(B, Vs), I1 = decl(B, Vs1), cpp_tdef_cut_vars(Vs, Vs1), C1 = C, St1 = St ; I \= decl(_, _), I \== none, I \== id('__tdef_d'), I1 = id('__tdef_d'), C1 = C, St1 = St ; C \== none, C \== id('__tdef_d'), I1 = I, C1 = id('__tdef_d'), St1 = St ; St \== none, St \== id('__tdef_d'), I1 = I, C1 = C, St1 = id('__tdef_d') ), A1 = A ; I1 = I, C1 = C, St1 = St, cpp_tdef_cut(A, L0, A1) ).
cpp_tdef_cut_(block(Ss), L, block(Ss1)) :- cpp_tdef_cut(Ss, L, Ss1).
cpp_tdef_cut_(default(L, A), L0, default(L, A1)) :- cpp_tdef_cut(A, L0, A1).
cpp_tdef_cut_(label(L, N, A), L0, label(L, N, A1)) :- cpp_tdef_cut(A, L0, A1).
cpp_tdef_cut_(try(L, A, Cs), L0, try(L, A1, Cs1)) :- ( cpp_tdef_cut(A, L0, A1), Cs1 = Cs ; A1 = A, cpp_tdef_cut(Cs, L0, Cs1) ).
cpp_tdef_cut_(catch(P, A), L0, catch(P, A1)) :- cpp_tdef_cut(A, L0, A1).
cpp_tdef_cut_3(L, L0, C, A, B, C1, A1, B1) :- ( L == L0, C \== id('__tdef_d'), C1 = id('__tdef_d'), A1 = A, B1 = B ; C1 = C, ( cpp_tdef_cut(A, L0, A1), B1 = B ; A1 = A, cpp_tdef_cut(B, L0, B1) ) ).
cpp_tdef_cut_vars(Vs, Vs1) :- append(As, [var(N, T, I)|Cs], Vs), ( I \== none, I \== id('__tdef_d'), append(As, [var(N, T, id('__tdef_d'))|Cs], Vs1) ; T \== base([], [typedef('__tdef_d')]), append(As, [var(N, base([], [typedef('__tdef_d')]), none)|Cs], Vs1) ).
%% ... AN ERROR OF THE TEXT THAT NO TEMPLATE PARAMETER TOUCHES IS THE PROGRAM'S, whether an instance is made or not (1.6.214; [temp.res.general]/6.1): `template <class T> void f(T)
%% { int x = "a"; }' was taken, and so was every fault but a name that nothing declares. The first of each text, and those that the walk is sure of
%% (cpp_tdef_sure/1), none of a body that defines a class, which depends, e(Error, Note, Line); the lowering says it where the template stands (ir_tdef_one/1)
cpp_tdef_fault(d(_, FL, _, _, Body, _, _), E0) :- cpp_tdef_sure(E0), \+ ( ck_sub_term(LC, Body), compound(LC), ( LC = struct(_, LMs) ; LC = union(_, LMs) ; LC = class(_, _, _, LMs) ), is_list(LMs) ), ( nb_current('$cpp_line', CL), integer(CL), CL > 0 -> true ; CL = FL ), E0 = error(X, where(Fn, line(L0))), ( integer(L0), L0 > 0 -> L = L0 ; L = CL ), L >= FL, E = error(X, where(Fn, line(L))),
    ( ck_sub_term(S, Body), compound(S), S =.. [F, L1|_], L1 == L, F \== block, S \= [_|_], cpp_tdef_simple(S) -> ( catch(cpp_rc_cands(E, L, S), _, fail) -> true ; true ) ; true ),
    ( nb_current('$ir_fail_note', Nt) -> true ; Nt = none ), nb_setval('$ir_fail_note', none), nb_getval('$cpp_tdefs', Fs), nb_setval('$cpp_tdefs', [e(E, Nt, L)|Fs]).
cpp_tdef_simple(S) :- functor(S, F, _), memberchk(F, [expr, '$tdef_part', return, declaration]).
cpp_tdef_sure(E) :- E = error(not_lowered(W), where(_, _)), \+ ( ( W = with_notes(W1, _) -> true ; W1 = W ), compound(W1), functor(W1, F, _), ( sub_atom(F, 0, _, _, incomplete) ; memberchk(F, [unknown_type, uncaptured, static_assert_failed, static_assert_unfolded]) ; memberchk(F, [undeclared_use, undeclared_call]), arg(1, W1, N), \+ cpp_tdef_lone(N) ) ), catch(ir_rc_class(E, clang, _), _, fail).   % each error that has clang's words (1.6.214; a list of thirty forms until then)
%% ... a name that nothing of the file declares by its tokens
cpp_tdef_lone(N) :- atom(N), catch(dr_tok_undeclared(N), _, fail), \+ ( nb_current('$cpp_tdef_ens', Es), memberchk(N, Es) ).   % (an enumerator of a text's own enumeration has the value that a template parameter gives)
cpp_tdef_one(d(Ns, L, Ps0, R0, Body, Dep0, Kd), K) :- cpp_tdef_params(Ps0, Dep0, Ps1, Dep1), ( ( cpp_tdef_dep(R0, Dep1) ; ck_sub_term(auto, R0) ) -> R = base([], [void]), W = void ; catch(ccl_resolve_type(R0, base(_, [void])), _, fail) -> R = R0, W = void ; R = R0, W = own ),
    cpp_tdef_s(Body, k(W), Dep1, B1, _, Xs0, []), cpp_tdef_selfs(Xs0, Dep0, Ps0, Body, Xs), atom_concat('tdef.', K, N), append(Ps1, [param(base([], [bool]), '__tdef_b'), param(base([], [int]), '__tdef_i')], Ps),
    ( Kd = in(C) -> Nm = scoped([C], N) ; Nm = N ), cpp_tdef_in_ns(Ns, function(L, none, R, Nm, Ps, false, B1), I), nb_setval('$cpp_line', L), nb_setval('$cpp_tdef_now', N), ( cpp_tdef_returns(Body) -> nb_setval('$cpp_tdef_ret', yes) ; nb_setval('$cpp_tdef_ret', no) ), nb_getval('$cpp_tdef_whos', Whos), findall(W1, member(L-W1, Whos), Ws1), nb_setval('$cpp_tdef_who', Ws1), cpp_isolated(cpp_items([I], Js)), cpp_tdef_out(Js, N, F), !, nb_getval('$cpp_tdefs', Fs), nb_setval('$cpp_tdefs', [t(Kd, F, Xs)|Fs]).
%% ... whether the text itself has a return, which the walk leaves out where it depends (1.6.285): `return sizeof...(A);' of a consteval template was `no return statement'
cpp_tdef_returns(T) :- compound(T), ( T = return(_, _) -> true ; \+ T = lambda(_, _, _, _), T =.. [_|As], member(A, As), cpp_tdef_returns(A) ), !.
%% ... a member that the text assigns to itself (ir_self_field/2), a name of the class that no parameter and no local hides
cpp_tdef_selfs(Xs, Dep, Ps, B, Ys) :- findall(N, ( member(P, Ps), arg(2, P, N) ; ck_sub_term(var(N, _, _), B) ), Ls),
    findall(Y, ( member(X, Xs), ( Y = X ; X = x(L, _, E), ck_sub_term(assign('=', A, C), E), cpp_tdef_own(A, Dep, Ls, N1), cpp_tdef_own(C, Dep, Ls, N2), N1 == N2, Y = x(L, self, N1) ) ), Ys).
cpp_tdef_own(arrow(this, N), Dep, _, N) :- memberchk(N, Dep).
cpp_tdef_own(id(N), Dep, Ls, N) :- memberchk(N, Dep), \+ memberchk(N, Ls).
cpp_tdef_in_ns([], I, I).
cpp_tdef_in_ns([N|Ns], I0, namespace(0, N, [I])) :- cpp_tdef_in_ns(Ns, I0, I).
cpp_tdef_out(Js, N, F) :- member(J, Js), ( J = function(_, _, _, N1, _, _, _), atom(N1), sub_atom(N1, _, _, _, N) -> F = J ; J = namespace(_, _, Ks), is_list(Ks), cpp_tdef_out(Ks, N, F) ).
%% ... the templates with a body, each with the namespaces around it, the names that depend and what it is: `held', a class template's
%% member function, whose words of its body's end clang drops at the definition; in(C), a member template of a class; or `own'
cpp_tdef_in(Is, Ns0, Us, Ns, L, Ps, R, Body, Dep, Kd) :- member(I, Is),
    (   I = namespace(_, N, Js), is_list(Js) -> append(Ns0, [N], Ns1), cpp_tdef_in(Js, Ns1, Us, Ns, L, Ps, R, Body, Dep, Kd)
    ;   I = extern_c(_, Js), is_list(Js) -> cpp_tdef_in(Js, Ns0, Us, Ns, L, Ps, R, Body, Dep, Kd)
    ;   Ns = Ns0, cpp_tdef_item(I, Us, [], none, L, Ps, R, Body, Dep, Kd) ).
%% cpp_tdef_item(Item, Units, Names, In, ...): In is `none' outside a template, c(C) in the class C, t(In) in a template there
cpp_tdef_item(template(_, TPs, I), Us, Dep0, In, L, Ps, R, Body, Dep, Kd) :- !, findall(P, ( member(TP, TPs), arg(2, TP, P), atom(P) ), Qs), Qs \== [], append(Qs, Dep0, Dep1), cpp_tdef_item(I, Us, Dep1, t(In), L, Ps, R, Body, Dep, Kd).
cpp_tdef_item(function(L, _, R, N, Ps, _, Body), Us, Dep0, t(In), L, Ps, R, Body, Dep, Kd) :- Body = block(_),
    (   N = scoped(Path, _) -> last(Path, C0), ( C0 = tmpl(C, Pat) -> cpp_tdef_class_at(Us, C, Pat, Ms), append(Ms, [C, this|Dep0], Dep), ( In == none -> Kd = held ; Kd = own ) ; atom(C0), Path = [C0], cpp_tdef_class(Us, C0, _), Dep = Dep0, Kd = in(C0) )
    ;   Dep = Dep0, Kd = own ).
cpp_tdef_item(declaration(L, _, _, [var(scoped(Path, N), T, E)]), Us, Dep0, t(none), L, [], base([], [void]), block([declaration(L, none, T, [var(N, T, E)])]), Dep, own) :- E \== none, atom(N), last(Path, tmpl(C, Pat)), cpp_tdef_class_at(Us, C, Pat, Ms),
    append(Ms, [C, this|Dep0], Dep1), exclude(==(N), Dep1, Dep), \+ cpp_tdef_dep(T, Dep), \+ cpp_tdef_dep(E, Dep).   % a static data member's definition, `template <class T> int A<T>::cnt = 4.5;'
cpp_tdef_item(declaration(L, S, _, [var(N, T, E)]), _, Dep, t(none), L, [], base([], [void]), block([declaration(L, none, T, [var(N, T, E)])]), Dep, Kd) :- S \== extern, E \== none, atom(N), \+ T = fn(_, _, _), \+ cpp_has_auto(T), \+ cpp_tdef_dep(T, Dep), \+ cpp_tdef_dep(E, Dep),
    ( ccl_init_mode(T, const) -> Kd = const ; catch(ccl_const_eval(E, _), _, fail) -> Kd = folded ; Kd = own ).   % a variable template's (1.6.214), as a file's object's: the comma of a value that folds is the read's word
cpp_tdef_item(method(L, _, R, M, Ps, _, Body), _, Dep, In, L, Ps, R, Body, Dep, Kd) :- Body = block(_), M \= operator(conv(_)), ( In = c(tmpl) -> Kd = held ; In = t(c(tmpl)) -> Kd = own ; In = t(c(C)), Kd = in(C) ).
%% ... a constructor's and a destructor's body, a conversion function's and those of the members of a class in the class template (1.6.214)
cpp_tdef_item(ctor(L, _, Ps, _, Body), Us, Dep0, In, L, Ps, R, Body, Dep, Kd) :- !, cpp_tdef_item(method(L, none, base([], [void]), ctor, Ps, none, Body), Us, Dep0, In, L, Ps, R, Body, Dep, Kd).
cpp_tdef_item(dtor(L, _, Body), Us, Dep0, In, L, Ps, R, Body, Dep, Kd) :- !, cpp_tdef_item(method(L, none, base([], [void]), dtor, [], none, Body), Us, Dep0, In, L, Ps, R, Body, Dep, Kd).
cpp_tdef_item(method(L, S, _, operator(conv(T)), Ps, Q, Body), Us, Dep0, In, L, Ps, R, Body, Dep, Kd) :- !, cpp_tdef_item(method(L, S, T, conv, Ps, Q, Body), Us, Dep0, In, L, Ps, R, Body, Dep, Kd).
cpp_tdef_item(nested(base(_, Ss)), Us, Dep0, c(tmpl), L, Ps, R, Body, Dep, Kd) :- !, member(class(_, C, [], Ms), Ss), is_list(Ms), cpp_tdef_members(Ms, Ns), append(Ns, [C|Dep0], Dep1), member(M, Ms), cpp_tdef_item(M, Us, Dep1, c(tmpl), L, Ps, R, Body, Dep, Kd).
cpp_tdef_item(declare(_, base(_, Ss)), Us, Dep0, In, L, Ps, R, Body, Dep, Kd) :- member(class(_, C, Bs, Ms), Ss), !,
    ( In == none -> Dep1 = Dep0, In1 = c(C) ; Bs == [], member(default_init(N, E), Ms), memberchk(dmi_line(N, L), Ms), cpp_tdef_dmi(N, E, Ms, Dep0, C, L, Ps, R, Body, Dep, Kd), Now = yes ; Now = no, Bs == [], cpp_tdef_members(Ms, Ns), append(Ns, [C, this|Dep0], Dep1), In1 = c(tmpl) ), ( Now == yes -> true ; member(M, Ms), cpp_tdef_item(M, Us, Dep1, In1, L, Ps, R, Body, Dep, Kd) ).
%% ... a default member initializer, a declaration of its own at its line
cpp_tdef_dmi(N, E, Ms, Dep0, C, L, [], base([], [void]), block([declaration(L, none, T, [var(N, T, E)])]), Dep, Kd) :- member(member(T, N0, _), Ms), N0 == N, !, cpp_tdef_members(Ms, Ns), append(Ns, [C, this|Dep0], Dep1), exclude(==(N), Dep1, Dep), \+ cpp_tdef_dep(T, Dep), \+ cpp_tdef_dep(E, Dep), ( cpp_tdef_static_const(T) -> Kd = const ; Kd = own ).
cpp_tdef_static_const(arr(_, T)) :- !, cpp_tdef_static_const(T).
cpp_tdef_static_const(base(Q, _)) :- memberchk(static, Q), memberchk(const, Q).   % a constant's, none of whose words the CFG holds are said (ccl_comma_reach/2)
%% ... a specialization's definition over the specializations' members too (1.6.288): `template <class T> int Q<T *>::f() { return v; }', whose v the primary has not, was `use of undeclared identifier 'v''
cpp_tdef_class_at(Us, C, Pat, Ns) :- cpp_special_pattern(Pat), catch('$cpp_spec'(C, _, _, _), _, fail), !, cpp_tdef_class(Us, C, Ns0),
    findall(Bs-Ms, ( '$cpp_spec'(C, _, _, declare(_, base(_, [S]))), compound(S), ( S = class(_, _, Bs, Ms) ; S = struct(_, Ms), Bs = [] ), is_list(Ms) ), Ss), \+ member([_|_]-_, Ss),
    findall(N, ( member(_-Ms, Ss), cpp_tdef_members(Ms, Ns1), member(N, Ns1) ), Ns2), append(Ns2, Ns0, Ns).
cpp_tdef_class_at(Us, C, _, Ns) :- cpp_tdef_class(Us, C, Ns).
cpp_tdef_class(Us, C, Ns) :- ck_sub_term(class(_, C, Bs, Ms), Us), Bs == [], !, cpp_tdef_members(Ms, Ns).
cpp_tdef_class(Us, C, Ns) :- ck_sub_term(struct(C, Ms), Us), is_list(Ms), !, cpp_tdef_members(Ms, Ns).   % ... of data members alone (1.6.214)
cpp_tdef_members(Ms, Ns) :- findall(N, ( member(M, Ms), cpp_tdef_mname(M, N), atom(N) ), Ns).
cpp_tdef_mname(template(_, _, M), N) :- !, cpp_tdef_mname(M, N).
cpp_tdef_mname(nested(base(_, Ss)), N) :- member(S, Ss), compound(S), ( S = class(_, N, _, _) ; S =.. [F, N0|As], memberchk(F, [struct, union, enum, enum_class]), ( N = N0 ; F == enum, As = [Es], is_list(Es), member(E, Es), compound(E), arg(1, E, N) ) ), N \== anon.   % a nested type's name depends in the class's functions outside it (1.6.219): `template <class X> typename A<X>::N A<X>::mk() { N r = {12}; return r; }' was `use of undeclared identifier 'r''
cpp_tdef_mname(M, N) :- compound(M), ck_sub_term(S, M), compound(S), ( S = union(anon, Ms) ; S = struct(anon, Ms) ; S = class(_, anon, _, Ms) ), is_list(Ms), member(M1, Ms), cpp_tdef_mname(M1, N).   % an anonymous union's are the class's (1.6.214)
cpp_tdef_mname(typedef(_, Vs), N) :- !, member(var(N, _, _), Vs).
cpp_tdef_mname(nested(base(_, [S])), N) :- compound(S), !, ( S = class(_, N, _, _) ; S \= class(_, _, _, _), arg(1, S, N) ; S = enum(_, Es), is_list(Es), member(enumerator(N, _), Es) ).   % a nested class, an enumeration and its enumerators (1.6.214): `template <class T> struct A { struct N { T v; }; static int f(int k = sizeof(N)); };' was `sizeof' of an incomplete type
cpp_tdef_mname(declare(_, base(_, Ss)), N) :- !, member(S, Ss), compound(S), ( arg(2, S, N) ; S = enum(_, Es), is_list(Es), member(E, Es), compound(E), arg(1, E, N) ).
cpp_tdef_mname(M, N) :- compound(M), functor(M, _, K), ( K >= 2, arg(2, M, N) ; K >= 4, arg(4, M, N) ; K >= 3, arg(3, M, N) ).
cpp_tdef_params([], Dep, [], Dep).
cpp_tdef_params([P|Ps], Dep0, Qs, Dep) :- arg(1, P, T), arg(2, P, N), ( cpp_tdef_dep(T, Dep0) -> Qs = Qs1, Dep1 = [N|Dep0] ; ck_sub_term(auto, T) -> Qs = Qs1, Dep1 = [N|Dep0] ; Qs = [param(T, N)|Qs1], cpp_tdef_less(Dep0, N, Dep1) ), cpp_tdef_params(Ps, Dep1, Qs1, Dep).
cpp_tdef_less(Dep0, N, Dep) :- ( memberchk(N, Dep0) -> exclude(==(N), Dep0, Dep) ; Dep = Dep0 ).
%% ... a term that names what depends, or that is not walked
cpp_tdef_dep(X, Dep) :- atom(X), !, memberchk(X, Dep).
cpp_tdef_dep(X, Dep) :- compound(X), ( functor(X, F, _), memberchk(F, [lambda, stmt_expr, class, requires, co_await, co_yield, throw]) -> true ; X = [H|T] -> ( cpp_tdef_dep(H, Dep) -> true ; cpp_tdef_dep(T, Dep) ) ; arg(_, X, A), cpp_tdef_dep(A, Dep) ), !.
%% ... a list of statements, the names that its declarations give depending or not
cpp_tdef_ss([], _, _, [], X, X).
cpp_tdef_ss([S|Ss], K, Dep0, Out, X0, X) :- cpp_tdef_s(S, K, Dep0, S1, Dep1, X0, X1), ( S1 == empty -> Out0 = Out1 ; Out0 = [S1|Out1] ), cpp_tdef_inits(S, Dep0, Dep1, Ps), append(Ps, Out0, Out), cpp_tdef_ss(Ss, K, Dep1, Out1, X1, X).
%% ... THE PARTS OF A DEPENDENT EXPRESSION THAT NAME NOTHING THAT DEPENDS ARE THE PROGRAM'S TOO (1.6.214; [temp.res.general]/6): `t + f("a")' over `int f(int)' was taken where no instance is made. Each is walked for its words
%% alone, a value thrown away; clang asks no conversion of an expression that depends, so of the part's own words those of the parse stand (ir_parse_word/1)
cpp_tdef_parts(L, E, Dep, Ss) :- cpp_tdef_part(E, Dep, Es, []), findall('$tdef_part'(L, cast(base([], [void]), P)), member(P, Es), Ss).
cpp_tdef_part(E, _, R, R) :- ( \+ compound(E) ; E = addr(X), ( X = id(_) ; X = scoped(_, _) ) ), !.
cpp_tdef_part(cast(T, A), Dep, [cast(T, int(0))|R], R) :- cpp_tdef_dep(A, Dep), \+ cpp_tdef_dep(T, Dep), catch(cpp_type_unknown(T, _), _, fail), !.
cpp_tdef_part(E, Dep, R0, R) :- cpp_tdef_under(E, As), !, ( \+ cpp_tdef_dep(E, Dep) -> R0 = [E|R] ; cpp_tdef_partl(As, Dep, R0, R) ).
cpp_tdef_part(_, _, R, R).
cpp_tdef_partl([], _, R, R).
cpp_tdef_partl([A|As], Dep, R0, R) :- cpp_tdef_part(A, Dep, R0, R1), cpp_tdef_partl(As, Dep, R1, R).
%% ... an expression's operands, a call's object and arguments; another form is no part
cpp_tdef_under(call(F, As), Bs) :- is_list(As), ( ( F = member(O, _) ; F = arrow(O, _) ) -> Bs = [O|As] ; Bs = As ).
cpp_tdef_under(bin(_, A, B), [A, B]).
cpp_tdef_under(assign(_, A, B), [A, B]).
cpp_tdef_under(index(A, B), [A, B]).
cpp_tdef_under(cond(A, B, C), [A, B, C]).
cpp_tdef_under(comma(A, B), [A, B]).
cpp_tdef_under(cast(_, A), [A]).
cpp_tdef_under(ccast(_, _, A), [A]).
cpp_tdef_under(X, [A]) :- X =.. [F, A], memberchk(F, [neg, pos, not, bitnot, deref, addr, preinc, predec, postinc, postdec]).
cpp_tdef_under(member(A, M), [A]) :- atom(M).
cpp_tdef_under(arrow(A, M), [A]) :- atom(M).
%% ... of a declaration's initializers, the variable gone or its type dependent
cpp_tdef_inits(declaration(L, _, B, Vs), Dep0, Dep, Ps) :- is_list(Vs), !, findall(P, ( member(var(_, T, I), Vs), compound(I), ( cpp_tdef_dep(B, Dep0) ; cpp_tdef_dep(T, Dep0) ; cpp_tdef_dep(I, Dep0) ), cpp_tdef_parts(L, I, Dep, Ps1), member(P, Ps1) ), Ps).
cpp_tdef_inits(S, Dep, _, Ps) :- ( S = if(L, C, _, _) ; S = if_constexpr(L, C, _, _) ; S = while(L, C, _) ; S = do(L, _, C) ; S = switch(L, C, _) ), !, ( cpp_tdef_dep(C, Dep) -> cpp_tdef_parts(L, C, Dep, Ps) ; Ps = [] ).
cpp_tdef_inits(for(L, I, C, St, _), Dep0, _, Ps) :- !, ( I = decl(_, Vs) -> findall(N, member(var(N, _, _), Vs), Ns), append(Ns, Dep0, Dep) ; Dep = Dep0 ), findall(P, ( member(E, [C, St]), E \== none, cpp_tdef_dep(E, Dep), cpp_tdef_parts(L, E, Dep, Ps1), member(P, Ps1) ), Ps).
cpp_tdef_inits(_, _, _, []).
cpp_tdef_part_word(w(W0, _, _)) :- ( W0 = err(_, _) -> true ; ( W0 = inst(_, W1) -> true ; W1 = W0 ), ( ir_word_core(W1, W) -> true ; W = W1 ), ( ir_parse_word(W1) -> true ; functor(W, F, _), memberchk(F, [shift_overflow, shift_negative, div_zero, self_cmp, str_cmp, array_cmp, comma_left]) ) ), !.
cpp_tdef_block([], empty) :- !.
cpp_tdef_block(Ss, block(Ss)).
cpp_tdef_s(block(Ss), K, Dep, block(Ss1), Dep, X0, X) :- !, cpp_tdef_ss(Ss, K, Dep, Ss1, X0, X).
cpp_tdef_s(declaration(L, Sto0, B, Vs), _, Dep0, S, Dep, X, X) :- is_list(Vs), !, ( Sto0 == static, forall(member(var(_, VT, _), Vs), cpp_tdef_plain(VT)) -> Sto = none ; Sto = Sto0 ),   % a static local's own word is its initializer's
    ( Sto == none, \+ cpp_tdef_dep(B, Dep0) -> cpp_tdef_vars(Vs, B, Dep0, Vs1, Dep) ; Vs1 = [], findall(N, member(var(N, _, _), Vs), Ns), append(Ns, Dep0, Dep) ), ( Vs1 == [] -> S = empty ; S = declaration(L, Sto, B, Vs1) ).
cpp_tdef_s(expr(L, E), _, Dep, S, Dep, X0, X) :- !, ( cpp_tdef_dep(E, Dep) -> cpp_tdef_parts(L, E, Dep, Ps), cpp_tdef_block(Ps, S), X0 = [x(L, value, E)|X] ; S = expr(L, E), X0 = X ).
cpp_tdef_s(if(L, C, A, B), K, Dep, if(L, C1, A1, B1), Dep, X0, X) :- !, cpp_tdef_cond(C, L, if, Dep, C1, X0, X1), cpp_tdef_s(A, K, Dep, A1, _, X1, X2), ( B == none -> B1 = none, X = X2 ; cpp_tdef_s(B, K, Dep, B1, _, X2, X) ).
cpp_tdef_s(if_constexpr(L, C, A, B), K, Dep, S, Dep, X0, X) :- !, cpp_tdef_s(A, K, Dep, A1, _, X0, X1), ( B == none -> B1 = none, X = X1 ; cpp_tdef_s(B, K, Dep, B1, _, X1, X) ), ( cpp_tdef_dep(C, Dep) -> S = if(L, id('__tdef_b'), A1, B1) ; S = if_constexpr(L, C, A1, B1) ).
cpp_tdef_s(while(L, C, A), K, Dep, while(L, C1, A1), Dep, X0, X) :- !, cpp_tdef_cond(C, L, while, Dep, C1, X0, X1), cpp_tdef_s(A, K, Dep, A1, _, X1, X).
cpp_tdef_s(do(L, A, C), K, Dep, do(L, A1, C1), Dep, X0, X) :- !, cpp_tdef_s(A, K, Dep, A1, _, X0, X1), cpp_tdef_cond(C, L, do, Dep, C1, X1, X).
cpp_tdef_s(for(L, I, C, St, A), K, Dep, for(L, I1, C1, St1, A1), Dep, X0, X) :- !,
    ( I = decl(B, Vs) -> ( cpp_tdef_dep(B, Dep) -> Vs1 = [], findall(N, member(var(N, _, _), Vs), Ns), append(Ns, Dep, Dep1) ; cpp_tdef_vars(Vs, B, Dep, Vs1, Dep1) ), ( Vs1 == [] -> I1 = none ; I1 = decl(B, Vs1) ) ; cpp_tdef_dep(I, Dep) -> I1 = none, Dep1 = Dep ; I1 = I, Dep1 = Dep ),
    ( C == none -> C1 = id('__tdef_b'), X1 = X0 ; cpp_tdef_cond(C, L, for, Dep1, C1, X0, X1) ), ( cpp_tdef_dep(St, Dep1) -> St1 = none ; St1 = St ), cpp_tdef_s(A, K, Dep1, A1, _, X1, X).
cpp_tdef_s(for_each(L, V, R, A), K, Dep, S, Dep, X0, X) :- V = var(N, T, _), atom(N), !,
    ( ( cpp_tdef_dep(R, Dep) ; cpp_tdef_dep(T, Dep) ) -> S = while(L, id('__tdef_b'), A1), Dep1 = [N|Dep] ; S = for_each(L, V, R, A1), cpp_tdef_less(Dep, N, Dep1) ), cpp_tdef_s(A, K, Dep1, A1, _, X0, X).
cpp_tdef_s(switch(L, E, A), K, Dep, switch(L, E1, A1), Dep, X0, X) :- !, ( cpp_tdef_dep(E, Dep) -> E1 = id('__tdef_i') ; E1 = E ), cpp_tdef_s(A, K, Dep, A1, _, X0, X).
cpp_tdef_s(case(L, V, A), K, Dep, S, Dep, X0, X) :- !, cpp_tdef_s(A, K, Dep, A1, _, X0, X), ( cpp_tdef_dep(V, Dep) -> S = A1 ; S = case(L, V, A1) ).
cpp_tdef_s(default(L, A), K, Dep, default(L, A1), Dep, X0, X) :- !, cpp_tdef_s(A, K, Dep, A1, _, X0, X).
cpp_tdef_s(label(L, N, A), K, Dep, label(L, N, A1), Dep, X0, X) :- !, cpp_tdef_s(A, K, Dep, A1, _, X0, X).
cpp_tdef_s(return(L, E), K, Dep, S, Dep, X0, X) :- !, ( cpp_tdef_dep(E, Dep) -> X0 = [x(L, value, E)|X] ; X0 = X ),
    ( cpp_tdef_dep(E, Dep) -> cpp_tdef_parts(L, E, Dep, Ps), cpp_tdef_block(Ps, S) ; K = k(own) -> cpp_tdef_goes(L, return(L, E), S) ; E = init(_) -> S = empty ; S = expr(L, cast(base([], [void]), E)) ).
cpp_tdef_s(typedef(L, Vs), _, Dep0, S, Dep, X, X) :- !, ( cpp_tdef_dep(Vs, Dep0) -> S = empty, findall(N, member(var(N, _, _), Vs), Ns), append(Ns, Dep0, Dep) ; S = typedef(L, Vs), Dep = Dep0 ).
cpp_tdef_s(try(L, A, Cs), K, Dep, try(L, A1, Cs1), Dep, X0, X) :- !, cpp_tdef_s(A, K, Dep, A1, _, X0, X1), cpp_tdef_catches(Cs, K, Dep, Cs1, X1, X).
cpp_tdef_s(S, _, Dep, S1, Dep, X, X) :- memberchk(S, [empty, return(_), break(_), continue(_), goto(_, _)]), !, ( S == empty -> S1 = S ; arg(1, S, L), cpp_tdef_goes(L, S, S1) ).
cpp_tdef_s(declare(_, base(_, Ss)), _, Dep0, empty, Dep, X, X) :- !, findall(N, ( member(S, Ss), compound(S), arg(_, S, N), atom(N) ), Ns), append(Ns, Dep0, Dep).
cpp_tdef_s(bindings(L, Q, Ns0, E), _, Dep0, S, Dep, X, X) :- is_list(Ns0), !, ( cpp_tdef_dep(E, Dep0) -> S = empty, findall(N, ( member(N0, Ns0), ( N0 = pack(N) -> true ; N = N0 ), atom(N) ), Ns), append(Ns, Dep0, Dep) ; S = bindings(L, Q, Ns0, E), Dep = Dep0 ).   % a structured binding over a dependent value gives names that depend (1.6.214): `auto [...xs] = t; return mul(xs...);' was a call of one argument, `no matching function', valid C++
cpp_tdef_s(_, _, Dep, empty, Dep, X, X).   % ... another form is not walked
cpp_tdef_catches([], _, _, [], X, X).
cpp_tdef_catches([catch(P, A)|Cs], K, Dep, [catch(P, A1)|Cs1], X0, X) :- ( P = param(T, N) -> \+ cpp_tdef_dep(T, Dep), cpp_tdef_less(Dep, N, Dep1) ; Dep1 = Dep ), cpp_tdef_s(A, K, Dep1, A1, _, X0, X1), cpp_tdef_catches(Cs, K, Dep, Cs1, X1, X).
%% ... what ends a path does so on one of the function's two roads: clang walks no paths there, and says the words of every line
cpp_tdef_goes(L, S, if(L, id('__tdef_b'), S, none)).
cpp_tdef_cond(C, _, _, _, id('__tdef_b'), X, X) :- ( C = int(_) ; C = bool(_) ), !.
cpp_tdef_cond(C, L, How, Dep, C1, X0, X) :- ( cpp_tdef_dep(C, Dep) -> C1 = id('__tdef_b'), X0 = [x(L, How, C)|X] ; C1 = C, X0 = X ).
%% ... a declaration's names: one of a dependent type is gone, a plain one's dependent initializer too, a constant's its name with it
cpp_tdef_vars([], _, Dep, [], Dep).
cpp_tdef_vars([var(N, T, I)|Vs], B, Dep0, Out, Dep) :-
    (   ( cpp_tdef_dep(T, Dep0) ; I \== none, cpp_tdef_dep(I, Dep0), ck_sub_term(Au, T), Au == auto ; I \== none, cpp_tdef_dep(I, Dep0), \+ ( T = ptr(Qp, _) -> Qp == [], \+ ( B = base(Qb, _), memberchk(constexpr, Qb) ) ; cpp_tdef_plain(T), T = base(Qs, _), Qs == [], B = base(Qs1, _), Qs1 == [] ) ) -> Out = Out1, Dep1 = [N|Dep0]
    ;   ( I \== none, cpp_tdef_dep(I, Dep0) -> I1 = none ; I1 = I ), Out = [var(N, T, I1)|Out1], cpp_tdef_less(Dep0, N, Dep1) ),
    cpp_tdef_vars(Vs, B, Dep1, Out1, Dep).
cpp_tdef_plain(base(_, Ss)) :- forall(member(S, Ss), memberchk(S, [int, char, short, long, signed, unsigned, float, double, bool])).
