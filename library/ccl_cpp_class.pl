%% ccl_cpp_class.pl -- a class's registration: nested classes defined out of their holder, friends, access control,
%% the selected destructor and the special members a class declares, inheriting constructors, using-declared methods,
%% nested enums and unions. A part of the C++ desugaring that ccl_cpp.pl loads (0.223): its rules as they stood
%% there, in their order.

%% A NESTED CLASS DEFINED OUT OF ITS ENCLOSING CLASS -- `class locale::facet : public __shared_count { ... };',
%% which is how libc++ writes its facets, its holder declaring only `class facet;' -- is the class `Enclosing.Nested'
%% under the name the forward declaration already gave the type (cpp_nested_names), and the holder's own types are
%% in scope inside it (cpp_encloses). The path is the classes it is written under; a namespace's segment in it
%% would be taken for one, which the flattened headers never write.
cpp_class_item_name(N, N) :- atom(N), !.
cpp_class_item_name(scoped(Path, N), Name) :- atom(N), atomic_list_concat(Path, '.', P), atomic_list_concat([P, '.', N], Name).
cpp_class_encloses(scoped(Path, _), Name) :- !, atomic_list_concat(Path, '.', Enc), cpp_encloses(Name, Enc).
cpp_class_encloses(_, _).
cpp_fn_body_mark(none, no) :- !.
cpp_fn_body_mark(_, yes).
cpp_union_class_members(Ms) :- is_list(Ms), member(M, Ms), ( M = ctor(_, _, _, _, _) ; M = dtor(_, _, _) ; M = method(_, _, _, _, _, _, _) ; M = member(T, N, _), atom(N), cpp_static_typed(T) ), !.   % ... and one with a static data member (1.6.196; [class.union]/2): `union U { static int arr[2]; int k; };' was C's, its `U::arr' `member_of_class(...)'
cpp_static_typed(base(Q, _)) :- !, is_list(Q), memberchk(static, Q).
cpp_static_typed(T) :- ( T = arr(_, X) ; T = ptr(_, X) ; T = ref(_, X) ; T = rref(_, X) ), !, cpp_static_typed(X).
cpp_union_class_decl(Ms) :- ( cpp_union_class_members(Ms) -> true ; is_list(Ms), ( memberchk(default_init(_, _), Ms) -> true ; cpp_union_defines(Ms) ) ).   % ... a union at namespace scope with a default member initializer too (1.6.55), and one that defines a class (1.6.214)
cpp_union_defines(Ms) :- is_list(Ms), member(M, Ms), ( M = nested(B) ; M = member(B, _, _) ), cpp_defines_class(B), !.
cpp_defines_class(base(_, [S])) :- compound(S), ( S = class(_, N, _, Is) ; S = struct(N, Is) ; S = union(N, Is) ), atom(N), N \== anon, is_list(Is), !.
cpp_defines_class(T) :- compound(T), ( T = arr(_, E) ; T = ptr(_, E) ), cpp_defines_class(E).
cpp_struct_promotes(_, Ms) :- member(member(T, _, _), Ms), cpp_static_type(T, _), !.   % ... AND ONE WITH A STATIC DATA MEMBER (0.112): a C struct has none, and laid out as C's the static took bytes and its out-of-class definition, `const bool Holder::flags[3] = {...}', found no class
cpp_struct_promotes(_, Ms) :- cpp_struct_types(Ms, B), member(member(T, _, _), Ms), cpp_inst_own_typed(T, B, T0), cpp_type(T0, T1), cpp_elem_class(T1, C), cpp_class_l(C, _), !.
%% ... AND A PLAIN STRUCT NAMED AS A BASE IS A CLASS: `struct Tag { }; struct X : Tag { ... }' is
%% everyday C++ (tag dispatch, and every empty base there is), and the reader keeps a struct of data
%% members as C's -- so nothing registered Tag and the derived class refused base_not_registered.
%% The names are collected BEFORE anything is registered, as the free functions are (cpp_note_fns),
%% since a base is named after its own item and the decision must be made once, for the registration
%% and the emission alike ('$cpp_promoted').
cpp_struct_promotes(N, _) :- '$cpp_base_named'(N), !.
%% ... the struct's own types, whose names a member's type may begin with (1.6.294, cpp_inst_own_typed/3)
cpp_struct_types(Ms, B) :- findall(N-T, ( member(typedef(_, Vs), Ms), is_list(Vs), member(var(N, T, _), Vs), atom(N) ), B0), ( B0 == [] -> B = [] ; cpp_td_close(B0, B0, B) ).
cpp_note_bases([]).
cpp_note_bases([I|Is]) :- cpp_note_bases_(I), cpp_note_bases(Is).
cpp_note_bases_(namespace(_, _, Js)) :- !, cpp_note_bases(Js).
cpp_note_bases_(extern_c(_, Js)) :- !, cpp_note_bases(Js).
cpp_note_bases_(template(_, _, I)) :- !, cpp_note_bases_(I).
cpp_note_bases_(include(_, _, file(_, _, unit(Js)))) :- !, cpp_note_bases(Js).      % the program's own header, read whole
cpp_note_bases_(declare(_, base(_, [class(_, _, Bases, Ms)]))) :- !,
    forall(( member(base(_, B00), Bases), cpp_note_base_atom(B00, B0) ), ( cpp_note_base_name(B0), ( cpp_alias_class(B0, B1) -> cpp_note_base_name(B1) ; true ) )),   % an alias of a struct names the struct too (0.117)
    ( is_list(Ms) -> cpp_note_bases(Ms) ; true ).                                    % a nested class's bases with them
%% ... A NESTED CLASS'S, WHATEVER HOLDS IT (1.6.214): `struct B { long k; }; struct P { int k; struct N : B { }; };' was `use of undeclared identifier 'P'', and `not lowered yet: base_not_registered('B','P.N')' before that, in every
%% version, unless a class of the file had the base too; so was one of a union, and one that a member's, an object's or a typedef's declaration defines
cpp_note_bases_(declare(_, base(_, [S]))) :- compound(S), ( S = struct(_, Ms) ; S = union(_, Ms) ), is_list(Ms), !, cpp_note_bases(Ms).
cpp_note_bases_(nested(B)) :- !, cpp_note_bases_(declare(0, B)).
cpp_note_bases_(member(T, _, _)) :- !, cpp_note_bases_in(T).
cpp_note_bases_(declaration(_, _, B, Vs)) :- !, cpp_note_bases_in(B), ( is_list(Vs), Vs = [var(_, T, _)|_], T \== B -> cpp_note_bases_in(T) ; true ).
cpp_note_bases_(typedef(_, [var(_, T, _)|_])) :- !, cpp_note_bases_in(T).
cpp_note_bases_(_).
cpp_note_bases_in(T) :- ( compound(T), T = base(_, [S]), compound(S), functor(S, K, _), memberchk(K, [class, struct, union]) -> cpp_note_bases_(declare(0, T)) ; compound(T), T =.. [K, _, T1], memberchk(K, [ptr, arr, ref]) -> cpp_note_bases_in(T1) ; true ).
cpp_note_base_name(N) :- ( '$cpp_base_named'(N) -> true ; assertz('$cpp_base_named'(N)) ).
%% ... AND A BASE QUALIFIED BY A NAMESPACE BY ITS NAME IN THE TABLES (0.221): the namespace's key where the name collided, else its
%% last name -- `struct D : ns::B { };' over `namespace ns { struct B { int n; }; }' promoted nothing, and D refused
%% base_not_registered('B', 'D')
cpp_note_base_atom(B0, B0) :- atom(B0), !.
cpp_note_base_atom(scoped(Path, N), K) :- atom(N), is_list(Path), ( catch(cpp_ns_key(Path, N, K0), _, fail) -> K = K0 ; K = N ).
%% A PLAIN STRUCT BOUND TO A BASE-CLAUSE TYPE PARAMETER IS A CLASS TOO (0.117): in `template <class B> struct D : B { int y; }' over
%% `struct P { int x; }' the base clause names the PARAMETER, so cpp_note_bases -- which runs before any instance exists -- noted
%% `B', promoted nothing, and `D<P>' refused base_not_registered(P, D.P). The instance promotes the base where it names it, before
%% it registers: the struct as a class (a plain struct has no method, no table and no constructor to emit, and its struct stood in
%% the output already), through an alias of the struct too. `baseparam.cpp'.
cpp_promote_plain_bases(Bases) :-
    forall(( member(B, Bases), cpp_base_name_of(B, N), atom(N), \+ cpp_class_l(N, _) ), ( cpp_promote_plain_base(N) -> true ; true )).
%% ... and the bases of the classes that a class's members define (1.6.214): a block's `struct P { int k; struct N : B { }; };'
cpp_promote_nested_bases(Ms) :- is_list(Ms), !, forall(( member(M, Ms), ( M = nested(T) ; M = member(T, _, _) ), compound(T), T = base(_, [S]), compound(S), ( S = class(_, _, Bs, Ms1) ; ( S = struct(_, Ms1) ; S = union(_, Ms1) ), Bs = [] ) ), ( ( Bs == [] -> true ; cpp_promote_plain_bases(Bs) ), cpp_promote_nested_bases(Ms1) )).
cpp_promote_nested_bases(_).
cpp_promote_plain_base(N0) :-
    (   ccl_tag(N0, Ms) -> N = N0 ; once(ccl_resolve_type(base([], [typedef(N0)]), base(_, [struct(N, Ms)]))), atom(N) ),   % ... through an alias of the struct too: `using PA = P; D<PA>'
    \+ '$cpp_promoted'(N), \+ cpp_class_l(N, _), is_list(Ms), \+ ccl_class_shape(Ms), \+ ccl_is_union_tag(Ms), \+ ccl_is_enum_tag(Ms),
    assertz('$cpp_promoted'(N)), assertz('$cpp_base_named'(N)), cpp_trace(promoted_base(N)),
    cpp_as_lib(no, cpp_isolated(cpp_register_class(struct, 0, N, [], Ms))).
%% the class a member's type names, through an array's element (`std::string names[2]' is two strings)
cpp_elem_class(MT, MC) :- cpp_class_of_type(MT, MC), !.
cpp_elem_class(MT, MC) :- ( MT = arr(_, ET) -> true ; ccl_resolve_type(MT, arr(_, ET)) ), cpp_elem_class(ET, MC).
cpp_array_bound_n(arr(B, _), N) :- ( ccl_const_eval(B, N) -> true ; cpp_refuse(0, array_member_bound(B)) ).
%% A FRIEND DEFINED IN THE CLASS BODY is a free function of the enclosing namespace that only argument-dependent
%% lookup finds -- the HIDDEN FRIEND, which is how `<iomanip>' writes every manipulator's inserter (`friend
%% basic_ostream<_CharT, _Traits> &operator<<(basic_ostream<_CharT, _Traits> &, const __iom_t6 &)' inside the
%% class `setw' returns) and how a program prints its own class (`friend ostream &operator<<(ostream &, const P &)').
%% Split out of the members at registration (cpp_split_friends), each is registered as the free function it is: a
%% template as a template (instantiated on use, the free operator road of 0.67 finds it), a plain one in a LIBRARY
%% class as a lazy function of the header (noted by its word for an operator, emitted where it is called), a plain
%% one in the PROGRAM's class declared as a file-scope function is and EMITTED WITH THE CLASS ('$cpp_friends').
cpp_register_class(L, C, Bases, Ms0) :- cpp_register_class(struct, L, C, Bases, Ms0).
cpp_register_class(K, L, C, Bases, Ms9) :- cpp_called_decltypes(Ms9, Ms0), cpp_auto_member_check(K, L, Ms0), cpp_note_access(K, C, Ms0), cpp_note_access_at(K, L, C, Ms0), cpp_note_base_access(K, C, Bases), cpp_note_cmp_parts(C, Bases, Ms0), nb_setval('$cpp_norm_bases', Bases), nb_setval('$cpp_cmp_cls', C), cpp_split_friends(Ms0, Ms1, Friends),
    cpp_registering(C, ( ( Friends == [] -> cpp_register_class__(K, L, C, Bases, Ms1) ; cpp_friends_pending(C, cpp_register_class__(K, L, C, Bases, Ms1)) ),
    cpp_register_friends(C, Friends), ( Friends == [] -> true ; cpp_nested_walk_later ), cpp_declare_later(C) )).
%% A DATA MEMBER'S decltype OF A CALL IS ITS TYPE BEFORE THE CLASS'S FUNCTIONS ARE DECLARED (1.6.219): `struct It { decltype(static_cast<const R *>(nullptr)->begin()) i; auto &operator*() const {
%% return *i; } };', an adaptor's ordinary iterator, deduced the result from a member of no known type, `not lowered yet: auto_result('It')'. An operand that names a member stays as written
cpp_called_decltypes(Ms, Ns) :- nb_getval('$cpp_in_lib', no), is_list(Ms), member(member(T, _, _), Ms), cpp_called_decltype(T, _), !, findall(N, ( member(M, Ms), ( M = member(T0, F, W), cpp_called_decltype(T0, E), \+ ( ck_sub_term(id(X), E), member(member(_, X1, _), Ms), X1 == X ), T0 = base(Q, _), catch(cpp_type(base(Q, [decltype(E)]), T1), _, fail) -> N = member(T1, F, W) ; N = M ) ), Ns).
cpp_called_decltypes(Ms, Ms).
cpp_called_decltype(base(_, [S]), E) :- nonvar(S), ( S = decltype(E) -> true ; S = typedef(P), atom(P), catch(ccl_typedef_of(P, base(_, [S1])), _, fail), nonvar(S1), S1 = decltype(E) ), ck_sub_term(C, E), nonvar(C), C = call(_, _), !.
%% A FRIEND THAT AN INSTANCE DEFINES IS WALKED WHERE THE CLASSES THAT ASKED FOR THE INSTANCE ARE COMPLETE ([temp.inst]/3; 1.6.214): `template <class D> struct Cmp { friend bool
%% operator!=(const D &a, const D &b) { return !(a == b); } };' with `struct Pt : Cmp<Pt>' whose own friend is the `==' was `not lowered yet: type(unknown)' -- the instance is made as
%% Pt's base is resolved, before Pt's friends are registered. The classes that are being registered are '$cpp_reg_open'; the bodies wait for the outermost's end
cpp_registering(C, G) :- ( nb_current('$cpp_reg_open', Os) -> true ; Os = [] ), nb_setval('$cpp_reg_open', [C|Os]),
    ( catch(G, E, ( nb_setval('$cpp_reg_open', Os), throw(E) )) -> nb_setval('$cpp_reg_open', Os) ; nb_setval('$cpp_reg_open', Os), fail ), ( Os == [] -> ( '$cpp_fwd_def'(C) -> cpp_isolated(( cpp_early_done(C), cpp_uses_waited(C) )) ; true ), cpp_friends_waited ; true ),
    ( nb_current('$cpp_fns_walked', yes) -> cpp_late_now ; true ).   % an instance that a body asks for, `sizeof(Q<long>)' over a braced constant of its own, has its bounds at once
