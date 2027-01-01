%% ccl_cpp_lambda.pl -- lambdas: a class of the captures, operator() the body, the captures, a generic lambda, the
%% result deduced from the first return. A part of the C++ desugaring that ccl_cpp.pl loads (0.223): its rules as
%% they stood there, in their order.

%% ---- lambdas: a class of the captures, operator() the body ----------------------------------
%% A LAMBDA IS DESUGARED ONCE (0.99): an `auto' method's result is deduced from its first return DESUGARED, and the
%% body walk desugared the same lambda again -- two closure classes, and `return [*this]() { ... }' stored the second
%% into a slot of the first's type. The closure is remembered by its text, its context and the captured locals' types.
cpp_lambda(Ctx, Caps, Ps0, Ret0, Body, E) :- cpp_lambda_key(Ctx, Caps, Ps0, Ret0, Body, Key), nb_getval('$cpp_lambda_memo', M), member(K0-E0, M), K0 == Key, !, cpp_lambda_again(E0, E).
%% ... whose object is the statement's temporary, destroyed at its end, though a check of the declaration walked it first with no list of them (1.6.260): `const T &r = [=] { return a; }();' never destroyed the captured a
%% ONE CLASS FOR A LAMBDA MADE IN A CLOSURE'S BODY (0.197): the enclosing lambda's result is deduced from its first return in
%% the context the enclosing lambda is made in, its body emitted in its own closure's, and the lambda between them was two
%% classes -- `[](int p) { return [p](int q) { ... }; }' returned a `lambda.3' from a call operator declared to return a
%% `lambda.2', which LLVM refused. A lambda met again in a closure whose ROOT context -- the context the outermost
%% enclosing closure was made in ('$cpp_closure_made') -- holds its class ('$cpp_lambda_cls') takes that class, and its
%% capture values are made again where it stands: an enclosing capture is the closure's member there (cpp_capturable/3)
cpp_lambda(Ctx, Caps, Ps0, Ret0, Body, E) :- atom(Ctx), '$cpp_closure_made'(Ctx, _), cpp_lambda_key(Ctx, Caps, Ps0, Ret0, Body, Key),
    cpp_lambda_root_key(Ctx, Key, RKey), '$cpp_lambda_cls'(RK0, Name, T, Captures0, This), RK0 == RKey, !,
    nb_setval('$cpp_lam_ret', Ret0), cpp_lambda_sig(Caps, Ps0, Name, _, _, _, _, _, SelfPs), cpp_captures(Ctx, Caps, SelfPs, Body, Captures1),
    findall(N-How, ( member(N-How0, Captures0), ( memberchk(N-How1, Captures1) -> How = How1 ; How = How0 ) ), Captures),   % the class's captures, each made where it stands (an init-capture's value walked here)
    cpp_lambda_capvals(Ctx, Captures, This, Ms0, Items), cpp_closure_value(T, Name, Ms0, Items, E), cpp_trace(lambda_class_again(Name)),
    nb_getval('$cpp_lambda_memo', M), nb_setval('$cpp_lambda_memo', [Key-E|M]), cpp_lambda_tmp_note(E).
cpp_lambda(Ctx, Caps, Ps0, Ret0, Body, E) :- cpp_lambda_(Ctx, Caps, Ps0, Ret0, Body, E, Name, T, Captures, This),
    cpp_lambda_key(Ctx, Caps, Ps0, Ret0, Body, Key), nb_getval('$cpp_lambda_memo', M), nb_setval('$cpp_lambda_memo', [Key-E|M]), cpp_lambda_tmp_note(E),
    cpp_lambda_root_key(Ctx, Key, RKey), assertz('$cpp_lambda_cls'(RKey, Name, T, Captures, This)), ( RKey = k(_, _, _, _, _, _, inst(_)), nb_current('$cpp_making', M0), is_list(M0), member(P, M0), atom(P), '$cpp_inst_at'(P, _, _), nb_current('$cpp_line', L), integer(L), L > 0 -> assertz('$cpp_lambda_in'(Name, P, L)) ; true ).   % a closure of an instance, with its line (1.6.196, ir_inst_chain/3)
%% THE USING-DECLARATIONS OF THE BLOCKS AROUND A LAMBDA STAND IN ITS BODY TOO (1.6.204, cpp_block_used/2): the closure's body is walked in frames
%% of its own, and `f(k)' in it under the block's `using n::f;' was the enclosing class's member f
cpp_lambda_uses(Ctx, block(Is), block(Js)) :- Ctx \== none, nb_getval('$ccl_scope', S), S \== [], findall(using(0, name(scoped(P, N))), ( member(F, S), ccl_fr_list(F, Es), member('$use'(N)-P, Es) ), Us), Us \== [], !, append(Us, Is, Js).
cpp_lambda_uses(_, B, B).
cpp_lambda_key(Ctx, Caps, Ps0, Ret0, Body, k(Ctx, Caps, Ps0, Ret0, Body, Ts, F)) :- ( cpp_lambda_names_fn(Caps-Body) -> cpp_fsig_now(F0), cpp_lctx(F0, F) ; cpp_lambda_instance(F) ),   % and THE FUNCTION IT IS MADE IN where its text spells that function's name (0.166, cpp_lambda_names_fn/1), or where it is an instance of the program's template (0.236)
    cpp_lambda_key_ids(Ps0, Body, Ids), findall(N-T, ( member(N, Ids), ( cpp_local(N) -> ( cpp_static_key(N, G) -> T = '$slk'(G) ; ccl_type_of(id(N), T) ) ; atom(Ctx), '$cpp_closure_made'(Ctx, _), cpp_capturable(Ctx, N, T) ) ), Ts).   % a name the lambda can capture: a local, or in a closure's body the closure's member (0.197); a static local is the one object that its key names (1.6.196)
cpp_lambda_root_key(Ctx, k(_, Caps, Ps0, Ret0, Body, Ts, F), k(R, Caps, Ps0, Ret0, Body, Ts, F)) :- cpp_lambda_root(Ctx, R).
cpp_lambda_root(Ctx, R) :- atom(Ctx), '$cpp_closure_made'(Ctx, C0), !, cpp_lambda_root(C0, R).
cpp_lambda_root(Ctx, Ctx).
%% A CLOSURE OF AN INSTANCE OF THE PROGRAM'S FUNCTION TEMPLATE IS THE INSTANCE'S OWN (0.236; [temp.inst], [expr.prim.lambda.closure]/1):
%% `tf<int>' and `tf<double>' each have their lambda's class, named in each (`Z2tfIiET_S0_EUlvE_'); keyed by the description of the
%% function the outermost closure is made in (cpp_fsig_root/2), so a lambda in a closure's body is the one the enclosing
%% function's walk made. The library's stay one per text (0.166: std::format's closures made per instance cost fmtcheck.cpp 10 s)
cpp_lambda_instance(F) :- \+ nb_current('$cpp_in_lib', yes), cpp_fsig_now(F0), cpp_fsig_root(F0, R), R = fsig(_, _, _, _, _, _, _, TA), TA \== none, !, F = inst(R).
cpp_lambda_instance(none).
%% A CLOSURE IS ONE PER ENCLOSING FUNCTION ONLY WHERE ITS TEXT SPELLS THAT FUNCTION'S NAME (0.166): a lambda whose body or
%% captures name `__func__', `__FUNCTION__', `__PRETTY_FUNCTION__', `source_location' or `__builtin_source_location', or
%% call a function of the program that takes a source location ('$cpp_srcloc_fn', noted with the unit's registries), is
%% `auto f(int)::(anonymous class)' in one function and `auto f(double)::(anonymous class)' in another; any other is one
%% class wherever its text, context and captured types are one (0.99's memo), as it was: keyed by the enclosing function
%% every time, the closures of std::format's library lambdas were made once per enclosing instance, and fmtcheck.cpp took
%% 72.6 s where it takes 62.9 s.
cpp_lambda_names_fn(T) :- atom(T), !, ( memberchk(T, ['__func__', '__FUNCTION__', '__PRETTY_FUNCTION__', '__builtin_source_location', '__builtin_FUNCTION', source_location]) -> true ; '$cpp_srcloc_fn'(T) ).
cpp_lambda_names_fn(T) :- compound(T), T \= str(_), T \= u8str(_), T =.. [_|As], member(A, As), cpp_lambda_names_fn(A), !.
cpp_note_srcloc_fns(Units) :- forall(( cpp_srcloc_fn_item(Units, N, Ps), cpp_srcloc_param(Ps) ), ( '$cpp_srcloc_fn'(N) -> true ; assertz('$cpp_srcloc_fn'(N)) )).
cpp_srcloc_fn_item(T, N, Ps) :- compound(T),
    (   T = function(_, _, _, N0, Ps, _, _) ; T = method(_, _, _, N0, Ps, _, _)
    ;   T = class(_, N0, _, Ms), is_list(Ms), member(ctor(_, _, Ps, _, _), Ms) ),   % a constructor's, by its class's name: `Lg a(1);'
    ( atom(N0) -> N = N0 ; N0 = scoped(_, N1), atom(N1) -> N = N1 ; N0 = tmpl(N1, _), atom(N1) -> N = N1 ).
cpp_srcloc_fn_item(T, N, Ps) :- compound(T), T \= str(_), T \= u8str(_), T =.. [_|As], member(A, As), cpp_srcloc_fn_item(A, N, Ps).
cpp_srcloc_param(T) :- atom(T), !, memberchk(T, [source_location, '__builtin_source_location', '__builtin_FUNCTION']).
cpp_srcloc_param(T) :- compound(T), T \= str(_), T \= u8str(_), T =.. [_|As], member(A, As), cpp_srcloc_param(A), !.
cpp_lambda_(Ctx, Caps, Ps0, Ret0, Body0, E, Name, T, Captures, This) :-
    nb_getval('$cpp_lambdas', K0), K is K0 + 1, nb_setval('$cpp_lambdas', K), cpp_unit_tag(UT), ( UT == '' -> atomic_list_concat(['lambda.', K], Name) ; atomic_list_concat(['lambda.', K, '_', UT], Name) ),   % THE UNIT'S TAG in the name (0.192, cpp_unit_tag/1)
    T = base([], [typedef(Name)]), ( ( \+ ccl_std_at_least(20) ; is_list(Caps), member(Cp, Caps), compound(Cp), functor(Cp, cap, _) ) -> assertz('$cpp_clo_bare'(Name)) ; true ),
    cpp_lambda_sig(Caps, Ps0, Name, Ps1, TPs, Ps, SN, Self, SelfPs),
    ( nb_getval('$cpp_in_lib', no), ( is_list(Caps), member(at(CL, Q), Caps), integer(CL), CL > 0 -> assertz('$cpp_closure_seq'(Name, Q)) ; cpp_closure_line(CL) ), nb_current('$ccl_src_file', CF), atom(CF) -> assertz('$cpp_closure_at'(Name, CF, CL)) ; true ),   % ITS PLACE, for clang++'s spelling of its type (1.6.56, cpp_closure_spelled/2)
    cpp_fsig_now(Encl), assertz('$cpp_pf_closure'(Name, Encl, Ps1)),                                   % the function it is made in, and its parameters as written: its call operator's own name (0.166)
    ( memberchk(tparams(ETPs), Caps) -> true ; ETPs = [] ), ( memberchk(dctx(Dc), Caps), cpp_dctx_encl(Dc, EnclN) -> true ; EnclN = Encl ), ( member(LAt, Caps), LAt = at(_, _) -> nb_setval('$cpp_lambda_at', LAt) ; nb_setval('$cpp_lambda_at', none) ), cpp_local_note(closure(Ps1, ETPs), Name, EnclN),   % and its local name (0.236, cpp_local_note/3), before its body is walked; a default argument's and a default member initializer's the parameter's and the member's (1.6.196)
    ( ( memberchk(mutable, Caps) ; SN \== none ) -> ( SN == none, member(Cm, Caps), compound(Cm), functor(Cm, cap, _) -> OpQs = [closure, mutcap] ; OpQs = [closure] ) ; OpQs = [const, closure] ),   % (`mutcap', a mutable one that captures, which a const object calls not, 1.6.291; one with no capture is called through its conversion)
      % A NON-MUTABLE LAMBDA'S CALL OPERATOR IS CONST ([expr.prim.lambda.closure]/5; 0.127): its by-value captures are const in the body, so a non-const member of one is no candidate and a non-const reference binds none
    ( memberchk(lvariadic, Caps) -> LV = true ; LV = false ),   % A LAMBDA WITH AN ELLIPSIS (1.6.58; [expr.prim.lambda.closure]/1): its operator() takes the arguments past its named parameters; the reader dropped the mark, and its call was `not lowered yet: call(id(f))'
    OpSig = fsig(member, Name, operator('()'), none, Ps1, LV, OpQs, none),                      % ITS BODY IS ITS CALL OPERATOR'S where its result is deduced too (0.236): a lambda or a local class made there is named in it, `ZZ3ilfvENKUlvE_clEvEUlvE_'
    cpp_lambda_caps_check(Ctx, Caps), nb_setval('$cpp_lam_ret', Ret0), cpp_lambda_caps(Ctx, Caps, SelfPs, Body0, Captures, Ms0, Items, This), cpp_note_cap_refs(Name, Ctx, Captures),
    ( Ps0 = [param(this(ST0), _)|_], ccl_unref(ST0, ST1), \+ ( ST1 = base(SQ, _), memberchk(const, SQ) ) -> Body = Body0 ; cpp_lambda_dep_writes(Caps, Ps1, Captures, Body0, Body), cpp_lambda_const_check(Caps, Captures, Body) ),   % (an explicit object's own type says it, `[n = 0](this auto &self) { return ++n; }'; 1.6.287)
   
    ( ( This = yes(EC) ; This = star(EC) ) -> cpp_note_closure_this(Name, EC) ; true ),
    findall(param(PT, N), ( member(cap(_, N, _), Caps), memberchk(N-How, Captures), cpp_cap_member_type(How, PT) ), InitPs), append(SelfPs, InitPs, RetPs),   % an init-capture's name is in scope where the result is deduced
    (   Ret0 \== none, TPs == [], cpp_auto_result(Ret0) -> cpp_with_fsig(OpSig, cpp_lambda_auto_ret(Ctx, Ret0, RetPs, Body, Ret))   % A WRITTEN `-> auto &&' (`-> auto &', `-> auto') IS DEDUCED AS A FUNCTION'S IS (0.132, [dcl.spec.auto]): kept as written, a caller typed the call by its decayed first return -- join_view's `auto&& __inner = [this]() -> auto&& { ... return *__get_outer(); }();' made a bitwise COPY of the inner vector, bound the reference to it and destroyed it at the scope's end, freeing the vector's own buffer (views::join crashed)
    ;   Ret0 \== none, TPs \== [] -> Ret = base([], [auto]), ( nb_getval('$cpp_in_lib', no) -> cpp_lambda_uneval_names(Ps, Ret0, Captures, RetU) ; RetU = Ret0 ), Trail = [trailing(RetU)]   % (its maker's locals, which it names with no capture, by their types: 1.6.294) A GENERIC LAMBDA'S WRITTEN RESULT names its own parameters (0.201): its call operator template's trailing type, made at the instance with its bindings (cpp_trailing_rets) and part of its signature -- `[](auto x) -> decltype(x + 1)' was resolved over the invented `$A1', `decltype_unknown', and libc++ 18's parallel algorithms dispatch through `[](auto &&... __args) -> decltype(std::__pstl_sort<_Policy>(...))'
    ;   Ret0 \== none -> cpp_lambda_written_ret(Ret0, RetPs, Ret)
    ;   TPs \== [] -> Ret = base([], [auto])
    ;   assertz('$cpp_lam_deduced'(Name)), cpp_with_fsig(OpSig, cpp_lambda_ret(Ctx, RetPs, Body, Ret)) ),   % IN THE ENCLOSING CONTEXT: a member named in the body is a call or an access of this, which has a type
    assertz('$cpp_closure_made'(Name, Ctx)), ( Ret0 == none, TPs == [] -> assertz('$cpp_lam_auto'(Name)) ; true ),
    ( nb_getval('$cpp_in_lib', yes) -> assertz('$cpp_lib_closure'(Name)) ; true ),   % A CLOSURE MADE IN A LIBRARY'S WALK IS THE LIBRARY'S CLASS (0.201, cpp_lib_class/1)
    ( cpp_lambda_scope(Ctx, Enc) -> asserta('$cpp_encl'(Name, Enc)) ; true ),   % A CLOSURE IS ENCLOSED BY THE CLASS IT IS MADE IN, as a nested class is: its types, statics and enumerators are in scope in the body, this captured or not -- a default argument filled inside a string's lambda, `__reset_internal_buffer(__rep __new_rep = __short())', named the nested __short and found nothing
    cpp_lambda_nx(Caps, OpQs, OpQsN, FMark),   % ITS NOEXCEPT (0.205, below)
    cpp_lib_lambda_req(Caps, TPs, OpQsN, OpQs0), ( var(Trail) -> OpQs1 = OpQs0 ; append(OpQs0, Trail, OpQs1) ),
    cpp_lambda_uneval_names(Ps, Body, Captures, BodyU0), cpp_lambda_statics(SelfPs, Body, Captures, BodyU0, BodyU1), cpp_lambda_const_places(SelfPs, Body, Captures, BodyU1, BodyU),
    cpp_lambda_defaults(Ps1, Ps, PsD), append(Self, PsD, MPs), Op0 = method(0, OpQs1, Ret, operator('()'), MPs, LV, BodyU),
    ( TPs == [] -> Op = Op0 ; Op = template(0, TPs, Op0) ),
    %% A CAPTURELESS LAMBDA CONVERTS TO A POINTER TO FUNCTION ([expr.prim.lambda.closure]/8; 0.112): its closure has a
    %% conversion operator to `R (*)(Ps)' answering the address of a STATIC INVOKER, `lambda.K.fn', which calls the
    %% operator() over a null `this' (nothing captured, nothing read through it) -- 0.100's thunk for a static method.
    %% libc++'s <format> writes its output buffer's flush as `__flush_([](_CharT *__p, size_t __n, void *__o) { ... })'
    %% into a member of function-pointer type; a generic lambda and one with an explicit object parameter have none here.
    (   Ms0 == [], TPs == [], SN == none, Ret \= base(_, [auto]), LV == false, \+ memberchk(cap(default, _), Caps)   % ... nor has one with a capture-default one (1.6.214), and none with an ellipsis, which clang++ refuses (`cannot compile this lambda conversion to variadic function yet')
    ->  atom_concat(Name, '.fn', Invoker), FPT = ptr([], fn(Ret, Ps, FMark)), ccl_declare(Invoker, fn(Ret, Ps, false)),   % a pointer to a NOEXCEPT function where the call operator does not throw ([expr.prim.lambda.closure]/8; 0.205)
        Conv = [method(0, [const], FPT, operator(conv(FPT)), [], false, block([return(0, addr(id(Invoker)))]))]
    ;   Conv = [] ),
    append(Ms0, [Op|Conv], Ms),
    G = cpp_item(declare(0, base([], [class(struct, Name, [], Ms)])), Its),
    cpp_note_encl_consts(Name), cpp_isolated(( cpp_register_class(0, Name, [], Ms), cpp_rc_inst(closure, ( nb_current('$cpp_in_lib', no) -> cpp_evaluated(G) ; call(G) )) )),   % its call operator's body evaluated, wherever the lambda stands (1.6.219): made while an outer lambda's result was deduced, `[] { return m; }()' was typed through a null object of the class, kept so and built with no word
    cpp_add_instance_items(Its),
    ( Conv \== [] -> cpp_closure_invoker(Name, Invoker, Ret, Ps, Its) ; true ),
    cpp_closure_value(T, Name, Ms0, Items, E).
%% A CAPTURE LIST'S FAULTS ([expr.prim.lambda.capture]/2, /5, /8; 1.6.214): `[i, i]', `[&i, i]', `[=, i]' and `[&, &i]' were taken, with no word, and `[this]' where there is none was
%% `unknown type name 'none''
cpp_lambda_caps_check(Ctx, Caps) :- ( nb_getval('$cpp_in_lib', no), cpp_caps_fault(Ctx, Caps, W) -> cpp_refuse_prog(W) ; true ).
cpp_caps_fault(Ctx, Caps, this_no_capture) :- ( memberchk(cap(this), Caps) ; memberchk(cap(star_this), Caps) ), \+ ( atom(Ctx), Ctx \== none ), !.
cpp_caps_fault(_, Caps, capture_by(D)) :- ( memberchk(cap(default, '='), Caps) -> D = '=', K = val ; memberchk(cap(default, _), Caps), D = '&', K = ref ), member(cap(K1, N), Caps), K1 == K, atom(N), !.
%% ... a closure whose lambda has a capture-default, which converts to no pointer to a function whatever it captures ([expr.prim.lambda.closure]/8; 1.6.214): `int (*p)(int) =
%% [&](int x) { return x; };' was taken
cpp_closure_default(C) :- '$cpp_lambda_cls'(k(_, Caps, _, _, _, _, _), C, _, _, _), !, memberchk(cap(default, _), Caps).
%% A CLOSURE OF A DEFAULT ARGUMENT AND OF A DEFAULT MEMBER INITIALIZER IS NAMED THERE (1.6.196; Itanium 5.1.8, clang's
%% getCurrentMangleNumberContext), not in the function whose call or constructor evaluates it: `struct S { int a = [] { ... }(); int m(int x =
%% [] { ... }()); }' has `N1S1aMUlvE_E' and `ZN1S1mEiEd_UlvE_', one closure in every unit that holds the class, and a free function's
%% default argument one of file scope, `$_N'. Named in the caller they took the caller's numbers, so clang++'s unit of the same inline
%% function named another closure so, and a unit linked with clang++'s ran the other's body. The mark is the lambda's own, among its
%% captures, put there where the class and the function note the initializer (cpp_dctx_mark/3), a lambda in a lambda's body left
cpp_dctx_mark(_, E, E) :- \+ nb_getval('$cpp_in_lib', no), !.
cpp_dctx_mark(D, E0, E) :- ( cpp_has_lambda(E0) -> cpp_dctx_mark_(D, E0, E) ; E = E0 ).
cpp_dctx_mark_(D, lambda(Caps, Ps, R, B), lambda([dctx(D)|Caps], Ps, R, B)) :- is_list(Caps), !, ( memberchk(dctx(_), Caps) -> fail ; true ).
cpp_dctx_mark_(D, T0, T) :- compound(T0), \+ T0 = str(_), \+ T0 = lambda(_, _, _, _), !, T0 =.. [F|As0], cpp_dctx_marks(As0, D, As), T =.. [F|As].
cpp_dctx_mark_(_, T, T).
cpp_dctx_marks([], _, []).
cpp_dctx_marks([A0|As0], D, [A|As]) :- cpp_dctx_mark_(D, A0, A), cpp_dctx_marks(As0, D, As).
cpp_has_lambda(T) :- compound(T), ( T = lambda(_, _, _, _) -> true ; T \= str(_), T =.. [_|As], member(A, As), cpp_has_lambda(A) ), !.
%% where it is: a member of its class (a local class's stays its constructor's), a parameter of the member function of a name,
%% counted from the last, or file scope
cpp_dctx_encl(dmi(C, N), var(smem(C, N))) :- !, \+ catch('$cpp_lname'(C, _, _), _, fail).
cpp_dctx_encl(darg(Name, K), Encl) :- ( cpp_dctx_member(Name, C, F) -> \+ catch('$cpp_lname'(C, _, _), _, fail), Encl = darg(F, K) ; Encl = none ).
cpp_dctx_member(Name, C, F) :- '$cpp_cls'(C, cls(_, _, Ms, _, _, _)), atom(C), atom_concat(C, R, Name), sub_atom(R, 0, 1, _, '.'), cpp_dctx_member_(Ms, C, Name, F), !.
cpp_dctx_member_(Ms, C, Name, fsig(member, C, M, Ret, Ps, V, Qs, none)) :- member(method(_, Qs, Ret, M, Ps, V, _), Ms), catch(cpp_mangle_q(C, M, Qs, Ps, Name), _, fail).
cpp_dctx_member_(Ms, C, Name, fsig(ctor, C, C, none, Ps, V, [], none)) :- member(ctor(_, _, Ps, _, _), Ms), catch(cpp_mangle(C, C, Ps, Name), _, fail), ( cpp_ctor_va_of(C, Ps, V) -> true ; V = false ).
%% THE LINE A CLOSURE IS MADE AT (1.6.56): the statement's where a statement is walked ('$cpp_temps' a list), else the file-scope
%% item's ('$cpp_item_line', cpp_items/2) -- a file-scope walk keeps no statement's line, and the last one is another
%% function's
cpp_closure_line(L) :- ccl_global('$cpp_temps', Ts, none), is_list(Ts), !, nb_current('$cpp_line', L), integer(L), L > 0.
cpp_closure_line(L) :- nb_current('$cpp_item_line', L), integer(L), L > 0.
%% A LAMBDA'S NOEXCEPT IS ITS CALL OPERATOR'S ([expr.prim.lambda.closure]/1, /8; 0.205): the reader's `lnx(yes)' and `lnx(cond(E))'
%% the qualifiers `noexcept' and `noexcept(E)' of its operator() -- a template's condition substituted at its instance, which
%% cpp_make_member/9 notes ('$cpp_nxdef') -- and the pointer a captureless one converts to is a pointer to a noexcept function
%% where its operator() cannot throw. The reader dropped it, and every closure's call was noexcept: `noexcept(a(1))' of `[](int
%% x) { return x + 1; }' and `std::is_nothrow_invocable_v<decltype(a), int>' were 1, where clang++ gives 0
cpp_lambda_nx(Caps, Qs, [noexcept|Qs], q(false, [noexcept])) :- memberchk(lnx(yes), Caps), !.
cpp_lambda_nx(Caps, Qs, [noexcept(E)|Qs], M) :- memberchk(lnx(cond(E)), Caps), !,
    ( catch(( cpp_unevaluated(cpp_expr(none, E, E1)), cpp_const_bool(E1, true) ), _, fail) -> M = q(false, [noexcept]) ; M = false ).
cpp_lambda_nx(_, Qs, Qs, false).
%% a lambda's parameters: its explicit object parameter apart, its template parameters and the ones its `auto's invent
cpp_lambda_sig(Caps, Ps0, Name, Ps1, TPs, Ps, SN, Self, SelfPs) :-
    ( Ps0 = [param(this(ST0), SN)|Ps1] -> true ; Ps1 = Ps0, SN = none ),                                         % C++23: an explicit object parameter: the closure itself, `this auto self'
    %% A GENERIC LAMBDA IS A CLOSURE WHOSE `operator()' IS A MEMBER TEMPLATE ([expr.prim.lambda.closure]/3), which
    %% is what an `auto' parameter means and what C++20's `[]<class T>(T)' writes out: the template's parameters are
    %% the lambda's own, then one INVENTED per `auto' (cpp_auto_params, 0.42's rule for an abbreviated function
    %% template), and the result type is deduced at the CALL, where the arguments are known. Refused by name since
    %% 0.42; libc++'s `__find_generic' is `[&]<class _ValT>(_ValT&& __val) -> bool { return __val == __value; }'.
    ( memberchk(tparams(TPs0), Caps) -> true ; TPs0 = [] ),
    cpp_auto_params(Ps1, 0, Ps1a0, TPsA), cpp_params_own(tmpl, Ps1a0, Ps1a), append(TPs0, TPsA, TPs00), cpp_lambda_constraint(Caps, Ps1a, TPs00, TPs),
    cpp_lambda_params(Ps1a, TPs, Ps),
    ( SN == none -> Self = [], SelfPs = Ps ; cpp_self_type(ST0, Name, ST), Self = [param(this(ST), SN)], SelfPs = [param(ST, SN)|Ps] ).
%% a lambda's captures where it is made: the closure's members and the values that initialize them, `this' among them
cpp_lambda_caps(Ctx, Caps, SelfPs, Body, Captures, Ms0, Items, This) :-
    cpp_captures(Ctx, Caps, SelfPs, Body, Captures0),
    (   cpp_captures_this(Ctx, Caps, Body, EC)                                                   % `[this]', and a default capture where the body names the enclosing class
    ->  ( memberchk(cap(star_this), Caps) -> This0 = star(EC) ; This0 = yes(EC) )
    ;   This0 = no ),
    ( This0 = yes(EC1) -> cpp_implicit_this(Caps, SelfPs, Body, EC1) ; true ), ( This0 \== no, Captures0 \== [], nb_getval('$cpp_in_lib', no) -> arg(1, This0, EC2), cpp_this_placed(Caps, SelfPs, Body, EC2, Captures0, Captures) ; Captures = Captures0 ),
    cpp_lambda_this_held(Caps, This0, This),
    cpp_lambda_capvals(Ctx, Captures, This, Ms0, Items).
%% THE OBJECT'S PLACE AMONG THE CAPTURES (1.6.258): where the list writes `this' or `*this', and under a capture-default after the captures whose first use stands before the object's; a mark
%% `'$this'-at' in the captures where it is not the first
cpp_this_placed(Caps, Ps, Body, EC, Cs, Cs1) :- ( append(Before, [C|_], Caps), ( C == cap(this) ; C == cap(star_this) ) -> findall(N, ( member(X, Before), ( X = cap(_, N) ; X = cap(_, N, _) ) ), Ns)
    ; findall(N, ( member(X, Caps), ( X = cap(K, N), K \== default ; X = cap(_, N, _) ) ), Ns0), cpp_lambda_free_order(Ps, Body, Fr), ( once(cpp_this_use(Body, Fr, EC, 0, U, _)), append(Fs, [U|_], Fr) -> true ; Fs = [] ), append(Ns0, Fs, Ns) ), !,
    findall(N-H, ( member(N-H, Cs), memberchk(N, Ns) ), As), ( As == [] -> Cs1 = Cs ; findall(N-H, ( member(N-H, Cs), \+ memberchk(N, Ns) ), Bs), append(As, ['$this'-at|Bs], Cs1) ).
%% ... the members and the values with the object's put at its mark
cpp_this_put(Cs, X, Xs, Ys) :- ( append(As, ['$this'-at|_], Cs) -> length(As, K), length(Hs, K), append(Hs, Ts, Xs), append(Hs, [X|Ts], Ys) ; Ys = [X|Xs] ).
%% C++20'S IMPLICIT CAPTURE OF this UNDER `[=]' IS DEPRECATED (1.6.218; [depr.capture.this], P0806R2; clang's warn_deprecated_this_capture, on by default): `[=] { return a; }' in a member
%% function is `implicit capture of 'this' with a capture default of '=' is deprecated', at the first use of the object, with the note of the capture's default; a static member, a name of the
%% lambda's own and an operand that is not evaluated are no use of it, and `[=, this]', `[=, *this]' and `[&]' say none. It was built with no word
cpp_implicit_this(Caps, Ps, Body, EC) :- nb_getval('$cpp_in_lib', no), ccl_std_at_least(20), \+ cpp_closure_class(EC), memberchk(cap(default, '='), Caps), \+ memberchk(cap(this), Caps),
    cpp_lambda_free(Ps, Body, Fr), ( nb_current('$cpp_line', L) -> true ; L = 0 ), once(cpp_this_use(Body, Fr, EC, L, N, L0)), !,
    ( memberchk(at(LL, _), Caps) -> true ; LL = L ), ( L0 =\= LL, nb_current('$ccl_src_file', F), catch(dr_this_line(F, L0, N, L1), _, fail) -> true ; L1 = L0 ),
    cpp_at_line(L1, cpp_warn(say('implicit capture of ''this'' with a capture default of ''='' is deprecated', ' [-Wdeprecated-this-capture]', [n(LL, 'add an explicit capture of ''this'' to capture ''*this'' by reference')]))).
cpp_implicit_this(_, _, _, _).
cpp_this_use(this, _, _, L, this, L) :- !.
cpp_this_use(id(N), Fr, C, L, N, L) :- !, ( N == this -> true ; atom(N), memberchk(N, Fr), \+ cpp_local(N), cpp_this_member(C, N) ).
cpp_this_use(T, Fr, C, L0, N, LN) :- compound(T), T =.. [F|As], \+ memberchk(F, [sizeof, sizeof_type, sizeof_pack, alignof, decltype, typeid, noexcept, requires, class]),
    ( As = [A|_], integer(A), A > 0, F \== int -> L = A ; L = L0 ), member(X, As), cpp_this_use(X, Fr, C, L, N, LN).
cpp_this_member(C, N) :- cpp_data_member(C, N, _), !.
cpp_this_member(C, N) :- cpp_has_member(C, N), \+ cpp_static_member(C, N, _), \+ cpp_static_method_class(C, N, _).
%% ... the captures of a reference, whose object clang's fortify check knows not (1.6.196, ir_fort_place/3)
cpp_note_cap_refs(Name, Ctx, Captures) :- forall(( member(N-How, Captures), atom(N), ( How = ref(_) ; How = val(_) ), ( cpp_local(N) -> ccl_declared(N, T), ( T = ref(_, _) ; T = rref(_, _) ) ; atom(Ctx), '$cpp_cap_ref'(Ctx, N) ) ), assertz('$cpp_cap_ref'(Name, N))).
cpp_lambda_capvals(Ctx, Captures, This, Ms0, Items) :-
    findall(member(MT, N, none), ( member(N-How, Captures), cpp_cap_member_type(How, MT) ), Ms1),
    findall(item([], V), ( member(N-How, Captures), cpp_cap_init(N, How, V0), cpp_expr(Ctx, V0, V) ), Items1),
    (   This = star(EC)                                                                          % `[*this]' ([expr.prim.lambda.capture]/10; 0.99): the OBJECT copied into the closure, reached through the same member
    ->  cpp_this_item(Ctx, EC, ThisV), cpp_this_quals(ThisV, TQ), cpp_this_put(Captures, member(base(TQ, [typedef(EC)]), '$this', none), Ms1, Ms0), cpp_this_put(Captures, item([], deref(ThisV)), Items1, Items)
    ;   This = yes(EC)                                                                           % `this' where the lambda is made: the method's pointer, or -- inside a closure that captured it -- the object's address (0.117)
    ->  cpp_this_item(Ctx, EC, ThisV), cpp_this_quals(ThisV, TQ), cpp_this_put(Captures, member(ref([], base(TQ, [typedef(EC)])), '$this', none), Ms1, Ms0), cpp_this_put(Captures, item([], ThisV), Items1, Items)   % a REFERENCE to the object, as a `[&x]' capture is: the lowering reads a reference member through, and the check counts it as one
    ;   Ms0 = Ms1, Items = Items1 ).
%% A GENERIC LAMBDA'S PARAMETERS THAT NAME ITS OWN TEMPLATE PARAMETERS STAY AS WRITTEN WHERE THE TABLES KNOW THE NAME (0.126): the template parameter hides every outer
%% name ([temp.local]), and `cpp_type' resolves through the tables. A typedef in a block joins the unit's one table, and libc++ writes `using _Up = __libcpp_remove_reference_t<_Tp>;'
%% inside a function: the second parameter of `[]<class _Tp, class _Up>(const _Tp &__t, const _Up &__u)' -- libc++ 21's `__synth_three_way', the comparison a vector's `<=>' is
%% built on -- became `const _Tp &', `_Up' could not be deduced and `std::three_way_comparable<std::vector<int>>' was false. Only a parameter whose type names such a
%% template parameter is kept; the rest resolve as before. `lambdatparam.cpp'. WHATEVER THE TABLES KNOW (0.162): resolved, `std::index_sequence<_Is...>'
%% with the pack `_Is' free was `integer_sequence<size_t>', no argument took it (argument_mismatch), and the in-place call of `[=]<size_t...
%% _Is>(index_sequence<_Is...>) { ... }(make_index_sequence<N>{})' -- libc++ 21's `__load_vector' -- reached the lowering raw. `vector.cpp'.
cpp_lambda_params(Ps0, TPs, Ps) :-
    findall(H, ( member(tparam(_, H, _), TPs), atom(H) ), Hidden), Hidden \== [], !,
    cpp_params_hiding(Ps0, Hidden, Ps).
cpp_lambda_params(Ps0, _, Ps) :- cpp_plain_params(Ps0, Ps).
%% ... its parameters' default arguments kept in the call operator's ([dcl.fct.default]/1; 1.6.196): `d(1)' of `[](int a, int b = 7) {...}' was
%% `no matching function for call to object of type '(lambda at ...)''
cpp_lambda_defaults([P0|Ps0], [P|Ps], [Q|Qs]) :- !, ( P0 = param(_, _, D), D \== none, P = param(T, N) -> Q = param(T, N, D) ; Q = P ), cpp_lambda_defaults(Ps0, Ps, Qs).
cpp_lambda_defaults(_, Ps, Ps).
cpp_params_hiding([], _, []).
cpp_params_hiding([P|Ps], Hidden, [Q|Qs]) :-
    (   cpp_param_t(P, T), member(H, Hidden), cpp_names_in(T, H) -> arg(2, P, N), Q = param(T, N)
    ;   cpp_plain_params([P], [Q]) ),
    cpp_params_hiding(Ps, Hidden, Qs).
%% A LAMBDA'S REQUIRES-CLAUSE IS ITS OPERATOR TEMPLATE'S CONSTRAINT ([expr.prim.lambda.closure]/3; 0.112; dropped by
%% the reader since 0.84): the head's and the trailing one, conjoined into the ONE requires entry the template's
%% parameters end with (cpp_auto_params' own), a parameter named in a `decltype' replaced by its declared type -- the
%% invented `$A1' for an `auto' -- so the check after the binding reads it. Only the PROGRAM's lambdas here; a library's
%% (libc++'s __synth_three_way, whose clause names the parameters themselves) is the TRAILING clause of its call operator
%% (cpp_lib_lambda_req, 0.136), checked as a member template's is, with the parameters declared: it had stayed unchecked.
cpp_lambda_constraint(Caps, Ps, TPs0, TPs) :- TPs0 \== [], \+ nb_getval('$cpp_in_lib', yes),
    findall(R, member(lreq(R), Caps), Rs0), Rs0 \== [], !,
    findall(R1, ( member(R0, Rs0), cpp_lreq_subst(R0, Ps, R1) ), Rs), cpp_conj_reqs(Rs, R),
    ( append(TPsA, [requires(R00)], TPs0) -> append(TPsA, [requires(bin('&&', R00, R))], TPs) ; append(TPs0, [requires(R)], TPs) ).
cpp_lambda_constraint(_, _, TPs, TPs).
cpp_lib_lambda_req(Caps, TPs, Qs, Qs1) :- TPs \== [], nb_getval('$cpp_in_lib', yes), findall(R, member(lreq(R), Caps), Rs), Rs \== [], !, cpp_conj_reqs(Rs, R), append(Qs, [requires(R)], Qs1).
cpp_lib_lambda_req(_, _, Qs, Qs).
cpp_lreq_subst(requires_expr(Qs, Rs), Ps, requires_expr(Qs1, Rs1)) :- !, cpp_lreq_subst(Qs, Ps, Qs1), findall(P, ( member(P, Ps), arg(2, P, N), \+ ( member(Q, Qs), compound(Q), arg(2, Q, N1), N1 == N ) ), Ps1), cpp_lreq_subst(Rs, Ps1, Rs1).   % ... whose own parameters hide the function's (1.6.285)
cpp_lreq_subst(base(Q, [decltype(id(N))]), Ps, T) :- atom(N), cpp_lreq_param(N, Ps, T0), !, ( Q == [] -> T = T0 ; ccl_add_quals(Q, T0, T) ).
cpp_lreq_subst(id(N), Ps, E) :- atom(N), cpp_lreq_param(N, Ps, T0), !, ccl_unref(T0, T), E = deref(cast(ptr([], T), int(0))).   % the name in an expression (1.6.214)
cpp_lreq_subst(X, Ps, Y) :- compound(X), !, X =.. [F|As], cpp_lreq_subst_l(As, Ps, Bs), Y =.. [F|Bs].
cpp_lreq_subst(X, _, X).
cpp_lreq_subst_l([], _, []).
cpp_lreq_subst_l([A|As], Ps, [B|Bs]) :- cpp_lreq_subst(A, Ps, B), cpp_lreq_subst_l(As, Ps, Bs).
cpp_lreq_param(N, Ps, T) :- ( memberchk(param(T0, N), Ps) ; memberchk(param(T0, N, _), Ps) ), !, ( T0 = pack(T1) -> T = T1 ; T = T0 ).   % (a pack's pattern, 1.6.285: the expansion stands around the name)
cpp_closure_invoker(Name, Invoker, Ret, Ps, Its) :-
    atom_concat(Name, '.op.call', Pfx), member(function(_, _, _, OpName, _, _, _), Its), atom(OpName), sub_atom(OpName, 0, _, _, Pfx), !,
    cpp_thunk_params(Ps, 1, IPs, Args),
    ( ccl_resolve_type(Ret, base(_, [void])) -> IB = block([expr(0, call(id(OpName), [nullptr|Args]))]) ; IB = block([return(0, call(id(OpName), [nullptr|Args]))]) ),
    cpp_add_instance_items([function(0, none, Ret, Invoker, IPs, false, IB)]).
cpp_closure_invoker(Name, _, _, _, _) :- cpp_refuse(0, closure_invoker(Name)).
%% THE CLOSURE OBJECT: a compound literal of its captures' values -- unless a capture BY VALUE is of a class with
%% constructors (a `std::string', a class with a destructor, the object itself under `[*this]'), which C++ COPIES
%% through its copy constructor ([expr.prim.lambda.capture]/10) and the closure's destructor destroys: then the
%% closure is built member by member as an aggregate whose member constructs is (cpp_aggregate_inits, the temporary
%% road of 0.83), a reference member BOUND to its object, and the temporary is destroyed with the statement or elided
%% into the local it initializes. Bitwise, `[t]' of a class with a destructor held a copy no constructor made and
%% destroyed it once more than it was made (0.101).
cpp_closure_value(_, _, Ms, Items, _) :- nb_getval('$cpp_in_lib', no), cpp_closure_copies(Ms, Items), fail.
cpp_closure_value(T, Name, Ms, Items, V) :- cpp_closure_spread(Ms, Items, Items1), Items1 \== Items, !, cpp_closure_value(T, Name, Ms, Items1, V).   % an array member takes its elements, a list of them where they are few (1.6.196, cpp_capture_how/3)
cpp_closure_value(T, Name, Ms, Items, stmt_expr(block(Ss))) :-
    member(member(MT, _, _), Ms), MT \= ref(_, _), cpp_element_type(MT, ME), cpp_class_of_type(ME, MC), ( cpp_elem_made(MC) -> true ; cpp_cloned_class(MC) ), !,
    cpp_class_l(Name, cls(_, Data, _, _, _)),
    findall(V, ( member(item(_, V0), Items), cpp_closure_bind_value(V0, V) ), Vs),
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), cpp_aggregate_vals(Data, Vs, id(Tmp), 0, Inits),
    (   cpp_dtor(Name, Dtor), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> nb_getval('$cpp_temps', Ts1), nb_setval('$cpp_temps', [tmp(Tmp, T, Dtor)|Ts1]), Ss0 = Inits
    ;   Ss0 = [declaration(0, none, T, [var(Tmp, T, none)])|Inits] ),
    append(Ss0, [expr(0, id(Tmp))], Ss), cpp_trace(closure_value(Name, Ss)).
cpp_closure_value(T, _, Ms, Items, stmt_expr(block(Ss))) :- cpp_closure_far(Ms, Items), !,   % ... and by a copy of the array where they are many
    ccl_gensym('$tmp', Tmp), ccl_declare(Tmp, T), cpp_closure_arrays(Ms, Items, Tmp, Items1, Cs),
    append([declaration(0, none, T, [var(Tmp, T, init(Items1))])|Cs], [expr(0, id(Tmp))], Ss).
cpp_closure_value(T, Name, _, Items, compound_lit(T, init(Items))) :- cpp_trace(closure_bitwise(Name)).
%% ... a capture of a class whose copy constructor is deleted ([expr.prim.lambda.capture]/15, [dcl.fct.def.delete]/2; 1.6.294): `[n]' and `[x = n]' over `N(const N &) = delete' copied the bytes with no word; the
%% constructor is chosen as a declaration's is, which refuses it
cpp_closure_copies([member(MT, _, _)|Ms], [item(_, V)|Is]) :- ( cpp_class_of_type(MT, C), MT \= ref(_, _), MT \= rref(_, _), \+ cpp_lib_class(C), catch('$cpp_mem_del'(C, '$ctor', _, Ps, _), _, fail), cpp_copy_or_move(C, Ps), cpp_lvalue(V), catch(cpp_class_of_type_of(V, D), _, fail), D == C -> ( cpp_ctor(C, [V], _) -> true ; true ) ; true ), cpp_closure_copies(Ms, Is).
cpp_closure_spread([], _, []).
cpp_closure_spread([member(T, _, _)|Ms], [item(D, V)|Is], [item(D, V1)|Js]) :- ( T = arr(_, _), V \= init(_), ( \+ cpp_plain_elements(T) -> true ; cpp_array_count(T, C), C =< 64 ) -> cpp_array_items(T, V, V1) ; V1 = V ), cpp_closure_spread(Ms, Is, Js).
cpp_array_count(arr(B, E), C) :- !, ccl_const_eval(B, N), ( catch(ccl_resolve_type(E, arr(B1, E1)), _, fail) -> cpp_array_count(arr(B1, E1), C1) ; C1 = 1 ), C is N * C1.
cpp_array_items(arr(B, E), V, init(Is)) :- ccl_const_eval(B, N), N1 is N - 1, numlist(0, N1, Ks), ( catch(ccl_resolve_type(E, arr(B1, E1)), _, fail) -> E2 = arr(B1, E1) ; E2 = none ),
    findall(item([], X), ( member(K, Ks), ( E2 == none -> X = index(V, int(K)) ; cpp_array_items(E2, index(V, int(K)), X) ) ), Is).
cpp_closure_far([member(T, _, _)|Ms], [item(_, V)|Is]) :- ( T = arr(_, _), V \= init(_) -> true ; cpp_closure_far(Ms, Is) ).
cpp_closure_arrays([], _, _, [], []).
cpp_closure_arrays([member(arr(B, E), N, _)|Ms], [item(_, V)|Is], Tmp, [item([], init([]))|Js], [expr(0, call(id(memcpy), [addr(member(id(Tmp), N)), V, sizeof_type(arr(B, E))]))|Cs]) :- V \= init(_), !, cpp_closure_arrays(Ms, Is, Tmp, Js, Cs).
cpp_closure_arrays([_|Ms], [I|Is], Tmp, [I|Js], Cs) :- cpp_closure_arrays(Ms, Is, Tmp, Js, Cs).
cpp_plain_elements(T) :- cpp_element_type(T, E), \+ ( cpp_class_of_type(E, C), ( cpp_has_ctors(C) ; cpp_dtor(C, _) ) ).
cpp_element_type(T, E) :- ( T = arr(_, T1) -> true ; T = base(_, [typedef(_)]), catch(ccl_resolve_type(T, arr(_, T1)), _, fail) ), !, cpp_element_type(T1, E).
cpp_element_type(T, T).
cpp_closure_bind_value(addr(X), X) :- !.                                                 % a reference capture's item is the object's address; the bind takes the object
cpp_closure_bind_value(id(this), deref(id(this))) :- !.                                 % `[this]': the reference member bound to the object
cpp_closure_bind_value(V, V).
%% A CLOSURE WITH A LAMBDA-CAPTURE HAS NO DEFAULT CONSTRUCTOR AND NO ASSIGNMENT, AND BELOW C++20 NONE HAS (1.6.287; [expr.prim.lambda.closure]/15): `is_default_constructible_v' and
%% `is_copy_assignable_v' of its type were 1, and `decltype(l) l2;' over a capture was built with members that nothing makes
cpp_closure_bare(C) :- atom(C), '$cpp_clo_bare'(C), !.
cpp_closure_class(C) :- '$cpp_clsn'(C, _, Clo, _), !, Clo == yes.
cpp_closure_class(C) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), cpp_closure_op(M), !.
cpp_closure_op(template(_, _, M)) :- !, cpp_closure_op(M).                                % a GENERIC lambda's operator() is a member template
cpp_closure_op(method(_, Qs, _, operator('()'), _, _, _)) :- memberchk(closure, Qs).   % a lambda's class: its operator() carries the mark
cpp_lambda_scope(self(C, _), C) :- !.
cpp_lambda_scope(none, C) :- !, cpp_class_ctx(C), atom(C), C \== none, catch(cpp_class_l(C, _), _, fail).   % made in a friend that the class defines (1.6.214), the library's too (1.6.289): `i - j' of two iterators of std::views::zip names its class's difference_type in a lambda
cpp_lambda_scope(Ctx, EC) :- atom(Ctx), Ctx \== none, ( cpp_closure_this(Ctx, EC) -> true ; cpp_closure_class(Ctx), cpp_enclosing(Ctx, EC) -> true ; cpp_class_l(Ctx, _), EC = Ctx ).   % the hop out is for a lambda made in a CLOSURE (0.132): made in a member of a NESTED class, the lambda went to the holder -- join_view's iterator writes `[this]() -> auto&& { if constexpr (__ref_is_glvalue) ... }', its own static was not folded, and the discarded branch was walked
%% A LAMBDA CAPTURES THIS where `[this]' says so, and under a DEFAULT capture where its body names anything of the
%% enclosing class -- a data member, a static or a method, or `this' itself. The closure keeps the enclosing object's
%% address in the member `'$this'', and inside its operator() a name of that class is reached through it, as C++'s
%% closure reaches it: the capture is by REFERENCE to the object (C++ captures the pointer, never the object).
%% ... A LAMBDA INSIDE A LAMBDA THAT CAPTURED THIS captures THE OBJECT, never the outer closure (0.117): `this' in the outer's body is
%% the enclosing object's address (cpp_closure_object), so `[this, k] { return s + k; }' made in `[this](int k) { ... }' reads
%% the member `s' of the class, as C++ has it. The outer closure itself stays what a default capture holds when the body
%% names the outer's own captures and none of the object's (the old road). `lambdathis.cpp'.
cpp_captures_this(Ctx, Caps, _, EC) :- atom(Ctx), ( memberchk(cap(this), Caps) ; memberchk(cap(star_this), Caps) ), !, ( cpp_closure_this(Ctx, EC0) -> EC = EC0 ; EC = Ctx ).
cpp_captures_this(Ctx, Caps, Body, EC) :- atom(Ctx), memberchk(cap(default, _), Caps),
    (   cpp_closure_this(Ctx, EC0), cpp_names_enclosing(EC0, Body) -> EC = EC0
    ;   cpp_names_enclosing(Ctx, Body), EC = Ctx ), !.
cpp_this_item(Ctx, EC, V) :- ( cpp_closure_this(Ctx, EC) -> cpp_closure_object([], V) ; V = id(this) ).
%% A LAMBDA'S CAPTURED OBJECT IS CONST WHERE ITS MEMBER FUNCTION IS (1.6.214; [expr.prim.this]/2, [expr.prim.lambda.closure]/6): `this' in a
%% const member function points to a const object, in a lambda of it too, nested ones and `[*this]''s copy among them -- `int l() const {
%% auto g = [this] { return f.m() + own_(); }; return g(); }' called the members that are not const, with no word, and `[this] { k = 5; }'
%% there was built. The program's code; the library's lambdas keep their object as it was
cpp_this_quals(V, Q) :- nb_getval('$cpp_in_lib', no), ( V = id(this) -> catch(ccl_type_of(V, T), _, fail), T = ptr(_, base(Q0, _)) ; V = addr(O), catch(ccl_type_of(O, T), _, fail), ( T = ref(_, base(Q0, _)) -> true ; T = base(Q0, _) ) ), is_list(Q0), !,
    findall(X, ( member(X, [const, volatile]), memberchk(X, Q0) ), Q).
cpp_this_quals(_, []).
cpp_names_enclosing(C, Body) :- cpp_ids(Body, Ids), member(N, Ids), cpp_has_member(C, N), !.
cpp_names_enclosing(_, Body) :- cpp_mentions_this(Body), !.
cpp_names_enclosing(C, Body) :- cpp_names_scoped_member(Body, C), !.   % ... AND A MEMBER OF IT OR OF A BASE NAMED WITH ITS CLASS, `S::m(x)' (1.6.26): it was no use of the object, and the call went out with a null this
cpp_mentions_this(this) :- !.
cpp_mentions_this(T) :- compound(T), T =.. [_|As], member(A, As), cpp_mentions_this(A), !.
cpp_names_scoped_member(scoped(Path, N), C) :- atom(N), catch(cpp_scope_class(Path, SC), _, fail), ( SC == C -> true ; catch(cpp_derives(C, SC), _, fail) ), cpp_has_member(SC, N), !.
cpp_names_scoped_member(T, C) :- compound(T), T \= scoped(_, _), T =.. [_|As], member(A, As), cpp_names_scoped_member(A, C), !.
cpp_has_member(C, N) :- cpp_data_member(C, N, _), !.
cpp_has_member(C, N) :- cpp_static_member(C, N, _), !.
cpp_has_member(C, N) :- '$cpp_mt'(C, N, _, _), !.                                        % a MEMBER TEMPLATE, which libc++'s vector names from a lambda inside emplace_back
cpp_has_member(C, N) :- nonvar(N), '$cpp_clsn'(C, Ns, _, _), !, ( memberchk(N, Ns) -> true ; cpp_base_scope(C, B), cpp_has_member(B, N) ), !.   % (a base's too, 1.6.219: `d(4)' of an operator() that the base has was refused)
cpp_has_member(C, N) :- cpp_class(C, cls(_, _, Ms, _, _, _)), member(M, Ms), cpp_member_named(M, N), !.
cpp_has_member(C, N) :- cpp_base_scope(C, B), cpp_has_member(B, N), !.
cpp_member_named(template(_, _, M), N) :- !, cpp_member_named(M, N).
cpp_member_named(method(_, _, _, N, _, _, _), N).
cpp_member_named(member(_, N, _), N).
cpp_note_closure_this(Name, C) :- nb_getval('$cpp_closure_this', L), nb_setval('$cpp_closure_this', [Name-C|L]).
%% A LAMBDA THAT CAPTURES `this' WHERE THERE IS NONE TO CAPTURE (1.6.69; [expr.prim.lambda.capture]/8, /10): in a lambda that
%% captured none, made in a member function, `[] { [this] { ... }; }' and `[*this]' are clang++'s `'this' cannot be implicitly
%% captured in this context' at the inner lambda, and a default capture whose body names a member too; in a static member
%% function, or a lambda made in one, `[this]' and `[*this]' are `'this' cannot be captured in this context', and a default
%% capture captures no `this', so the body's member is `invalid use of member 'm' in static member function'. Each built, the
%% static one's `this' a null pointer. The function is the walk's: an outer lambda's result is deduced in the enclosing class's
%% context, its call operator's signature the walk's. A LAMBDA IN AN UNEVALUATED OPERAND IS NO EXCEPTION (1.6.70): C++20's
%% `sizeof([this] { return m; })' in a lambda that captured nothing is clang++'s words as well, where it built
cpp_lambda_this_held(_, no, no) :- !.
cpp_lambda_this_held(Caps, This0, This) :-
    (   nb_getval('$cpp_in_lib', no), cpp_fsig_now(F), cpp_lambda_this_kind(F, K)   % in an unevaluated operand too (1.6.70): C++20's `sizeof([this] { ... })'
    ->  (   K == member -> ( ( memberchk(cap(this), Caps) ; memberchk(cap(star_this), Caps) ) -> true ; F = fsig(member, C0, _, _, _, _, _, _), cpp_unthis_note(C0) ), cpp_refuse_prog(this_not_captured)
        ;   ( memberchk(cap(this), Caps) ; memberchk(cap(star_this), Caps) ) -> cpp_refuse_prog(this_cannot_capture)
        ;   This = no )
    ;   This = This0 ).
cpp_lambda_this_kind(F, K) :- F = fsig(member, C0, _, _, _, _, FQs0, _), atom(C0),
    (   catch('$cpp_pf_closure'(C0, _, _), _, fail) -> \+ cpp_closure_this(C0, _), cpp_closure_outer(F, 0, _, FQs), ( memberchk(static, FQs) -> K = static ; K = member )
    ;   memberchk(static, FQs0), K = static ).
cpp_closure_this(Ctx, C) :- atom(Ctx), nb_getval('$cpp_closure_this', L), memberchk(Ctx-C, L).
cpp_this_of_closure(arrow(id(this), '$this')).                                           % the enclosing OBJECT, an lvalue through the reference member (the closure's own this is a pointer)
cpp_closure_member(N, Hops, member(B, N)) :- cpp_this_of_closure(R), cpp_hops(R, Hops, B).
cpp_closure_object(Hops, addr(B)) :- cpp_this_of_closure(R), cpp_hops(R, Hops, B).       % its address, which a method takes as `this'
%% the closure's own type for `this auto self': by value, by reference (an rvalue reference read as one), or as named
cpp_self_type(base(Q, [auto]), Name, base(Q, [typedef(Name)])) :- !.
cpp_self_type(ref(Q, T0), Name, ref(Q, T)) :- !, cpp_self_type(T0, Name, T).
cpp_self_type(rref(Q, T0), Name, ref(Q, T)) :- !, cpp_self_type(T0, Name, T).
cpp_self_type(T, _, T).
%% the captures, Name-val(Type) | Name-ref(Type): the ones named, then, under a default, every enclosing local the body names
%% A CAPTURE BY REFERENCE REFERS TO THE ENTITY'S OWN TYPE ([expr.prim.lambda.capture]/12; 0.227): an array stays an array and a
%% `const' stays, where a capture by copy decays. Decayed, libc++ 22's `emplace_back' lambda captured its `const char (&)[6]'
%% argument as a reference to a `const char *', which no address of an array binds: the member was bound to a temporary holding the
%% address (ir_init_sub/4), and the string was made from the temporary's bytes
cpp_captures(Ctx, Caps, Ps, Body, Captures) :- cpp_captures_(Ctx, Caps, Ps, Body, Captures), findall(N-R, ( member(N-ref(_), Captures), ( catch(ccl_declared(N, T), _, fail), ( T = ref(_, _) ; T = rref(_, _) ) -> R = yes ; R = no ) ), Rs), ( nb_current('$cpp_cap_refs', Rs0), is_list(Rs0) -> true ; Rs0 = [] ), ( Rs == [] -> true ; append(Rs, Rs0, Rs1), nb_setval('$cpp_cap_refs', Rs1) ).
%% ... a captured reference, whose type a word names with its `&' (1.6.214)
cpp_capture_was_ref(N) :- nb_current('$cpp_cap_refs', Rs), is_list(Rs), memberchk(N-R, Rs), R == yes.
cpp_captures_(Ctx, Caps, Ps, Body, Captures) :-
    findall(N-How, ( member(cap(K, N), Caps), ( K == val ; K == ref ), cpp_capturable(Ctx, N, CT), CT \== unknown, cpp_capture_how(K, CT, How) ), Explicit0),
    findall(N-How, ( member(cap(K, N, E), Caps), once(cpp_init_capture(Ctx, K, E, How)) ), Inits),   % once: the walk of a call leaves a second answer, and `[s = mk(7)]' was two members, made by two calls (1.6.196)
    append(Explicit0, Inits, Explicit1), ( Explicit0 \== [], Inits \== [], nb_getval('$cpp_in_lib', no) -> findall(X, ( member(C, Caps), ( C = cap(_, N) ; C = cap(_, N, _) ), once(( member(X, Explicit1), X = N-_ )) ), Explicit) ; Explicit = Explicit1 ),   % (in the list's order, 1.6.258)
    findall(V-VT, ( ck_sub_term(var(V, VT, _), Body), atom(V) ; member(P9, Ps), arg(1, P9, VT), arg(2, P9, V), atom(V) ), VTs), nb_setval('$cpp_read_vars', VTs),   % the body's own objects, whose types the maker knows not (cpp_read_cand/2)
    cpp_lambda_free_order(Ps, Body, Names0), findall(N, ( member(N, Names0), \+ cpp_static_shared(N, Body), \+ cpp_constant_reads(N, Body), \+ ( cpp_block_decl(N, D9), D9 = declaration(_, extern, _, _) ) ), Names),   % a static local is no capture (cpp_lambda_statics/5), nor a constant whose value alone is read
    (   memberchk(cap(default, D), Caps)
    ->  ( D == '=' -> DK = val ; DK = ref ),
        findall(N-How, ( member(N, Names), \+ memberchk(N-_, Explicit), cpp_capturable(Ctx, N, CT), CT \== unknown, cpp_capture_how(DK, CT, How) ), Implicit)
    ;   findall(N-How, ( member(N, Names), sub_atom(N, 0, _, _, '$vtd'), cpp_capturable(Ctx, N, CT), CT \== unknown, cpp_capture_how(val, CT, How) ), Im0),   % a variably modified typedef's bound is taken unasked (1.6.214, cpp_td_bounds/5)
        findall(N, ( member(N, Names), \+ memberchk(N-_, Im0) ), Names1), cpp_uncaptured(Ctx, Caps, Body, Names1, Explicit, Im1), append(Im0, Im1, Implicit) ),
    append(Explicit, Implicit, Captures).
%% A LOCAL THAT A LAMBDA WITH NO CAPTURE-DEFAULT NAMES AND CAPTURES NOT IS AN ERROR ([expr.prim.lambda.capture]/7; 1.6.214): `int x = 0; auto l = [] { return x; };' was `use of
%% undeclared identifier 'x'', and beside a file's object of the name it was that object, with no word. Each use is clang++'s `variable 'x' cannot be implicitly captured in a
%% lambda with no capture-default specified' at its statement's line, with the notes of the declaration, of the lambda -- the innermost that captures it not -- and of the captures
%% that would take it. An unevaluated operand is no use; nor is a constant's read by its value, a static's, an extern's, a function's, and a reference's to static storage
cpp_uncaptured(Ctx, Caps, Body, Names, Explicit, Implicit) :- nb_getval('$cpp_in_lib', no),
    findall(N-How, ( member(N, Names), \+ memberchk(N-_, Explicit), cpp_must_capture(Ctx, N, CT), cpp_capture_how(ref, CT, How) ), Imp), Imp \== [], findall(N, member(N-_, Imp), Ns),
    ( nb_current('$cpp_line', L) -> true ; L = 0 ), findall(U, cpp_uncap_use(Body, unk, L, L-Caps, Ns, U), Us), Us \== [], !, cpp_uncap_say(Us, []), Implicit = Imp.
cpp_uncaptured(_, _, _, _, _, []).
cpp_must_capture(Ctx, N, CT) :- cpp_capturable(Ctx, N, CT), CT \== unknown, \+ cpp_block_decl(N, _), \+ ( ccl_enumerator_tag(N, Tag), CT = base(_, [typedef(Tag)]) ), \+ catch(ccl_resolve_type(CT, fn(_, _, _)), _, fail),   % an enumerator by its own type: the table of them has another function's too (1.6.218)
    \+ ( nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), ccl_fr_in(F, '$sl'(N), _) ).
%% each use: u(Name, Line, the lambda's line and captures); C what its place does with an object (cpp_read_place/4): a constant's name is a use where the place takes
%% the object for certain, and any other name wherever it stands
cpp_uncap_use(T, _, _, _, _, _) :- \+ compound(T), !, fail.
cpp_uncap_use(id(N), C, L, Lm, Ns, u(N, L, Lm)) :- !, atom(N), memberchk(N, Ns), ( ( cpp_local_constant(N) ; cpp_local_agg(N) ) -> cpp_read_kind(C, N, odr) ; true ).
cpp_uncap_use(lambda(Cs, _, _, B), _, L, Lm, Ns0, U) :- !, findall(N, ( member(cap(K, N), Cs), memberchk(K, [val, ref]) ), Es), ( memberchk(cap(default, _), Cs) -> Lm1 = Lm ; Lm1 = L-Cs ),
    (   member(N, Es), memberchk(N, Ns0), U = u(N, L, Lm)
    ;   member(cap(K, _, E), Cs), cpp_init_cap_kind(K, C1), cpp_uncap_use(E, C1, L, Lm, Ns0, U)
    ;   findall(N, ( member(N, Ns0), \+ memberchk(N, Es) ), Ns), cpp_uncap_use(B, unk, L, Lm1, Ns, U) ).
cpp_uncap_use(catch(P, B), _, L, Lm, Ns0, U) :- !, cpp_fv_params([P], Ps), findall(N, ( member(N, Ns0), \+ memberchk(N, Ps) ), Ns), cpp_uncap_use(B, unk, L, Lm, Ns, U).
cpp_uncap_use(block(Is), _, L, Lm, Ns, U) :- is_list(Is), !, cpp_uncap_block(Is, L, Lm, Ns, U).   % a name that an earlier statement of the block declares is that one (1.6.218)
cpp_uncap_use(T, C, L0, Lm, Ns, U) :- functor(T, F, _), F \== class, \+ cpp_uneval_form(F),
    ( arg(1, T, A), integer(A), A > 0, F \== int -> L = A ; L = L0 ), cpp_read_place(T, C, X, C1), cpp_uncap_use(X, C1, L, Lm, Ns, U).
cpp_uncap_block([I|Is], L, Lm, Ns0, U) :- cpp_fv_names(I, Es), ( I = declaration(_, _, _, Vs), is_list(Vs) -> findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ds) ; Ds = [] ),
    findall(N, ( member(N, Ns0), \+ memberchk(N, Es), \+ memberchk(N, Ds) ), Ns), ( Ds \== [], Ns \== Ns0 -> cpp_uncap_vars(I, L, Lm, Ns0, U) ; cpp_uncap_use(I, unk, L, Lm, Ns, U) ).
cpp_uncap_block([I|Is], L, Lm, Ns0, U) :- cpp_fv_names(I, Es), ( I = declaration(_, _, _, Vs), is_list(Vs) -> findall(N, ( member(var(N, _, _), Vs), atom(N) ), Ds) ; Ds = [] ),
    findall(N, ( member(N, Ns0), \+ memberchk(N, Es), \+ memberchk(N, Ds) ), Ns), Ns \== [], cpp_uncap_block(Is, L, Lm, Ns, U).
%% ... each declarator's initializer after its own name, before the next one's
cpp_uncap_vars(declaration(L, S, T, [V|Vs]), _, Lm, Ns0, U) :- ( V = var(N, _, _), atom(N) -> findall(X, ( member(X, Ns0), X \== N ), Ns) ; Ns = Ns0 ),
    (   cpp_uncap_use(declaration(L, S, T, [V]), unk, L, Lm, Ns, U) ; Vs \== [], cpp_uncap_vars(declaration(L, S, base([], []), Vs), L, Lm, Ns, U) ).
%% the forms whose operand is not evaluated, in which a name is no odr-use ([expr.context]/1, [basic.def.odr]/5) and needs no capture: `[] { return noexcept(s.f()); }',
%% `alignof(decltype(d))' and, beside the constant's value, `kc + sizeof(kc)' were `variable ... cannot be implicitly captured'
cpp_uneval_form(F) :- memberchk(F, [sizeof, sizeof_type, sizeof_pack, alignof, alignof_type, alignof_expr, decltype, decltype_expr, typeof, typeid, noexcept, noexcept_expr, requires]).
cpp_uncap_say([], _).
cpp_uncap_say([u(N, L, LL0-Caps)|Us], Vs) :- ( memberchk(at(LL, _), Caps) -> true ; LL = LL0 ), findall(x, ( member(V, Vs), V == N-L-LL ), Xs), length(Xs, J),   % the uses of one line, each its own
    cpp_default_cap_notes(Caps, none, LL, Ds),
    Ns = [n(local(N, LL), ['''', N, ''' declared here']), n(LL, ['lambda expression begins here']), n(LL, ['capture ''', N, ''' by value']), n(LL, ['capture ''', N, ''' by reference'])|Ds],
    ( cpp_rc_on -> ir_rc_pend(error(not_lowered(with_notes(uncaptured(N, J), Ns)), where(file, line(L))), file) ; cpp_refuse(L, with_notes(uncaptured(N, J), Ns)) ), cpp_uncap_say(Us, [N-L-LL|Vs]).
%% ... the notes of a capture-default, none where the list captures a variable by its name (clang's buildLambdaCaptureFixit); in the file F, or by the line alone
cpp_default_cap_notes(Caps, _, _, []) :- member(cap(K, V), Caps), memberchk(K, [val, ref]), atom(V), !.
cpp_default_cap_notes(Caps, F, LL, Ds) :- findall(D, ( member(K, [value, reference]), \+ ( K == value, memberchk(cap(this), Caps), \+ ccl_std_at_least(20) ), W = ['default capture by ', K], ( F == none -> D = n(LL, W) ; D = n(F, LL, W) ) ), Ds).
%% A BLOCK'S DECLARATION OF A FUNCTION OR OF AN EXTERN OBJECT, AND A REFERENCE THAT IT BINDS TO STATIC STORAGE, are reached by a lambda and by a local class with no capture
%% (1.6.214; [expr.prim.lambda.capture]/7, [basic.def.odr]/5, [class.local]/1): `int h(int); auto b = [] { return h(2); };' of a function that another unit defines and `int &r = g;
%% [] { return r; }' were `use of undeclared identifier'. The body begins with the declaration again, as with a static's
cpp_block_decl(N, D) :- atom(N), nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), !, ccl_fr_in(F, '$bdl'(N), D).
cpp_note_block_decls(Ctx, Sto, B, Vs) :- ( nb_getval('$cpp_in_lib', no), member(var(N, T, I), Vs), atom(N), cpp_block_redecl(Ctx, Sto, B, N, T, I, D), ccl_declare('$bdl'(N), D), fail ; true ).
cpp_block_redecl(_, Sto, B, N, T, _, declaration(0, extern, B, [var(N, T, none)])) :- ( Sto == extern -> true ; T = fn(_, _, _) ), !.
cpp_block_redecl(Ctx, _, B, N, T, I0, declaration(0, none, B, [var(N, T, I)])) :- T = ref(_, _), ( I0 = ctor([I]) -> true ; I0 = init([item([], I)]) -> true ; I = I0 ), cpp_static_lvalue(Ctx, I).
cpp_static_lvalue(Ctx, id(G)) :- atom(G), !, ( cpp_local(G) -> ( cpp_static_key(G, _) -> true ; cpp_block_decl(G, _) ) ; \+ ( Ctx \== none, cpp_data_member(Ctx, G, _) ), ( catch(ccl_gdeclared(G, _), _, fail) -> true ; atom(Ctx), Ctx \== none, catch(cpp_static_use(Ctx, G, _), _, fail) ) ).
cpp_static_lvalue(_, scoped(P, N)) :- !, atom(N), ( catch(cpp_scope_class(P, C), _, fail) -> \+ catch(cpp_data_member(C, N, _), _, fail) ; true ).
cpp_static_lvalue(Ctx, paren(E)) :- !, cpp_static_lvalue(Ctx, E).
cpp_static_lvalue(Ctx, member(E, M)) :- !, atom(M), cpp_static_lvalue(Ctx, E).
cpp_static_lvalue(Ctx, index(E, int(_))) :- cpp_static_lvalue(Ctx, E).
%% A STATIC LOCAL THAT A LAMBDA'S BODY NAMES IS REACHED WITH NO CAPTURE (1.6.132, 1.6.196; [expr.prim.lambda.capture]/7, [basic.def.odr]/10:
%% only a variable of automatic storage is captured): `static int n; auto g = [] { return ++n; };' was `use of undeclared identifier
%% 'n'' -- the closure's call operator is a function of its own, and the static is its function's private global --, and under
%% `[=]' the static was COPIED into the closure, so a later read met the value that it had where the lambda was made. From 1.6.132 the
%% closure held a reference to the static: it was a pointer larger a static than clang++'s, and, no captureless one, converted to no
%% pointer to a function, `no viable conversion from '(lambda at ...)' to 'int (*)()''. The body begins with a declaration of the
%% static instead, `extern' as a block's of a file's object is, whose base holds the static's key, `'$slk'(N, G)', as the static's own
%% declaration does (cpp_static_keyed/3); the lowering gives it the static's symbol (ir_slk_bind/2), whose function is lowered first
%% (cpp_slk_units/2). A CONSTANT IS READ BY ITS
%% VALUE, as before (0.258: a const integer's `'$cv'(N)', a constexpr floating one's `'$cvf'(N)', an aggregate's members
%% `'$lagg'(N)' where the body reads its members alone)
%% ... AND A LOCAL CLASS'S MEMBER FUNCTIONS NAME THE STATICS OF THEIR FUNCTION SO TOO ([class.local]/1; 1.6.196): `static int n; struct L { int g()
%% { return ++n; } };' was `use of undeclared identifier 'n''. A member's name of the class or of a base hides one
%% ... in a default member initializer and a constructor's initializer too, and each name of the function in an unevaluated operand (1.6.218): `static int n; int v[3];
%% struct L { int a = n; int b = sizeof(v); L() : a(n + 1) {} };' was `use of undeclared identifier 'n'', a valid program. An initializer holds no declaration: it calls
%% a static member function of the class, made for it, whose body begins with the static's declaration and gives the static
cpp_local_statics(Ms0, Bs, Ms) :- findall(N, ( ck_sub_term(X, Ms0), nonvar(X), X = id(N), atom(N), ( cpp_static_key(N, _) -> true ; cpp_local(N) ) ), Ns0), Ns0 \== [], !, sort(Ns0, Ns),
    cpp_local_hid(Ns, Ms0, Bs, Hs), cpp_local_statics_(Ms0, Hs, Ms1),
    findall(A, ( member(M, Ms1), ( M = default_init(_, I) ; M = ctor(_, _, _, I, _) ; M = template(_, _, ctor(_, _, _, I, _)) ), ck_sub_term(X, I), nonvar(X), X = call(id(F), []), atom(F), atom_concat('$st_', N, F), cpp_static_giver(N, F, A) ), As0), sort(As0, As), append(Ms1, As, Ms).
cpp_local_statics(Ms, _, Ms).
%% the names of the list that a member of the class or of a base hides
cpp_local_hid(Ns, Ms, Bs, Hs) :- findall(N-x, ( member(N, Ns), ( member(Mb, Ms), cpp_local_declares(Mb, N) -> true ; member(base(_, B), Bs), cpp_local_base_has(B, N) -> true ) ), Hs).
cpp_local_declares(M, N) :- cpp_member_named(M, N), !.
cpp_local_declares(typedef(_, Vs), N) :- is_list(Vs), memberchk(var(N, _, _), Vs), !.   % a type's name and an enumerator too (1.6.219)
cpp_local_declares(nested(base(_, [S])), N) :- compound(S), ( S = enum(_, Es), is_list(Es), member(X, Es), X = enumerator(N, _) -> true ; S = class(_, N, _, _) -> true ; S =.. [_, N|_] ), !.
%% ... ANY OTHER USE OF AN AUTOMATIC LOCAL OF ITS FUNCTION ([class.local]/1, [basic.def.odr]/2; 1.6.219) is clang++'s `reference to local variable 'x' declared in enclosing function 'f'', with
%% the note of its declaration; it was `use of undeclared identifier 'x''
cpp_local_locals(Ms0, Bs, Ms) :- nb_getval('$cpp_in_lib', no), findall(N, ( ck_sub_term(X, Ms0), nonvar(X), X = id(N), atom(N), cpp_local(N) ), Ns0), Ns0 \== [], !, sort(Ns0, Ns), cpp_local_hid(Ns, Ms0, Bs, Hs), cpp_local_locals_(Ms0, Ms0, Hs, Ms).
cpp_local_locals(Ms, _, Ms).
cpp_local_locals_([], _, _, []).
cpp_local_locals_([M0|Ms0], All, Hs, [M|Ms]) :- ( \+ cpp_local_unused(M0, All), cpp_local_local_(M0, Hs, M1) -> M = M1 ; M = M0 ), cpp_local_locals_(Ms0, All, Hs, Ms).
%% (a default member initializer that each constructor's own initializer stands for is not used)
cpp_local_unused(default_init(N, _), All) :- memberchk(ctor(_, _, _, _, _), All), \+ ( member(ctor(_, _, _, Is, _), All), \+ ( is_list(Is), memberchk(init(N, _), Is) ) ).
cpp_local_local_(method(L, Q, R, N, Ps, V, B0), Hs, method(L, Q, R, N, Ps, V, B)) :- compound(B0), cpp_local_names(Ps, B0, Hs, B).
cpp_local_local_(ctor(L, Q, Ps, Is0, B0), Hs, ctor(L, Q, Ps, Is, B)) :- compound(B0), cpp_local_names(Ps, Is0, Hs, Is), cpp_local_names(Ps, B0, Hs, B).
cpp_local_local_(dtor(L, Q, B0), Hs, dtor(L, Q, B)) :- compound(B0), cpp_local_names([], B0, Hs, B).
cpp_local_local_(default_init(N, E0), Hs, default_init(N, E)) :- cpp_local_names([], E0, Hs, E).
cpp_local_local_(member(T0, N, W), Hs, member(T, N, W)) :- cpp_lambda_uneval_names([], T0, Hs, T1), cpp_local_names([], T1, Hs, T).
cpp_local_local_(template(L, TPs, M0), Hs, template(L, TPs, M)) :- cpp_local_local_(M0, Hs, M).
cpp_local_names(Ps, B1, Hs, B) :- cpp_lambda_free(Ps, B1, Ns0), findall(N-CT, ( member(N, Ns0), \+ memberchk(N-_, Hs), cpp_must_capture(none, N, CT) ), NTs), findall(N, member(N-_, NTs), Ns), ( nb_current('$cpp_line', L) -> true ; L = 0 ),
    findall(u(N, UL), ( Ns \== [], cpp_uncap_use(B1, unk, L, L-[], Ns, u(N, UL, _)) ), Us), ( Us == [] -> B = B1 ; cpp_local_say(Us), findall(N-T, ( member(N-T, NTs), memberchk(u(N, _), Us) ), Rs), cpp_uneval_subst_all(Rs, B1, B2), cpp_local_placed(Rs, B2, B) ).
%% (a refused use stands as an object at some address: one at none has a word of its own)
cpp_local_placed([], B, B).
cpp_local_placed([_-T|Rs], B0, B) :- ccl_unref(T, U), cpp_subst_term(deref(cast(ptr([], U), int(0))), deref(cast(ptr([], U), int(16))), B0, B1), cpp_local_placed(Rs, B1, B).
cpp_local_say([]).
cpp_local_say([u(N, L)|Us]) :- cpp_local_encl(N, L, W), T = with_notes(local_ref(N, W), [n(local(N, L), ['''', N, ''' declared here'])]), ( cpp_rc_on -> ir_rc_pend(error(not_lowered(T), where(file, line(L))), file) ; cpp_refuse(L, T) ), cpp_local_say(Us).
cpp_local_encl(N, L, W) :- ( nb_current('$ccl_src_file', F) -> true ; nb_current('$ccl_file', F) ), ( dr_en_any(F, N, L, DL) -> true ; dr_note_place(local(N, L), F, DL) ), dr_en_toks(F, Ts), append(Pre, [tok(id, N, L)|_], Ts), ccl_encl_of(Pre, N, DL, W), !.
cpp_local_base_has(B0, N) :- ( catch(cpp_base_name(B0, B), _, fail) -> cpp_has_member(B, N) ; atom(B0), ccl_tag(B0, Ms), member(member(_, N, _), Ms) ), !.
cpp_local_statics_([], _, []).
cpp_local_statics_([M0|Ms0], Hs, [M|Ms]) :- cpp_local_static_(M0, Hs, M), !, cpp_local_statics_(Ms0, Hs, Ms).
cpp_local_static_(method(L, Q, R, N, Ps0, V, B0), Hs, method(L, Q, R, N, Ps, V, B)) :- compound(B0), cpp_lambda_uneval_names([], Ps0, Hs, Ps), cpp_lambda_uneval_names(Ps0, B0, Hs, B1), cpp_lambda_statics(Ps, B1, Hs, B1, B).
cpp_local_static_(ctor(L, Q, Ps0, Is0, B0), Hs, ctor(L, Q, Ps, Is, B)) :- compound(B0), cpp_lambda_uneval_names([], Ps0, Hs, Ps), cpp_local_init(Ps0, Is0, Hs, Is), cpp_lambda_uneval_names(Ps0, B0, Hs, B1), cpp_lambda_statics(Ps, B1, Hs, B1, B).
cpp_local_static_(dtor(L, Q, B0), Hs, dtor(L, Q, B)) :- compound(B0), cpp_lambda_uneval_names([], B0, Hs, B1), cpp_lambda_statics([], B1, Hs, B1, B).
cpp_local_static_(default_init(N, I0), Hs, default_init(N, I)) :- !, cpp_local_init([], I0, Hs, I).
cpp_local_static_(template(L, TPs, M0), Hs, template(L, TPs, M)) :- !, cpp_local_static_(M0, Hs, M).
cpp_local_static_(nested(base(Q, [class(K, N, Bs, Ms0)])), _, nested(base(Q, [class(K, N, Bs, Ms)]))) :- is_list(Ms0), !, cpp_local_statics(Ms0, Bs, Ms).
cpp_local_static_(M, _, M).
cpp_local_init(Ps, I0, Hs, I) :- cpp_lambda_uneval_names(Ps, I0, Hs, I1), cpp_lambda_free(Ps, I1, Names), ccl_used_names(I1, [], Used),
    findall(N-F, ( member(N, Names), memberchk(N, Used), \+ memberchk(N-_, Hs), cpp_static_shared(N, I1), atom_concat('$st_', N, F) ), NFs), cpp_given_all(NFs, I1, I).
cpp_given_all([], I, I).
cpp_given_all([N-F|NFs], I0, I) :- cpp_given(I0, N, F, I1), cpp_given_all(NFs, I1, I).
cpp_given(T, _, _, T) :- \+ compound(T), !.
cpp_given(id(N0), N, F, call(id(F), [])) :- N0 == N, !.
cpp_given([A|As], N, F, [B|Bs]) :- !, cpp_given(A, N, F, B), cpp_given(As, N, F, Bs).
cpp_given(T, N, F, T1) :- T =.. [G|As], cpp_given(As, N, F, Bs), T1 =.. [G|Bs].
cpp_static_giver(N, F, method(0, [static], R, F, [], false, block([D, return(0, id(N))]))) :- cpp_static_decl(N, D), D = declaration(_, _, _, [var(_, T, _)]), ( T = ref(_, _) -> R = T ; R = ref([], T) ).
cpp_lambda_statics(Ps, Body, Captures, B0, B) :- cpp_lambda_free(Ps, Body, Names), ccl_used_names(Body, [], Used),
    findall(D, ( member(N, Names), memberchk(N, Used), \+ memberchk(N-_, Captures), ( cpp_block_decl(N, D0) -> cpp_block_decl_all(D0, D) ; cpp_static_shared(N, Body), cpp_static_decl(N, D) ) ), Ds),
    ( Ds == [] -> B = B0 ; B0 = block(Is) -> append(Ds, Is, Js), B = block(Js) ; append(Ds, [B0], Js), B = block(Js) ).
cpp_block_decl_all(D0, D) :- ( D0 = declaration(_, none, _, [var(_, _, I)]), cpp_ids(I, [G|_]), cpp_local(G), ( cpp_block_decl(G, D1) -> true ; cpp_static_decl(G, D1) ) -> cpp_block_decl_all(D1, D) ; fail ).
cpp_block_decl_all(D, D).
cpp_static_decl(N, declaration(0, extern, base(['$slk'(N, G)], [int]), [var(N, T, none)])) :- nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), !, ccl_fr_in(F, '$slk'(N), G), ccl_fr_in(F, N, T), ( '$cpp_slk_used'(G) -> true ; assertz('$cpp_slk_used'(G)) ).
cpp_static_key(N, G) :- atom(N), nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), !, ccl_fr_in(F, '$slk'(N), G).
%% ... a static local's declaration with its key, and the key in its frame; a body's `extern' declaration of one has its static's
cpp_static_keyed(static, B0, Vs, B) :- B0 = base(Q, S), is_list(Q), nb_getval('$ccl_scope', [_|_]), !, cpp_static_ids(Vs, B0, Ks), append(Ks, Q, Q1), B = base(Q1, S), cpp_static_marks(Ks).
cpp_static_keyed(extern, B, _, B) :- B = base(Q, _), is_list(Q), memberchk('$slk'(_, _), Q), !, cpp_static_marks(Q).
cpp_static_keyed(_, B, _, B).
cpp_static_marks(Q) :- forall(member('$slk'(N, G), Q), ( ccl_declare('$sl'(N), static), ccl_declare('$slk'(N), G) )).
%% ... the key, one for the declaration in each walk of its function (a result is deduced by a walk of its own): by the function, the text and
%% the place among the declarations of that text in the walk ('$cpp_slk_n', cpp_with_fsig/2)
cpp_static_ids([], _, []).
cpp_static_ids([V|Vs], B, ['$slk'(N, G)|Ks]) :- V = var(N, _, _), atom(N), !, cpp_static_id(N, V, B, G), cpp_static_ids(Vs, B, Ks).
cpp_static_ids([_|Vs], B, Ks) :- cpp_static_ids(Vs, B, Ks).
cpp_static_id(N, V, B, G) :- cpp_fsig_now(F0), ( F0 =.. [fsig, FK, FC, FN, _|FR] -> F =.. [fsig, FK, FC, FN|FR] ; F = F0 ),   % its result is deduced by one of the walks 
    ( nb_current('$cpp_slk_n', Ns0) -> true ; Ns0 = [] ), ( nb_current('$cpp_line', L) -> true ; L = 0 ), T = t(L, V, B),
    findall(x, ( member(T1, Ns0), T1 == T ), Xs), length(Xs, C), nb_setval('$cpp_slk_n', [T|Ns0]),
    ( '$cpp_slk_id'(N, K, G0), K == k(F, T, C) -> G = G0 ; ccl_gensym('$slk', G), assertz('$cpp_slk_id'(N, k(F, T, C), G)) ).
%% ... and the functions that name another's static local after the function that holds it, whose lowering gives the static its symbol
cpp_slk_units(Us, Us) :- \+ '$cpp_slk_used'(_), !.
cpp_slk_units(Us0, Us) :- maplist(cpp_slk_unit, Us0, Us).
cpp_slk_unit(unit(Is0), unit(Is)) :- !, cpp_slk_items(Is0, Is).
cpp_slk_unit(U, U).
cpp_slk_items(Is0, Is) :- cpp_slk_keyed(Is0, Ks), findall(D, ( member(k(_, Ds, _), Ks), member(D, Ds) ), All), cpp_slk_place(Ks, All, [], Is).
cpp_slk_keyed([], []).
cpp_slk_keyed([I0|Is], [k(I, Ds, Us)|Ks]) :- ( I0 = extern_c(X, Js0), is_list(Js0) -> cpp_slk_items(Js0, Js), I = extern_c(X, Js) ; I0 = namespace(L, N, Js0), is_list(Js0) -> cpp_slk_items(Js0, Js), I = namespace(L, N, Js) ; I = I0 ),
    cpp_slk_keys(I, Ds, Us), cpp_slk_keyed(Is, Ks).
%% the keys that an item defines and those that it uses and does not define
cpp_slk_keys(I, Ds, Us) :- findall(K-G, ( ck_sub_term(D, I), nonvar(D), D = declaration(_, Sto, base(Q, _), _), memberchk(Sto-K, [static-d, extern-u]), is_list(Q), member('$slk'(_, G), Q), '$cpp_slk_used'(G) ), L),
    findall(G, member(d-G, L), Ds), findall(G, ( member(u-G, L), \+ memberchk(G, Ds) ), Us).
%% each item in its order, one that uses a key not yet placed after the item that defines it
cpp_slk_place([], _, _, []) :- !.
cpp_slk_place(Ks, All, Done, Is) :- cpp_slk_pass(Ks, All, Done, Done1, Is1, Ks1), ( Is1 == [] -> findall(I, member(k(I, _, _), Ks1), Is) ; cpp_slk_place(Ks1, All, Done1, Is2), append(Is1, Is2, Is) ).
cpp_slk_pass([], _, Done, Done, [], []).
cpp_slk_pass([k(I, Ds, Us)|Ks], All, Done0, Done, Is, Rs) :-
    (   \+ ( member(G, Us), memberchk(G, All), \+ memberchk(G, Done0) ) -> append(Ds, Done0, Done1), Is = [I|Is1], cpp_slk_pass(Ks, All, Done1, Done, Is1, Rs)
    ;   Rs = [k(I, Ds, Us)|Rs1], cpp_slk_pass(Ks, All, Done0, Done, Is, Rs1) ).
cpp_static_shared(N, Body) :- ccl_static_local(N, F), \+ ccl_fr_in(F, '$cv'(N), _), \+ ccl_fr_in(F, '$cvf'(N), _),
    \+ ( ccl_fr_in(F, '$lagg'(N), _), cpp_member_reads_only(Body, N) ).
cpp_member_reads_only(T, _) :- \+ compound(T), !.
cpp_member_reads_only(member(id(N0), _), N) :- N0 == N, !.
cpp_member_reads_only(id(N0), N) :- !, N0 \== N.
cpp_member_reads_only(T, N) :- T =.. [_|As], forall(member(A, As), cpp_member_reads_only(A, N)).
cpp_lconst_typed(N, V, E) :- nb_getval('$cpp_in_lib', no), cpp_lconsts_now(LC), memberchk('$cvt'(N)-T, LC), T \= base(_, [int]), !, E = cast(T, int(V)).
cpp_lconst_typed(_, V, int(V)).
%% ... NOR IS A CONSTANT OF THE FUNCTION WHOSE EVERY USE READS ITS VALUE ([basic.def.odr]/5, [expr.prim.lambda.capture]/7; 1.6.196): `const int c = 5;
%% auto z = [=] { return c + x; };' captures x alone, and `[=] { return c; }' nothing, so its closure is empty; each held a copy of c, and
%% its size was not clang++'s. A use under an operator, a condition, a cast, an object's initializer that is no reference, a return and an
%% argument by value reads the value; an address, a reference's binding and any other use names the object, and captures it
cpp_constant_reads(N, Body) :- cpp_local_constant(N), cpp_reads_value(Body, N, unk).
cpp_local_constant(N) :- atom(N), nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), !, ( ccl_fr_in(F, '$cv'(N), _) -> true ; ccl_fr_in(F, '$cvf'(N), _) ), \+ ccl_fr_in(F, '$sl'(N), _).
cpp_local_agg(N) :- nb_getval('$ccl_scope', Fs), ccl_fr_frame(Fs, N, F), ccl_fr_in(F, '$lagg'(N), _), !.   % a constexpr array, record or pointer
cpp_reads_value(T, _, _) :- \+ compound(T), !.
cpp_reads_value(T, _, _) :- functor(T, F, _), memberchk(F, [sizeof, sizeof_type, alignof, alignof_expr, alignof_type, decltype, noexcept_expr]), !.   % an unevaluated operand reads nothing (1.6.214)
cpp_reads_value(id(N0), N, C) :- !, ( N0 == N -> cpp_read_kind(C, N, val) ; true ).
cpp_reads_value(lambda(Caps, _, _, B), N, _) :- !, \+ ( is_list(Caps), member(Cp, Caps), ( Cp = cap(_, N0) ; Cp = cap(_, N0, _) ), N0 == N ), \+ ( member(cap(K, _, E), Caps), cpp_init_cap_kind(K, C1), \+ cpp_reads_value(E, N, C1) ), cpp_reads_value(B, N, unk).
cpp_reads_value(T, _, _) :- functor(T, F, _), cpp_uneval_form(F), !.
cpp_reads_value(T, N, C) :- \+ ( cpp_read_place(T, C, X, C1), \+ cpp_reads_value(X, N, C1) ).
cpp_init_cap_kind(K, C) :- ( K == init_ref -> C = odr ; C = val ).   % `[&r = kc]' binds the object, `[r = kc]' copies its value
%% WHAT A PLACE DOES WITH AN OBJECT NAMED THERE ([basic.def.odr]/5), each part X of a term with its kind: `val' reads its value, `odr' takes the object, ref(T) binds a
%% reference to T to it -- the object where T is its type, a temporary of its value where not --, `unk' is not known here. A place that is not known captures the name
%% under a default and refuses nothing: `K<kc> k;', `case kc:', `static_assert(kb)', `if constexpr (kb)', `int x{kc};' and `int{kc}' in a lambda with no capture were
%% `variable 'kc' cannot be implicitly captured', and so was a constant's value read beside a use of the object, `kc + use(kc)', at its own place too
cpp_read_place(T, C, X, C) :- is_list(T), !, member(X, T).
cpp_read_place(T, C, X, C1) :- cpp_read_parts(T, C, Cs), !, nth1(I, Cs, C1), arg(I, T, X).
cpp_read_place(call(F, As), _, X, C) :- is_list(As), !, ( ( F = member(O, M), atom(M) -> X = O, C = odr ; X = F, C = unk ) ;   % a member function's object is the object (1.6.219): `[] { return x.get(); }' over a constexpr x was `use of undeclared identifier 'x''
     cpp_read_params(F, As, Ks), nth1(I, As, X), ( nth1(I, Ks, K) -> C = K ; C = val ) ).
cpp_read_place(T, _, X, unk) :- arg(_, T, X).
cpp_read_parts(cond(_, _, _), C, [val, C, C]).
cpp_read_parts(comma(_, _), C, [odr, C]).   % a value thrown away is not read ([expr.context]/2)
cpp_read_parts(paren(_), C, [C]).
cpp_read_parts(member(_, _), odr, [odr, unk]).
cpp_read_parts(item(_, _), C, [unk, C]).
cpp_read_parts(init(_), C, [C]).
cpp_read_parts(ctor(_), C, [C]).
cpp_read_parts(cast(Ty, _), _, [unk, C]) :- cpp_read_into(Ty, C).
cpp_read_parts(ccast(_, Ty, _), _, [unk, unk, C]) :- cpp_read_into(Ty, C).
cpp_read_parts(compound_lit(Ty, _), _, [unk, C]) :- cpp_read_into(Ty, C).
cpp_read_parts(var(_, Ty, _), _, [unk, unk, C]) :- cpp_read_into(Ty, C).
cpp_read_parts(return(_, _), _, [unk, C]) :- ( nb_current('$cpp_lam_ret', RT), RT \== none -> cpp_read_into(RT, C) ; C = val ).
cpp_read_parts(T, _, Cs) :- functor(T, F, N), cpp_read_table(F, N, Cs).
cpp_read_table(bin, 3, [unk, val, val]).
cpp_read_table(index, 2, [val, val]).
cpp_read_table(arr, 2, [val, unk]).
cpp_read_table(assign, 3, [unk, odr, val]).
cpp_read_table(neg, 1, [val]).
cpp_read_table(pos, 1, [val]).
cpp_read_table(not, 1, [val]).
cpp_read_table(bitnot, 1, [val]).
cpp_read_table(addr, 1, [odr]).
cpp_read_table(expr, 2, [unk, odr]).
cpp_read_table(if, 4, [unk, val, unk, unk]).
cpp_read_table(if_constexpr, 4, [unk, val, unk, unk]).
cpp_read_table(while, 3, [unk, val, unk]).
cpp_read_table(do, 3, [unk, unk, val]).
cpp_read_table(switch, 3, [unk, val, unk]).
cpp_read_table(for, 5, [unk, odr, val, odr, unk]).
cpp_read_table(static_assert, 3, [unk, val, unk]).
cpp_read_table(case, 3, [unk, val, unk]).
cpp_read_table(enumerator, 2, [unk, val]).
cpp_read_table(tmpl, 2, [unk, val]).
cpp_read_table('$narrow_checked', 2, [unk, val]).
%% ... a declared type's: a reference's, a scalar's and an `auto''s value, a name's by what it is
cpp_read_into(T, ref(X)) :- ( T = ref(_, X) ; T = rref(_, X) ), !.
cpp_read_into(base(_, [void]), odr) :- !.   % `(void)kc' reads no value
cpp_read_into(T, val) :- ( cpp_plain_written(T) ; T = base(_, [auto]) ; cpp_read_scalar(T) ), !.
cpp_read_into(_, unk).
cpp_read_kind(ref(T), N, K) :- !, ( catch(( ccl_resolve_type(T, R), cpp_read_scalar(T), ccl_type_of(id(N), NT0), ccl_unref(NT0, NT), ccl_resolve_type(NT, RN), ir_unqual(R, R1), ir_unqual(RN, R2), \+ cpp_same_type(R1, R2) ), _, fail) -> K = val ; K = odr ).
cpp_read_kind(K, _, K).
cpp_read_kind(val, N, K) :- nb_getval('$cpp_in_lib', no), catch(( ccl_type_of(id(N), T), cpp_class_of_type(T, _) ), _, fail), !, K = odr.   % a class's value is its copy constructor's argument, and `x[1]' its operator's object (1.6.219)
%% ... a call's arguments', by the parameters of the function where one alone has the name, else by those that every candidate agrees on
cpp_read_params(F0, As, Ks) :- ( F0 = id(F) ; F0 = scoped([std], F) ), atom(F), catch(ccl_declared(F, fn(_, Ps, _)), _, fail), \+ cpp_fn_valset(F), !, cpp_read_params_of(Ps, As, Ks).
cpp_read_params(F0, As, Ks) :- findall(Ks1, ( catch(cpp_read_cand(F0, Ps), _, fail), is_list(Ps), length(As, NA), cpp_arity_fits(Ps, NA), cpp_read_params_of(Ps, As, Ks1) ), Kss), Kss = [K1|_], !,
    findall(K, ( nth1(I, K1, K0), ( member(Kx, Kss), \+ ( nth1(I, Kx, K2), cpp_read_alike(K0, K2) ) -> K = unk ; K = K0 ) ), Ks).
cpp_read_params(_, As, Ks) :- findall(unk, member(_, As), Ks).
cpp_read_params_of(Ps, As, Ks) :- findall(K, ( nth1(I, As, _), ( nth1(I, Ps, P) -> ( cpp_param_type_of(P, PT) -> cpp_read_into(PT, K) ; K = unk ) ; K = val ) ), Ks).
cpp_read_alike(ref(_), ref(_)) :- !.
cpp_read_alike(K, K).
%% the functions that a call's name may be, by their parameters: free ones, templates and a class's members
cpp_read_cand(F0, Ps) :- ( F0 = id(F) ; F0 = scoped([std], F) ), atom(F), ( '$cpp_fn'(F, _, Ps, _, _) ; cpp_template(F, _, function(_, _, _, _, Ps, _, _)) ).
cpp_read_cand(F0, Ps) :- ( F0 = member(O, M) ; F0 = arrow(O1, M), O = deref(O1) ), atom(M), ( O = id(V), nb_current('$cpp_read_vars', VTs), memberchk(V-T0, VTs) -> true ; ccl_type_of(O, T0) ), T0 \== unknown, ccl_unref(T0, T), cpp_class_of_type(T, C), ( cpp_class_method(C, M, _, _, Ps, _) ; '$cpp_mt'(C, M, _, method(_, _, _, _, Ps, _, _)) ).
%% a scalar's type as written, or an array of one
cpp_plain_written(arr(_, T)) :- !, cpp_plain_written(T).
cpp_plain_written(ptr(_, _)) :- !.
cpp_plain_written(base(_, Ss)) :- is_list(Ss), Ss \== [], \+ ( member(S, Ss), \+ ( atom(S), S \== auto ) ).
%% ... or by a name of one (1.6.214): `f(c)' of a const enumeration in a lambda with no capture was refused
cpp_read_scalar(T) :- nonvar(T), T = base(_, [_|_]), nb_getval('$cpp_in_lib', no), catch(( ccl_resolve_type(T, R), ( ccl_is_arith(R) -> true ; R = ptr(_, _) -> true ; cpp_enum_type(R) ) ), _, fail), !.
cpp_read_scalar(ptr(_, _)).
%% A CAPTURED CONSTANT WHERE A CONSTANT EXPRESSION STANDS ([expr.const]/6, [expr.prim.lambda.capture]/11; 1.6.196): `[c] { int a[c]; }', `case
%% c:', `static_assert(c == 5)' and `A<c>' over the function's `const int c = 5;' read the constant, no member of the closure; each was
%% refused, `variable-sized object may not be initialized', `case value is not a constant expression'
cpp_lambda_const_places(Ps, Body, Captures, B0, B) :- cpp_lambda_free(Ps, Body, Names), nb_getval('$ccl_scope', Fs),
    findall(N-X, ( member(N, Names), ( memberchk(N-How, Captures) -> ( How = val(_) ; How = ref(_) ) ; true ), ccl_fr_frame(Fs, N, F), ccl_fr_in(F, '$cv'(N), V), integer(V), ccl_fr_in(F, N, T), ( catch(ccl_resolve_type(T, base(_, [int])), _, fail) -> X = int(V) ; X = cast(T, int(V)) ) ), NVs),
    ( NVs == [] -> B = B0 ; cpp_const_places(B0, NVs, B) ).
cpp_const_places(T, _, T) :- \+ compound(T), !.
cpp_const_places(arr(N, T0), Vs, arr(M, T)) :- !, cpp_const_place(N, Vs, M), cpp_const_places(T0, Vs, T).
cpp_const_places(case(L, E0, S0), Vs, case(L, E, S)) :- !, cpp_const_place(E0, Vs, E), cpp_const_places(S0, Vs, S).
cpp_const_places(enumerator(A, E0), Vs, enumerator(A, E)) :- !, cpp_const_place(E0, Vs, E).   % (1.6.214): `[&] { enum { Q = c }; return (int) Q; }' was 0
cpp_const_places(static_assert(L, E0, M), Vs, static_assert(L, E, M)) :- !, cpp_const_place(E0, Vs, E).
cpp_const_places(tmpl(N, As0), Vs, tmpl(N, As)) :- !, cpp_const_place(As0, Vs, As).
cpp_const_places(T0, Vs, T) :- T0 =.. [F|As0], cpp_const_places_l(As0, Vs, As), T =.. [F|As].
cpp_const_places_l([], _, []).
cpp_const_places_l([A0|As0], Vs, [A|As]) :- cpp_const_places(A0, Vs, A), cpp_shadow_drop(A0, Vs, Vs1), cpp_const_places_l(As0, Vs1, As).
%% ... up to a declaration of the name in the body, whose object is another ([basic.scope.scope]): `{ char kc = 1; same<decltype(kc), char>; }' had the outer
%% constant's type, with no word
cpp_shadow_drop(A, Vs, Vs1) :- compound(A), cpp_shadow_names(A, Ns), member(N, Ns), memberchk(N-_, Vs), !, findall(M-X, ( member(M-X, Vs), \+ memberchk(M, Ns) ), Vs1).
cpp_shadow_drop(_, Vs, Vs).
cpp_shadow_names(declaration(_, _, _, Ds), Ns) :- !, cpp_shadow_names(decl(_, Ds), Ns).
cpp_shadow_names(decl(_, Ds), Ns) :- !, is_list(Ds), findall(N, ( member(var(N, _, _), Ds), atom(N) ), Ns).   % a for's and a condition's
cpp_shadow_names([P|Ps], Ns) :- is_list(Ps), findall(N, ( member(Q, [P|Ps]), ( Q = param(_, N) ; Q = param(_, N, _) ; Q = cap(_, N, _) ), atom(N) ), Ns).   % a lambda's parameters and its init-captures
cpp_const_place(T, _, T) :- \+ compound(T), !.
cpp_const_place(id(N), Vs, X) :- memberchk(N-X0, Vs), !, X = X0.
cpp_const_place(T0, Vs, T) :- T0 =.. [F|As0], cpp_const_place_l(As0, Vs, As), T =.. [F|As].
cpp_const_place_l([], _, []).
cpp_const_place_l([A0|As0], Vs, [A|As]) :- cpp_const_place(A0, Vs, A), cpp_const_place_l(As0, Vs, As).
%% AN ENCLOSING LOCAL THAT A LAMBDA NAMES IN UNEVALUATED OPERANDS ALONE IS NOT CAPTURED, AND HAS ITS TYPE THERE (1.6.132;
%% [basic.def.odr]/2, [expr.prim.lambda.capture]/7: `sizeof(x)', `decltype(x)', `alignof' and `noexcept(x)' use nothing): `int x;
%% auto f = [] { return sizeof(x); };' was `use of undeclared identifier 'x'', and `decltype(x) y;' there `not lowered yet:
%% decltype_unknown' -- the closure's call operator is a function of its own, with none of its maker's locals. Each such name
%% is written out of the body: `decltype(x)' is its declared type, and in any other operand the name is an lvalue of its type
%% that nothing evaluates, `*(T *)0' (ccl_used_names/3 gives the names that the body uses). A capture of the name is the
%% closure's own: `[x = 2.5] { return sizeof(x); }' asks the capture's type
cpp_lambda_uneval_names(Ps, Body, Captures, Body1) :-
    cpp_lambda_free(Ps, Body, Names), ccl_used_names(Body, [], Used),
    findall(N-CT, ( member(N, Names), \+ memberchk(N, Used), \+ memberchk(N-_, Captures), cpp_local(N), ccl_type_of(id(N), CT), CT \== unknown ), NTs),
    cpp_uneval_subst_all(NTs, Body, Body2),
    findall(N-CT, ( nb_getval('$cpp_in_lib', no), member(N, Names), memberchk(N, Used), \+ memberchk(N-_, Captures), cpp_local(N), ( cpp_local_constant(N) -> true ; cpp_local_agg(N) ), ccl_type_of(id(N), CT), CT \== unknown ), Cs), cpp_const_decltype(Cs, Body2, Body1).
%% ... AND A CONSTANT THAT THE BODY READS TOO HAS ITS TYPE IN `decltype(kc)' AND `decltype((kc))' ([dcl.type.decltype]/1): `[] { return kc + same<decltype(kc),
%% const int>; }' asked the type of the value that stands for the name, int, with no word. The name alone: under any other form it may be a constant still
cpp_const_decltype([], B, B) :- !.
cpp_const_decltype(_, T, T) :- \+ compound(T), !.
cpp_const_decltype(Cs, base(Q, [decltype(E)]), T) :- ( E = id(N) ; E = paren(id(N)) ), atom(N), memberchk(N-CT, Cs), !, cpp_uneval_subst(base(Q, [decltype(E)]), N, CT, T).
cpp_const_decltype(Cs, sizeof(X), sizeof(X1)) :- nonvar(X), cpp_encl_root(X, N), memberchk(N-CT, Cs), !, cpp_uneval_subst(X, N, CT, X1).   % ... and a constexpr array's size beside its element, `sizeof u + u[1]' (1.6.219)
cpp_const_decltype(Cs, T, T1) :- T =.. [F|As], cpp_const_decltype_l(As, Cs, Bs), T1 =.. [F|Bs].
cpp_const_decltype_l([], _, []).
cpp_const_decltype_l([A|As], Cs, [B|Bs]) :- cpp_const_decltype(Cs, A, B), cpp_shadow_drop(A, Cs, Cs1), cpp_const_decltype_l(As, Cs1, Bs).
cpp_uneval_subst_all([], B, B).
cpp_uneval_subst_all([N-CT|NTs], B0, B) :- cpp_uneval_subst(B0, N, CT, B1), cpp_uneval_subst_all(NTs, B1, B).
cpp_uneval_subst(T, _, _, T) :- \+ compound(T), !.
cpp_uneval_subst(base(Q, [decltype(id(N0))]), N, CT, T) :- N0 == N, !, cpp_merge_quals(Q, CT, T).
cpp_uneval_subst(id(N0), N, CT, deref(cast(ptr([], CT1), int(0)))) :- N0 == N, !, ccl_unref(CT, CT1).
cpp_uneval_subst(T, N, CT, T1) :- T =.. [F|As], cpp_uneval_subst_l(As, N, CT, Bs), T1 =.. [F|Bs].
cpp_uneval_subst_l([], _, _, []).
cpp_uneval_subst_l([A|As], N, CT, [B|Bs]) :- cpp_uneval_subst(A, N, CT, B), cpp_uneval_subst_l(As, N, CT, Bs).
%% AN ARRAY CAPTURED BY COPY IS COPIED WHOLE (1.6.196; [expr.prim.lambda.capture]/10, the type of the member is the entity's; /15, an array's
%% elements are direct-initialized in increasing order): `char b[4] = "abc"; auto f = [b]() mutable { b[0] = 'X'; ... };' wrote
%% the outer b and a later write of b was read through the closure, with no word -- the member was a pointer --, and `sizeof(b)' in
%% the body was 8. The copy is cpp_closure_value/5's
cpp_capture_how(val, CT, val(arr(int(N), E))) :- ccl_unref(CT, CT0), catch(ccl_resolve_type(CT0, arr(B, E)), _, fail), catch(ccl_const_eval(B, N), _, fail), integer(N), N > 0, !.
cpp_capture_how(val, CT, val(CT1)) :- cpp_decayed(CT, CT1).
cpp_capture_how(ref, CT, ref(CT1)) :- ccl_unref(CT, CT1).
%% A NAME A LAMBDA CAN CAPTURE is a local of the function it is made in or -- inside a closure's operator() -- a capture of that
%% closure ([expr.prim.lambda.capture]/9; 0.117): `[a] { return [a] { return a + 1; }(); }' and the default captures of
%% `[=] { return [=] { return a * b; }(); }' named the outer closure's members, which are no locals, so the inner lambda captured
%% nothing and its body met `undeclared(a)'. The member is read as the body reads it (`this->a'), its type unreferenced.
%% `lambdanest.cpp'.
cpp_capturable(_, N, CT) :- cpp_local(N), !, ccl_type_of(id(N), CT0), ( CT0 = arr(_, E), ccl_arr_param(N) -> CT = ptr([], E) ; CT = CT0 ).
cpp_capturable(Ctx, N, CT) :- atom(Ctx), Ctx \== none, atom(N), \+ sub_atom(N, 0, 1, _, '$'), cpp_closure_class(Ctx), cpp_data_member(Ctx, N, Hops),
    cpp_access(id(this), N, Hops, E), ccl_type_of(E, CT0), ccl_unref(CT0, CT).
%% AN INIT-CAPTURE ([expr.prim.lambda.capture]/6), C++14's `[n = e]' and `[&r = e]': a member named by the capture,
%% of e's type decayed (`auto n = e') or a reference bound to e (`auto &r = e'), initialized by e in the ENCLOSING
%% scope. The reader has taken it since 0.91 (libc++'s radix sort, `[__map = std::move(__map)]') and nothing made the
%% member, so the body named nothing and the result type was refused (lambda_result_type; test/cpp/run/initcapture.cpp).
%% The initializer is walked ONCE, here, and passed on as walked (0.60's rule for an initializer).
%% AN INIT-CAPTURE BY REFERENCE OF WHAT IS NO LVALUE (1.6.133; [expr.prim.lambda.capture]/6: `[&r = e]' declares `auto &r = e;'):
%% `[&r = 5]' is clang++'s `non-const lvalue reference to type 'int' cannot bind to a temporary of type 'int''; it was `not
%% lowered yet: lvalue(int(5))'
cpp_init_capture(_, K, E, _) :- K \== init, nb_getval('$cpp_in_lib', no), ccl_global('$cpp_temps', Ts, none),
    catch(( \+ cpp_string_literal(E, _), cpp_arg_type(E, T0), T0 \== unknown, ccl_unref(T0, T1), ccl_resolve_type(T1, T), \+ cpp_record_type(T), \+ cpp_arg_lvalue(E), ir_type_aka(T, TS) ), _, fail),
    ( Ts == none -> true ; nb_setval('$cpp_temps', Ts) ), !, cpp_refuse_prog(ref_temp_bind('non-const', TS, TS)).
cpp_init_capture(Ctx, K, E, How) :- cpp_expr(Ctx, E, E1), ( K \== init, cpp_string_literal(E1, T0) -> true ; cpp_arg_type(E1, T0) ), T0 \== unknown, ccl_unref(T0, T1), ( K == init -> true ; cpp_ref_call_value_check(ref([], T1), E1) ),   % `[&r = mk(1)]' by the function that the call chose (1.6.196)
    ( K == init -> cpp_decayed(T1, CT), How = val(CT, '$cpp_walked'(E1)) ; How = ref(T1, '$cpp_walked'(E1)) ).
%% A NON-MUTABLE LAMBDA'S BY-VALUE CAPTURES ARE CONST ([expr.prim.lambda.capture]/11, [expr.prim.lambda.closure]/5, 0.117): its
%% operator() is a const member, so a write to a member copied into the closure is ill-formed. The closure's operator() here
%% is never const (a constness that no write check would read), so the rule is applied to the lambda's text: an assignment, an
%% increment or a decrement whose left side is a by-value capture, or a member of one (`c.x = 1', `++n'), is refused by name
%% unless the lambda is `mutable'. A name the body declares itself, a parameter, is not the capture (cpp_bound); a write
%% THROUGH a copied pointer (`*p = 1', `p[i] = 1', `p->x = 1') is the pointee's, which a const pointer leaves writable.
cpp_lambda_const_check(Caps, Captures, Body) :-
    (   memberchk(mutable, Caps) -> true
    ;   cpp_const_captures(Captures, Body, Ns),
        (   Ns \== [], cpp_capture_written(Body, Ns, 0, W, L) -> cpp_refuse(L, assign_to_capture(W)) ; true ) ).
cpp_const_captures(Captures, Body, Ns) :- cpp_declared_names(Body, Bound), findall(N, ( member(N-How, Captures), compound(How), functor(How, val, _), \+ memberchk(N, Bound) ), Ns).
%% ... a generic lambda's assignment of a value that its own `auto' parameters name is its instance's to say ([temp.res]; 1.6.214): `[n](auto k) { n =
%% k; }' is no error till it is called, and is one there, with the note of the instance; the write is marked for cpp_expr/3
cpp_lambda_dep_writes(Caps, Ps, Captures, Body0, Body) :- \+ memberchk(mutable, Caps), findall(N, ( member(P, Ps), P = param(PT, N), atom(N), cpp_has_auto(PT) ), Ds), Ds \== [], cpp_const_captures(Captures, Body0, Ns), Ns \== [], !,
    cpp_dep_writes(Body0, Ds, Ns, Body).
cpp_lambda_dep_writes(_, _, _, Body, Body).
cpp_dep_writes(T, _, _, T) :- ( \+ compound(T) ; T = str(_) ; T = lambda(_, _, _, _) ), !.
cpp_dep_writes(assign(Op, P0, R), Ds, Ns, assign(Op, '$cap_const'(W), R)) :- cpp_capture_root(P0, N), memberchk(N, Ns), cpp_ids(R, Is), member(I, Is), memberchk(I, Ds), !, ( P0 = id(_) -> W = N ; W = part(N) ).
cpp_dep_writes(T0, Ds, Ns, T) :- T0 =.. [F|As0], cpp_dep_writes_l(As0, Ds, Ns, As), T =.. [F|As].
cpp_dep_writes_l([], _, _, []).
cpp_dep_writes_l([A0|As0], Ds, Ns, [A|As]) :- cpp_dep_writes(A0, Ds, Ns, A), cpp_dep_writes_l(As0, Ds, Ns, As).
cpp_declared_names(param(_, N), [N]) :- atom(N), !.                            % a nested lambda's parameter hides a capture of its name
cpp_declared_names(param(_, N, _), [N]) :- atom(N), !.
cpp_declared_names(var(N, T, I), [N|Ns]) :- atom(N), !, cpp_declared_names(T, N1), cpp_declared_names(I, N2), append(N1, N2, Ns).
cpp_declared_names(T, Ns) :- compound(T), !, T =.. [_|As], cpp_declared_names_list(As, Ns).
cpp_declared_names(_, []).
cpp_declared_names_list([], []).
cpp_declared_names_list([A|As], Ns) :- cpp_declared_names(A, N1), cpp_declared_names_list(As, N2), append(N1, N2, Ns).
%% ... NOR IS A NESTED LAMBDA'S OWN COPY THE CAPTURE (1.6.214; [expr.prim.lambda.capture]/10): `[n](auto g) { return [g, n]() mutable { return n-- <= 0 ? 0 : g(); }; }'
%% was refused, a write of the outer closure's n; its initializers are the outer body's
cpp_capture_written(lambda(Caps, _, _, B), Ns0, L0, W, L) :- is_list(Caps), !,
    (   cpp_capture_written_args(caps(Caps), Ns0, L0, W, L) -> true
    ;   findall(N, ( member(N, Ns0), \+ memberchk(cap(val, N), Caps), \+ member(cap(_, N, _), Caps), \+ ( memberchk(cap(default, '='), Caps), \+ memberchk(cap(ref, N), Caps) ) ), Ns), Ns \== [], cpp_capture_written(B, Ns, L0, W, L) ).
cpp_capture_written(T, Ns, L0, W, L) :- compound(T),
    (   T = assign(_, Lhs, _), cpp_capture_root(Lhs, N), memberchk(N, Ns) -> ( Lhs = id(_) -> W = N ; W = part(N) ), L = L0
    ;   ( T = preinc(X) ; T = postinc(X) ; T = predec(X) ; T = postdec(X) ), cpp_capture_root(X, N), memberchk(N, Ns) -> ( X = id(_) -> W = N ; W = part(N) ), L = L0
    ;   T =.. [_, A1|_], integer(A1) -> cpp_capture_written_args(T, Ns, A1, W, L)       % a statement carries its line first
    ;   cpp_capture_written_args(T, Ns, L0, W, L) ).
cpp_capture_written_args(T, Ns, L0, W, L) :- T =.. [_|As], member(A, As), cpp_capture_written(A, Ns, L0, W, L), !.
cpp_capture_root(id(N), N) :- atom(N), !.
cpp_capture_root(member(X, _), N) :- cpp_capture_root(X, N).
cpp_capture_root(index(X, _), N) :- cpp_capture_root(X, N), cpp_local(N), \+ ccl_arr_param(N), catch(( ccl_type_of(X, T), ccl_resolve_type(T, arr(_, _)) ), _, fail).   % an array copied whole (1.6.214)
cpp_cap_member_type(val(CT), CT).
cpp_cap_member_type(val(CT, _), CT).
cpp_cap_member_type(ref(CT), ref([], CT)).
cpp_cap_member_type(ref(CT, _), ref([], CT)).
cpp_cap_init(N, val(_), id(N)).
cpp_cap_init(_, val(_, E), E).
cpp_cap_init(N, ref(_), addr(id(N))).
cpp_cap_init(_, ref(_, '$cpp_walked'(E)), '$cpp_walked'(addr(E))).
cpp_lambda_again(stmt_expr(block([declaration(0, none, T, [var(X, T, none)])|Is])), stmt_expr(block(Js))) :- nb_getval('$cpp_in_lib', no), atom(X), ccl_global('$cpp_temps', Ts, none), is_list(Ts), cpp_class_of_type(T, C), cpp_dtor(C, D), !, ( memberchk(tmp(X, _, _), Ts) -> true ; ccl_declare(X, T), nb_setval('$cpp_temps', [tmp(X, T, D)|Ts]) ), cpp_lambda_inner(Is, Js).   % (declared, 1.6.300: `auto f() { return [t](int q) { ... }(1); }' over a t with a destructor was `not lowered yet: call(stmt_expr(...' in every version)
cpp_lambda_again(E, E) :- ( nb_getval('$cpp_in_lib', no), cpp_lambda_tmp(E, X), ccl_global('$cpp_temps', Ts, none), is_list(Ts) -> forall(catch('$cpp_lam_tmp'(X, Y, T, D), _, fail), cpp_lambda_held(Y, T, D)) ; true ).
%% ... the temporaries of its captures' initializers too, declared in their blocks by a walk with no list, or held by a list that was thrown away: `return [c = T([=] { return t.get(); }())] { ... }();' never destroyed the inner closure's copy of t (1.6.300)
cpp_lambda_held(X, T, D) :- nb_getval('$cpp_temps', Ts), ( memberchk(tmp(X, _, _), Ts) -> true ; ccl_declare(X, T), ( D = flag(F, _), \+ ccl_declared(F, _) -> ccl_declare(F, base([], [int])) ; true ), nb_setval('$cpp_temps', [tmp(X, T, D)|Ts]) ).
cpp_lambda_inner(T, T) :- \+ compound(T), !.
cpp_lambda_inner([declaration(0, none, T, [var(X, T1, none)])|Is], Js) :- T1 == T, atom(X), sub_atom(X, 0, _, _, '$tmp'), cpp_class_of_type(T, C), cpp_dtor(C, D), !, cpp_lambda_held(X, T, D), cpp_lambda_inner(Is, Js).
cpp_lambda_inner([I|Is], [J|Js]) :- !, cpp_lambda_inner(I, J), cpp_lambda_inner(Is, Js).
cpp_lambda_inner(T, T1) :- T =.. [F|As], cpp_lambda_inner(As, Bs), T1 =.. [F|Bs].
%% ... and one that a walk with a list of its own made, which was thrown away (1.6.300): `return [t = T(1)](int p) { return p; }(1) ? T(2) : T(3);' was `not lowered yet: undeclared('$tmp_4')'
cpp_lambda_tmp(stmt_expr(block(Is)), X) :- is_list(Is), append(_, [expr(_, id(X))], Is), atom(X), !.
cpp_lambda_tmp_note(E) :- ( cpp_lambda_tmp(E, X), ccl_global('$cpp_temps', Ts, none), is_list(Ts), memberchk(tmp(X, _, _), Ts), \+ catch('$cpp_lam_tmp'(X, _, _, _), _, fail) -> forall(( member(tmp(Y, T, D), Ts), ( Y == X -> true ; ck_sub_term(Z, E), Z == id(Y) -> true ) ), assertz('$cpp_lam_tmp'(X, Y, T, D))) ; true ).
%% THE NAMES THAT A LAMBDA'S BODY TAKES FROM AROUND IT ARE THOSE THAT NO SCOPE IN IT DECLARES ([basic.scope.block], [expr.prim.lambda.capture]/7; 1.6.214): a name declared
%% anywhere in the body was none, so `[=] { { int z = 1; f(z); } return z; }' captured no z, `use of undeclared identifier 'z'', and an inner lambda's parameter was one:
%% `[](int x) { return [=](int y) { return [=](int z) { return x + y + z; }; }; }' beside a local z had two classes for one closure, `no viable conversion from returned value'
cpp_lambda_free(Ps, Body, Names) :- nb_getval('$cpp_in_lib', no), !, cpp_fv_params(Ps, Bs), cpp_fv(Body, Bs, Ns, []), sort(Ns, Names).
cpp_lambda_free(Ps, Body, Names) :-
    cpp_ids(Body, Ids0), sort(Ids0, Ids), findall(N, member(param(_, N), Ps), PNs), cpp_bound(Body, Bs0), append(PNs, Bs0, Bound),
    findall(N, ( member(N, Ids), \+ memberchk(N, Bound) ), Names).
%% ... in the order of their first uses, which clang gives the implicit captures ([expr.prim.lambda.capture]/7, /10 leaves it open; 1.6.258): the closure's members, its copies and their destruction were in the names' own order
cpp_lambda_free_order(Ps, Body, Names) :- ( nb_getval('$cpp_in_lib', no) -> cpp_fv_params(Ps, Bs), cpp_fv(Body, Bs, Ns, []), list_to_set(Ns, Names) ; cpp_lambda_free(Ps, Body, Names) ).
cpp_lambda_key_ids(Ps, Body, Ids) :- ( nb_getval('$cpp_in_lib', no) -> cpp_lambda_free(Ps, Body, Ids) ; cpp_ids(Body, Ids0), sort(Ids0, Ids) ).
cpp_fv_params(Ps, Ns) :- findall(N, ( is_list(Ps), member(P, Ps), ( P = param(_, N) ; P = param(_, N, _) ), atom(N) ), Ns).
cpp_fv(T, _, R, R) :- \+ compound(T), !.
cpp_fv(id(N), Bs, Ns, R) :- atom(N), !, ( memberchk(N, Bs) -> Ns = R ; Ns = [N|R] ).
cpp_fv(lambda(Caps, Ps, Ret, B), Bs, Ns, R) :- !, cpp_fv_caps(Caps, Bs, Ns, R1), cpp_fv_params(Ps, Ps1), findall(N, ( member(cap(_, N, _), Caps), atom(N) ), Cs), append(Ps1, Cs, Bs1), append(Bs1, Bs, Bs2), cpp_fv(l(Ps, Ret, B), Bs2, R1, R).
cpp_fv(catch(P, B), Bs, Ns, R) :- cpp_fv_params([P], Ps), !, append(Ps, Bs, Bs1), cpp_fv(B, Bs1, Ns, R).   % a handler's parameter (1.6.219): `[] { try { ... } catch (int p) { return p; } }' beside an outer p was `variable 'p' cannot be implicitly captured'
cpp_fv(block(Is), Bs, Ns, R) :- is_list(Is), !, cpp_fv_block(Is, Bs, Ns, R).
cpp_fv(T, Bs, Ns, R) :- cpp_fv_level(T, Vs, []), append(Vs, Bs, Bs1), T =.. [_|As], cpp_fv_list(As, Bs1, Ns, R).
%% ... a nested lambda's captures are uses, whatever its body names ([expr.prim.lambda.capture]/7; 1.6.300): `[=] { return [q] { return 2; }(); }' captures q; it was `use of undeclared identifier 'q'', valid C++
cpp_fv_caps([], _, R, R).
cpp_fv_caps([C|Cs], Bs, Ns, R) :- ( C = cap(K, N), atom(N), memberchk(K, [val, ref, pack, ref_pack]) -> ( memberchk(N, Bs) -> Ns = R1 ; Ns = [N|R1] ) ; cpp_fv(C, Bs, Ns, R1) ), cpp_fv_caps(Cs, Bs, R1, R).
cpp_fv_list([], _, R, R).
cpp_fv_list([A|As], Bs, Ns, R) :- cpp_fv(A, Bs, Ns, R1), cpp_fv_list(As, Bs, R1, R).
cpp_fv_block([], _, R, R).
cpp_fv_block([I|Is], Bs, Ns, R) :- cpp_fv_names(I, Es), append(Es, Bs, Bs0), ( I = declaration(_, _, T, Vs) -> cpp_fv(T, Bs0, Ns, R0), cpp_fv_vars(Vs, Bs0, Bs1, R0, R1) ; cpp_fv(I, Bs0, Ns, R1), Bs1 = Bs0 ), cpp_fv_block(Is, Bs1, R1, R).
%% ... the names that a statement declares beside its objects: a structured binding's and an enumeration's enumerators, each of which beside a local of the name
%% outside was `variable 'z' cannot be implicitly captured in a lambda', where the body names its own
cpp_fv_names(I, Ns) :- ( I = bindings(_, _, Ns0, _) ; I = bindings(_, Ns0) ), is_list(Ns0), !, findall(N, ( member(N0, Ns0), ( N0 = pack(N) -> true ; N = N0 ), atom(N) ), Ns).
cpp_fv_names(I, Ns) :- cpp_fv_enumerators(I, Ns).
cpp_fv_vars([], Bs, Bs, R, R).
cpp_fv_vars([V|Vs], Bs0, Bs, Ns, R) :- ( V = var(N, _, _), atom(N) -> Bs1 = [N|Bs0] ; Bs1 = Bs0 ), cpp_fv(V, Bs1, Ns, R1), cpp_fv_vars(Vs, Bs1, Bs, R1, R).
%% ... what a statement that is no block declares, a for's and a condition's, for the whole of it
%% ... AND THE ENUMERATORS THAT A STATEMENT DECLARES HIDE AN OUTER LOCAL'S NAME (1.6.218; [basic.scope.block]/1): `double R = 0.5; auto l = [] { enum M : short { R = 3 }; M r = R;
%% ... };' was `variable 'R' cannot be implicitly captured', and under a default the outer R was a member of the closure
cpp_fv_enumerators(I, Ns) :- ( I = declaration(_, _, T, _) -> true ; I = declare(_, T) -> true ; I = typedef(_, [var(_, T, _)|_]) ), T = base(_, Ss), is_list(Ss), !,
    findall(N, ( member(enum(_, Es), Ss), is_list(Es), member(E, Es), compound(E), functor(E, enumerator, _), arg(1, E, N), atom(N) ), Ns).
cpp_fv_enumerators(_, []).
cpp_fv_level(T, Vs, R) :- ( \+ compound(T) ; T = lambda(_, _, _, _) ; T = block(_) ), !, Vs = R.
cpp_fv_level(var(N, _, I), Vs, R) :- atom(N), !, Vs = [N|R0], cpp_fv_level(I, R0, R).
cpp_fv_level(T, Vs, R) :- cpp_fv_names(T, Ns), Ns = [_|_], !, append(Ns, R0, Vs), T =.. [_|As], cpp_fv_levels(As, R0, R).   % ... a range-based for's and a condition's
cpp_fv_level(T, Vs, R) :- T =.. [_|As], cpp_fv_levels(As, Vs, R).
cpp_fv_levels([], R, R).
cpp_fv_levels([A|As], Vs, R) :- cpp_fv_level(A, Vs, R0), cpp_fv_levels(As, R0, R).
cpp_ids(id(N), [N]) :- atom(N), !.
cpp_ids(T, Ns) :- compound(T), !, T =.. [_|As], cpp_ids_list(As, Ns).
cpp_ids(_, []).
cpp_ids_list([], []).
cpp_ids_list([A|As], Ns) :- cpp_ids(A, N1), cpp_ids_list(As, N2), append(N1, N2, Ns).
cpp_bound(var(N, _, _), [N]) :- atom(N), !.
cpp_bound(T, Ns) :- compound(T), !, T =.. [_|As], cpp_bound_list(As, Ns).
cpp_bound(_, []).
cpp_bound_list([], []).
cpp_bound_list([A|As], Ns) :- cpp_bound(A, N1), cpp_bound_list(As, N2), append(N1, N2, Ns).
%% the result type when not written: the first return's, typed under the parameters
%% A WRITTEN RESULT TYPE IS RESOLVED UNDER THE LAMBDA'S PARAMETERS ([expr.prim.lambda]: the trailing return type is in
%% the parameters' scope; 0.93): libc++ 18's basic_string move constructor initializes `__r_' from an immediately
%% invoked `[](basic_string &__s) -> decltype(__s.__r_) && { ... return std::move(__s.__r_); }(__str)', and resolved
%% with no parameter in scope the decltype was untyped, the lambda's result unknown, and the member `not constructed'
cpp_lambda_written_ret(Ret0, Ps, Ret) :- cpp_in_frame(( ccl_declare_params(Ps), cpp_type(Ret0, Ret) )).
cpp_lambda_ret(Ps, Body, Ret) :- cpp_lambda_ret(none, Ps, Body, Ret).
cpp_lambda_auto_ret(Ctx, base(Q, [auto]), Ps, Body, Ret) :- memberchk(decltype_auto, Q), !, cpp_decltype_auto_ret(Ctx, Ps, Body, Ret0), ( Ret0 == none -> cpp_rc_no_result(none, Ps, Body, Ret) ; Ret = Ret0 ).
cpp_lambda_auto_ret(Ctx, base(Q, [auto]), Ps, Body, Ret) :- !, cpp_lambda_ret(Ctx, Ps, Body, Ret), cpp_ret_constrained(0, base(Q, [auto]), Ret).
cpp_lambda_auto_ret(Ctx, ptr(Q, P), Ps, Body, Ret) :- !, cpp_lambda_ret(Ctx, Ps, Body, R), cpp_auto_ptr_ret(ptr(Q, P), R, Ret).
cpp_lambda_auto_ret(Ctx, Ret0, Ps, Body, Ret) :- Ret0 =.. [K, Q, base(QA, [auto])], cpp_lambda_ret_mode(Ctx, Ps, Body, keep, T0, Lv), ccl_unref(T0, T1), cpp_merge_quals(QA, T1, T), cpp_ref_auto_result(K, Q, T, Lv, Ret).
%% A `decltype(auto)' RESULT IS THE FIRST RETURN'S decltype ([dcl.type.auto.deduct]/5; 0.132), the return desugared in the
%% context as an `auto' result's is: an unparenthesized name or member access its DECLARED type, any other expression its
%% type under the reference its value category says -- an lvalue `T &' (`*it', a call returning one, `a[i]'), an xvalue
%% `T &&' (`std::move(*it)', a call returning one), a prvalue `T' without its top-level cv when it is no class. No return:
%% `void'; an untyped one: `none', which the caller refuses by its own name. The reader does not keep parentheses, so
%% `return (x);' is taken as `return x;'.
cpp_decltype_auto_ret(Ctx, Ps, Body0, Ret) :- cpp_in_frame(cpp_decltype_auto_ret_(Ctx, Ps, Body0, Ret)).
cpp_decltype_auto_ret_(_, Ps, block(['$in_class'(C, Body)]), Ret) :- !, cpp_in_class(C, cpp_decltype_auto_ret_(C, Ps, Body, Ret)).   % a friend template's (cpp_lambda_ret_mode_/6)
cpp_decltype_auto_ret_(Ctx, Ps, Body0, Ret) :- ccl_declare_params(Ps), cpp_body_typedefs(Body0, Body),
    (   cpp_first_return_in(Ctx, Body, E00)
    ->  ( E00 = paren(E) -> Paren = yes ; E = E00, Paren = no ),
        ( catch(cpp_unevaluated(cpp_expr(Ctx, E, E1)), error(not_lowered(W), Wh), ( cpp_unthis_word(W) -> throw(error(not_lowered(W), Wh)) ; cpp_trace(lambda_ret_refused(W)), fail )) -> true ; E1 = E ),   % unevaluated, as the `auto' road's (0.206)
        ( Paren == yes, cpp_decltype_paren_src(E, E1, T) -> Ret = T ; cpp_decltype_auto_of(E1, T) -> Ret = T ; Ret = none )   % `return (x);' is decltype((x)), a reference to x (0.197)
    ;   Ret = base([], [void]) ).
cpp_decltype_auto_of(E, T) :- cpp_decltype_of(E, T00), T00 \== unknown, !, cpp_decltype_off(T00, T0),
    (   ( T0 = ref(_, _) ; T0 = rref(_, _) ) -> T = T0
    ;   ( E = id(_) ; E = member(_, _) ; E = arrow(_, _) ) -> T = T0                                   % an unparenthesized name or member access: its declared type
    ;   cpp_xvalue_object(E) -> ccl_unref(T0, T1), T = rref([], T1)
    ;   cpp_lvalue(E) -> ccl_unref(T0, T1), T = ref([], T1)
    ;   cpp_prvalue_type(T0, T) ).
%% the first return DESUGARED in the enclosing context and then typed, as a method's auto result already was
%% (cpp_method_ret): the body of a lambda in a member function names the class's members, which have a type only
%% once they are the calls and accesses the desugaring makes of them -- and here, where the lambda stands, the
%% enclosing locals and `this' are still in scope
cpp_lambda_ret(Ctx, Ps, Body0, Ret) :- cpp_lambda_ret_mode(Ctx, Ps, Body0, decay, Ret).
%% ... Mode `keep' leaves the type as the return's expression has it: `auto &f() { return g; }' deduces `T &' with T the OBJECT's type, qualifiers and all
cpp_lambda_ret_mode(Ctx, Ps, Body0, Mode, Ret) :- cpp_lambda_ret_mode(Ctx, Ps, Body0, Mode, Ret, _).
%% ... an access that the walk here may not have is the body's own to ask, as the friend that it is (1.6.214): `friend auto operator-(Q a, Q b) { return a.v_ - b.v_; }' gave 0
cpp_lambda_ret_mode(Ctx, Ps, Body0, Mode, Ret, Lv) :- cpp_in_frame(cpp_lambda_ret_mode_(Ctx, Ps, Body0, Mode, Ret0, Lv, Why)),
    ( Ret0 == none -> cpp_rc_no_result(Why, Ps, Body0, Ret) ; nonvar(Why), Why = refused(Wf, _), \+ ( ( Wf = access(_, _, _) ; Wf = with_notes(access(_, _, _), _) ) ), Ret0 = base([], S), ir_rc_on, nb_getval('$cpp_in_lib', no) -> Ret = base([noresult], S) ; Ret = Ret0 ).   % ... its return's own fault, at its line (1.6.214): `template <class T> auto f(T k) { return k.x; }' of an int was `not lowered yet: instance_refused('f.int',lambda_result_type)'
%% ... a return whose expression the walk refused has its words, and one of a member that the class has not (1.6.214); a name that nothing declares is the recovery's (cpp_rc_no_result/4)
cpp_ret_fault(_) :- \+ nb_getval('$cpp_in_lib', no), !.
cpp_ret_fault(refused(W, _)) :- W == lambda_result_type, !.
cpp_ret_fault(refused(W, Wh)) :- nonvar(W), !, throw(error(not_lowered(W), Wh)).
cpp_ret_fault(member(X, M)) :- atom(M), ccl_type_of(X, T0), T0 \== unknown, ccl_unref(T0, T), ( cpp_class_of_type(T, C) -> \+ cpp_has_member(C, M) ; true ), !, cpp_no_member(M, X, T).
cpp_ret_fault(_).
%% ... a friend template's body in its class's words (1.6.214): `template <class P2> friend auto g(Q a, Q<P2> b) { using R = Ra<P2::num>; return Q<R>(b.v); }' was deduced over the alias itself
cpp_lambda_ret_mode_(_, Ps, block(['$in_class'(C, Body)]), Mode, Ret, Lv, Why) :- !, cpp_in_class(C, cpp_lambda_ret_mode_(C, Ps, Body, Mode, Ret, Lv, Why)).
cpp_lambda_ret_mode_(Ctx, Ps, Body0, Mode, Ret, Lv, Why) :- ccl_declare_params(Ps), cpp_body_typedefs(Body0, Body),
    (   cpp_first_return_in(Ctx, Body, E)
    ->  ( catch(cpp_at_return(Body, E, cpp_unevaluated(cpp_expr(Ctx, E, E1))), error(not_lowered(W), Wh), ( cpp_unthis_word(W) -> throw(error(not_lowered(W), Wh)) ; cpp_trace(lambda_ret_refused(W)), Why = refused(W, Wh) )) -> ( nonvar(Why) -> E1 = E ; Why = E1 ) ; E1 = E, Why = E ),   % traced: the refusal behind a `lambda_result_type' is otherwise silent. UNEVALUATED (0.206): a temporary the return's expression makes is no temporary of the statement the deduction runs in -- `c_api_make(std::out_ptr(up))' destroyed, at its end, an `out_ptr_t' slot that only the deduction of out_ptr's `auto' result had registered, never constructed: a segmentation fault
        ( cpp_lvalue(E1), \+ cpp_xvalue_object(E1) -> Lv = yes ; Lv = no ),   % a member of an xvalue is one (0.121)
        ( cpp_deduced_ret(E1, T), T \== unknown -> ( Mode == keep -> Ret = T ; cpp_decayed(T, Ret) ) ; Ret = none ),   % DECAYED, the top-level qualifiers dropped ([dcl.spec.auto]: `auto' deduces as a by-value parameter; 0.104): `return partial_ordering::equivalent', a static const, made `common_comparison_category_t' a `const partial_ordering' that `is_same_v' told from the plain one
        true
    ;   Ret = base([], [void]) ).
%% THE BLOCK TYPEDEFS BEFORE THE FIRST RETURN are substituted into it before its type is asked (0.60's rule at walk
%% time, beside 0.81's declarations before the return): libc++'s `transform' writes `using _Up = remove_cv_t<
%% invoke_result_t<_Func, _Tp &>>; ... return optional<_Up>(...)', and the first return typed raw instantiated
%% `optional<_Up>' on the free name (its bases refused `argument_mismatch' one by one). Only the body's top level:
%% a return inside an `if' sits in the statements substituted after the alias.
cpp_body_typedefs(block(Ss), block(Ss1)) :- !, cpp_body_typedefs_(Ss, Ss1).
cpp_body_typedefs(B, B).
cpp_body_typedefs_([], []).
cpp_body_typedefs_([typedef(L, Vs)|Ss], [typedef(L, Vs)|Ss2]) :- !,
    ( catch(( cpp_vars(none, Vs, Vs1), cpp_block_typedefs(Vs1, B) ), Err, ( Err = error(not_lowered(W), _), cpp_unthis_word(W) -> throw(Err) ; cpp_trace(body_typedef_refused(Err)), fail )), B \== [] -> cpp_subst(Ss, B, Ss1) ; Ss1 = Ss ), cpp_body_typedefs_(Ss1, Ss2).
cpp_body_typedefs_([using(L, name(scoped(Path, N)))|Ss], [using(L, name(scoped(Path, N)))|Ss2]) :- atom(N), cpp_ns_key(Path, N, K), K \== N, cpp_key_names_type(K), !,   % a block's using-declaration of a class under its key (above), for the deduced result too
    cpp_subst(Ss, [N-base([], [typedef(K)])], Ss1), cpp_body_typedefs_(Ss1, Ss2).
cpp_body_typedefs_([S|Ss], [S|Ss1]) :- cpp_body_typedefs_(Ss, Ss1).
%% THE TYPE A DEDUCED RESULT HAS: a CONDITIONAL over two class arms is the one the other converts to ([expr.cond]/4,
%% the composite type), never the second arm taken alone -- `return x > 5 ? std::optional<int>(x - 5) : std::nullopt'
%% deduced `nullopt_t' and `optional<nullopt_t>' behind it; a cast to void is void; anything else is its own type.
cpp_deduced_ret(cond(_, A, B), T) :- ccl_type_of(A, TA), TA \== unknown, ccl_type_of(B, TB), TB \== unknown, TA \== TB,
    (   cpp_class_of_type(TA, CA), \+ cpp_class_of_type_of(B, CA), catch(cpp_converting_ctor(CA, B), error(not_lowered(_), _), fail) -> T = TA
    ;   cpp_class_of_type(TB, CB), \+ cpp_class_of_type_of(A, CB), catch(cpp_converting_ctor(CB, A), error(not_lowered(_), _), fail) -> T = TB ), !.
cpp_deduced_ret(E, T) :- cpp_const_typed(E, T), !.   % A MEMBER OF A CONST OBJECT IS CONST (0.121; [expr.ref]/6, [dcl.type.cv]): the type of `std::forward<const V &>(v).__head' under `auto &&' is `const T &' -- libc++'s variant `__get_alt' deduced `T &', the copy constructor of a variant forwarded a non-const alternative and moved the source's string out
cpp_deduced_ret(E, T) :- ccl_type_of(E, T).
%% ... AND WHAT AN ARRAY MEMBER OF A CONST OBJECT GIVES (1.6.214; [dcl.type.cv], [conv.array]): in a const member function `return e;' over an `int e[3]', `&d[0]', `*d' and `e + 1' are of const
%% elements. The deduced result had none, and the function's own return was refused, `cannot initialize return object of type 'int *' with an lvalue of type 'const int[3]''
%% ... two arithmetic arms of two types are a value of their common type (1.6.258): `[=] { return i ? s : c; }' of a captured short and a char was `return type 'short' must match previous return type 'int''
cpp_cond_mixed(A, B) :- ccl_type_of(A, TA), TA \== unknown, ccl_type_of(B, TB), TB \== unknown, ccl_unref(TA, UA), ccl_unref(TB, UB), once(ccl_resolve_type(UA, RA)), once(ccl_resolve_type(UB, RB)), ccl_is_arith(RA), ccl_is_arith(RB), cpp_strip_quals(RA, _, XA), cpp_strip_quals(RB, _, XB), XA \== XB.
cpp_const_typed(addr(X), ptr([], T)) :- !, cpp_const_typed(X, T).
cpp_const_typed(bin(Op, A, _), ptr([], T)) :- !, memberchk(Op, ['+', '-']), cpp_array_place(A), cpp_const_typed(A, T0), ccl_resolve_type(T0, arr(_, T)).
cpp_const_typed(cond(_, A, B), T) :- !, \+ cpp_cond_mixed(A, B), ( cpp_const_typed(A, T) -> true ; cpp_const_typed(B, T) ).
cpp_const_typed(deref(X), T) :- !, cpp_array_place(X), cpp_const_typed(X, T0), ccl_resolve_type(T0, arr(_, T)).
cpp_const_typed(X, T) :- ( X = member(_, _) ; X = arrow(_, _) ; X = index(_, _) ), ccl_type_of(X, T0), T0 \== unknown, T0 \= ref(_, _), T0 \= rref(_, _), \+ cpp_type_const(T0), cpp_obj_const(X, const), cpp_cv_top([const], T0, T).
cpp_first_return(return(_, E), E) :- !.
cpp_first_return(lambda(_, _, _, _), _) :- !, fail.                                              % A LAMBDA'S RETURN IS THE LAMBDA'S, never the enclosing function's (0.100): `auto make(int n) { int x = n; auto f = [&x](int k) { return x + k; }; return f; }' took `x + k' for make's first return, and with the lambda's `k' undeclared there refused lambda_result_type
cpp_first_return(declare(_, _), _) :- !, fail.                                                   % nor a local class's method's
cpp_first_return(T, E) :- compound(T), T =.. [_|As], member(A, As), cpp_first_return(A, E), !.
%% THE LOCALS DECLARED ON THE WAY TO THE FIRST RETURN are in scope when its expression is typed: libc++'s hash
%% table writes `pair<iterator, bool> __r = __node_insert_unique(__h.get()); if (...) ...; return __r;' in a
%% lambda, and with the parameters alone declared `__r' had no type (lambda_result_type). Every declaration before
%% the return -- in its block and the blocks around it, a for's own -- is desugared for its DECLARATIONS only
%% (cpp_stmt declares as it walks), the output dropped; a refusal there is nothing, the walk of the body says it.
%% AND A RETURN IN A DISCARDED `if constexpr' BRANCH DOES NOT DEDUCE ([stmt.if]/2; 0.104): the condition is decided
%% here, with those locals in scope, and only the kept branch is entered -- libc++'s `__get_comp_type' opens with
%% `if constexpr (__cat == _None) return void();', and the first return taken textually made every
%% `common_comparison_category_t' void; a condition that does not fold leaves both branches, as the walk does.
cpp_first_return_in(Ctx, block(Ss), E) :- !, cpp_first_return_in_(Ss, Ctx, E).
cpp_first_return_in(Ctx, if_constexpr(_, C, T, Else), E) :- catch(( cpp_expr(Ctx, C, C1), cpp_ce_bool(C1, V) ), _, fail), !,
    ( V == true -> cpp_first_return_in(Ctx, T, E) ; cpp_first_return_in(Ctx, Else, E) ).
cpp_first_return_in(Ctx, if_constexpr(_, _, T, Else), E) :- !, ( cpp_first_return_in(Ctx, T, E) -> true ; cpp_first_return_in(Ctx, Else, E) ).
cpp_first_return_in(Ctx, if(_, _, T, Else), E) :- !, ( cpp_first_return_in(Ctx, T, E) -> true ; cpp_first_return_in(Ctx, Else, E) ).
cpp_first_return_in(Ctx, for(_, Init, _, _, S), E) :- !, ( Init = decl(B, Vs) -> cpp_declare_only(Ctx, declaration(0, none, B, Vs)) ; true ), cpp_first_return_in(Ctx, S, E).
cpp_first_return_in(Ctx, while(_, _, S), E) :- !, cpp_first_return_in(Ctx, S, E).
cpp_first_return_in(Ctx, do(_, S, _), E) :- !, cpp_first_return_in(Ctx, S, E).
cpp_first_return_in(Ctx, switch(_, _, S), E) :- !, cpp_first_return_in(Ctx, S, E).
cpp_first_return_in(Ctx, label(_, _, S), E) :- !, cpp_first_return_in(Ctx, S, E).
cpp_first_return_in(Ctx, case(_, _, S), E) :- !, cpp_first_return_in(Ctx, S, E).
cpp_first_return_in(Ctx, default(_, S), E) :- !, cpp_first_return_in(Ctx, S, E).
%% ... and a handler's own exception (1.6.218): `[](int n) { try { thrower(n); } catch (int e) { return e * 2; } return 0; }' was `lambda_result_type'
cpp_first_return_in(Ctx, try(_, B, Cs), E) :- ( cpp_first_return_in(Ctx, B, E) -> true ; member(catch(P, H), Cs), ( P = any -> true ; ccl_declare_params([P]) ), cpp_first_return_in(Ctx, H, E) -> true ; fail ), !.
cpp_first_return_in(_, S, E) :- cpp_first_return(S, E).
cpp_first_return_in_([S0|Ss], Ctx, E) :- cpp_block_union(S0, U, C), !, cpp_subst_term(U, C, S0, S), cpp_first_return_in_([S|Ss], Ctx, E).   % ... a union with a constructor or a member function (1.6.259)
cpp_first_return_in_([declare(L, base(_, [class(K, N, Bases, Ms)]))|Ss], Ctx, E) :- atom(N), N \== anon, !,   % A LOCAL CLASS (0.121) is registered on the way, the statements after it naming it by its own name (cpp_stmts)
    cpp_local_class(L, K, N, Bases, Ms, Name), cpp_class_scoped(Ss, N, Name, Ss1), cpp_first_return_in_(Ss1, Ctx, E).
cpp_first_return_in_([declaration(L, Sto, B, Vs)|Ss], Ctx, E) :- B = base(_, [class(K, anon, Bases, Ms)]), !,
    cpp_local_class(L, K, anon, Bases, Ms, Name), cpp_subst_term(class(K, anon, Bases, Ms), typedef(Name), declaration(L, Sto, B, Vs), D1),
    cpp_declare_only(Ctx, D1), cpp_first_return_in_(Ss, Ctx, E).
cpp_first_return_in_([declaration(L, Sto, B, Vs)|Ss], Ctx, E) :- B = base(_, [class(K, N, Bases, Ms)]), atom(N), !,   % ... and a named one (1.6.196), as cpp_stmts has it: `[](auto a) { struct L { int g(); } l{a}; static int z; return l.g() + ++z; }' was `no_member(g, ...)'
    cpp_sco_tag(K, N, T), cpp_subst_term(class(K, N, Bases, Ms), T, declaration(L, Sto, B, Vs), D1),
    cpp_first_return_in_([declare(L, base([], [class(K, N, Bases, Ms)])), D1|Ss], Ctx, E).
cpp_first_return_in_([typedef(_, Vs)|Ss], Ctx, E) :- !,   % A BLOCK TYPEDEF OF A NESTED BLOCK (0.132), as the body's own (cpp_body_typedefs): libc++'s ranges::to deduces its container in `if constexpr (...) { using _Result = decltype(_Container(...)); return type_identity<_Result>{}; }', and the free `_Result' was the deduced type
    ( catch(( cpp_vars(none, Vs, Vs1), cpp_block_typedefs(Vs1, B) ), Err, ( Err = error(not_lowered(W), _), cpp_unthis_word(W) -> throw(Err) ; cpp_trace(body_typedef_refused(Err)), fail )), B \== [] -> cpp_subst(Ss, B, Ss1) ; Ss1 = Ss ),
    cpp_first_return_in_(Ss1, Ctx, E).
cpp_first_return_in_([S|Ss], Ctx, E) :- ( cpp_tag_step(plain, S, Ss, Ss1) -> true ; cpp_tag_step(enum, S, Ss, Ss1) ), !, cpp_first_return_in_(Ss1, Ctx, E).   % a plain class, a union or an enumeration of the body (1.6.196)
cpp_first_return_in_([S|Ss], Ctx, E) :- S = declare(_, base(_, [E0])), compound(E0), functor(E0, F, _), memberchk(F, [enum, enum_class, struct, union]), !, cpp_enum_note_own(S), cpp_declare_only(Ctx, S), cpp_enum_in_frame(E0), cpp_first_return_in_(Ss, Ctx, E).
cpp_first_return_in_([S|Ss], Ctx, E) :- S = declaration(_, _, base(_, [E0]), _), compound(E0), E0 = enum(_, Es), is_list(Es), !, cpp_enum_note_own(S), cpp_enum_in_frame(E0), cpp_declare_only(Ctx, S), cpp_first_return_in_(Ss, Ctx, E).   % ... with its objects, `[] { enum { a = 40 } e = a; return a + e; }' (1.6.214)
cpp_first_return_in_([S|Ss], Ctx, E) :- S = bindings(_, _, Ns, _), memberchk(pack(_), Ns), !,   % A STRUCTURED BINDING PACK (0.198, cpp_binding_names): the statements after it name its elements, as cpp_stmts has them
    nb_setval('$cpp_bindpack', none), cpp_declare_only(Ctx, S), nb_getval('$cpp_bindpack', PB), nb_setval('$cpp_bindpack', none),
    ( PB == none -> Ss1 = Ss ; cpp_subst(Ss, PB, Ss1) ), cpp_first_return_in_(Ss1, Ctx, E).
cpp_first_return_in_([S|Ss], Ctx, E) :-
    (   ( S = declaration(_, _, _, _) ; S = bindings(_, _, _, _) ) -> cpp_declare_only(Ctx, S), cpp_first_return_in_(Ss, Ctx, E)
    ;   cpp_first_return_in(Ctx, S, E) -> true
    ;   cpp_first_return_in_(Ss, Ctx, E) ).
%% an unscoped enumeration's enumerators, objects of its type to the deduction (1.6.196): `enum { X = 3 }; ... return (int) z + X;'
cpp_enum_in_frame(enum(N, Es)) :- is_list(Es), !, ( N == anon -> T = base([], [enum(anon, Es)]) ; T = base([], [enum(N, none)]) ), forall(( member(enumerator(A, _), Es), atom(A) ), ccl_declare(A, T)).
cpp_enum_in_frame(_).
cpp_declare_only(Ctx, S) :- ( catch(cpp_rc_off(cpp_stmt(Ctx, S, _)), error(not_lowered(W), Wh), ( cpp_unthis_word(W) -> throw(error(not_lowered(W), Wh)) ; cpp_trace(declare_only_refused(W)), fail )) -> true ; cpp_trace(declare_only_failed), true ).
%% ... BUT A LAMBDA'S BODY THAT NAMES THE CLASS WITH NO `this' IS REFUSED WHEREVER IT IS WALKED (1.6.69): an inner lambda made
%% while the outer one's result is deduced said its words there, and the deduction went on to `lambda_result_type'
cpp_unthis_word(W) :- ( memberchk(W, [this_not_captured, this_cannot_capture, static_this, nonstatic_no_object, read_only]) -> true ; W = static_member_use(_) ; W = assign_to_capture(_) ; W = const_method_member(_) ; W = const_this(_, _) ), !.   % ... a write of a const object's member and a call of one that is not const (1.6.214)