%% ... AND SO ARE ITS VIRTUAL FUNCTIONS (1.6.214; [temp.inst]/3, /4): `template <class T> struct Cl : Shape { double area() const override { return static_cast<const T *>(this)->impl(); } };' with
%% `struct Tri : Cl<Tri>' was `static_cast from 'const Cl<Tri> *' to 'const Tri *' is not allowed', a valid program refused in every version: its table's functions were walked as Tri's base was made
cpp_slots_wait(C, Base, Defaults, Slots, Ms) :- nb_getval('$cpp_in_lib', no), nb_current('$cpp_reg_open', Os), member(D, Os), D \== C, !, catch('$cpp_inst'(C, _), _, fail), \+ cpp_lib_class(C), assertz('$cpp_slots_late'(C, Base, Defaults, Slots, Ms)).
cpp_friends_waited :- '$cpp_slots_late'(C, Base, Defaults, Slots, Ms0), \+ cpp_pends(C), retract('$cpp_slots_late'(C, Base, Defaults, Slots, Ms0)), !,   % (an instance's over a class to come once that is there, 1.6.268)
    findall(M, ( member(M, Ms0), \+ ( M = method(_, _, _, _, _, _, _), cpp_member_mangled(C, M, N), cpp_instance_done(N) ) ), Ms),
    ( cpp_isolated(cpp_slot_fns(C, Base, Defaults, Slots, Ms, Is)) -> true ; cpp_refuse(0, instance_not_emitted(C)) ), cpp_own_fns(Is), cpp_add_instance_items(Is), cpp_friends_waited.
cpp_friends_waited :- '$cpp_friends_wait'(C, Fs), \+ cpp_pends(C), retract('$cpp_friends_wait'(C, Fs)), !, cpp_bef_off(cpp_isolated(cpp_in_class(C, cpp_friends_items(C, Fs, Is)))), cpp_note_inline_defs(Is), cpp_add_instance_items(Is), cpp_friends_waited.   % (outside the scopes of the function whose walk asked for the instance)
cpp_friends_waited.
%% A NON-STATIC DATA MEMBER OF `auto' TYPE (1.6.73; [dcl.spec.auto.general]/5): clang++'s `'auto' not allowed in non-static struct
%% member' at the member's line, the class's key as the program wrote it; `struct S { auto m = 1; };' was `not lowered yet:
%% no_member(m, ...)' at the constructor that its default member initializer made
cpp_auto_member_check(K, L, Ms) :- ( nb_getval('$cpp_in_lib', no), memberchk(K, [struct, class, union]), member(member(T, M, _), Ms), atom(M), T = base(Q, [auto]), \+ memberchk(static, Q) -> ( memberchk(dmi_line(M, L1), Ms) -> true ; L1 = L ), cpp_refuse(L1, auto_member(K)) ; true ).
%% A MEMBER WHOSE DEDUCED RESULT NEEDS A HIDDEN FRIEND OF ITS CLASS WAITS FOR THE FRIENDS (0.201; [dcl.spec.auto]/11: the result
%% is deduced where the function is used, and the friends are the class's): the deduction is asked as the class registers, before
%% its friends are registered (they name the class), and `*(*this + __n)' of libc++ 21's `__ra_iterator::operator[]', flat_set's
%% iterator, over the friend `operator+', had no type -- `auto_result(C)'. While a class with friends registers
%% ('$cpp_friends_pending'), a member whose deduced result is refused is kept ('$cpp_auto_later', cpp_auto_waits/3) and deduced and
%% declared once the friends are (cpp_declare_later/1), in the class's words; refused again, the refusal is the class's, as it was.
cpp_friends_pending(C, G) :- assertz('$cpp_friends_pending'(C)),
    catch(( call(G) -> R = yes ; R = no ), E, ( retractall('$cpp_friends_pending'(C)), throw(E) )), retractall('$cpp_friends_pending'(C)), R == yes.
cpp_declare_later(C) :- \+ '$cpp_auto_later'(C, _), !.
cpp_declare_later(C) :- forall(retract('$cpp_auto_later'(C, m(Sig, Ret0, ThisT, Ps1, Body, V, Name, Ps, Qs))),
    cpp_in_class(C, cpp_with_sigdecl(C, cpp_declare_later_(C, Sig, Ret0, ThisT, Ps1, Body, V, Name, Ps, Qs)))).
cpp_declare_later_(C, Sig, Ret0, ThisT, Ps1, Body, V, Name, Ps, Qs) :- nb_getval('$ccl_scope', S0),
    (   catch(cpp_with_fsig(Sig, cpp_method_ret(C, Ret0, [param(ThisT, this)|Ps1], Body, Ret)), E, ( nb_setval('$ccl_scope', S0), throw(E) )) -> true
    ;   nb_setval('$ccl_scope', S0), cpp_refuse(0, auto_result(C)) ),
    ccl_declare(Name, fn(Ret, [param(ThisT, this)|Ps1], V)), cpp_note_defaults(Name, Ps), cpp_note_static_abi(Qs, Name).
%% a deduced result refused while the class's friends wait: the member's declaration kept for after them
cpp_auto_waits(error(not_lowered(_), _), C, Ret0, Rec) :- cpp_auto_result(Ret0), '$cpp_friends_pending'(C), !, Rec = m(_, _, _, _, _, _, Name, _, _),
    ( '$cpp_auto_later'(C, m(_, _, _, _, _, _, N0, _, _)), N0 == Name -> true ; assertz('$cpp_auto_later'(C, Rec)) ).   % once a member: a record replaced declares the members twice (cpp_register_class_)
%% ACCESS CONTROL ([class.access], 0.117; "not done" since 0.34, when `public', `private' and `protected' were read and ignored).
%% THE PROGRAM'S OWN classes only -- a library class's discipline is the library's, as its functions are not checked -- note
%% at registration, `'$cpp_acc'(Class, Name, Access)', the access each member NAME was declared under (a `class' starts private,
%% a `struct' and a `union' public; `public:' and kin move it on; a `using Base::m;' puts m under the access it stands at;
%% an overload set is as open as its most open member, so a name is refused only where every overload is), `'$ctor'' and
%% `'$dtor'' for the special members, and `'$cpp_afriend'(Class, class(F) | fn(F) | any)' for its friends (`friend class F;',
%% `friend void f(C &);', a friend function template included; a friend class template or anything this cannot name: `any', which opens the class to everyone). The
%% walk of the PROGRAM'S code asks cpp_check_access/3 where it NAMES a member: `x.m', `p->m', a bare `m' in a member or a
%% derived class's, `C::f()', a method call, a constructor chosen for a local or a `new'. It refuses by name,
%% `access(private, Owner, m)'. An access in a library function (`$cpp_in_lib') is the library's own and never asked.
%% What is not asked, so is accepted (the rule is applied where it is cheap and certain; a conversion to a base asks its access since 1.6.214, ir_base_conv/4): an inheritance's own access
%% (`class D : private B' leaves B's public members public here), a pointer to member, a nested type's name, a
%% destructor, an operator used as one, and a protected member's object type ([class.protected]). An unscoped enum's enumerators have
%% its access, and a static member's value, a static function's and an enumerator named by its class are asked too (1.6.102: `A::s',
%% `A::e1' of a private section built)
cpp_note_access(K, C, Ms) :- nb_getval('$cpp_in_lib', no), atom(C), !, ( K == class -> A0 = private ; A0 = public ), nb_setval('$cpp_acc_label', no), cpp_note_access_(Ms, C, A0).
cpp_note_access(_, _, _).
%% ... AND WHERE EACH MEMBER HAS ITS ACCESS (1.6.214): clang++'s note of a member named where its access forbids it, `declared private here' at the
%% member's line, `implicitly' where no access specifier stands before it, '$cpp_acc_at'(Class, Name, Access, Implicit, Line); and each
%% constructor's own access, '$cpp_ctor_acc', since an overloaded name's is its most open one: `P q(1.5);' over a public P(int) and a private P(double)
cpp_note_access_at(K, L, C, Ms) :- nb_getval('$cpp_in_lib', no), atom(C), is_list(Ms), !, ( K == class -> A0 = private ; A0 = public ), retractall('$cpp_ctor_acc'(C, _, _, _, _)), cpp_note_access_at_(Ms, L, C, A0, implicitly).
cpp_note_access_at(_, _, _, _).
cpp_note_access_at_([], _, _, _, _).
cpp_note_access_at_([M|Ms], L, C, A0, I0) :- cpp_anon_record(M, Ns), !, cpp_note_access_at_(Ns, L, C, A0, I0), cpp_note_access_at_(Ms, L, C, A0, I0).   % (an anonymous union's, 1.6.291)
cpp_note_access_at_([M|Ms], L, C, A0, I0) :- ( M = method(ML9, Qs9, _, N9, Ps9, _, _), A0 \== (public) -> assertz('$cpp_meth_acc'(C, N9, Ps9, Qs9, A0, I0, ML9)) ; true ), ( M = access(A) -> A1 = A, I1 = explicitly ; A1 = A0, I1 = I0, ( A0 \== (public), cpp_acc_line(M, L, N, ML) -> assertz('$cpp_acc_at'(C, N, A0, I0, ML)) ; true ),
        ( M = ctor(CL, _, Ps, _, _) -> assertz('$cpp_ctor_acc'(C, CL, Ps, A0, I0)) ; true ) ), cpp_note_access_at_(Ms, L, C, A1, I1).
cpp_acc_line(member(T, N, _), L, N, ML) :- atom(N), !, cpp_member_line(L, N, T, ML).
cpp_acc_line(method(ML, _, _, N, _, _, _), _, N, ML) :- ( atom(N) ; N = operator(_) ), !.
cpp_acc_line(ctor(ML, _, _, _, _), _, '$ctor', ML) :- !.
cpp_acc_line(dtor(ML, _, _), _, '$dtor', ML) :- integer(ML), !.
cpp_acc_line(typedef(TL, [var(N, _, _)|_]), _, N, TL) :- atom(N), integer(TL), TL > 0, !.   % (a member type's, 1.6.291)
cpp_acc_line(nested(base(_, [S])), L, N, ML) :- cpp_nested_type_name(S, N), !, ( cpp_nested_tok_line(N, L, ML) -> true ; ML = L ).
cpp_acc_line(template(_, _, M0), L, N, ML) :- ( M0 = [M|_] -> true ; M = M0 ), cpp_acc_line(M, L, N, ML).
%% ... the line of a nested type's name after its keyword, from the line of its class on
cpp_nested_tok_line(N, L0, L) :- integer(L0), ( ccl_line_plain(L0, F, P0) -> true ; nb_current('$ccl_src_file', F), P0 = L0 ), catch(dr_en_toks(F, Ts), _, fail), append(Pre, [tok(id, N, P)|_], Ts), integer(P), P >= P0, last(Pre, tok(_, K, _)), memberchk(K, [class, struct, union, enum]), !, L is L0 + P - P0.
cpp_acc_noted(C, N, A, gnotes([n(line(L), [W])])) :- ( N = ctor(L, I) -> true ; ( ( N == '$dtor_call' ; N = dtor_of(_) ) -> M = '$dtor' ; M = N ), catch('$cpp_acc_at'(C, M, A, I, L), _, fail) ), integer(L), !, cpp_acc_words(I, A, W).
cpp_acc_words(I, A, W) :- ( I == implicitly -> atomic_list_concat(['implicitly declared ', A, ' here'], W) ; atomic_list_concat(['declared ', A, ' here'], W) ).
%% THE CONSTRUCTOR THAT THE ARGUMENTS CHOOSE IS ASKED ITS ACCESS (1.6.214; [class.access]/4, [class.ctor]): `C c;', `C a[2];', `C();' and `P q = p;' of the
%% program's class whose chosen constructor is private or protected are clang++'s `calling a private constructor of class 'C''; each built where another (a field's special members are cpp_ctor_part_inacc/6's)
%% constructor of the class was public. A derived class's own bases are asked by none
cpp_ctor_access_check(C, Args) :- atom(C), nb_getval('$cpp_in_lib', no), \+ nb_current('$cpp_base_ctor', yes), \+ nb_current('$cpp_memberwise', yes), \+ ( nb_current('$cpp_base_ctor', field), ( Args == [] -> true ; Args = [A9], catch(cpp_class_of_type_of(A9, D9), _, fail), cpp_class_fits(D9, C) ) ), catch('$cpp_ctor_acc'(C, _, _, A0, _), _, fail), A0 \== (public), is_list(Args), \+ cpp_class_prvalue_arg(C, Args), \+ cpp_implicitly_copied(C, Args), !,
    length(Args, N), findall(Qs-Ps, ( '$cpp_ctor_acc'(C, L, Ps, A, I), Qs = [q(L, A, I)], cpp_arity_fits(Ps, N) ), All),
    (   catch(cpp_as_callee(C, ( findall(Q-Ps, ( member(Q-Ps, All), cpp_args_fit(Ps, Args) ), [C1|Cs]), ( Cs == [] -> C1 = Q1-_ ; cpp_pick_q([C1|Cs], Args, Q1-_) ) )), error(not_lowered(_), _), fail), Q1 = [q(L1, A1, I1)], A1 \== (public),
        cpp_acc_closed(C, A1)
    ->  ( nb_current('$cpp_base_ctor', field) -> cpp_refuse_prog(part_ctor_access(field, A1, C)) ; cpp_refuse_prog(access(A1, C, ctor(L1, I1))) )
    ;   true ).
cpp_ctor_access_check(_, _).
%% ... an object of the class, or of one derived from it, whose copy no constructor that the class declares makes, `Money b = a;' over a private `explicit Money(long)' and an
%% `operator double': the one declared was asked over the conversion, a valid program refused
cpp_implicitly_copied(C, [A]) :- catch(cpp_class_of_type_of(A, D), _, fail), cpp_class_fits(D, C),
    \+ ( '$cpp_ctor_acc'(C, _, Ps, _, _), is_list(Ps), Ps = [P|_], compound(P), arg(1, P, T), ( T = ref(_, X) ; T = rref(_, X) ; X = T ), catch(cpp_class_of_type(X, C), _, fail) ), !.
%% ... whether the code that is walked may not name a member of access A of C, one that '$cpp_acc' holds for N
cpp_acc_closed(C, N, A) :- atom(C), catch('$cpp_acc'(C, N, A), _, fail), cpp_acc_closed(C, A), !.
cpp_acc_closed(C, A) :- nb_getval('$cpp_in_lib', no), A \== (public), cpp_body_ctx(BC), \+ cpp_may_access(BC, C, A, '$ctor', none), \+ ( cpp_class_ctx(CC), CC \== BC, cpp_may_access(CC, C, A, '$ctor', none) ).
%% ... and a delete's destructor, which clang++ says as a call
cpp_delete_access(Ctx, C) :- catch(cpp_check_access(Ctx, C, '$dtor'), error(not_lowered(access(A, O, '$dtor')), W), throw(error(not_lowered(access(A, O, '$dtor_call')), W))).
cpp_note_access_([], _, _).
cpp_note_access_([M|Ms], C, A0) :- ( M = access(A) -> A1 = A, nb_setval('$cpp_acc_label', yes) ; cpp_access_decl(M, C, A0), A1 = A0 ), cpp_note_access_(Ms, C, A1).
cpp_access_decl(M, C, A) :- cpp_anon_record(M, Ns), !, cpp_note_access_(Ns, C, A).   % an anonymous aggregate's members are the holder's, under the section's access
cpp_access_decl(member(_, N, _), C, A) :- atom(N), !, cpp_acc_put(C, N, A).
%% ... an anonymous union's or struct's members, which are its holder's (1.6.291)
cpp_access_decl(method(L, _, _, operator('='), [P], _, B), C, A) :- !, cpp_acc_put(C, operator('='), A), cpp_sacc_put(C, assign, P, L, A, B).   % ... with its place (1.6.214, cpp_inacc/6)
cpp_access_decl(method(_, _, _, M, _, _, _), C, A) :- ( atom(M) ; M = operator(_) ), !, cpp_acc_put(C, M, A).   % (a conversion function's too, 1.6.291)
%% ...   % an OPERATOR by its name `operator(Op)' (0.127): `a < b' over a private operator< is refused
cpp_access_decl(nested(base(_, [S])), C, A) :- cpp_nested_type_name(S, N), !, cpp_acc_put(C, N, A), ( S = enum(_, Es), is_list(Es) -> forall(( member(enumerator(E, _), Es), atom(E) ), cpp_acc_put(C, E, A)) ; true ).   % A NESTED TYPE'S NAME has the access it is declared under (0.127; [class.access]/4): `Outer::Secret' named outside
cpp_access_decl(typedef(_, Vs), C, A) :- !, forall(( member(var(N, _, _), Vs), atom(N) ), cpp_acc_put(C, N, A)).   % ... a member typedef's and alias's too
cpp_access_decl(ctor(L, _, Ps, _, B), C, A) :- !, cpp_acc_put(C, '$ctor', A), cpp_sacc_put(C, ctors, Ps, L, A, B), ( Ps = [P|Ps1], cpp_params_no_args(Ps1) -> cpp_sacc_put(C, ctor, P, L, A, B) ; true ), ( A \== (public), nb_getval('$cpp_in_lib', no) -> assertz('$cpp_ctor_acc'(C, Ps, A)) ; true ).
cpp_access_decl(dtor(L, _, B), C, A) :- !, ( A == (public) -> true ; nb_setval('$cpp_dtor_closed', yes) ), cpp_acc_put(C, '$dtor', A), cpp_sacc_put(C, dtor, none, L, A, B).
cpp_access_decl(template(_, _, M0), C, A) :- !, ( M0 = [M|_] -> true ; M = M0 ), cpp_access_decl(M, C, A).
cpp_access_decl(using(_, name(Q)), C, A) :- !, cpp_using_last(Q, N), ( ( atom(N), N \== C ; nonvar(N), N = operator(_) ) -> cpp_acc_put(C, N, A), assertz('$cpp_cls_use'(C, N)) ; true ).
cpp_access_decl(using(_, pack(_)), C, _) :- !, assertz('$cpp_cls_use'(C, any)).
cpp_access_decl(friend(_, Fs), C, _) :- !, ( Fs == [] -> cpp_afriend_put(C, any) ; forall(member(F, Fs), cpp_note_friend(C, F)) ).
cpp_access_decl(_, _, _).
cpp_anon_record(M, Ns) :- nonvar(M), ( M = member(base(_, [S]), N0, _), ( N0 == anon -> true ; ccl_anon_member(N0) ) ; M = nested(base(_, [S])) ), nonvar(S), ( S = struct(anon, Ns) ; S = union(anon, Ns) ), is_list(Ns), !.
%% ... AND EACH SPECIAL MEMBER THAT IS NOT PUBLIC, with its place and clang++'s note of it (1.6.214): `'$cpp_sacc'(Class, What, Param, Line-Note, Access)', What `ctors' with the parameters, `ctor' of one parameter,
%% `assign' and `dtor', which a class that holds one or derives from one asks (cpp_inacc/6)
cpp_sacc_put(C, W, P, L, A, B) :- ( A == (public) -> true ; ccl_deleted_body(B, _) -> true ; ( nb_getval('$cpp_acc_label', yes) -> I = '' ; I = 'implicitly ' ), atomic_list_concat([I, 'declared ', A, ' here'], N), assertz('$cpp_sacc'(C, W, P, L-N, A)) ).
cpp_nested_type_name(class(_, N, _, _), N) :- atom(N), N \== anon.
cpp_nested_type_name(struct(N, _), N) :- atom(N), N \== anon.
cpp_nested_type_name(union(N, _), N) :- atom(N), N \== anon.
cpp_nested_type_name(enum(N, _), N) :- atom(N), N \== anon.
cpp_nested_type_name(enum_class(N, _), N) :- atom(N).
%% THE ACCESS OF A BASE (0.127; [class.access.base]/1): `class D : private B' -- a class's unwritten one private, a struct's public -- under
%% which B's public and protected members are D's private ones (`protected B': D's protected ones); noted by the base AS WRITTEN and
%% matched to the resolved base where it is asked (cpp_base_access)
cpp_note_base_access(K, C, Bases) :- nb_getval('$cpp_in_lib', no), atom(C), !, ( K == class -> D = private ; D = public ),
    forall(member(base(A0, Q), Bases), ( cpp_base_acc_word(A0, D, A), assertz('$cpp_bacc'(C, Q, A)) )).
cpp_note_base_access(_, _, _).
cpp_base_acc_word(virtual(A0), D, A) :- !, cpp_base_acc_word(A0, D, A).
cpp_base_acc_word(none, D, D) :- !.
cpp_base_acc_word(A, _, A).
cpp_base_access(C, B, A) :- '$cpp_bacc'(C, Q, A0), ( Q == B ; catch(cpp_base_name(Q, B1), _, fail), B1 == B ), !, A = A0.
cpp_base_access(_, _, public).
%% A WAY TO A BASE THAT NO CONVERSION TAKES (1.6.294; [conv.ptr]/3, [dcl.init.ref]/5, [class.access.base]/4): a base that the class has twice, and one whose every path has a
%% hop that is not open -- to a trait each hop is public, asked outside any class ([meta.rel]), to an operand what the class Ctx may name. `std::is_convertible_v<P *, B *>' over `struct P : private B'
%% was true, and a shared_ptr of a class with a private enable_shared_from_this base set its weak pointer
cpp_way_barred(D, A, Ctx) :- atom(D), atom(A), D \== A, findall(P, ir_base_paths(D, A, P), Ps), Ps = [_|_],
    (   findall(K, ( member(P, Ps), ir_path_object(P, K) ), Ks0), sort(Ks0, Ks), Ks = [_, _|_] -> true
    ;   \+ ( member(P, Ps), \+ ( member(h(X, Y), P), cpp_base_access(X, Y, Acc), Acc \== (public), \+ ( Ctx \== '$trait', cpp_may_access(Ctx, X, Acc, '$ctor', none) ) ) ) ).
cpp_note_friend(C, friend_class(Q)) :- Q = scoped(P, L), atom(L), P \= [global], catch(cpp_type(base([], [typedef(Q)]), T), _, fail), ( cpp_rec_tag(T, K) -> true ; T = base(_, [typedef(K)]) ), atom(K), !, cpp_afriend_put(C, class(K)).   % a class nested in another by its own key (1.6.283): `friend H::Fd;' befriended a class Fd of the file
cpp_note_friend(C, friend_class(Q)) :- !, ( cpp_friend_class_name(Q, F) -> cpp_afriend_put(C, class(F)) ; cpp_afriend_put(C, any) ).
%% ... the friend operators of a class's item, seen from it on (1.6.280, cpp_op_unseen/4; 1.6.281: they were put when the class was registered, before every item)
cpp_item_friends(I) :- ( nb_getval('$cpp_in_lib', no), functor(I, F0, _), \+ memberchk(F0, [function, namespace, linkage]), \+ I = template(_, _, function(_, _, _, _, _, _, _)) -> forall(( ck_sub_term(X, I), nonvar(X), X = friend(_, Fs), is_list(Fs), member(F, Fs), nonvar(F), F = method(L, _, _, operator(Op), Ps, _, _), \+ cpp_friend_dep(I, Ps), catch(cpp_decl_key(Ps, K, _), _, fail) ), cpp_decls_put([d(friend(Op), K, none, L, [])])) ; true ).
%% ... whose parameters name no parameter of a template around it, nor the template itself: their types, an instance over the free name, `P<U>' of `template <class U> friend P<U> operator&(P a, P<U> b)', were made for the key, and the
%% members of that instance were `unknown type name 'U'' (1.6.294)
cpp_friend_dep(I, Ps) :- ck_sub_term(X, I), nonvar(X), ( X = tparam(_, N, _) ; I = template(_, [_|_], _), X = class(_, N, _, _) ; X = template(_, [_|_], friend(_, _)), N = '$any' ), atom(N), ( N == '$any' -> arg(3, X, friend(_, Fs)), member(method(_, _, _, _, Ps1, _, _), Fs), Ps1 == Ps ; cpp_term_mentions(Ps, N) ), !.
cpp_note_friend(C, F) :- cpp_friend_fn_name(F, N), !, ( cpp_friend_fn_key(C, N, K) -> true ; K = N ), cpp_afriend_put(C, fn(K)).
cpp_note_friend(C, _) :- cpp_afriend_put(C, any).
%% ... the function of the class's own namespace ([namespace.memdef]/3), by its key where another namespace has the name too: `friend int pn(const G &);' of the
%% second of two namespaces was no friend, `'g' is a private member of 'p2::G''
cpp_friend_fn_key(C, N, K) :- atom(N), atom(C), catch(cpp_encl_chain(C, Cs), _, fail), member(E, Cs), catch('$cpp_type_ns'(E, NP), _, fail), !, cpp_ns_key(NP, N, K).
cpp_friend_fn_name(method(_, _, _, N, _, _, _), N) :- cpp_friend_fn_atom(N).
cpp_friend_fn_name(function(_, _, _, N, _, _, _), N) :- cpp_friend_fn_atom(N).
cpp_friend_fn_name(declaration(_, _, _, [var(N, _, _)|_]), N) :- cpp_friend_fn_atom(N).
cpp_friend_fn_name(template(_, _, I), N) :- cpp_friend_fn_name(I, N).
cpp_friend_fn_atom(N) :- ( atom(N) ; N = operator(_) ), !.
cpp_friend_class_name(Q, F) :- ( atom(Q) -> F = Q ; Q = tmpl(F0, _), atom(F0) -> F = F0 ; Q = scoped(_, L), cpp_friend_class_name(L, F) ).
cpp_afriend_put(C, F) :- ( '$cpp_afriend'(C, F) -> true ; assertz('$cpp_afriend'(C, F)) ).
%% most open wins: public before protected before private
cpp_acc_put(C, N, A) :- ( '$cpp_acc'(C, N, A0) -> ( cpp_acc_rank(A, R), cpp_acc_rank(A0, R0), R < R0 -> retract('$cpp_acc'(C, N, A0)), assertz('$cpp_acc'(C, N, A)) ; true ) ; assertz('$cpp_acc'(C, N, A)) ).
cpp_acc_rank(public, 0).
cpp_acc_rank(protected, 1).
cpp_acc_rank(private, 2).
%% may the code of Ctx (a member of a class, a lambda in one, a function) name member N of class C?
cpp_check_access(Ctx, C, N) :- cpp_check_access(Ctx, C, N, none).
%% ... and named through an OBJECT of class C (`x.m', `p->m'), where a protected non-static member asks the object's class too
cpp_check_access_obj(Ctx, C, N) :- cpp_check_access(Ctx, C, N, obj(C)).
cpp_check_access_call(Ctx, C, N, F) :- ( nb_getval('$cpp_in_lib', no), cpp_acc_owner(C, N, O, protected), catch(ccl_declared(F, fn(_, [_|Ps], _)), _, fail), catch(cpp_params_key(Ps, K), _, fail), cpp_class(O, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, N, Ps1, _, _), Ms), memberchk(static, Qs), catch(cpp_params_key(Ps1, K1), _, fail), K1 == K -> cpp_check_access(Ctx, C, N, none) ; cpp_check_access_obj(Ctx, C, N) ).   % ... a call of the function F, of no object where it is static (1.6.219)
%% ... AND THE FUNCTION THAT THE CALL CHOSE IS ASKED ITS OWN ACCESS (1.6.291; [class.access.general]/4, [over.match.general]/3): `a.f(1.5)' over a public `f(int)' and a private `f(double)' was built, for a name's
%% access is its most open overload's. '$cpp_meth_acc'(Class, Name, Params, Qualifiers, Access, Implicit, Line) holds the closed ones
cpp_overload_access(Ctx, C, N, F) :- nb_getval('$cpp_in_lib', no), atom(C), atom(F), '$cpp_meth_acc'(_, N, _, _, _, _, _), cpp_overload_owner(C, N, O), '$cpp_acc'(O, N, A0), catch(ccl_declared(F, fn(_, [_|Ps], _)), _, fail), catch(cpp_params_key(Ps, K), _, fail),
    '$cpp_meth_acc'(O, N, Ps1, Qs, A, I, L), A \== A0, catch(cpp_in_class(O, cpp_resolved_params(Ps1, Ps2)), _, fail), catch(cpp_params_key(Ps2, K1), _, fail), K1 == K, catch(cpp_mangle_q(O, N, Qs, Ps1, F1), _, fail), F1 == F, \+ cpp_may_access(Ctx, O, A, N, obj(C)), !, cpp_acc_words(I, A, W), cpp_noted(access(A, O, N), [n(L, [W])], W1), cpp_refuse_prog(W1).
cpp_overload_access(_, _, _, _).
cpp_overload_owner(C, N, O) :- ( '$cpp_acc'(C, N, _) -> O = C ; cpp_base_scope(C, B), cpp_overload_owner(B, N, O) ), !.
%% ... an operator, a conversion function and an allocation function of a class that the program's code uses as one, asked from the body that is walked
cpp_op_access(C, M) :- ( nb_getval('$cpp_in_lib', no), atom(C), cpp_body_ctx(BC) -> cpp_check_access(BC, C, M) ; true ).
%% ... a temporary's destructor, clang++'s `temporary of type 'A' has private destructor'
cpp_temp_access(T) :- ( nb_current('$cpp_dtor_closed', yes), nb_getval('$cpp_in_lib', no), catch(cpp_class_of_type(T, C), _, fail), cpp_acc_closed(C, '$dtor', A), \+ ( cpp_body_ctx(BC), cpp_may_access(BC, C, A, '$dtor', none) ) -> cpp_refuse_prog(access(A, C, dtor_of(T))) ; true ).
%% ... the type that an enumerator's path names in its class, `A::E::X' of a private `enum class E'
cpp_enum_scope_access(Ctx, Path) :- ( nb_getval('$cpp_in_lib', no), append(Pre, [E], Path), Pre = [_|_], atom(E), catch(cpp_scope_class(Pre, C), _, fail), atom(C) -> cpp_check_access(Ctx, C, E) ; true ).
%% ... and a pointer to member, whose class must be the code's own or one derived from it ([class.protected]/1)
cpp_ptm_access(Ctx, C, N) :- catch(cpp_check_access_obj(Ctx, C, N), error(not_lowered(W), Wh), ( nb_current('$ir_fail_note', acc_on(S)) -> nb_setval('$ir_fail_note', acc_name(S)) ; true ) ), ( var(W) -> true ; throw(error(not_lowered(W), Wh)) ).
%% A NAME THAT SEVERAL BASES DECLARE IS AMBIGUOUS ([class.member.lookup]/2 to /6; 1.6.214): `c.x' and `c->f()' of `struct C : A, B {}' where each of A and B has an x and an f took A's
%% with no word; clang++'s `member 'x' found in multiple base classes of different types', and `non-static member 'r' found in multiple base-class subobjects of type 'R':' where one class
%% is a base twice, with each path. The class's own declaration hides its bases', a using-declaration's among them, and one in a class hides a virtual base's; a static member, a
%% type and an enumerator are one in several subobjects. The program's classes: a library's base declares none here
cpp_check_ambiguous(C, N) :- cpp_rc_pend_say(C), ( nb_getval('$cpp_in_lib', no), atom(C), atom(N), \+ memberchk(N, ['$ctor', '$dtor']), cpp_lookup_set(C, N, Es0), Es0 = [_, _|_], cpp_lookup_kept(Es0, Es), cpp_ambiguous_word(C, N, Es, W)
    -> ( nb_current('$cpp_line', L) -> true ; L = 0 ), cpp_refuse(L, W) ; true ).
cpp_lookup_set(C, N, [e(C, [])]) :- '$cpp_acc'(C, N, _), !.
cpp_lookup_set(C, N, Es) :- ( cpp_lib_class(C) -> Bs = [] ; catch(cpp_bases_written(C, Bs), _, fail) -> true ; Bs = [] ), findall(e(X, [h(C, B)|P]), ( member(B-_, Bs), atom(B),   % as written, no primary virtual base that the layout moved
      cpp_lookup_set(B, N, Es1), member(e(X, P), Es1) ), Es).
cpp_lookup_kept(Es0, Es) :- findall(k(X, K, P), ( member(e(X, P), Es0), ir_path_object(P, K) ), Ks0), cpp_lookup_once(Ks0, [], Ks),
    findall(e(X, P), ( member(k(X, K, P), Ks), \+ ( K = [v, V|_], member(k(Y, _, _), Ks), Y \== X, cpp_vbases_of(Y, Vs), memberchk(V, Vs) ) ), Es).
cpp_lookup_once([], _, []).
cpp_lookup_once([k(X, K, P)|Ks], Seen, Out) :- ( memberchk(X-K, Seen) -> Out = Out1 ; Out = [k(X, K, P)|Out1] ), cpp_lookup_once(Ks, [X-K|Seen], Out1).
cpp_ambiguous_word(_, N, Es, W) :- Es = [e(X, _)|Es1], Es1 \== [],
    (   member(e(Y, _), Es1), Y \== X -> findall(Z, member(e(Z, _), Es), Zs0), cpp_once_each(Zs0, [], Zs), W = member_ambiguous_types(N, Zs)
    ;   cpp_object_member(X, N), findall(PT, ( member(e(_, P), Es), ir_path_text(P, PT) ), PTs), W = member_ambiguous_objects(N, X, PTs) ), !.
cpp_once_each([], _, []).
cpp_once_each([X|Xs], S, Ys) :- ( memberchk(X, S) -> Ys = Ys1 ; Ys = [X|Ys1] ), cpp_once_each(Xs, [X|S], Ys1).
%% ... a data member that is not static, or a function of the name that is not
cpp_object_member(X, N) :- ( cpp_data_member(X, N, []) -> true ; cpp_class(X, cls(_, _, Ms, _, _, _)), member(method(_, Qs, _, N, _, _, _), Ms), \+ memberchk(static, Qs) ), !.
cpp_check_access(Ctx, C, N, Obj) :- cpp_check_ambiguous(C, N),
    (   nb_getval('$cpp_in_lib', no), atom(C), ( atom(N) ; N = operator(_) ), cpp_acc_owner(C, N, Owner, A), A \== (public), \+ cpp_may_access(Ctx, Owner, A, N, Obj)
    ->  ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( A == protected, cpp_access_scopes(Ctx, Ss), member(S, Ss), cpp_derives(S, Owner) -> nb_setval('$ir_fail_note', acc_on(S)) ; true ), cpp_refuse(L, access(A, Owner, N))   % (dr_acc_note/6)
    ;   true ).
%% the class on C's way down through its bases that declares N, and the access it has AS A MEMBER OF C: a base's private member stays
%% the base's; a public or protected one reached through a protected or private base is C's own protected or private one (0.127,
%% [class.access.base]/1) -- a library base's member counts public, as nothing notes it, where C is the program's
cpp_acc_owner(C, N, Owner, A) :-
    (   '$cpp_acc'(C, N, A0) -> Owner = C, A = A0
    ;   memberchk(N, ['$ctor', '$dtor']) -> fail                                          % a constructor and a destructor are the class's own, never a base's (an implicit one is public)
    ;   cpp_class_l(C, cls(B, _, _, _, _)), atom(B), B \== none, \+ '$cpp_vprim'(C, B), cpp_acc_base(C, B, N, Owner, A) -> true
    ;   '$cpp_extra'(C, Es), member(E, Es), cpp_acc_base(C, E, N, Owner, A) -> true
    ;   cpp_class_l(C, cls(B, _, _, _, _)), '$cpp_vprim'(C, B), \+ '$cpp_vprim_ind'(C, B), cpp_acc_base(C, B, N, Owner, A) -> true ).   % a primary virtual base moved first after the bases written after it (0.176)
cpp_acc_base(C, B, N, Owner, A) :-
    (   cpp_acc_owner(B, N, Owner0, A1) -> true
    ;   '$cpp_bacc'(C, _, _), cpp_lib_class(B), atom(N), catch(cpp_has_member(B, N), _, fail) -> Owner0 = B, A1 = public ),
    (   A1 == private -> Owner = Owner0, A = private
    ;   cpp_base_access(C, B, BA), cpp_acc_rank(BA, RB), cpp_acc_rank(A1, R1), RB > R1 -> Owner = C, A = BA
    ;   Owner = Owner0, A = A1 ).
%% ... a PROTECTED non-static member named through an object, from a class S derived from its owner, only on an object of S or of a class
%% derived from S ([class.protected]; 0.127): `b.secret' of a Base inside Derived's member is refused, `o.secret' of an OwnType is not
%% THE CONSTRUCTOR THAT THE ARGUMENTS CHOOSE IS ASKED FOR ITS OWN ACCESS (1.6.214; [class.access.general]/4, [over.match.general]/3): `K k(1);' over
%% `class K { K(int); public: K(); };' was built, since a name's access was the most open of its overloads; clang++ says `calling a private
%% constructor of class 'K'', and of a base `base class 'K' has private constructor'. The code's class is any that the walk is in
cpp_ctor_acc_ok(C, Ps) :-
    (   nb_getval('$cpp_in_lib', no), atom(C), '$cpp_ctor_acc'(C, _, _), catch(cpp_params_key(Ps, K), _, fail), '$cpp_ctor_acc'(C, Ps0, A), catch(cpp_params_key(Ps0, K0), _, fail), K0 == K,
        \+ ( member(G, ['$cpp_acc_scope', '$cpp_class_ctx', '$cpp_body_ctx']), nb_current(G, Cx), atom(Cx), Cx \== none, cpp_may_access(Cx, C, A, '$ctor', none) ), \+ cpp_may_access(none, C, A, '$ctor', none)
    ->  ( ( nb_current('$cpp_base_ctor', B9), memberchk(B9, [yes, field]) ; nb_current('$cpp_implicit_ctor', yes) ) -> true ; cpp_refuse(0, access(A, C, '$ctor')) )   % a base's and a member's are the constructor's own words (cpp_ctor_part_inacc/6)
    ;   true ).
%% AN OBJECT MADE OF ONE OF ITS OWN CLASS ASKS NOT THE OTHER CONSTRUCTORS' ACCESS (1.6.214; [dcl.init.general]/16.6.1, [class.copy.ctor]/6): `Key k =
%% Key::make(1);' over a class whose constructors are private is the prvalue itself, and `Key c = k;' calls the implicit copy constructor, which
%% is public; each was `calling a private constructor of class 'Key''. A copy constructor that the class declares is asked still
cpp_ctor_copies(C, [A]) :- catch(cpp_class_of_type_of(A, D), _, fail), ( D == C -> true ; cpp_derives(D, C) ),
    ( D == C, \+ cpp_lvalue(A), \+ cpp_xvalue_object(A), \+ catch(cpp_arg_type(A, ref(_, _)), _, fail) -> true ; cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(ctor(_, _, [P|_], _, _), Ms), cpp_rc_copies(P, C, _) ) ), !.
cpp_may_access(Ctx, Owner, A, N, Obj) :-
    cpp_access_scopes(Ctx, Scopes),
    (   memberchk(Owner, Scopes) -> true
    ;   A == protected, member(S, Scopes), cpp_derives(S, Owner), cpp_protected_object(Obj, S, Owner, N) -> true
    ;   '$cpp_afriend'(Owner, F), cpp_friend_match(F, Scopes) -> true
    ;   A == protected, '$cpp_afriend'(S, F), S \== Owner, cpp_derives(S, Owner), cpp_friend_match(F, Scopes), cpp_protected_object(Obj, S, Owner, N) -> true   % a friend of a class derived from it (1.6.283; [class.protected]/1): `friend int sum(const C &c) { return c.im; }' of C
    ;   cpp_tdef_may_access(Owner) ).
%% ... A TEMPLATE'S OWN TEXT, walked as `tdef.K' (cpp_tdefs/1), IS THE TEMPLATE'S FUNCTION AND ITS CLASSES' ([class.friend], [class.access.nest]): the friends
%% `template <class T> friend int peekg(T &, const G &);' and `template <class T> friend class W;' and a member of a class template in the class that has the
%% private member were refused their `x.g', `'g' is a private member of 'G''.
cpp_tdef_may_access(Owner) :- nb_current('$cpp_cur_fn', K), atom(K), sub_atom(K, 0, _, _, 'tdef.'), nb_current('$cpp_tdef_who', Ws), is_list(Ws), member(w(Fn, Cs), Ws),
    ( memberchk(Owner, Cs) ; '$cpp_afriend'(Owner, F), ( F = fn(F1) -> ( F1 == Fn ; cpp_fn_is(F1, Fn) ) ; cpp_friend_match(F, Cs) ) ), !.
cpp_protected_object(none, _, _, _) :- !.
cpp_protected_object(obj(C), S, Owner, N) :- ( C == S ; cpp_derives(C, S) ; atom(N), cpp_static_member(Owner, N, _) ; cpp_no_object_member(Owner, N) ), !.
%% ... a static member function and an enumerator are named through any object (1.6.219; [class.protected]/1): `b.sg()' of a Base's own `static int sg()' in Derived's member was `'sg' is a protected
%% member of 'Base''. A call asks by the function that it chose (cpp_check_access_call/4), any other use by the name, none of whose functions is an object's
cpp_no_object_member(C, N) :- \+ catch(cpp_data_member(C, N, _), _, fail), \+ catch('$cpp_mt'(C, N, _, _), _, fail), cpp_class(C, cls(_, _, Ms, _, _, _)), \+ ( member(method(_, Qs, _, N, _, _, _), Ms), \+ memberchk(static, Qs) ).
cpp_friend_match(any, _) :- !.
cpp_friend_match(class(F), Scopes) :- !, member(S, Scopes), cpp_friend_is(F, S).
cpp_friend_match(fn(F), _) :- nb_current('$cpp_cur_fn', N), cpp_fn_is(F, N).
%% the friend `S<!C>' of a MEMBER class template (V<T>::S) is named by its SHORT name, and its instances are those of the template `V.S' (0.118; sentinelpair.cpp, which 0.117's gate refused: `friend class S<!C>;' did not open S<false>'s members to S<true>)
cpp_friend_is(F, F) :- !.
cpp_friend_is(F, S) :- '$cpp_inst'(S, inst(T, _)), ( T == F -> true ; '$cpp_nested_tmpl'(_, F, T) ), !.
%% a friend FUNCTION TEMPLATE's instance is the friend: `peekg.G' (an instance is `F.<keys>') for `friend int peekg(T &, const G &)', `op.shl.2.c1...' for an operator
cpp_fn_is(F, F) :- !.
cpp_fn_is(operator(Op), N) :- !, atom(N), cpp_op_word(Op, W), atomic_list_concat(['op.', W, '.'], Pfx), sub_atom(N, 0, _, _, Pfx).
cpp_fn_is(F, N) :- atom(F), atom(N), atom_concat(F, '.', Pfx), sub_atom(N, 0, _, _, Pfx).
%% the classes whose members the code is: its own class and the classes it is nested in, a closure's through the class it was made in
cpp_access_scopes(Ctx, Scopes) :- ( Ctx = self(C0, _) -> true ; atom(Ctx), Ctx \== none -> C0 = Ctx ; nb_current('$cpp_acc_scope', C0) -> true ; C0 = none ), cpp_encl_chain(C0, Scopes).
cpp_encl_chain(none, []) :- !.
cpp_encl_chain(C, [C|Cs]) :- ( cpp_enclosing(C, E), E \== C -> cpp_encl_chain(E, Cs) ; Cs = [] ).
cpp_with_access_scope(C, Goal) :- ( nb_current('$cpp_acc_scope', C0) -> true ; C0 = none ), nb_setval('$cpp_acc_scope', C),
    ( catch(Goal, E, (nb_setval('$cpp_acc_scope', C0), throw(E))) -> nb_setval('$cpp_acc_scope', C0) ; nb_setval('$cpp_acc_scope', C0), fail ).
cpp_with_fn(N, Goal) :- ( nb_current('$cpp_cur_fn', N0) -> true ; N0 = none ), nb_setval('$cpp_cur_fn', N),
    ( catch(Goal, E, (nb_setval('$cpp_cur_fn', N0), throw(E))) -> nb_setval('$cpp_cur_fn', N0) ; nb_setval('$cpp_cur_fn', N0), fail ).
%% A FRIEND THAT AN INSTANCE DEFINES IS NO DEFINITION WHERE NOTHING CALLS IT (1.6.214; [temp.inst]/3.1, /4): `friend bool operator==(const Vec &a, const Vec &b)' over an
%% element with no `==' refused each program that makes a Vec of it. The body's error waits, by the function's name, and is the program's where the unit names the function
%% (cpp_friend_faults/1)
cpp_friends_items(C, Fs, []) :- nb_getval('$cpp_in_lib', no), catch('$cpp_inst'(C, inst(_, As)), _, fail), \+ cpp_lib_class(C), member(base(_, [typedef(X)]), As), atom(X), \+ '$cpp_cls'(X, _), catch(ir_incomplete_type(base([], [typedef(X)]), _), _, fail), !, forall(member(F, Fs), assertz('$cpp_friends_never'(F))).
cpp_friends_items(C, Fs, Is) :- nb_getval('$cpp_in_lib', no), catch('$cpp_inst'(C, _), _, fail), \+ cpp_lib_class(C), !, cpp_friends_tried(Fs, Is).
cpp_friends_items(_, Fs0, Is) :- cpp_cmp_fns_left(Fs0, Fs), cpp_friend_items(Fs, Is).
%% ... AND ONE OF AN INSTANCE OVER A CLASS THAT THE UNIT NEVER DEFINES IS WALKED WHERE THE UNIT NAMES IT ALONE (1.6.270): `class Ch; struct Req { Vec<Ch> all(); };' over a Vec whose friend
%% `<<' walks a std::vector<T> was `arithmetic on a pointer to an incomplete type 'Ch'', the error of a member of the library that the body had asked for
cpp_never_friends(Is, Is) :- \+ catch('$cpp_friends_never'(_), _, fail), !.
cpp_never_friends(Is0, Is) :- findall(N, ( member(I, Is0), I = function(_, _, _, N, _, _, _) ), Ds), '$cpp_friends_never'(F), cpp_friend_named(F, N0), member(I0, Is0), cpp_friend_asked(I0, N0, Ds, _), !,
    retract('$cpp_friends_never'(F)), cpp_friends_tried([F], Is1), cpp_note_inline_defs(Is1), cpp_flush_instances(Is1, Is2), append(Is0, Is2, Is3), cpp_never_friends(Is3, Is).
cpp_never_friends(Is, Is).
cpp_friends_tried([], []).
cpp_friends_tried([F|Fs], Is) :- cpp_cmp_fn_gone(F), !, cpp_friends_tried(Fs, Is).
cpp_friends_tried([F|Fs], Is) :- ( nb_current('$cpp_warns', Ws) -> true ; Ws = [] ), catch(cpp_isolated(cpp_item(F, Is1)), E, true),
    ( var(E) -> true ; E = error(not_lowered(_), _), cpp_friend_named(F, N) -> assertz('$cpp_friend_fault'(N, E)), nb_setval('$cpp_warns', Ws), Is1 = [] ; throw(E) ), cpp_friends_tried(Fs, Is2), append(Is1, Is2, Is).
cpp_friend_named(function(_, _, _, M, Ps, _, _), N) :- ( M = operator(Op) -> cpp_free_operator(Op, Ps, N) ; atom(M), N = M ).
cpp_friend_faults(_) :- \+ catch('$cpp_friend_fault'(_, _), _, fail), !.
cpp_friend_faults(Is) :- findall(N, ( member(I, Is), I = function(_, _, _, N, _, _, _) ), Ds), forall('$cpp_friend_fault'(N0, E), ( member(I0, Is), cpp_friend_asked(I0, N0, Ds, L) -> cpp_friend_said(E, N0, L) ; true )).
%% ... the line of the innermost statement that names it, and clang's note there
cpp_friend_asked(I, N0, Ds, L) :- atom_concat(N0, '.', P), ck_sub_term(X, I), compound(X), X = id(M), atom(M), ( M == N0 ; sub_atom(M, 0, _, _, P) ), \+ memberchk(M, Ds), !,
    findall(L1, ( ck_sub_term(S, I), compound(S), functor(S, _, K), K > 1, arg(1, S, L1), integer(L1), L1 > 0, ck_sub_term(Y, S), Y == X ), Ls), ( last(Ls, L) -> true ; L = 0 ).
cpp_friend_said(error(not_lowered(W), Wh), N0, L) :- ( atomic_list_concat([op, W1, _], '.', N0), cpp_op_word(Op, W1) -> atom_concat(operator, Op, S) ; S = N0 ), ( W = with_notes(W2, Ns) -> true ; W2 = W, Ns = [] ),
    throw(error(not_lowered(with_notes(W2, [n(L, ['in instantiation of member function \'', S, '\' requested here'])|Ns])), Wh)).
cpp_friend_items([], []).
cpp_friend_items([F|Fs], Items) :- cpp_item(F, Is), cpp_friend_items(Fs, Js), append(Is, Js, Items).
cpp_split_friends(Ms, Ms1, Friends) :- cpp_split_friends_(Ms, Ms, Ms1, Friends).
cpp_split_friends_([], _, [], []).
cpp_split_friends_([friend(_, Fs)|Ms], All, Ms1, Friends) :- !, findall(F, ( member(M0, Fs), cpp_trailing_ret(M0, M), cpp_friend_item(M, All, F0), cpp_friend_req(M, F0, F) ), F1), cpp_split_friends_(Ms, All, Ms1, F2), append(F1, F2, Friends).
cpp_split_friends_([template(L, TPs, friend(_, Fs))|Ms], All, Ms1, Friends) :- !, findall(template(L, TPs, F), ( member(M0, Fs), cpp_trailing_ret(M0, M), cpp_friend_item(M, All, F) ), F1),   % (its trailing result is the result, 1.6.283: `friend auto operator+(const P &p, const V &v) -> P<T, V>')
    cpp_split_friends_(Ms, All, Ms1, F2), append(F1, F2, Friends).
cpp_split_friends_([M|Ms], All, [M|Ms1], Friends) :- cpp_split_friends_(Ms, All, Ms1, Friends).
%% A DEFAULTED FRIEND `operator==' ([class.compare.default]/1: a friend of the class taking two of it) compares the
%% data members in order, as a defaulted member `==' does -- libc++'s ordering classes write `friend constexpr bool
%% operator==(strong_ordering, strong_ordering) noexcept = default;', and taken as a body it would have been emitted
%% as the word `default' (0.101)
cpp_friend_item(method(L, _, _, operator('=='), [P1, P2], V, default), All, function(L, none, base([], [bool]), operator('=='), [param(T1, A), param(T2, B)], V, block([return(L, Cond)]))) :- !,
    cpp_friend_param(P1, '$a', T1, A), cpp_friend_param(P2, '$b', T2, B),
    findall(Pc, ( member(member(MT, N, _), All), atom(N), \+ cpp_static_type(MT, _), cpp_cmp_pieces(MT, member(id(A), N), member(id(B), N), Pcs), member(Pc, Pcs) ), Pieces1),
    ( nb_current('$cpp_norm_bases', Bases) -> true ; Bases = [] ), cpp_cmp_base_pieces(Bases, id(A), id(B), Pieces0), append(Pieces0, Pieces1, Pieces),
    cpp_cmpdef_put('==', L, [param(T1, A), param(T2, B)], Pieces, base([], [bool])), ( cpp_cmp_ill('==', L) -> Cond = bool(true) ; cpp_eq_conj(Pieces, Cond) ).
%% ... AND THE OTHER FOUR AND `!=' (1.6.281; [class.compare.secondary]): `friend bool operator<(const A &, const A &) = default' is `(a <=> b) < 0', and `!=' is `!(a == b)'
cpp_friend_item(method(L, _, _, operator(Op), [P1, P2], V, default), _, function(L, none, base([], [bool]), operator(Op), [param(T1, A), param(T2, B)], V, block([return(L, E)]))) :- memberchk(Op, ['!=', '<', '>', '<=', '>=']), !,
    cpp_friend_param(P1, '$a', T1, A), cpp_friend_param(P2, '$b', T2, B), cpp_cmpdef_put(Op, L, [param(T1, A), param(T2, B)], self, base([], [bool])), ( cpp_cmp_ill(Op, L) -> E = bool(true) ; cpp_cmp_secondary(Op, id(A), id(B), E) ).
%% ... AND A DEFAULTED FRIEND `operator<=>' (1.6.196; [class.compare.default]/1, /4): the members' first difference, as a defaulted member's
%% answers, and with it the `==' that a class with no `==' of its own is given, a friend too. It was dropped, and `a < b' was
%% `no_operator(==)'
cpp_friend_item(method(L, _, _, operator('<=>'), [P1, P2], V, default), _, function(L, none, base([], [int]), operator('<=>'), [P1, P2], V, block([return(L, int(0))]))) :- cpp_cmp_ill('<=>', L), !.
cpp_friend_item(method(L, _, Ret0, operator('<=>'), [P1, P2], V, default), All, F) :- !,
    cpp_friend_param(P1, '$a', T1, A), cpp_friend_param(P2, '$b', T2, B), Ps = [param(T1, A), param(T2, B)],
    findall(Pc, ( member(member(MT, N, _), All), atom(N), \+ cpp_static_type(MT, _), cpp_cmp_pieces(MT, member(id(A), N), member(id(B), N), Pcs), member(Pc, Pcs) ), Pieces),
    (   cpp_cmpdef_put('<=>', L, Ps, Pieces, Ret0), cpp_at_line(L, cpp_defaulted_ordering(Ret0, Pieces, Ret, RetC)), cpp_ordering_body(L, Pieces, RetC, Body), F = function(L, none, Ret, operator('<=>'), Ps, V, Body)
    ;   \+ ( ( member(X, All) ; member(friend(_, Fs), All), member(X, Fs) ), X = method(_, _, _, operator('=='), _, _, _) ), cpp_cmpdef_put('==', L, Ps, Pieces, implicit), cpp_eq_conj(Pieces, Cond), F = function(L, none, base([], [bool]), operator('=='), Ps, V, block([return(L, Cond)])) ).
cpp_friend_item(method(L, Qs, Ret, M, Ps, V, Body), _, function(L, Sto, Ret, M, Ps, V, Body)) :- Body \== none, Body \== default,   % a friend DECLARED only names a function defined elsewhere: nothing here
    ( memberchk(noexcept, Qs) -> Sto = nxif(bool(true), none) ; memberchk(noexcept(E), Qs) -> Sto = nxif(E, none) ; Sto = none ),   % ITS NOEXCEPT KEPT (0.199): `friend void swap(A &, A &) noexcept' was dropped, and `noexcept(swap(a, b))' answered false
    ( Sto = nxif(E1, _) -> assertz('$cpp_nxsrc'(M, Ps, E1)) ; true ), cpp_friend_word(L, Qs, M, Ps).
%% a hidden friend's word, constexpr or plain, as the reader notes a free function's (1.6.196, ccl_note_plain_fn/4): `constexpr int k = get(S(3));'
%% over a friend that is not constexpr folded
cpp_friend_word(L, Qs, M, Ps) :- ( nb_current('$cpp_in_lib', no) -> ( ( memberchk(constexpr, Qs) ; memberchk(consteval, Qs) ) -> W = cx ; W = plain ), ccl_fn_key(M, K), assertz('$ccl_fnword'(L, K, Ps, W)) ; true ).
%% A HIDDEN FRIEND WHOSE REQUIRES-CLAUSE IS UNMET is no candidate and is not instantiated ([temp.inst]/11,
%% [over.match.viable]/3), as a member is not (0.110): the split keeps the clause, `req(R, F)', and the friend is
%% registered only where R holds in its class, decided once the class is registered (`cpp_friends_viable/3'). Why:
%% libc++ 18's transform_view iterator declares `friend constexpr auto operator<=>(const __iterator &, const
%% __iterator &) requires random_access_range<_Base> && three_way_comparable<iterator_t<_Base>>', and deducing its
%% `auto' over a `__wrap_iter', which has no `<=>', refused and left the view's `begin()' undeclared (0.113).
%% `friendreq.cpp'.
cpp_friend_req(method(_, Qs, _, _, _, _, _), F, req(R, F)) :- memberchk(requires(R), Qs), !.
cpp_friend_req(_, F, F).
cpp_friends_viable(_, [], []).
cpp_friends_viable(C, [req(R, F)|Fs], Out) :- !, F = function(_, _, _, _, Ps, _, _),
    ( cpp_member_req_holds(C, [], Ps, R) -> Out = [F|Out1] ; cpp_trace(friend_req_unmet(C, R)), Out = Out1 ), cpp_friends_viable(C, Fs, Out1).
cpp_friends_viable(C, [F|Fs], [F|Out]) :- cpp_friends_viable(C, Fs, Out).
cpp_friend_param(P, D, T, N) :- ( P = param(T, N0) ; P = param(T, N0, _) ), ( atom(N0), N0 \== none, N0 \== anon -> N = N0 ; N = D ).
cpp_register_friends(_, []) :- !.
cpp_register_friends(C, Friends0) :- cpp_friends_viable(C, Friends0, Friends),
    (   nb_getval('$cpp_in_lib', yes) -> cpp_register_lazy_friends(C, Friends)
    ;   cpp_friends_resolved(C, Friends, Friends1),   % THE PROGRAM'S HIDDEN FRIEND IS WRITTEN IN ITS CLASS'S WORDS TOO (0.115), as the library's is (0.112): `friend T operator-(const It &, const It &)' of a class template's nested `It' kept `It' bare, and the lowering met `typedef('It')'
        assertz('$cpp_friend_inst'(C, Friends1)), cpp_note_friend_fns(Friends1), cpp_friend_tmpl_ns(C, Friends1), cpp_register_(Friends1), ( retract('$cpp_friends'(C, Old)) -> append(Old, Friends1, New) ; New = Friends1 ), assertz('$cpp_friends'(C, New)) ).
%% a friend template that its class alone defines is of the class's namespace ([namespace.memdef]/3; 1.6.214): `_ZN1n2tfIiEET_RKNS_1WIiEES1_...' was `_Z2tfIiiE...'
cpp_friend_tmpl_ns(C, Fs) :- forall(( member(template(_, _, I), Fs), catch(cpp_template_name(I, N), _, fail), atom(N), \+ catch('$cpp_own_ns_full'(N, _), _, fail), \+ catch('$cpp_own_ns'(N, _), _, fail), \+ catch('$cpp_tmpl'(N, _, _), _, fail), \+ catch('$cpp_fn'(N, _, _, _, _), _, fail),
    catch(cpp_class_scope(C, P, _), _, fail), P \== [] ), assertz('$cpp_own_ns_full'(N, P))).
%% ... AND ONE OF THE FILE'S OVERLOAD SETS (1.6.72; [class.friend]/7, [over.match]/1): a hidden friend beside a free function of its
%% name, `friend int fr(H)' and `int fr(double)', was no candidate of a call -- `fr(h)' was refused `no matching function for call
%% to 'fr'', where clang++ calls the friend; its plain function is noted as the file's are (cpp_note_fns/1). EVERY ONE IS SINCE 1.6.196:
%% beside a C function of its name, `friend int read(Conn &, int)' and <unistd.h>'s, beside another class's friend
%% (cpp_note_friend_sets/1), and alone, its type in the file's table -- `auto l = [&] { return one(a); };' over a friend was
%% `not lowered yet: lambda_result_type', and `nm(a).c_str()' over one that returns a std::string `no member named 'c_str''. A name
%% that the friend makes an overload set has its other functions' types by their names of the set, the friends' and the file's own
cpp_note_friend_fns(Fs) :- forall(( member(F, Fs), F = function(_, _, _, N, _, _, _), atom(N) ), cpp_note_fns([F])), forall(member(function(LO, _, _, operator(Op), PsO, VO, _), Fs), cpp_fn_at(operator(Op), PsO, VO, LO)),   % (an operator's line, for the notes, 1.6.280)
    forall(( member(function(_, _, _, N, _, _, _), Fs), atom(N) ),
           ( ( cpp_fn_overloaded(N), catch(ccl_gdeclared(N, fn(R0, Ps0, V0)), _, fail), is_list(Ps0) -> cpp_friend_decl(N, R0, Ps0, V0) ; true ),
             forall(( '$cpp_friend_inst'(_, Gs), member(function(_, _, R, N, Ps, V, _), Gs) ), cpp_friend_decl(N, R, Ps, V)) )).
cpp_friend_decl(N, R, Ps, V) :- cpp_fn_name_va(N, Ps, V, yes, Name), ( catch(ccl_declared(Name, _), _, fail) -> true ; cpp_c_decl_put(Name, fn(R, Ps, V)) ).
cpp_friends_resolved(_, [], []).
cpp_friends_resolved(C, [function(L, Sto, Ret0, M, Ps0, V, Body)|Fs], [function(L, Sto, Ret, M, Ps, V, Body)|Rs]) :- !,
    ( catch(cpp_in_class(C, ( cpp_type_or_self(Ret0, Ret), cpp_resolved_params(Ps0, Ps) )), error(not_lowered(_), _), fail) -> true ; Ret = Ret0, Ps = Ps0 ),
    cpp_friends_resolved(C, Fs, Rs).
cpp_friends_resolved(C, [template(L, TPs0, I0)|Fs], [template(L, TPs, I)|Rs]) :- !, cpp_friend_tmpl_words(C, TPs0, I0, TPs, I), cpp_friends_resolved(C, Fs, Rs).
cpp_friends_resolved(C, [F|Fs], [F|Rs]) :- cpp_friends_resolved(C, Fs, Rs).
cpp_register_lazy_friends(_, []).
cpp_register_lazy_friends(C, [template(L, TPs0, Item0)|Fs]) :- !,
    cpp_friend_tmpl_words(C, TPs0, Item0, TPs, Item),
    cpp_register_([template(L, TPs, Item)]), ( cpp_template_name(Item, N), \+ '$cpp_lib'(N) -> assertz('$cpp_lib'(N)) ; true ), cpp_register_lazy_friends(C, Fs).
%% A LIBRARY CLASS'S HIDDEN FRIEND IS WRITTEN IN THE CLASS'S WORDS (0.112): `friend bool operator==(const __iterator &,
%% const __iterator &)' inside filter_view's iterator names the NESTED class bare, and kept so the call site -- the
%% range-for's `__b != __e', rewritten `!(__b == __e)' -- read `__iterator' in its own words and matched nothing
%% (no_operator(==)). Its types are resolved in the class where it is registered, and its body is walked there when
%% it is emitted ('$cpp_friend_in'), as a member's is; the program's own class emits its friends with the class.
cpp_register_lazy_friends(C, [function(L, Sto, Ret0, M, Ps0, V, Body)|Fs]) :- !,
    ( catch(cpp_in_class(C, ( cpp_type_or_self(Ret0, Ret), cpp_resolved_params(Ps0, Ps) )), error(not_lowered(_), _), fail) -> true ; Ret = Ret0, Ps = Ps0 ),
    ( M = operator(Op) -> cpp_free_operator(Op, Ps, N) ; N = M ), Item = function(L, Sto, Ret, N, Ps, V, Body),
    cpp_fn_put(N, Ps, Body, lazy(Item)), assertz('$cpp_friend_in'(N, Ps, C)), ( '$cpp_lib'(N) -> true ; assertz('$cpp_lib'(N)) ), cpp_register_lazy([Item]), cpp_register_lazy_friends(C, Fs).
cpp_register_lazy_friends(C, [_|Fs]) :- cpp_register_lazy_friends(C, Fs).
%% A FRIEND TEMPLATE IS WRITTEN IN ITS CLASS'S WORDS (0.115): libc++'s `elements_view<_View, _Np>::__sentinel' declares
%% `template <bool _OtherConst> requires sentinel_for<sentinel_t<_Base>, ...> friend bool operator==(const
%% __iterator<_OtherConst> &, const __sentinel &)', and deduced at the call site, with no class, `__iterator' named no
%% template, `__sentinel' no class and `_Base' nothing: `deduction_failed(__iterator)', and the range-for's `!=' over
%% `m | views::keys' had taken the iterator's own `==' by arity, a sentinel bound to an `__iterator &'. Its head and its
%% parameters are rewritten where it is registered: a member class template's short name to its registered name (the
%% sibling's, an enclosing class's), the class's own short name to the class, a class typedef to its type in the class.
cpp_friend_tmpl_words(C, TPs0, function(L, S, R0, M, Ps0, V, B0), TPs, function(L, S, R, M, Ps, V, B)) :- !,
    cpp_tparam_names(TPs0, TNs),
    ( '$cpp_inst'(C, inst(T, _)), '$cpp_nested_tmpl'(_, Own, T) -> true ; Own = none ),
    cpp_ftw(TPs0, C, TNs, Own, TPs), cpp_ftw(R0, C, TNs, Own, R), cpp_ftw(Ps0, C, TNs, Own, Ps),
    ( B0 = block(_) -> B = block(['$in_class'(C, B0)]) ; B = B0 ).   % and its BODY is walked in the class where it is instantiated, as a plain hidden friend's is: `__get_current(__x)' is the sentinel's own static member template
cpp_friend_tmpl_words(_, TPs, Item, TPs, Item).
cpp_ftw(X, _, _, _, X) :- var(X), !.
cpp_ftw(tmpl(N, As0), C, TNs, Own, tmpl(MN, As)) :- atom(N), \+ memberchk(N, TNs), catch(cpp_nested_template_of(C, N, MN), _, fail), !, cpp_ftw(As0, C, TNs, Own, As).
cpp_ftw(typedef(N), C, _, Own, typedef(C)) :- N == Own, !.
cpp_ftw(typedef(N), C, TNs, _, T) :- atom(N), \+ memberchk(N, TNs), catch(cpp_class_typedef(C, N, T0, Def), _, fail), !,
    ( catch(cpp_in_class(Def, cpp_type(base([], [typedef(N)]), T1)), _, fail), T1 = base(_, [_]) -> T1 = base(_, [T]) ; T0 = base(_, [T]) -> true ; T = typedef(N) ).
cpp_ftw(T0, C, TNs, Own, T) :- compound(T0), !, T0 =.. [F|As0], cpp_ftw_list(As0, C, TNs, Own, As), T =.. [F|As].
cpp_ftw(T, _, _, _, T).
cpp_ftw_list([], _, _, _, []).
cpp_ftw_list([A|As], C, TNs, Own, [B|Bs]) :- cpp_ftw(A, C, TNs, Own, B), cpp_ftw_list(As, C, TNs, Own, Bs).
cpp_register_class__(K, L, C, Bases, Ms000) :- cpp_members_own(Bases, Ms000, Ms00), ( atom(C), \+ catch('$cpp_class_kw'(C, _), _, fail) -> assertz('$cpp_class_kw'(C, K)) ; true ),                                               % the traces fire only under '$cpp_trace'
    cpp_note_specials(C, Ms00),                                                                  % what the class DECLARES of its special members, before the record drops a deleted one (0.200)
    ( memberchk(final_class, Ms00), \+ '$cpp_final'(C) -> assertz('$cpp_final'(C)) ; true ),            % a class declared `final' (0.206): `__is_final' asks it
    forall(( member(method(_, FSp, _, FM, _, _, _), Ms00), atom(FM), memberchk(final, FSp), \+ '$cpp_final_fn'(C, FM) ), assertz('$cpp_final_fn'(C, FM))), ( member(dtor(_, DSp, _), Ms00), is_list(DSp), memberchk(final, DSp), \+ '$cpp_final_fn'(C, '$dtor') -> assertz('$cpp_final_fn'(C, '$dtor')) ; true ),   % ... and its methods declared `final' (1.6.77): a derived class's declaration of the name is refused
    ( memberchk(vis(VK), Ms00), \+ '$cpp_cls_vis'(C, _) -> assertz('$cpp_cls_vis'(C, VK)) ; true ),   % its visibility (1.6.196), its implicit members', its tables' and its typeinfo's (ir_cls_vis/2)
    ( member(cppattr(What, At), Ms00), \+ '$cpp_attr'(C, What, At), assertz('$cpp_attr'(C, What, At)), fail ; true ),   % its attributes and its members' (1.6.196, ir_type_nodiscard/2)
    ( memberchk(abi_tag(Ts), Ms00), \+ '$cpp_abi_tag'(C, _) -> assertz('$cpp_abi_tag'(C, Ts)) ; true ),   % its ABI tags (0.236), which the mangler spells
    cpp_inherit_ctors(L, Bases, Ms00, Ms01i), cpp_mark_inherited(Ms00, Ms01i, Ms01), cpp_inherit_methods(L, C, Bases, Ms01, Ms0),
    ( '$cpp_union'(C) -> Un = yes ; Un = no ), ( cpp_norm_members(Un, Ms0, Bases, Ms) -> true ; cpp_refuse(L, members_not_normalized(C)) ),
    ( Un == no -> cpp_note_anon_grps(Ms0, C) ; true ),
    %% `C() = default;' IS the implicit default constructor, and declaring it keeps the class default-constructible
    %% where its other constructors would have suppressed it -- libc++'s `union __rep' writes it beside three others,
    %% and a member of that type had nothing to construct with (member_not_constructed).
    %% ... but a CONSTRAINED one, `filter_view() requires default_initializable<_View> && ... = default', is a default
    %% constructor only where its constraints hold ([temp.inst]/11, 0.110's rule for a member): for a ref_view they do
    %% not, and made the implicit way it default-constructed the ref_view member, which has no default constructor
    %% (member_not_constructed). Decided once the class is registered, in its own words.
    ( memberchk(ctor(_, DQs, [], _, default), Ms0), \+ '$cpp_default_ctor'(C) -> ( memberchk(requires(_), DQs) -> DReq = DQs ; assertz('$cpp_default_ctor'(C)), cpp_note_default_at(C, Ms0), DReq = none ) ; DReq = none ),
    ( cpp_implicit_beside_inherited(C, Ms00, Ms0) -> assertz('$cpp_default_ctor'(C)) ; true ),   % ... and one that declares none beside those that it inherits (1.6.214)
    cpp_nested_names(L, C, Ms),                                                                  % the NAMES first: a member of a nested type resolves before the nested class exists
    ( cpp_register_class_extras(C, Ms) -> true ; cpp_refuse(L, class_extras(C)) ),
    cpp_selected_dtor(C, Ms0, Ms, MsD),                                                          % of its prospective destructors, the one whose constraints hold (0.201)
    ( cpp_in_class(C, cpp_register_class_(K, L, C, Bases, MsD)) -> true ; cpp_refuse(L, class_not_registered(C)) ),   % its own typedefs resolve its members' types
    ( DReq == none -> true ; cpp_method_viable(C, DReq, []) -> ( '$cpp_default_ctor'(C) -> true ; assertz('$cpp_default_ctor'(C)) ) ; cpp_trace(default_ctor_unmet(C)) ),
    ( cpp_declares_no_ctor(Ms00), \+ cpp_declares_no_ctor(Ms0), \+ '$cpp_default_ctor'(C), cpp_default_parts(C) -> assertz('$cpp_default_ctor'(C)) ; true ),   % the implicit one beside the inherited (1.6.214)
    ( '$cpp_inst'(C, _) -> true ; cpp_rc_class_asserts(C, Ms00) ),                                 % its static assertions, in its words (0.205); an instance's once it is complete (cpp_instance_body_/4, 0.221)
    cpp_nested_classes(L, C, Ms), cpp_nested_walk_later.                                                                % then the nested classes themselves, the enclosing one registered so its own name resolves inside them
%% A STATIC ASSERTION AMONG A CLASS'S MEMBERS ([class.mem]/1, [dcl.pre]/10; 0.205) is checked once the class is registered, in
%% its words (its statics and typedefs, cpp_in_class/2): an instance's once its template's arguments are substituted, a template's
%% never. It was read and dropped: `struct A { static_assert(sizeof(int) == 8); };' compiled, where clang++ refuses it.
%% ... AND AN INSTANCE'S ONCE THE INSTANCE IS COMPLETE (0.221): its struct, its vtable and its friends emitted (cpp_instance_body_/4).
%% Asked while it registered, a failure threw out of the middle of it, a probe that made the instance caught the throw (a candidate's
%% check, a type resolved where it can, cpp_type_or_self/2), and the instance was left named and half made -- its destructor, emitted
%% later, read a vtable nothing declared (`template <class T> struct B { static_assert(sizeof(T) == 1); virtual ~B() {} };').
cpp_member_asserts(C, Ms) :- forall(member(static_assert(L, E, M), Ms), cpp_in_class(C, cpp_static_assert(none, L, E, M))).
%% ... and its enumerations' values that the read left to the desugaring (1.6.214, cpp_enum_deferred_in/3), at the value's line
cpp_member_enums_deferred(L, C, Ms) :- nb_getval('$cpp_in_lib', no), !, findall(L1-(W-Nt), ( member(M, Ms), cpp_enum_deferred_in(M, N, Es), ( nb_current('$ccl_src_file', F), catch(dr_enum_value_line(F, N, L, L0), _, fail) -> true ; L0 = L ),
        nb_setval('$ir_fail_note', none), catch(cpp_in_class(C, cpp_enum_deferred(L0, Es)), error(not_lowered(W), where(_, line(L1))), true), nonvar(W), nb_getval('$ir_fail_note', Nt) ), Fs), ( Fs == [] -> true ; nb_setval('$ir_fail_note', none), cpp_rc_softs(Fs) ).   % (the class stands)
cpp_member_enums_deferred(_, _, _).
%% THE SELECTED DESTRUCTOR (C++20 [class.dtor]/4; 0.201): of the prospective destructors a class declares, the one whose constraints
%% hold is its destructor, chosen once the class's typedefs are noted, in its own words (cpp_method_viable/3). libc++'s std::expected
%% writes `~__repr() requires(is_trivially_destructible_v<_Err>) = default;' beside `~__repr() requires(!is_trivially_destructible_v<_Err>)
%% { __destroy_union_member(); }': the defaulted one is the implicit destructor (the normalization drops it), and the other was kept
%% whatever its clause said, so `std::expected<void, int>'s destructor named a member whose own clause is unmet (`undeclared').
%% ... AND OF THOSE THAT HOLD THE MOST CONSTRAINED (1.6.283; [class.dtor]/4): `~O() requires std::is_trivially_destructible_v<T> = default;' beside `~O() {}' was
%% `destructor cannot be redeclared'. The class's record has lost a defaulted one, so the choice is among the members as they were read
cpp_selected_dtor(C, Ms0, Ms, Ms1) :- findall(Rs, ( member(dtor(_, Qs, _), Ms0), cpp_dtor_reqs(Qs, Rs) ), Ds), Ds = [_, _|_], !, findall(Rs, ( member(Rs, Ds), cpp_method_viable(C, Rs, []) ), Vs),
    (   Vs = [_, _|_], member(Best, Vs), \+ ( member(X, Vs), X \== Best, \+ catch(cpp_more_constrained(c([], Best), c([], X)), _, fail) ) -> Ks = [Best] ; Ks = Vs ), cpp_keep_dtors(Ms, Ks, Ms1).
cpp_selected_dtor(_, _, Ms, Ms).
cpp_dtor_reqs(Qs, Rs) :- ( is_list(Qs) -> findall(requires(R), member(requires(R), Qs), Rs) ; Rs = [] ).
cpp_keep_dtors([], _, []).
cpp_keep_dtors([M|Ms], Ks, Ms1) :- ( M = dtor(_, Qs, _), cpp_dtor_reqs(Qs, Rs), \+ ( member(K, Ks), K == Rs ) -> cpp_trace(dtor_unmet(M)), Ms1 = Ms2 ; Ms1 = [M|Ms2] ), cpp_keep_dtors(Ms, Ks, Ms2).
%% A CLASS THAT ONLY INHERITS CONSTRUCTORS HAS ITS IMPLICIT DEFAULT ONE ([class.default.ctor]/1, [namespace.udecl]/16; 1.6.214): `D d;' of `struct D : B { using
%% B::B; int k = 3; };' over `struct B { B() = default; B(int); };' was `no matching constructor for initialization of 'D''. A base's `B() {}' comes with its others
%% and is it
cpp_implicit_beside_inherited(C, Ms00, Ms0) :- \+ '$cpp_default_ctor'(C), \+ ( member(M, Ms00), ( M = ctor(_, _, _, _, _) ; M = template(_, _, ctor(_, _, _, _, _)) ) ), once(( member(M1, Ms0), M1 = ctor(_, Qs, _, _, _), memberchk(inherited, Qs) )),
    \+ ( member(ctor(_, _, Ps, _, _), Ms0), cpp_arity_fits(Ps, 0) ), \+ cpp_lib_class(C).
%% where a default constructor written `= default' stands: its line, and how many constructors of the record are before it (cpp_ctor_cands/2; 1.6.214)
cpp_note_default_at(C, Ms) :- append(Ms1, [ctor(L, _, [], _, default)|_], Ms), !, findall(x, ( member(ctor(L1, Qs, _, _, B), Ms1), integer(L1), L1 > 0, \+ memberchk(inherited, Qs), B \== default, \+ ccl_deleted_body(B, _) ), Xs), length(Xs, K), assertz('$cpp_default_ctor_at'(C, L, K)).
%% THE SPECIAL MEMBERS A CLASS DECLARES (0.200; [class.copy.ctor]/1, /6, /8, [class.copy.assign]/2, /4): `'$cpp_sdecl'(C, What, P,
%% Body)' for each constructor of one parameter P (or of more, the others defaulted) and each assignment of one, What `ctor' or
%% `assign', and for the destructor, What `dtor' and P `none'; Body `delete', `default' or `user'; and `'$cpp_dctor'(C, Ps)' for
%% each constructor declared deleted. The class's record drops a member `= delete' and keeps a defaulted one as the implicit one,
%% so it does not say what the class declared, which decides whether the implicit copy and move are there and whether one is
%% deleted (cpp_special_there/2). Which of them is a copy or a move is asked once the class is registered (cpp_sdecl/3).
%% ... AND EACH MEMBER FUNCTION AND CONSTRUCTOR DECLARED DELETED, with its reason (0.257): `'$cpp_mem_del'(C, Name, Qs, Ps, Why)', a
%% constructor's Name `'$ctor'', which a call's resolution asks (cpp_deleted_member_wins/4)
cpp_note_specials(C, Ms) :- retractall('$cpp_sdecl'(C, _, _, _)), retractall('$cpp_dctor'(C, _)), retractall('$cpp_cpok'(C, _, _)), retractall('$cpp_mem_del'(C, _, _, _, _)),
    retractall('$cpp_udecl_ctor'(C)), ( ( memberchk(ctor(_, _, _, _, _), Ms) ; memberchk(template(_, _, ctor(_, _, _, _, _)), Ms) ) -> assertz('$cpp_udecl_ctor'(C)) ; true ),   % ... AND WHETHER IT DECLARES A CONSTRUCTOR (1.6.55; [class.default.ctor]/1): an inherited one is the base's, a deleted or a defaulted one the class's
    forall(( member(M, Ms), cpp_special_decl(M, What, P, Body) ), assertz('$cpp_sdecl'(C, What, P, Body))),
    forall(( member(ctor(_, _, Ps, _, B), Ms), ccl_deleted_body(B, _) ), assertz('$cpp_dctor'(C, Ps))),
    retractall('$cpp_sdecl_line'(C, _, _, _)), forall(( member(M8, Ms), ( M8 = ctor(_, _, [], _, default) -> W8 = ctor0, P8 = none ; cpp_special_decl(M8, W8, P8, _) ), M8 =.. [_, L8|_], integer(L8) ), assertz('$cpp_sdecl_line'(C, W8, P8, L8))), forall(( member(ctor(L7, Q7, [], _, default), Ms), is_list(Q7), memberchk(explicit, Q7), integer(L7) ), assertz('$cpp_sdecl_line'(C, ctor0x, none, L7))),   % ... `C() = default' among them, ctor0
    retractall('$cpp_del_line'(C, _, _, _)), forall(( member(M9, Ms), cpp_del_lined(M9, N9, Ps9, L9), integer(L9) ), assertz('$cpp_del_line'(C, N9, Ps9, L9))),
    forall(( member(M, Ms), cpp_deleted_member(M, N, Qs, Ps, Why) ), assertz('$cpp_mem_del'(C, N, Qs, Ps, Why))).
cpp_special_decl(ctor(_, _, [P|Ps], _, B), ctor, P, K) :- forall(member(Q, Ps), Q = param(_, _, _)), cpp_body_kind(B, K).
cpp_special_decl(ctor(L, _, [], _, default), ctor, dflt(L), default).   % a default one defaulted, which leaves the record too (1.6.214): `struct H { H() = default; H(int); }; struct In { H h; } x;' found no constructor of H
cpp_special_decl(method(_, _, _, operator('='), [P], _, B), assign, P, K) :- cpp_body_kind(B, K).
cpp_special_decl(dtor(_, _, B), dtor, none, K) :- cpp_body_kind(B, K).
cpp_body_kind(B, K) :- ( ccl_deleted_body(B, _) -> K = delete ; B == default -> K = default ; K = user ).
%% ... and the line of each, a destructor's too, for clang++'s note `'N' has been explicitly marked deleted here' (1.6.214, cpp_del_mark/4)
cpp_del_lined(method(L, _, _, N, Ps, _, B), N, Ps, L) :- ccl_deleted_body(B, _).
cpp_del_lined(ctor(L, _, Ps, _, B), '$ctor', Ps, L) :- ccl_deleted_body(B, _).
cpp_del_lined(dtor(L, _, B), '$dtor', [], L) :- ccl_deleted_body(B, _).
cpp_deleted_member(method(_, Qs, _, N, Ps, _, B), N, Qs, Ps, Why) :- ccl_deleted_body(B, Why).
cpp_deleted_member(ctor(_, Qs, Ps, _, B), '$ctor', Qs, Ps, Why) :- ccl_deleted_body(B, Why).
%% INHERITING CONSTRUCTORS: `using Base::Base;' in a class body gives the class every constructor of its base --
%% each synthesized here as a constructor of the same parameters (the base's words resolved, the defaults kept,
%% an unnamed parameter named) whose initializer hands them to the base and whose body is empty; the base's copy
%% and move constructors are not inherited (C++11 [class.inhctor]). libc++'s tree writes its node destructor as
%% `struct __generic_container_node_destructor<__tree_node<...>, _Alloc> : __tree_node_destructor<_Alloc> { using
%% __tree_node_destructor<_Alloc>::__tree_node_destructor; };', and `_Dp(__na, true)' found no constructor.
%% ... OF EACH BASE THAT A USING-DECLARATION NAMES SO, IN A CLASS OF SEVERAL TOO, AND BY A TEMPLATE'S PARAMETER (1.6.214; [class.qual]/2.2: the last name
%% of the path written twice): `struct M : A, B { using A::A; };', `template <class T> struct X : T { using T::T; };' and `struct V : Ts... { using
%% Ts::Ts...; };' inherited none, and `M m(3);' was `no matching constructor for initialization of 'M''
cpp_inherit_ctors(L, Bases, Ms0, Ms) :-
    findall(Base-UL, ( member(using(UL0, name(U)), Ms0), cpp_ctor_using(U, Bases, Ms0, Base), ( integer(UL0), UL0 > 0 -> UL = UL0 ; UL = L ) ), Bs0), Bs0 \== [], !, findall(Base, member(Base-_, Bs0), Bs1), cpp_dedupe(Bs1, Bs),   % each at the using-declaration's line
    findall(M, ( member(Base, Bs), cpp_class(Base, cls(_, _, BMs, _, _, _)), once(member(Base-UL, Bs0)), cpp_inherited_ctor(UL, Ms0, Base, BMs, M) ), Ctors),
    append(Ms0, Ctors, Ms), length(Ctors, NC), cpp_trace(inherit(Bs, NC)).
cpp_inherit_ctors(_, _, Ms, Ms).
%% the base whose constructors a using-declaration names: `using __base::__base;' through the class's own alias (optional's storage chain); `using
%% __perfect_forward<_Op, _Args...>::__perfect_forward;' through an ALIAS TEMPLATE's name, the base clause's own head (libc++'s bind_front, 0.100); a
%% template's parameter, whose substitution leaves the name `$base_ctor' (cpp_subst_elems/3); and among several bases the one that the path names
cpp_ctor_using(U, Bases, Ms0, Base) :- cpp_using_last(U, N), atom(N), member(base(_, B0), Bases), catch(cpp_base_name(B0, Base), _, fail),
    ( N == '$base_ctor' -> true ; cpp_own_name(Base, N) -> true ; cpp_alias_names_base(Ms0, N, Base) -> true ; cpp_tmpl_head(B0, N) ),
    ( Bases = [_] -> true ; U = scoped(Path, _), last(Path, Q), ( catch(cpp_base_name(Q, QB), _, fail), QB == Base -> true ; atom(Q), cpp_alias_names_base(Ms0, Q, Base) ) ), !.
cpp_inherited_ctor(L, Ms0, Base, BMs, ctor(L, Qs, Ps1, [init(Base, Args)], block([]))) :-
    member(ctor(_, Qs0, Ps0, _, Body), BMs), \+ ccl_deleted_body(Body, _), \+ cpp_copy_or_move(Base, Ps0), \+ cpp_own_hides_ctor(Ms0, Base, Ps0), \+ ( Ps0 == [], cpp_declares_no_ctor(Ms0) ),
    cpp_in_class(Base, cpp_named_params(Ps0, 1, Ps1, Ids)), cpp_inh_args(Ps1, Ids, [], Args), cpp_inh_quals(Qs0, Qs).
%% ... AND A BASE'S DEFAULT CONSTRUCTOR THAT ITS RECORD HAS NOT, the implicit one and one written `= default' (1.6.283; [over.match.funcs.general]/8), where the class declares constructors and
%% none of them is the default one: `struct A {}; struct B : A { using A::A; B(int) {} int k = 3; }; B b;' was `no matching constructor for initialization of 'B''
cpp_inherited_ctor(L, Ms0, Base, BMs, ctor(L, [], [], [init(Base, [])], block([]))) :-
    \+ cpp_lib_class(Base), \+ cpp_declares_no_ctor(Ms0), \+ ( member(ctor(_, _, Ps, _, _), BMs), cpp_arity_fits(Ps, 0) ), ( catch('$cpp_default_ctor'(Base), _, fail) -> true ; \+ catch('$cpp_udecl_ctor'(Base), _, fail) ), \+ cpp_own_hides_ctor(Ms0, Base, []), \+ catch(cpp_no_default_ctor(Base), _, fail).
%% ... AND THE BASE'S CONSTRUCTOR TEMPLATES ([namespace.udecl]): optional's storage chain inherits, level by level, `template <class... _Args>
%% __optional_destruct_base(in_place_t, _Args &&...)', and without them `optional(_Up &&)' found no base constructor
cpp_inherited_ctor(L, _, Base, BMs, template(L, TPs, ctor(L, Qs, Ps1, [init(Base, Args)], block([])))) :-
    member(template(_, TPs, ctor(_, Qs0, Ps0, _, Body)), BMs), \+ ccl_deleted_body(Body, _),
    cpp_named_params_t(Ps0, 1, Ps1, Ids), cpp_tparam_names(TPs, TNs), cpp_inh_args(Ps1, Ids, TNs, Args), cpp_inh_quals(Qs0, Qs).
%% EACH ARGUMENT IS HANDED ON AS IT CAME ([class.inhctor.init]/1: the base's constructor is called with the arguments themselves; group F): a
%% parameter that is an rvalue reference, a pack of forwarding references among them, was handed as the lvalue that its name is, so libc++'s
%% optional, whose storage inherits its constructors three levels deep, copied where clang++ moves, and a type of no copy was refused. A name of a
%% type that an instance settles is cast to `T &&', which collapses over an lvalue reference; a scalar's value stays as it is.
cpp_inh_quals(Qs0, Qs) :- findall(Q, ( member(Q, Qs0), ( Q == explicit ; nonvar(Q), Q = explicit(_) ; Q == constexpr ; Q == consteval ) ), Qs).   % ... constexpr where the base's is ([dcl.constexpr]/1)
cpp_inh_args([], [], _, []).
cpp_inh_args([P|Ps], [A0|As0], TNs, [A|As]) :- ( P = param(T, _) ; P = param(T, _, _) ), !, cpp_inh_arg(T, A0, TNs, A), cpp_inh_args(Ps, As0, TNs, As).
cpp_inh_arg(pack(T), pack(I), TNs, pack(A)) :- !, cpp_inh_arg(T, I, TNs, A).
cpp_inh_arg(rref(Qs, T), I, TNs, A) :- !, ( T = base(_, [typedef(P)]), atom(P), memberchk(P, TNs) -> A = ccast(static, rref(Qs, T), I) ; A = move(I) ).
cpp_inh_arg(base(Q, [typedef(P)]), I, TNs, ccast(static, rref([], base(Q, [typedef(P)])), I)) :- TNs \== [], !.
cpp_inh_arg(base(_, [typedef(P)]), I, _, move(I)) :- atom(P), cpp_class(P, _), !.
cpp_inh_arg(_, I, _, I).
%% ... NOT ONE OF THE PARAMETERS OF A CONSTRUCTOR THAT THE CLASS DECLARES (1.6.196; [namespace.udecl]/14): `struct R : S { R() : S(1) {} using S::S; };' over `S() {}' made two `R()', an `invalid redefinition'
%% ... AND A BASE'S DEFAULT CONSTRUCTOR ONLY WHERE THE CLASS DECLARES CONSTRUCTORS OF ITS OWN AND NONE OF THEM IS THE DEFAULT ONE (1.6.214; [namespace.udecl]/16,
%% [class.default.ctor]/1): a class that declares none keeps its implicit default constructor beside the inherited ones, the record's mark of it as of a `C() = default' one.
%% `struct Q : P { using P::P; };' over `P() = default' and `P(int)' had none, and `Q q;' was `no matching constructor for initialization of 'Q''
cpp_declares_no_ctor(Ms) :- \+ ( member(M, Ms), nonvar(M), ( M = ctor(_, _, _, _, _) -> true ; M = template(_, _, ctor(_, _, _, _, _)) ) ).
cpp_own_hides_ctor(Ms, Base, Ps) :- member(ctor(_, _, Ps1, _, _), Ms), length(Ps, N), length(Ps1, N), catch(( cpp_in_class(Base, cpp_redef_sig(Ps, false, S)), cpp_redef_sig(Ps1, false, S) ), _, fail), !.
%% ... a type of the base's own among them (1.6.264): `hb(std::streambuf *)' beside `using std::basic_iostream<char>::basic_iostream;', whose parameter is a `basic_streambuf<char_type, traits_type> *', was `call to constructor of 'hb' is ambiguous'
cpp_own_hides_ctor(Ms, Base, Ps) :- member(ctor(_, _, Ps1, _, _), Ms), length(Ps, N), length(Ps1, N), cpp_fwd_same(Base, Ps, Ps1), !.
%% ... EACH MARKED `inherited' AMONG ITS QUALIFIERS (1.6.65; [namespace.udecl]/16, [class.default.ctor]/1): an inherited constructor is no
%% constructor that the class declares, so the class keeps its implicit default constructor, and one that a part of the class
%% leaves uninitialized is deleted ([class.inhctor.init]/1) -- cpp_own_ctor_declared/1, cpp_inherited_gone/4
cpp_mark_inherited(Ms0, Ms1, Ms) :- append(Ms0, New, Ms1), !, findall(M, ( member(M0, New), cpp_mark_inherited_(M0, M) ), New1), append(Ms0, New1, Ms).
cpp_mark_inherited(_, Ms, Ms).
cpp_mark_inherited_(ctor(L, Qs, Ps, I, B), ctor(L, [inherited|Qs], Ps, I, B)) :- !.
cpp_mark_inherited_(template(L, TPs, ctor(L1, Qs, Ps, I, B)), template(L, TPs, ctor(L1, [inherited|Qs], Ps, I, B))) :- !.
cpp_mark_inherited_(M, M).
%% a constructor template's parameters stay as written (its own parameters resolve at the call), a pack forwarded as an expansion
cpp_named_params_t([], _, [], []).
cpp_named_params_t([P|Ps], I, [P1|Ps1], [A|As]) :-
    ( P = param(T, N0) -> D = none ; P = param(T, N0, D) ), ( N0 == anon -> atom_concat('$i', I, N) ; N = N0 ),
    ( D == none -> P1 = param(T, N) ; P1 = param(T, N, D) ), ( T = pack(_) -> A = pack(id(N)) ; A = id(N) ), I1 is I + 1, cpp_named_params_t(Ps, I1, Ps1, As).
%% USING-DECLARED METHODS, `using Base::f;' and `using Bs::operator()...;' (0.121): the class's overload set for the name is
%% its own methods AND the named base's ([namespace.udecl]/16), and the call road looks in the class first and in a base only
%% where nothing in the class fits -- so the base's `f(int)' was taken for a call of `f(2.0)' that the base's other `f(double)'
%% answers exactly, and libc++'s `__all_overloads<__overload<int, 0>, __overload<double, 1>>' (std::variant's converting
%% constructor, C++17's `overloaded' idiom) chose by position. Each method and method template of the named base becomes a
%% FORWARDER of the class: the same name, qualifiers, parameters and result, whose body calls the base's by its qualified
%% name over the base sub-object (`this->Base::f(args)', never virtual). The overload rules then see one set. One
%% the class declares itself with the same parameter types and qualifiers hides the base's.
cpp_inherit_methods(_, C, _, Ms0, _) :- member(using(_, name(Q)), Ms0), cpp_using_last(Q, N), \+ catch('$cpp_mused'(C, N), _, fail), assertz('$cpp_mused'(C, N)), fail.   % the names that the class's using-declarations join to its own (1.6.214, cpp_method_hides/2)
%% ... AND A DATA MEMBER'S, AND ONE OF A BASE'S BASE (1.6.214; [namespace.udecl]/3): with `struct B : A { int x; };' a `using A::x;' of `struct C : B' is A's x, where every x of C was B's, WITH NO WORD
cpp_inherit_methods(_, C, Bases, Ms0, _) :- atom(C), nb_getval('$cpp_in_lib', no), cpp_using_path(Ms0, Q, N), atom(N), cpp_using_base(Q, Bases, Base), catch(cpp_data_member(Base, N, _), _, fail), \+ '$cpp_data_using'(C, N, _), assertz('$cpp_data_using'(C, N, Base)), fail.
cpp_inherit_methods(L, C, Bases, Ms0, Ms) :-
    findall(D-N, ( cpp_using_path(Ms0, Q, N), cpp_fwd_name(N), cpp_using_base(Q, Bases, Base), cpp_using_holder(Base, N, D) ), Us0), Us0 \== [], !,
    cpp_dedupe(Us0, Us),
    findall(F, ( member(Base-N, Us), cpp_fwd_member(Base, N, Ms0, L, F0), ( Base \== C, atom(Base), cpp_own_name(C, Base) -> cpp_fwd_global(F0, Base, F) ; F = F0 ) ), Fs),
    append(Ms0, Fs, Ms), length(Fs, K), cpp_trace(inherit_methods(C, K)).
cpp_inherit_methods(_, _, _, Ms, Ms).
%% ... whose base has the class's own bare name in another scope (1.6.282): `this->S::all(i)' in up::S named up::S, and the forwarding member called itself
cpp_fwd_global(X, _, X) :- \+ compound(X), !.
cpp_fwd_global(scoped([B0], N), B, scoped([global, B], N)) :- B0 == B, !.
cpp_fwd_global(X, B, Y) :- X =.. [K|As], cpp_fwd_global_l(As, B, Bs), Y =.. [K|Bs].
cpp_fwd_global_l([], _, []).
cpp_fwd_global_l([A|As], B, [C|Cs]) :- cpp_fwd_global(A, B, C), cpp_fwd_global_l(As, B, Cs).
cpp_fwd_name(N) :- ( atom(N) ; N = operator(Op), Op \= conv(_) ), !.
%% the class that a member's using-declaration names, whose name a namespace may lead, `using std::basic_iostream<char>::read;', and the class that holds the name, itself
%% or a base of its own (1.6.264; [namespace.udecl]/3, [class.qual]): the base's functions were none of the set beside the class's own `read', `no matching member function'
cpp_using_path(Ms, Q, N) :- member(using(_, name(scoped(P, N))), Ms), ( P = [Q] -> true ; nb_getval('$cpp_in_lib', no), append(P0, [X], P), X \= global, \+ memberchk(global, P0), Q = scoped(P0, X) ).   % (a namespace's path before the base's name, 1.6.282: `using io::S::all;')
cpp_using_holder(Base, N, D) :- ( cpp_using_holds(Base, N, D0) -> D = D0 ; D = Base ).   % (a base of several asked each, 1.6.266: `using R::w;' over `struct R : P, Q' whose Q has w stopped at P)
cpp_using_holds(Base, N, D) :- ( cpp_class(Base, cls(_, _, Ms, _, _, _)), member(M, Ms), ( M = method(_, _, _, N0, _, _, _) ; M = template(_, _, method(_, _, _, N0, _, _, _)) ), N0 == N -> D = Base ; cpp_base_scope(Base, B), cpp_using_holds(B, N, D) ), !.
cpp_using_base(Q, Bases, Base) :- catch(cpp_base_name(Q, QB), _, fail), member(base(_, B0), Bases), B0 \= virtual(_), catch(cpp_base_name(B0, Base), _, fail), ( Base == QB -> true ; cpp_own_name(Base, Q) ), !.
cpp_using_base(Q, Bases, QB) :- nb_getval('$cpp_in_lib', no), catch(cpp_base_name(Q, QB), _, fail), atom(QB), member(base(_, B0), Bases), B0 \= virtual(_), catch(cpp_base_name(B0, B1), _, fail), atom(B1), catch(cpp_derives(B1, QB), _, fail), !.
cpp_fwd_member(Base, N, Ms0, L, F) :-
    cpp_class(Base, cls(_, _, BMs, _, _, _)),
    (   member(method(_, Qs0, Ret, N, Ps0, V, Body0), BMs), TPs = none, TNs = []
    ;   member(template(_, TPs, method(_, Qs0, Ret, N, Ps0, V, Body0)), BMs), cpp_tparam_names(TPs, TNs) ),
    \+ ccl_deleted_body(Body0, _), Body0 \== default, \+ memberchk(requires(_), Qs0), \+ memberchk(explicit_this(_, _), Qs0),
    \+ cpp_fwd_hidden(Base, Ms0, N, Qs0, V, Ps0), ( TPs == none, cpp_fwd_virtual(Base, N, Qs0, Ps0, V) -> Virt = yes ; Virt = no ),
    findall(Q, ( member(Q, Qs0), ( Q == const ; Q == 'volatile' ; Q == 'static' ; Q == noexcept ; Q = noexcept(_) ; Q = refq(_) ; Q = trailing(_) ) ), Qs1),
    ( Virt == yes -> Qs = [forwarded|Qs1] ; Qs = Qs1 ),
    cpp_fwd_params(Ps0, TNs, 1, Ps, As),
    ( memberchk(static, Qs) -> Call = call(scoped([Base], N), As) ; Virt == yes -> findall(X, ( member(X, [const, volatile]), memberchk(X, Qs) ), Cv), Call = call(arrow(cast(ptr([], base(Cv, [typedef(Base)])), this), N), As) ; memberchk(refq(rvalue), Qs) -> Call = call(member(move(deref(this)), scoped([Base], N)), As) ; Call = call(arrow(this, scoped([Base], N)), As) ),   % (a `&&' one on an rvalue, 1.6.281)
    ( Ret = base(_, [void]) -> Stmt = expr(L, Call) ; Stmt = return(L, Call) ),
    M = method(L, Qs, Ret, N, Ps, V, block([Stmt])),
    ( TPs == none -> F = M ; F = template(L, TPs, M) ).
%% ... hidden by one of its parameter types, its cv-qualifiers and its ref-qualifier ([namespace.udecl]/14; 1.6.214): `using A::c;' beside
%% `int c(int) const' brought A's `int c(int)' in no more, and an object that is not const called the const one
cpp_fwd_hidden(Base, Ms0, N, Qs0, V, Ps0) :- cpp_fwd_ptypes(Ps0, Ts), cpp_slot_quals(Qs0, V, Cq), ( member(method(_, Qs1, _, N, Ps1, V1, _), Ms0), K = plain ; member(template(_, _, method(_, Qs1, _, N, Ps1, V1, _)), Ms0), K = tmpl ),
    cpp_slot_quals(Qs1, V1, Cq), cpp_fwd_ptypes(Ps1, Ts1), ( Ts1 = Ts -> true ; K == plain, length(Ps0, A), length(Ps1, A), cpp_fwd_same(Base, Ps0, Ps1) ), !.
cpp_fwd_same(Base, Ps0, Ps1) :- catch(cpp_in_class(Base, cpp_plain_params(Ps0, Qs0)), _, fail), catch(cpp_plain_params(Ps1, Qs1), _, fail), \+ ( nth0(I, Qs0, P), nth0(I, Qs1, Q), cpp_param_t(P, T), cpp_param_t(Q, U), cpp_param_fn_type(T, T1), cpp_param_fn_type(U, U1), \+ catch(cpp_same_type(T1, U1), _, fail) ).
%% ... and a virtual one, whose forwarder is no function of the class's table and calls through the object's (1.6.214): the set of `using A::f;'
%% over a virtual `f(double)' and an `f(int)' is one, where each name with a virtual function was asked of the class first and then of the base
cpp_fwd_virtual(Base, N, Qs, Ps, V) :- cpp_class_l(Base, cls(_, _, _, _, Slots)), memberchk(slot(N, _, _, _, _), Slots), cpp_in_class(Base, cpp_slot_key_of(N, Qs, Ps, V, K)), memberchk(slot(N, K, _, _, _), Slots), !.
cpp_fwd_ptypes([], []).
cpp_fwd_ptypes([P|Ps], [T|Ts]) :- ( P = param(T, _) ; P = param(T, _, _) ), !, cpp_fwd_ptypes(Ps, Ts).
%% the parameters named, and each handed on as it came: a forwarding reference (`_Up &&' of a template) by the cast
%% `std::forward' is, any other rvalue reference and a value by `move', an lvalue reference as it is, a pack as an expansion
cpp_fwd_params([], _, _, [], []).
cpp_fwd_params([P|Ps], TNs, I, [P1|Ps1], [A|As]) :-
    ( P = param(T, N0) -> D = none ; P = param(T, N0, D) ), ( N0 == anon -> atom_concat('$i', I, N) ; N = N0 ),
    ( D == none -> P1 = param(T, N) ; P1 = param(T, N, D) ),
    cpp_fwd_arg(T, TNs, N, A), I1 is I + 1, cpp_fwd_params(Ps, TNs, I1, Ps1, As).
cpp_fwd_arg(pack(T), TNs, N, pack(A)) :- !, cpp_fwd_arg(T, TNs, N, A).
cpp_fwd_arg(rref(Qs, base(Q, [typedef(P)])), TNs, N, ccast(static, rref(Qs, base(Q, [typedef(P)])), id(N))) :- atom(P), memberchk(P, TNs), !.
cpp_fwd_arg(rref(_, _), _, N, move(id(N))) :- !.
cpp_fwd_arg(ref(_, _), _, N, id(N)) :- !.
cpp_fwd_arg(T, _, N, id(N)) :- nb_getval('$cpp_in_lib', no), catch(( cpp_type(T, T1), ccl_resolve_type(T1, RT) ), _, fail), cpp_record_type(RT), catch(cpp_trivially_copyable(RT), _, fail), !.   % the value of a class of plain data is no owner that moves (1.6.214)
cpp_fwd_arg(_, _, N, move(id(N))).
cpp_alias_names_base(Ms, N, Base) :- member(typedef(_, Vs), Ms), member(var(N, T0, _), Vs), catch(cpp_type(T0, T), _, fail), cpp_class_of_type(T, Base), !.
%% the head of a base clause: the template-id's name, an alias template's included, under any scope
cpp_tmpl_head(tmpl(N, _), N) :- !.
cpp_tmpl_head(scoped(_, X), N) :- !, cpp_tmpl_head(X, N).
cpp_tmpl_head(N, N) :- atom(N).
cpp_using_last(scoped(_, N), N) :- ( atom(N) ; N = operator(_) ), !.   % an operator too, `using Bs::operator()...' (0.121): the name failed here and with it the whole registration of the class
cpp_using_last(N, N) :- atom(N).
%% the class's OWN name: the instance's, or the template's it was made from -- an initializer naming the injected class name
%% (`__value_func(std::forward<_Fp>(__f), allocator<_Fp>())', libc++'s delegating constructor) arrives SUBSTITUTED to the
%% instance's name (cpp_subst on init/2, 0.100), and answered only by the template's name the delegation fell to the
%% `a class named as a base' clause of cpp_init_known and was dropped: every std::function was constructed empty
cpp_own_name(Base, N) :- Base == N, !.
cpp_own_name(Base, N) :- '$cpp_inst'(Base, inst(N0, _)), N0 == N.
cpp_own_name(Base, N) :- nb_getval('$cpp_in_lib', no), atom(Base), atom(N), atomic_list_concat(Ps, '.', Base), Ps = [_, _|_], last(Ps, N), \+ catch('$cpp_inst'(Base, _), _, fail), !.
cpp_own_name(Base, N) :- nb_getval('$cpp_in_lib', no), atom(Base), atom(N), atom_concat(N, '.local', P), sub_atom(Base, 0, _, _, P), !.   % ... and a local class's (1.6.283): `Q(int i, int j) : Q(i + j) { }' in a function was `member initializer 'Q' does not name a non-static data member or base class'
%% (a nested class's own name, 1.6.214): `struct L : In { using In::In; };' in the class that holds In
cpp_copy_or_move(Base, [P]) :- ( P = param(T, _) ; P = param(T, _, _) ), ( T = ref(_, base(_, [typedef(Base)])) ; T = rref(_, base(_, [typedef(Base)])) ), !.
cpp_copy_or_move(Base, [P]) :- cpp_named_self(Base, P, _), !.   % ... or one that names the class otherwise, `S(const S<T> &)' (0.198, cpp_named_self/3)
cpp_named_params([], _, [], []).
cpp_named_params([P|Ps], I, [P1|Ps1], [id(N)|As]) :-
    ( P = param(T0, N0) -> D = none ; P = param(T0, N0, D) ), ( N0 == anon -> atom_concat('$i', I, N) ; N = N0 ),
    cpp_type_or_self(T0, T), ( D == none -> P1 = param(T, N) ; P1 = param(T, N, D) ), I1 is I + 1, cpp_named_params(Ps, I1, Ps1, As).
%% A NESTED CLASS is a type of the class that holds it (`Plain::Nested' outside, `Nested' within) and a class of its
%% own under the mangled name `Enclosing.Nested'; the enclosing class's typedefs are in scope inside it, as C++ has it
cpp_nested_name(nested(base(_, [class(_, N, _, Ms)])), N, Ms) :- atom(N), Ms \== none.
cpp_nested_name(nested(base(_, [class(N, none)])), N, none) :- atom(N).     % `class facet;' inside its holder: the NAME of a class defined out of it, a type of the holder all the same
cpp_nested_name(nested(base(_, [struct(N, none)])), N, none) :- atom(N).   % ... and `struct B;', as `class B;' (1.6.101): `A::B *p' was `no_member_type('A','B')'
cpp_nested_name(nested(base(_, [struct(N, Ms)])), N, Ms) :- atom(N), Ms \== none.
cpp_nested_name(nested(base(_, [union(N, Ms)])), N, Ms) :- atom(N), Ms \== none.     % a nested UNION: a type of the class, no class of its own
cpp_nested_name(nested(base(_, [union(N, none)])), N, none) :- atom(N).   % ... and `union U;', as `struct B;' (1.6.102): `q::A::U u' was `no_member_type('A','U')'
%% the TYPE a nested name has: a union's is a union's, or its layout would be a struct's -- libc++'s `__rep' holds
%% the short and the long representation of a string in the same bytes, and as a struct it was their sum
cpp_nested_spec(M, Name, base([], [union(Name, none)])) :- M = nested(base(_, [union(_, _)])), \+ cpp_nested_union_class(M), !.
cpp_nested_spec(_, Name, base([], [typedef(Name)])).       % a union-CLASS is named as any class is; its tag carries the union marker
cpp_nested_names(L, C, Ms) :-
    forall( ( member(M, Ms), cpp_nested_name(M, N, _) ),
            ( atomic_list_concat([C, '.', N], Name), cpp_nested_spec(M, Name, Spec), cpp_ctype_put(C, N, Spec),
              ( '$cpp_nested'(Name, _, _, _, M0), \+ ( cpp_nested_name(M0, _, none), \+ cpp_nested_name(M, _, none) ) -> true ; retractall('$cpp_nested'(Name, _, _, _, _)), assertz('$cpp_nested'(Name, L, C, N, M)) ) ) ),   % (a definition after its declaration, `class In; struct User { In *p; }; class In { ... };', 1.6.214: the declaration's entry stayed, and a member of it was `field has incomplete type 'In'')
    forall( cpp_nested_enum_in(C, Ms, _, N, Name, Spec),
            ( cpp_ctype_put(C, N, base([], [typedef(Name)])),
              cpp_enum_members(Spec, Es), ccl_note_tag(Name, Es), cpp_note_nested_enum(N), ( functor(Spec, enum_class, _) -> cpp_note_nested_enum(scoped(Name)), ( ccl_scoped_enum(Name) -> true ; ccl_tab_add_last('$ccl_enums', ['$s'(Name)-1]) ) ; true ) ) ).    % in the tag table AT ONCE: a member's type names it while the class is being declared
cpp_nested_classes(L, C, Ms) :- forall( ( member(M, Ms), cpp_nested_name(M, N, NMs), NMs \== none ), cpp_nested_try(C, N, cpp_nested_class(L, C, N, NMs, M)) ),
    forall( cpp_nested_enum_in(C, Ms, _, _, Name, Spec), ( ( catch('$cpp_inst'(C, _), _, fail) -> arg(2, Spec, Es), cpp_in_class(C, cpp_enum_fits(L, C, Es, all)) ; true ), Spec =.. [F, _, Es0], cpp_enum_own_base(C, Es0, Es1), ( cpp_enum_settled(C, Es1, Es2) -> ccl_note_tag(Name, Es2), ccl_tables_changed ; Es2 = Es1 ), ( nb_current('$cpp_fns_walked', no), nb_getval('$cpp_in_lib', no), cpp_enum_left(Es2) -> assertz('$cpp_late_enum'(C, Name, Es2)) ; true ), Spec1 =.. [F, Name, Es2], cpp_nested_enum_item(L, Name, Spec1) ) ).
%% a nested class made where its definition out of the class stands (1.6.283, cpp_qd_stays/5): the declaration's entry is the definition's from here on
cpp_nested_def(L, Q, S) :- cpp_qd_split(S, Qs, T, S1), catch(cpp_scope_class(Qs, C), _, fail), M = nested(base(Q, [S1])), cpp_nested_name(M, T, NMs), NMs \== none, atomic_list_concat([C, '.', T], Name),
    retractall('$cpp_nested'(Name, _, _, _, _)), assertz('$cpp_nested'(Name, L, C, T, M)), cpp_nested_try(C, T, cpp_nested_class(L, C, T, NMs, M)), cpp_nested_walk_later.
%% ... ITS FIXED TYPE A TYPE OF ITS CLASS IS THAT TYPE (1.6.219; [basic.scope.class]/1): `struct S { typedef short sh; enum E : sh { I }; E e; };' was `unknown type name 'sh'', and a member of the
%% enumeration `no member named 'e' in 'S''; a block's of a member function too, whose size was an int's with no word
cpp_enum_own_base(C, [enum_base(B)|Es], [enum_base(B1)|Es]) :- nb_getval('$cpp_in_lib', no), catch(cpp_in_class(C, cpp_type(B, B1)), _, fail), !.
cpp_enum_own_base(_, Es, Es).
%% A NESTED ENUM is a type of the class that holds it, as a nested class is: `ios_base::seekdir', which libc++'s
%% basic_streambuf writes in three of its methods and which refused as no_member_type -- only a typedef, a nested
%% class and a nested union were class-scope types. The enum is ONE TAG at file scope under the mangled name
%% `Enclosing.Name' and no class of its own; its enumerators keep their own names, as every enum's do here.
cpp_nested_enum(C, nested(base(_, [enum(N, Es)])), N, Name, enum(Name, Es)) :- atom(N), is_list(Es), atomic_list_concat([C, '.', N], Name).
cpp_nested_enum(C, nested(base(_, [enum_class(N, Es)])), N, Name, enum_class(Name, Es)) :- atom(N), is_list(Es), atomic_list_concat([C, '.', N], Name).
%% ... each of a class's enumerations of no name has a tag of its own, `D.anon' and `D.anon2' (1.6.300): `struct D { enum { p = 1 }; enum { r = -7 }; };' gave `(long)D::r' 4294967289, the second's value in the first's type, WITH NO WORD, in every version
cpp_nested_enum_in(C, Ms, M, N, Name, Spec) :- append(Pre, [M|_], Ms), cpp_nested_enum(C, M, N0, Name0, Spec0),
    ( N0 == anon, nb_getval('$cpp_in_lib', no), findall(x, ( member(P, Pre), cpp_nested_enum(C, P, anon, _, _) ), Xs), Xs \== [] -> length(Xs, K), K1 is K + 1, atom_concat(anon, K1, N), atomic_list_concat([C, '.', N], Name), Spec0 =.. [F, _, Es], Spec =.. [F, Name, Es] ; N = N0, Name = Name0, Spec = Spec0 ).
%% ... and an enumerator whose value only the class's scope gives has it written in the enumeration, whose type the values choose ([dcl.enum]/7): `static constexpr int k = 4; enum { q = k - 36 };' was an unsigned one
cpp_enum_settled(C, Es0, Es) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), member(enumerator(_, E), Es0), cpp_enum_open(E), !, cpp_enum_settle(Es0, C, Es), Es \== Es0.
%% ... AND ONE OVER A FUNCTION THAT IS WALKED LATER IS SETTLED BEFORE THE FIRST ITEM AT WHICH ITS VALUES ARE THERE (1.6.300): `enum { m = P::p.sum() - 10 };' of a constexpr object p was an unsigned enumeration, its -4 as a long 4294967292,
%% WITH NO WORD, in every version
cpp_enum_left(Es) :- member(enumerator(_, E), Es), cpp_enum_open(E), !.
cpp_late_enums :- findall(l(C, N, Es), catch('$cpp_late_enum'(C, N, Es), _, fail), Ls), ( Ls == [] -> true ; forall(member(l(C, N, Es), Ls), cpp_late_enum(C, N, Es)) ).
cpp_late_enum(C, N, Es0) :- ( cpp_late_trying(cpp_enum_settled(C, Es0, Es)), \+ cpp_enum_left(Es) -> retractall('$cpp_late_enum'(C, N, _)), ccl_note_tag(N, Es), ccl_tables_changed,
    ( clause('$cpp_out'(K, declare(L, base(Q, [S]))), true), compound(S), S =.. [F, N, _], memberchk(F, [enum, enum_class]) -> retract('$cpp_out'(K, declare(L, base(Q, [S])))), S1 =.. [F, N, Es], asserta('$cpp_out'(K, declare(L, base(Q, [S1])))) ; true ) ; true ).
cpp_enum_settle([], _, []).
cpp_enum_settle([enumerator(N, E)|Es], C, [enumerator(N, E1)|Fs]) :- cpp_enum_open(E), catch(cpp_static_const(C, N, V), _, fail), V = int(K), integer(K), !, ( K < 0 -> J is -K, E1 = neg(int(J)) ; E1 = int(K) ), cpp_enum_settle(Es, C, Fs).
cpp_enum_settle([E|Es], C, [E|Fs]) :- cpp_enum_settle(Es, C, Fs).
cpp_enum_open(E) :- compound(E), ck_sub_term(X, E), compound(X), ( X = id(_) ; X = scoped(_, _) ; X = call(_, _) ; X = sizeof_type(_) ; X = sizeof(_) ; X = member(_, _) ), !.
cpp_enum_members(enum(_, Es), Es).
cpp_enum_members(enum_class(_, Es), Es).
cpp_nested_enum_item(_, Name, _) :- '$cpp_nested_out'(Name), !.
cpp_nested_enum_item(L, Name, Spec) :- assertz('$cpp_nested_out'(Name)), cpp_trace(nested_enum(Name)),
    cpp_add_instance_items([declare(L, base([], [Spec]))]).
%% A QUALIFIED ENUMERATOR IS THE VALUE ITS OWN ENUM GIVES IT (0.126). The enumerators' table ('$ccl_enums') is keyed by the bare name, so
%% `B::X' beside `A::X' -- two enum classes, two classes' nested enums, a namespace's -- took the value of whichever the table
%% answered first, a SILENT wrong answer: `(int) B::X' printed A::X's value, `T::D::W' (an enum nested in a class T) the one of `S::D::W',
%% and a `case state::Consonant:' naming an enum nested in the class being walked reached the lowering raw (`case(scoped([state], ...))':
%% only a file-scope enum's name was asked, the nested one is `Enclosing.Name' in the tag table). libc++ 21's grapheme-cluster
%% rules switch over `__GB9c_indic_conjunct_break_state' whose `__Consonant' is also `__inCB_property::__Consonant'
%% (std::print and std::format of a string). The path names the enum (cpp_enum_path_tag/3: the class-nested one by the class being
%% walked or the class the path names, the file-scope one by its name) and the value is taken from THAT enum's own list, an
%% initializer folded with the enumerators before it substituted, as the reader gives it (ccl_declare_enumerators); an enum with an
%% initializer that does not fold is left to the table, which answers as it did. Remembered per enum and name ('$cpp_enumv'). The nested
%% enums' names are '$cpp_nenum' facts, so that a qualified name which is no enum's costs one failed lookup. `enumscope.cpp'.
cpp_enumerator(Path, N, V) :- ( cpp_class_ctx(Cx) -> true ; Cx = none ), cpp_enumerator(Cx, Path, N, V).
cpp_enumerator(Ctx, Path, N, V) :- atom(N), cpp_enum_path_tag(Ctx, Path, Tag), ( cpp_enum_value(Tag, N, V) -> true ; cpp_enum_key_name(Path, N, NK), cpp_enum_value(Tag, NK, V) -> true ; cpp_enum_own_key(Tag, N, NK), cpp_enum_value(Tag, NK, V) ), !.
cpp_enumerator(_, Path, N, V) :- atom(N), cpp_ns_enum_tag(Path, N, NK, Tag), cpp_enum_value(Tag, NK, V), !.   % `n::y': an unscoped enum's enumerator named through its namespace (0.198, below)
cpp_enumerator(_, Path, N, V) :- atom(N), cpp_hdr_enum_tag(Path, N, Tag), cpp_enum_value(Tag, N, V), !.   % ... a HEADER's (0.201, below)
cpp_enumerator(_, Path, N, V) :- atom(N), cpp_enum_scope(Path), ccl_enum_value(N, V), !.   % the table's answer, where the enum's own list does not fold
%% ... by the key that it has in the enumeration's own list, whatever its namespace's is (1.6.300): `m2::m::k' of n2's m2 beside an n3::q::m2, whose enumerators have longer keys than the enumeration
cpp_enum_own_key(Tag, N, NK) :- nb_getval('$cpp_in_lib', no), catch(ccl_tag(Tag, Ms), _, fail), is_list(Ms), atom_concat('.', N, DN), ( member(enumerator(NK, _), Ms) ; member(enumerator(NK), Ms) ), atom(NK), atom_concat(_, DN, NK), !.
cpp_enum_path_tag(Ctx, [E], Tag) :- atom(E), '$cpp_nenum'(E), cpp_enum_class_of(Ctx, C), cpp_class_typedef(C, E, base(_, [typedef(Tag)]), _), !.   % `state::Consonant' in a member of the class that declares `state', or of one derived from it or nested in it
cpp_enum_path_tag(_, Path, Tag) :- append(Prefix, [E], Path), Prefix = [_|_], atom(E), '$cpp_nenum'(E), ccl_last(Prefix, Q), atom(Q), cpp_class_l(Q, _), cpp_class_typedef(Q, E, base(_, [typedef(Tag)]), _), !.   % `S::D::X': the class named before the enum
cpp_enum_path_tag(_, Path, Tag) :- append(Prefix, [E], Path), Prefix = [_|_], atom(E), ccl_last(Prefix, Q), compound(Q), ( nb_getval('$cpp_in_lib', no) -> true ; '$cpp_nenum'(E) ), catch(cpp_scope_class(Prefix, C), _, fail), atom(C), cpp_class_typedef(C, E, base(_, [typedef(Tag)]), _), atom(Tag), ccl_tag(Tag, Ms), is_list(Ms), ccl_is_enum_tag(Ms), !.   % ... a template's instance (1.6.214): `T<3>::E::u' of a scoped enumeration of T was another u of the unit, or 0, with no word
cpp_enum_path_tag(_, Path, Tag) :- nb_getval('$cpp_in_lib', no), append(Prefix, [E], Path), Prefix = [_|_], atom(E), '$cpp_nenum'(E), catch(cpp_scope_class(Prefix, Q), _, fail), atom(Q), cpp_class_typedef(Q, E, base(_, [typedef(Tag)]), _), !.   % ... a nested class's and a template's instance's (1.6.214), `A::B::F::u' and `T<int>::F::u'
cpp_enum_path_tag(_, Path, K) :- append(Prefix, [E], Path), Prefix = [_|_], atom(E), cpp_ns_key(Prefix, E, K), K \== E, ccl_tag(K, Ms), Ms \== none, ccl_is_enum_tag(Ms), !.   % `n2::Mode::Fast': a tag two namespaces declare, by its key (0.127)
cpp_enum_path_tag(Ctx, Path, Tag) :- cpp_enum_class_alias(Ctx, Path, Tag), !.   % AN ALIAS OF AN ENUMERATION names its enumerators (1.6.196), below: a class's, and one that the path names through its class
cpp_enum_path_tag(_, Path, E) :- append(_, [E], Path), atom(E), ccl_tag(E, Ms), Ms \== none, ccl_is_enum_tag(Ms), \+ cpp_path_is_ns(Path), !.   % a file-scope enum, its namespaces flattened away
cpp_enum_path_tag(_, Path, Tag) :- cpp_enum_scope_alias(Path, Tag), !.   % ... a block's and a namespace's
%% ... a path that a namespace has whole names no enumeration of its last name (1.6.300): `c::b::v' of a namespace c::b beside the file's `enum class b { v = 31 };' was 31, with no word, in every version
cpp_path_is_ns(Path) :- nb_getval('$cpp_in_lib', no), ( Path = [global|P] -> P = [_|_] ; P = Path, P = [_, _|_] ), catch('$cpp_ns_path'(P), _, fail), !.
%% AN ALIAS OF AN ENUMERATION NAMES ITS ENUMERATORS ([dcl.enum]/11 with [dcl.typedef]/1; 1.6.196): `using E = g::K;' in a class or a block and
%% `E::ep' is g::K's ep. No clause took the alias, so the name went to the table of all enumerators by its bare name, which answers with
%% another enumeration's of the name with no word -- `y == Q::none' over `using Q = q::K;' was p::K's none -- and which since 1.6.194 holds
%% no scoped enumeration's enumerator that another enumeration has too: every program over <format> was refused
%% `undeclared('__Regional_Indicator')', a name that libc++'s break table says through `using __EGC = ...::__property;'
%% ... and in a constant that is folded from the written term (ccl_const_eval/2: a static member's initializer, an enumerator's), by the enum's own list
cpp_enum_class_alias(Ctx, Path, Tag) :- append(Prefix, [E], Path), atom(E), ( Prefix == [] -> cpp_enum_class_of(Ctx, C) ; ccl_last(Prefix, Q), atom(Q), catch(cpp_class_l(Q, _), _, fail), C = Q ), cpp_class_typedef(C, E, T, D), cpp_in_class(D, cpp_enum_aliased(T, Tag)), !.
cpp_enum_scope_alias(Path, Tag) :- append(Prefix, [E], Path), atom(E), ( Prefix \== [], cpp_ns_key(Prefix, E, K) -> true ; K = E ), ccl_typedef_of(K, _), cpp_enum_aliased(base([], [typedef(K)]), Tag), !.
cpp_enum_alias_value(P, N, V) :- ( catch(cpp_class_ctx(Cx), _, fail) -> true ; Cx = none ), ( cpp_enum_class_alias(Cx, P, Tag) -> true ; cpp_enum_scope_alias(P, Tag) ), ccl_tag(Tag, Es), is_list(Es), cpp_enum_walk(Es, 0, [], Ps), memberchk(N-V0, Ps), ( V0 = int(V1) -> V = V1 ; V = V0 ).   % the value itself (1.6.214): `enum { k = K::F::q };' over a class's enumeration held the literal, refused with no word
cpp_enum_aliased(T0, Tag) :- T0 = base(_, [S0]), ( S0 = typedef(_) -> true ; S0 = enum(_, _) -> true ; S0 = enum_class(_, _) ),
    catch(( cpp_type(T0, T1), ccl_resolve_type(T1, base(_, [S])) ), _, fail), compound(S), ( S = enum(Tag, _) ; S = enum_class(Tag, _) ), !, atom(Tag), Tag \== anon.
cpp_enum_class_of(Ctx, C) :- atom(Ctx), Ctx \== none, !, C = Ctx.
cpp_enum_class_of(_, C) :- cpp_class_ctx(C).
%% `Shape::Circle', an enumerator of an UNSCOPED enum nested in the class the path names: the enumerators are the class's
%% members ([dcl.enum]/11), and the enum is the nested one whose list holds the name (0.127; the path names no enum)
cpp_enum_class_tag(Path, N, Tag) :- append(_, [Q], Path), atom(Q), catch(cpp_class_l(Q, cls(_, Data, Ss, _, _)), _, fail), \+ memberchk(member(_, N, _), Data), \+ memberchk(N-_, Ss), '$cpp_nenum'(E), atom(E),
    catch(cpp_class_typedef(Q, E, base(_, [typedef(Tag)]), _), _, fail), atom(Tag), \+ '$cpp_nenum'(scoped(Tag)), ccl_tag(Tag, Ms), is_list(Ms), memberchk(enumerator(N, _), Ms), !.   % (no scoped enumeration's, 1.6.214: `S::u' beside `enum class E { u }' was E's)
cpp_enum_key_name(Path, N, NK) :- append(Prefix, [_], Path), Prefix = [_|_], cpp_ns_key(Prefix, N, NK), NK \== N.   % ... its enumerator renamed with it (cpp_qualify_enum)
cpp_enum_key_name([E], N, NK) :- atom(E), catch('$cpp_ns_own'(E), _, fail), atomic_list_concat(Segs, '.', E), append(Prefix, [_], Segs), Prefix = [_|_], cpp_ns_key(Prefix, N, NK), NK \== N, !.   % ... and through the tag's own key, `n2.Mode', which the names' resolution wrote for the path: `n2::Mode::Fast' was the other namespace's Fast by the table of all enumerators, with no word
%% `n::y', AN ENUMERATOR OF AN UNSCOPED ENUM OF THE PROGRAM'S NAMESPACE named through the namespace (0.198; [namespace.qual],
%% [dcl.enum]/10: an unscoped enum's enumerators are names of the enum's scope): the enum is the one of that namespace -- its tag
%% recorded with the namespace's named path ('$cpp_type_ns', cpp_ns_resolve) -- whose list holds the name, or its key where two
%% namespaces declare it (cpp_ns_key, cpp_qualify_enum). No road took it: `enum C { c = n::y + 1 };' was refused
%% `enumerator_not_constant(c)', the path naming no enum
cpp_ns_enum_tag(Path, N, NK, Tag) :- is_list(Path), Path = [_|_], cpp_ns_named_path(Path, NP0), delete(NP0, global, NP), NP \== [],
    ( cpp_ns_key(Path, N, NK0) -> NK = NK0 ; NK = N ), '$cpp_type_ns'(NK, NP), '$cpp_type_ns'(Tag, NP), atom(Tag),
    ccl_tag(Tag, Ms), is_list(Ms), ccl_is_enum_tag(Ms), \+ ccl_scoped_enum(Tag), memberchk(enumerator(NK, _), Ms), !.
%% A LIBRARY HEADER'S UNSCOPED ENUMERATOR NAMED THROUGH ITS NAMESPACE (0.201): `regex_constants::ECMAScript' in a case label
%% of <regex>, inside basic_regex, whose class has a static member of that name -- the name flattened into the class's scope
%% and the label reached the lowering raw. The enum is the one the table of values names for the enumerator, its tag placed
%% by the header index in a namespace whose named path ends with the path's, and the path names no class.
cpp_hdr_enum_tag(Path, N, Tag) :- is_list(Path), Path = [_|_], forall(member(S, Path), ( atom(S) ; S = inline(_) )),
    cpp_ns_named_path(Path, Q0), delete(Q0, global, Q), Q \== [],
    ccl_enumerator_tag(N, Tag), atom(Tag), \+ ccl_scoped_enum(Tag),
    ( catch('$cpp_hdr_ns'(Tag, P0), _, fail) -> true ; catch('$cpp_hdr_ast_ns'(Tag, P0), _, fail) ), is_list(P0), cpp_ns_named_path(P0, NP), append(_, Q, NP),
    \+ catch(cpp_scope_class(Path, _), _, fail), !.
cpp_enum_value(Tag, N, V) :- '$cpp_enumv'(Tag, N, V0), !, V = V0.
cpp_enum_value(Tag, N, V) :- \+ '$cpp_enumv'(Tag, '$walked', _), ccl_tag(Tag, Es), is_list(Es), ccl_is_enum_tag(Es),   % the whole list once: every enumerator that folds is remembered, the rest are the table's
    ( nb_current('$cpp_enum_walking', W0) -> true ; W0 = [] ), \+ memberchk(Tag, W0),   % never an enum's walk inside its own (0.198: an initializer names another enum's enumerators, cpp_enum_quals/2)
    nb_setval('$cpp_enum_walking', [Tag|W0]), ( catch(cpp_enum_walk_in(Tag, Es, Pairs), _, fail) -> nb_setval('$cpp_enum_walking', W0) ; nb_setval('$cpp_enum_walking', W0), fail ),
    cpp_enum_remember(Pairs, Tag), assertz('$cpp_enumv'(Tag, '$walked', 0)), '$cpp_enumv'(Tag, N, V0), !, V = V0.
%% ... a class's enumeration's in the words of the class that holds it (1.6.196): `enum { r = (int)Q::none };' over the class's `using Q = q::K;'
cpp_enum_walk_in(Tag, Es, Pairs) :- ( sub_atom(Tag, _, _, _, '.'), '$cpp_nested_out'(Tag), '$cpp_ctype'(C, E, base(_, [typedef(Tag)])), atomic_list_concat([C, '.', E], Tag) -> cpp_in_class(C, cpp_enum_walk(Es, 0, [], Pairs)) ; cpp_enum_walk(Es, 0, [], Pairs) ).
cpp_enum_walk([], _, Seen, Seen) :- !.
cpp_enum_walk([enum_base(_)|Es], K, Seen, Pairs) :- !, cpp_enum_walk(Es, K, Seen, Pairs).
cpp_enum_walk([enumerator(M, E)|Es], K, Seen, Pairs) :-
    (   E == none -> V0 = K
    ;   cpp_replace_ids(E, Seen, E1), cpp_enum_quals(E1, E2), ( catch(ccl_const_eval(E2, V1), _, fail) -> true ; nb_getval('$cpp_in_lib', no), catch(( cpp_expr(none, E2, E3), cpp_const_int(E3, V1) ), _, fail) ), ( integer(V1) ; V1 = big(_) ) -> V0 = V1 ), !,
      % a value past 2^60 too (1.6.194): the walk failed there, and `E::a' of `a = 1LL << 61' was another a of the unit; and a constexpr call's (1.6.214): `struct S { enum class E { u = f() + 20 }; };' beside another u was that u's, with no word
    ccl_w_add(V0, 1, K1), cpp_enum_walk(Es, K1, [M-int(V0)|Seen], Pairs).
cpp_enum_walk(_, _, Seen, Seen).   % an initializer that does not fold ends the walk: the enumerators before it stand
%% AN INITIALIZER THAT NAMES ANOTHER ENUM'S ENUMERATOR BY ITS QUALIFIED NAME folds it as its own enum gives it (0.198):
%% libc++ 21's `_PartialOrdResult::__less = static_cast<signed char>(_OrdResult::__less)' ended the walk, and the name was the
%% table's, right only by the order of <compare>'s two enums
cpp_enum_quals(scoped(P, N), int(V)) :- atom(N), is_list(P), catch(cpp_enumerator(P, N, V), _, fail), !.
cpp_enum_quals(E0, E) :- cpp_own_size(E0, E), !.
cpp_enum_quals(T, T1) :- compound(T), !, T =.. [F|Xs], cpp_enum_quals_list(Xs, Ys), T1 =.. [F|Ys].
cpp_enum_quals(T, T).
cpp_enum_quals_list([], []).
cpp_enum_quals_list([X|Xs], [Y|Ys]) :- cpp_enum_quals(X, Y), cpp_enum_quals_list(Xs, Ys).
%% ... the size of the class's own type, not of the file's of its name (1.6.214; [basic.scope.class]/1): `struct S { double v; }; template <class T> struct G { struct S { T v; }; enum { A = sizeof(S) }; };'
%% was the file's S, eight, with no word
cpp_own_size(sizeof(X), sizeof_type(T)) :- nonvar(X), X = id(N), cpp_enumr_size(N, T), !.
cpp_own_size(E0, E) :- compound(E0), ( E0 = sizeof_type(T) ; E0 = alignof_type(T) ), nb_getval('$cpp_in_lib', no), cpp_names_own_type(T), catch(cpp_unevaluated(cpp_expr(none, E0, E)), _, fail), !.
%% a type that names one that the class being walked, or a base or a holder of it, has by the name
cpp_names_own_type(T) :- cpp_class_ctx(C), atom(C), C \== none, once(( ck_sub_term(X, T), compound(X), ( X = typedef(N) ; X = struct(N, none) ; X = union(N, none) ; X = class(N, none) ), atom(N), catch(cpp_class_typedef(C, N, _, _), _, fail) )).
cpp_enum_remember([], _).
cpp_enum_remember([M-int(V)|Ps], Tag) :- assertz('$cpp_enumv'(Tag, M, V)), cpp_enum_remember(Ps, Tag).
cpp_note_nested_enum(N) :- ( '$cpp_nenum'(N) -> true ; assertz('$cpp_nenum'(N)) ).
%% THE ENCLOSING CLASS'S OWN REGISTRATION CAN ASK FOR A NESTED CLASS: declaring vector's members resolves types that
%% instantiate templates, whose bodies call vector's members, whose bodies name `_ConstructTransaction' -- all before
%% cpp_nested_classes, which comes last so a nested class's own members see the enclosing one registered. So the name
%% is recorded when the TYPE is (cpp_nested_names) and the class is registered on the first ask, once ('$cpp_nesting').
cpp_nested_ready(Name) :- '$cpp_nested'(Name, L, C, N, M), \+ ( nb_getval('$cpp_nesting', Ns), memberchk(Name, Ns) ), !,
    nb_getval('$cpp_nesting', Ns0), nb_setval('$cpp_nesting', [Name|Ns0]),
    cpp_nested_name(M, N, NMs), NMs \== none,
    (   catch(cpp_nested_class(L, C, N, NMs, M), E, ( nb_setval('$cpp_nesting', Ns0), throw(E) ))   % IN PROGRESS while it registers, and no longer after: a registration a candidate's check abandons must not leave the name marked, or every later ask fails silently (0.69's rule)
    ->  nb_setval('$cpp_nesting', Ns0)
    ;   nb_setval('$cpp_nesting', Ns0), fail ).
%% A MEMBER CLASS OF AN INSTANCE IS DECLARED WITH IT AND DEFINED WHERE ITS DEFINITION IS ASKED ([temp.inst]/3; 1.6.214): `template <class T> struct Q { struct I { typename T::type x; }; int k; }; Q<int> q;' is clang++'s program, and so are a
%% false static assertion of I, a base that T does not make and an array of a negative size, a pointer to I, a function that takes or gives one and a body that nobody calls; the instance made each of its classes and was refused for one that nothing uses.
%% A class that the arguments make none is kept as its refusal, '$cpp_inst_fault'(Name, Error), which the first use that asks it complete says, as an instance's whose body was refused (1.6.172)
cpp_nested_try(C, N, G) :- cpp_nested_of_inst(C), !, atomic_list_concat([C, '.', N], Name),
    (   catch('$cpp_nest_bad'(Name), _, fail) -> true
    ;   findall(f(X, Y), '$cpp_assert_failed'(X, Y), Fs), ( nb_current('$cpp_nest_try', Tr) -> true ; Tr = no ), nb_setval('$cpp_nest_try', yes), ( catch(G, E, true) -> R = yes ; R = no ), nb_setval('$cpp_nest_try', Tr),
        (   var(E) -> R == yes
        ;   ( E = error(not_lowered(_), _) ; E = error(W, here(_, _)), memberchk(W, [static_assert_failed(_), static_assert_unfolded(_), static_assert_unfolded]) ) -> cpp_reset('$cpp_assert_failed'/2), forall(member(f(X1, Y1), Fs), assertz('$cpp_assert_failed'(X1, Y1))), nb_setval('$ir_fail_note', none),
            retractall('$cpp_cls'(Name, _)), retractall('$cpp_clsl'(Name, _)), retractall('$cpp_clsn'(Name, _, _, _)), retractall('$cpp_nested_out'(Name)), ccl_tab_del('$ccl_tags', Name), ccl_tables_changed, cpp_trace(nested_refused(Name)), ( '$cpp_cls'(C, _) -> ( cpp_nested_tmpl_of(C, TN), catch(cpp_inst_fault_place(TN, E, E1), _, fail) -> true ; E = error(W, here(_, L0)) -> cpp_rc_assert_of(L0, W, none, [], error(W1, _)), E1 = error(not_lowered(W1), where(file, line(L0))) ; E1 = E ), assertz('$cpp_nest_bad'(Name)), assertz('$cpp_inst_fault'(Name, E1)) ; true )   % (asked before its holder is registered it is asked again)
        ;   throw(E) ) ).
cpp_nested_try(_, _, G) :- call(G).
cpp_nested_of_inst(C) :- nb_getval('$cpp_in_lib', no), catch('$cpp_inst'(C, inst(N, _)), _, fail), !, cpp_lib_origin(N, no), \+ cpp_class_spec_own(C).
cpp_nested_of_inst(C) :- cpp_enclosing(C, E), E \== C, cpp_nested_of_inst(E).
%% ... a plain union's member of a type that the arguments make none, which its types' walk leaves as written: it was built
cpp_nested_union_types(C, Ms) :- ( member(member(T, _, _), Ms), \+ \+ ( ck_sub_term(S, T), compound(S), S = typedef(scoped(_, _)) ), cpp_nested_of_inst(C), cpp_type(T, _), fail ; true ).
cpp_nested_bounds(L, C, Ms) :- ( member(member(T, N, _), Ms), cpp_neg_bound_type(T), cpp_nested_of_inst(C) -> cpp_member_line(L, N, T, ML), throw(error(not_lowered(neg_array(N)), where(file, line(ML)))) ; true ).   % a member array of a negative size
cpp_nested_tmpl_of(C, N) :- ( '$cpp_inst'(C, inst(N0, _)) -> N = N0 ; cpp_enclosing(C, E), E \== C, cpp_nested_tmpl_of(E, N) ).
cpp_nested_named(Name) :- ( '$cpp_nested'(Name, _, C, N, _) -> cpp_nested_try(C, N, ( cpp_nested_ready(Name) -> true ; true )) ; true ).   % named, and no more
%% A NESTED UNION is a nested TYPE and no class of its own: it has no methods and no constructors, and its LAYOUT
%% must stay a union's. Its name resolves inside the enclosing class as a nested class's does (cpp_nested_names),
%% and the union itself is emitted once at file scope under the mangled name. libc++'s `basic_string' keeps its
%% short and its long representation in one -- `union __rep' -- and hands it to a template as an argument, where
%% the name did not resolve and the instance came out with no members at all.
%% A NESTED UNION THAT DECLARES A CONSTRUCTOR OR A METHOD is a CLASS whose members share storage -- libc++'s
%% `basic_string::__rep' has four constructors and is how a string is short or long -- so it goes the class's whole
%% road ('$cpp_union' spells its tag and its declaration a union's; ccl_is_union_tag is the one test). One with
%% only data members is a plain union: a type of the enclosing class and nothing more, emitted once.
cpp_nested_union_class(nested(base(_, [union(N, Ms)]))) :- ( N == anon -> ( cpp_union_class_members(Ms) -> true ; nb_getval('$cpp_in_lib', no), cpp_union_defines(Ms) ) ; cpp_union_class_decl(Ms) ).   % one with a default member initializer too (1.6.214), as at namespace scope: `struct E { union Un { int x = 7; char c; } un; };' left x with no value, WRONG WITH NO WORD
cpp_nested_class(L, C, N, NMs, M) :- M = nested(base(_, [union(_, _)])), \+ cpp_nested_union_class(M), !,
    atomic_list_concat([C, '.', N], Name),
    (   '$cpp_nested_out'(Name) -> true
    ;   assertz('$cpp_nested_out'(Name)), cpp_trace(nested_union(Name)), cpp_encloses(Name, C),
        cpp_isolated(cpp_in_class(C, ( cpp_member_types(NMs, NMs1), cpp_nested_union_types(C, NMs1), cpp_nested_bounds(L, C, NMs1), ccl_note_tag(Name, NMs1), cpp_note_late(Name, NMs1),   % in the tag table AT ONCE: a template argument names it before the unit's items are noted
                       cpp_item(declare(L, base([], [union(Name, NMs1)])), Items) ))),
        cpp_add_instance_items(Items) ).
cpp_nested_class(L, C, N, NMs, M) :- M = nested(base(_, [union(_, _)])), !, atomic_list_concat([C, '.', N], Name),
    (   cpp_class_l(Name, _) -> true
    ;   ( '$cpp_union'(Name) -> true ; assertz('$cpp_union'(Name)) ), cpp_encloses(Name, C), cpp_trace(nested_union_class(Name)),
        \+ \+ ( cpp_isolated(( cpp_register_class(L, Name, [], NMs), ( nb_getval('$cpp_in_lib', no), \+ cpp_enclosers_ready(C) -> assertz('$cpp_nested_later'(C, L, union, Name, [], NMs)), Items = [] ; cpp_item(declare(L, base([], [class(union, Name, [], NMs)])), Items) ) )),
                cpp_add_instance_items(Items) ) ).
cpp_nested_class(L, C, N, NMs, M) :-
    atomic_list_concat([C, '.', N], Name), cpp_trace(nested(Name)),
    (   cpp_class_l(Name, _) -> true
    ;   cpp_nested_bounds(L, C, NMs),
        ( M = nested(base(_, [class(K0, _, Bs0, _)])) -> K = K0, ( nb_getval('$cpp_in_lib', no) -> cpp_bases_in(C, Bs0, Bases) ; Bases = Bs0 ) ; K = struct, Bases = [] ),
        cpp_encloses(Name, C),
        ( '$cpp_lazy_c'(C) -> cpp_lazy_instance(yes, Name) ; '$cpp_lazy_p'(C) -> cpp_lazy_instance(prog, Name) ; true ),   % A NESTED CLASS OF A LAZY CLASS IS LAZY: its members come as they are used. Registered eagerly, basic_ostream's `sentry' walked its constructor, which calls flush(), whose body declares a sentry -- the class still mid-registration, so the ask failed and the local was initialized as a plain value
        \+ \+ ( cpp_isolated(( cpp_register_class(K, L, Name, Bases, NMs), ( nb_getval('$cpp_in_lib', no), \+ cpp_enclosers_ready(C) -> assertz('$cpp_nested_later'(C, L, K, Name, Bases, NMs)), Items = [] ; cpp_in_class(C, cpp_rc_nested_item(declare(L, base([], [class(K, Name, Bases, NMs)])), Items)) ) )),   % in its holder's words, a base's arguments too (1.6.214): `struct Holder { struct In : Eq<In> { ... } in; };' made an Eq<In> of no class; inside `\+ \+', as an instantiation is (0.68): `__tree_deleter''s registration left 148 MB behind
                cpp_add_instance_items(Items) ) ).
%% ... THE PROGRAM'S, ASKED BY A MEMBER OF ITS TYPE BEFORE ITS HOLDER IS REGISTERED, IS LAID OUT THEN AND ITS BODIES WALKED ONCE THE HOLDER IS
%% (1.6.214; [class.mem.general]/6: a nested class's member functions are in the holder's complete class too): `struct S { static int g; struct In
%% { int a() { return g; } } in; };' beside the file's `int g' read the file's, with no word, and beside a function `int g(int)' was refused
%% ... AND ONCE THE HOLDER'S FRIENDS ARE THERE: `struct P { int x; friend int norm(P p) { return p.x; } struct Less { bool operator()(P a, P b) const { return norm(a) < norm(b); } }; };'
%% was `use of undeclared identifier 'norm'' in every version, the nested class's bodies walked before the holder's friends were registered
cpp_enclosers_ready(C) :- cpp_class_l(C, _), \+ '$cpp_friends_pending'(C), ( cpp_enclosing(C, E), E \== C -> cpp_enclosers_ready(E) ; true ).
cpp_nested_walk_later :- forall(( '$cpp_nested_later'(C, L, K, Name, Bases, NMs), cpp_enclosers_ready(C), retract('$cpp_nested_later'(C, L, K, Name, Bases, NMs)) ),
    \+ \+ ( cpp_isolated(cpp_in_class(C, cpp_rc_nested_item(declare(L, base([], [class(K, Name, Bases, NMs)])), Items))), cpp_add_instance_items(Items) )).
%% which class holds a nested one: its typedefs are in scope inside, INCLUDING the ones it inherits, so the lookup
%% goes to the enclosing class itself (which walks its own bases) rather than a copy of its direct entries
cpp_encloses(Nested, C) :- ( '$cpp_encl'(Nested, _) -> true ; asserta('$cpp_encl'(Nested, C)) ).
%% A STATIC MEMBER WHOSE TYPE IS A TEMPLATE'S NAME HAS ITS ARGUMENTS FROM ITS INITIALIZER, as a declaration's object ([dcl.type.class.deduct]/1, [class.static.data]/4; 1.6.300): `static constexpr std::array a{3, 1, 2};' was no constant and then an array of no class, in every version
cpp_statics_guided(C, Ms0, Ms) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), member(M, Ms0), cpp_static_guided(Ms0, M, _), !, findall(M2, ( member(M1, Ms0), ( cpp_static_guided(Ms0, M1, M2) -> true ; M2 = M1 ) ), Ms).
cpp_statics_guided(_, Ms, Ms).
cpp_static_guided(Ms, member(base(Q, [typedef(TN0)]), N, B), member(base(Q, [typedef(tmpl(TN, Args))]), N, B)) :- atom(N), is_list(Q), memberchk(static, Q), memberchk(default_init(N, I), Ms), nonvar(I), cpp_ctad_name(TN0, TN), atom(TN), \+ cpp_class_l(TN, _), \+ ccl_typedef_of(TN, _), catch(cpp_class_template(TN, _, _), _, fail),
    cpp_init_args(I, As), ( As \== [] ; I == init([]) ), catch(cpp_ctad_init(TN, I, As, Args), error(not_lowered(_), _), fail), !.
cpp_register_class_(K, L, C, Bases0, Ms0) :-
    cpp_statics_guided(C, Ms0, Ms1), cpp_mark_va_twins(Ms1, Ms),   % a member with an ellipsis beside its plain twin is marked (1.6.38, below)
    forall(( member(method(_, Qs, _, N, _, _, _), Ms), memberchk(static, Qs), atom(N), \+ '$cpp_sfn_pre'(C, N) ), assertz('$cpp_sfn_pre'(C, N))),   % its static functions' names before its record: a member's type may call one (cpp_type_names_call/2, 0.201)
    cpp_primary_first(C, Bases0, Bases),
    ( Bases = [base(virtual(_), _)|_] -> ( '$cpp_vbase'(C) -> true ; assertz('$cpp_vbase'(C)) ) ; true ),
    (   Bases = [] -> Base = none
    ;   Bases = [base(_, B0)] -> cpp_base_name(B0, Base), cpp_path_holder(C, Bases, Base)
    ;   cpp_extra_bases(L, C, Bases, Base) ),

    ( nb_current('$cpp_reg_base', RB0) -> true ; RB0 = [] ), nb_setval('$cpp_reg_base', [C-Base|RB0]),
    ( cpp_split_members(Ms, Data00, Statics, Defaults) -> true ; cpp_refuse(L, members_not_split(C)) ),
    ( cpp_member_types_now(C, Data00, Data0a, Later) -> true ; cpp_refuse(L, member_types(C)) ),   % each member's type resolved under the class's own typedefs (`pointer __begin_;'), but one that names a call (below) (the base in scope till then, 1.6.214: `struct D : B { T<bk> t; };' over a constant of B)
    ( '$cpp_vbase'(C), \+ '$cpp_vprim'(C, _) -> cpp_slots(none, Base, Ms, C, Slots) ; cpp_slots(Base, none, Ms, C, Slots) ),   % over a VIRTUAL base the table is the class's own: the shared base keeps its own pointer inside its sub-object, and an override of its functions is a slot of the class's own table (0.177) -- but a NEARLY EMPTY one is the primary, its slots the table's first (0.174)
    nb_setval('$cpp_reg_base', RB0),   % ... and each slot's signature read with the base in scope (1.6.264; [class.virtual]/2): `struct hb : B<char> { virtual int w(ct c); }; struct hc : hb { int w(ct c); };' over B's `typedef T ct;' was two functions, and hb's was called for hc's, WITH NO WORD
    (   ( Slots \== [], ( '$cpp_vbase'(C) ; \+ cpp_has_table(Base) ) ; '$cpp_vbase'(C) ; '$cpp_lvb'(C, _, _), \+ cpp_has_table(Base) )      % the class introduces the table: its pointer is a member of its own -- and a class over a VIRTUAL base always has one (0.160): its table carries the base's offset
    ->  cpp_vt_tag(C, VT), VPtr = [member(ptr([], base([], [struct(VT, none)])), '$vptr', none)]
    ;   VPtr = [] ),
    append(VPtr, Data0a, DataA), cpp_class_put(C, cls(Base, DataA, Ms, Statics, Defaults, Slots)),
    (   Later == no -> Data = DataA
    ;   cpp_statics_early(Statics, C), cpp_members_early(Ms, C), cpp_declare_statics(Statics, C),   % the class's functions and statics declared first, as a typedef resolved after the registration finds them
        ( cpp_member_types(Data0a, Data0) -> true ; cpp_refuse(L, member_types(C)) ), cpp_keep_unfolded(Data0a, Data0, Data0k), append(VPtr, Data0k, Data),
        retractall('$cpp_cls'(C, _)), retractall('$cpp_clsl'(C, _)), retractall('$cpp_sfn'(C, _)), retractall('$cpp_decl'(C, _, _, _)), cpp_class_put(C, cls(Base, Data, Ms, Statics, Defaults, Slots)) ),   % the record REPLACED
    cpp_note_late(C, Data),   % a member's bound that waits for the functions (1.6.214)
    cpp_note_claims(C),   % the virtual bases a base sub-object takes as its primary (0.174)
    ( '$cpp_vbase'(C), \+ '$cpp_vprim'(C, _), Base \== none, cpp_has_table(Base), \+ cpp_empty_class(Base), \+ '$cpp_poly_extra'(C, Base, '$base') -> assertz('$cpp_poly_extra'(C, Base, '$base')) ; true ),   % ... one with a table and no virtual function too, a table of virtual bases' offsets (0.235): it kept its own, whose offsets are its complete object's
    cpp_inherit_poly_extras(C, Base),   % A POLYMORPHIC VIRTUAL BASE is a sub-object with a table of its own (0.110): this class's SECONDARY table goes in it, the base's slots with this class's overriders behind thunks, the offset to the complete object and this class's type_info -- it had kept the base's own table, so `pa->f()' through the base called the base's f and typeid named the base
    cpp_note_nontrivial(C, Base, Data, Ms, Slots),
    ( cpp_layout_pod(K, C, Bases, Ms, Data, Defaults, Slots) -> true ; '$cpp_nonpod'(C) -> true ; assertz('$cpp_nonpod'(C)) ),
    cpp_base_layout(C, Base, Data, Data1), cpp_align_tag(C, Ms, Data1, Data20), cpp_pod_mark(C, Data20, Data2),
    cpp_empty_vbases_laid(L, C, Data2),   % an empty virtual base this model cannot move refused by name (0.235)
    ( '$cpp_union'(C) -> Tagged = [union_tag|Data2] ; Tagged = Data2 ), ccl_note_tag(C, Tagged),
    ( cpp_nv_form(C, Data2, NVData) -> cpp_nv_tag(C, NV), ccl_note_tag(NV, NVData) ; true ),   % the struct (or UNION) it becomes, in the table at once: its members have types while its methods are walked
    cpp_names_only(C, Ms, Statics, MsN, SsN), ( MsN == Ms, SsN == Statics -> true ; retractall('$cpp_cls'(C, _)), retractall('$cpp_clsl'(C, _)), retractall('$cpp_sfn'(C, _)), retractall('$cpp_decl'(C, _, _, _)), cpp_class_put(C, cls(Base, Data, MsN, SsN, Defaults, Slots)) ),
    cpp_in_class(C, ( cpp_statics_early(SsN, C), cpp_with_sigdecl(C, cpp_declare_members(MsN, C)), cpp_declare_statics(SsN, C) )).   % its signatures name instances of its own template as names only (cpp_sig_waits, 0.136)
%% A MEMBER FUNCTION THAT IS DECLARED ONLY AND A STATIC DATA MEMBER ASK NONE OF THEIR TYPES COMPLETE (1.6.246; [temp.inst]/2, [dcl.fct]/12), as a free prototype
%% (cpp_named_vars/3): `struct S { Q<int> m(Q<char>); static Q<int> s; };' over a template whose body is refused at those arguments was refused, where clang++ builds
cpp_names_only(C, Ms0, Ss0, Ms, Ss) :- nb_getval('$cpp_in_lib', no), \+ cpp_lib_class(C), \+ '$cpp_inst'(C, _), !, cpp_in_class(C, ( cpp_named_members(Ms0, Ms), cpp_named_statics(Ss0, Ss) )).
cpp_names_only(_, Ms, Ss, Ms, Ss).
cpp_named_members([], []).
cpp_named_members([M0|Ms0], [M|Ms]) :- ( M0 = method(L, Qs, R0, N, Ps0, V, none), catch(cpp_named_part(fn(R0, Ps0, V), fn(R, Ps, V)), error(not_lowered(_), _), fail) -> M = method(L, Qs, R, N, Ps, V, none) ; M = M0 ), cpp_named_members(Ms0, Ms).
cpp_named_statics([], []).
cpp_named_statics([N-T0|Ss0], [N-T|Ss]) :- ( nonvar(T0), catch(cpp_named_part(T0, T), error(not_lowered(_), _), fail) -> true ; T = T0 ), cpp_named_statics(Ss0, Ss).
%% A MEMBER WITH AN ELLIPSIS BESIDE ONE OF THE SAME PARAMETERS AND QUALIFIERS WITHOUT IT IS AN OVERLOAD OF ITS OWN (1.6.38;
%% [dcl.fct]/4, [over.load]), as a free function's is (cpp_fn_name_va/5): `int m(int)' and `int m(int, ...)' were both
%% `T.m.int', LLVM's `invalid redefinition of function'. The one with the ellipsis is marked `ellipsis_twin' among its
%% qualifiers in the class's record, which every road that names a member reads, and its name ends `.z', the Itanium ABI's
%% code of an ellipsis (cpp_mangle_q/5); a member template is not marked
cpp_mark_va_twins(Ms0, Ms) :- findall(M-K-Q, ( member(method(_, Qs, _, M, Ps, V, _), Ms0), V \== true, cpp_params_key(Ps, K), cpp_va_quals_key(Qs, Q) ), Plain),
    ( Plain == [] -> Ms = Ms0 ; cpp_mark_va_list(Ms0, Plain, Ms) ).
cpp_mark_va_list([], _, []).
cpp_mark_va_list([M0|Ms0], Plain, [M|Ms]) :- cpp_mark_va_one(M0, Plain, M), cpp_mark_va_list(Ms0, Plain, Ms).
cpp_mark_va_one(method(L, Qs, R, M, Ps, true, B), Plain, method(L, [ellipsis_twin|Qs], R, M, Ps, true, B)) :- \+ memberchk(ellipsis_twin, Qs),
    cpp_params_key(Ps, K), cpp_va_quals_key(Qs, Q), memberchk(M-K-Q, Plain), !.
cpp_mark_va_one(X, _, X).
cpp_va_quals_key(Qs, k(S, C, R)) :- ( memberchk(static, Qs) -> S = s ; S = n ), ( memberchk(const, Qs) -> C = c ; C = n ), ( memberchk(refq(Q), Qs) -> R = Q ; R = none ).
%% an out-of-class definition with the ellipsis takes its declaration's mark (cpp_item/2's member definition)
cpp_member_va_quals(C, M, Ps, V, Qs0, [ellipsis_twin|Qs0]) :- V == true, catch(cpp_class(C, cls(_, _, Ms, _, _, _)), _, fail), cpp_params_key(Ps, K),
    member(method(_, MQs, _, M, MPs, true, _), Ms), memberchk(ellipsis_twin, MQs), cpp_params_key(MPs, K), !.
cpp_member_va_quals(_, _, _, _, Qs, Qs).
