%% ccl_cpp_lookup.pl -- the functions that a name finds ([basic.lookup.unqual], [namespace.qual], [namespace.udir], [namespace.udecl], [namespace.memdef]/3): a name that functions of two of
%% the program's namespaces have, a class's hidden friends among them. The namespaces flatten, and the walk that keys a name by its namespace (ccl_cpp_namespace.pl) goes from a declaration to its
%% uses; here each use of such a name, a call's callee or a value, is looked up from its own place, scope by scope, before that walk, and written '$lk'(I), I the number of its row, which the walk
%% passes by. What a row finds is settled at the unit's end: one namespace's functions, by its key or its path; those of several, or some of a namespace's alone, a set (cpp_uj_name/3); none, a set
%% that the arguments' namespaces may fill. A part of the C++ desugaring that ccl_cpp.pl loads (1.6.299).
%% A namespace is its whole path, an inline one's segment `inline(N)' and an unnamed one's its unit's name, and a function's declaration its path and its line, D-L; the tables hold what the walk of
%% the unit has passed so far: '$lk_nm'(Name) a name that is asked, '$lk_ns'(Path), '$lk_fn'(Name, Path, Line), '$lk_ob'(Name, Path) another entity, '$lk_cl'(Name, Path) a class or an enumeration, '$lk_use'(Name, Path, Declarations) a
%% using-declaration, '$lk_dir'(Path, Nominated), '$lk_al'(Path, Alias, Path), '$lk_r'(I, Row)
cpp_lk_reset :- forall(member(T, ['$lk_ns'/1, '$lk_fn'/3, '$lk_ob'/2, '$lk_cl'/2, '$lk_use'/3, '$lk_dir'/2, '$lk_al'/3, '$lk_r'/2, '$lk_ar'/5, '$lk_sg'/5, '$lk_tag'/2, '$lk_nl'/2]), cpp_reset(T)), assertz('$lk_ns'([])).
cpp_lk_units(Units, Flat, Qs, Units1) :- forall(member(T, ['$lk_nm'/1, '$lk_hd'/1, '$lk_v'/2, '$cpp_lk_late'/4, '$cpp_lk_dep'/1, '$cpp_lk_sug'/2, '$cpp_lk_brings'/3, '$cpp_lk_unbrought'/3, '$cpp_lk_nons'/2]), cpp_reset(T)), ( catch(cpp_lk_names(Flat, Qs, Ns), _, fail) -> true ; Ns = [] ), forall(member(N, Ns), assertz('$lk_nm'(N))), ( Ns == [] -> true ; cpp_lk_heads(Flat) ),
    ( Ns == [], \+ ( member(in(Pu, using(_, namespace(Qu))), Flat), Pu \== c, atom(Qu), \+ cpp_lk_lib_space(Qu) ) -> Units1 = Units ; ( nb_current('$cpp_trace', yes) -> cpp_trace(lookup(Ns)) ; true ), nb_setval('$lk_qs', Qs), nb_setval('$lk_n', 0), cpp_lk_each(Units, Units1) ).
cpp_lk_each([], []).
cpp_lk_each([U|Us], [V|Vs]) :- ( U = unit(Is) -> cpp_lk_reset, cpp_lk_items(Is, [], Js), findall(I-R, '$lk_r'(I, R), IRs), cpp_lk_closes(IRs), cpp_lk_brought, V = unit(Js) ; V = U ), cpp_lk_each(Us, Vs).
%% ... the functions that a namespace's using-declarations bring, which its classes' arguments find there too ([basic.lookup.argdep]/4)
cpp_lk_brought :- forall(( '$lk_use'(N, P, Ds), cpp_lk_paths(Ds, Ps), cpp_ns_named_path(P, NP), member(D, Ps), cpp_lk_key(N, D, K), \+ '$cpp_lk_brings'(N, NP, K) ), assertz('$cpp_lk_brings'(N, NP, K))).
%% ... a set's correction names a row of its own, which stands before it
cpp_lk_closes([]).
cpp_lk_closes([I-R|IRs]) :- cpp_lk_close(R, I, X), assertz('$lk_v'(I, X)), cpp_lk_closes(IRs).
%% THE NAMES ASKED: those of the functions and of the friends that a namespace has, but for one that a library header declares too. A name of the file's scope alone is the walk's
cpp_lk_names(Flat, Qs, Ns) :- findall(N-P, ( member(in(P0, I), Flat), P0 \== c, ( cpp_lk_fn_name(I, N) ; cpp_lk_friend_name(I, N) ), cpp_ns_named_path(P0, P) ), Fs0), sort(Fs0, Fs),
    findall(N, ( member(N-P, Fs), P \== [] ), Ns0), sort(Ns0, Ns1), findall(N, ( member(N, Ns1), cpp_lk_own_name(N), ( member(N-P1, Fs), member(N-P2, Fs), P2 \== P1 -> memberchk(q(_, N, _), Qs) ; true ) ), Ns).
%% ... the names that namespaces alone have, '$lk_hd'(Name), of which a path's first is told where its place does not find it
cpp_lk_heads(Flat) :- findall(S, ( member(in(P, _), Flat), P \== c, member(X, P), ( X = inline(S) -> true ; S = X ), atom(S), \+ cpp_anon_seg(S) ), Ss0), sort(Ss0, Ss), forall(member(S, Ss), assertz('$lk_hd'(S))),
    forall(( member(in(P, I), Flat), P \== c, cpp_lk_head_other(I, S), '$lk_hd'(S) ), retract('$lk_hd'(S))).
cpp_lk_head_other(I, S) :- ( cpp_lk_ob_name(I, S) ; cpp_lk_class_name(I, S) ; I = using(_, U), ( U = namespace_alias(S, _) ; U = name(scoped(_, S)) ) ; ck_sub_term(T, I), compound(T), ( T = tparam(_, S, _) ; T = class(_, S, _, _) ; T = using(_, namespace_alias(S, _)) ; T = typedef(_, Vs), is_list(Vs), member(var(S, _, _), Vs) ; T = using(_, alias(S, _)) ) ), atom(S).
cpp_lk_own_name(N) :- \+ catch('$cpp_ns_libkeyed'(N), _, fail), \+ cpp_lib_declares(N), \+ cpp_lk_inst_fn(N).
%% ... a function of a type macro's instance, `vector_int_push', is found from every place, wherever its first use put it (1.6.300)
cpp_lk_inst_fn(N) :- nb_current('$ccl_instances', Is), is_list(Is), member(inst(_, _, T, _), Is), catch(ccl_inst_type_name(T, TN), _, fail), atom(TN), atom_concat(TN, '_', P), sub_atom(N, 0, _, _, P), !.
cpp_lk_fn_name(I, N) :- cpp_lk_fn_name(I, N, _).
cpp_lk_fn_name(function(L, _, _, N, _, _, _), N, L) :- atom(N), N \== main.
cpp_lk_fn_name(declaration(L, _, _, Vs), N, L) :- is_list(Vs), member(var(N, fn(_, _, _), _), Vs), atom(N).
cpp_lk_fn_name(template(_, _, I), N, L) :- cpp_lk_fn_name(I, N, L).
%% ... the functions that an item's classes declare as friends, members of the class's namespace
cpp_lk_friend_name(template(_, _, I), N) :- !, cpp_lk_friend_name(I, N).
cpp_lk_friend_name(I, N) :- ( I = declare(_, base(_, [S])) ; I = declaration(_, _, base(_, [S]), _) ; I = typedef(_, [var(_, base(_, [S]), _)|_]) ), nonvar(S), cpp_lk_class_friend(S, N).
cpp_lk_class_friend(S, N) :- ( S = class(_, _, _, Ms) ; S = struct(_, Ms) ), is_list(Ms), member(M, Ms), nonvar(M), cpp_lk_member_friend(M, N).
cpp_lk_member_friend(friend(_, Fs), N) :- !, is_list(Fs), member(F0, Fs), nonvar(F0), ( F0 = template(_, _, F) -> true ; F = F0 ), nonvar(F), F = method(_, _, _, N, _, _, _), atom(N).
cpp_lk_member_friend(template(_, _, M), N) :- !, nonvar(M), cpp_lk_member_friend(M, N).
cpp_lk_member_friend(class(K, C, Bs, Ms), N) :- !, cpp_lk_class_friend(class(K, C, Bs, Ms), N).
cpp_lk_member_friend(member(base(_, [S]), _, _), N) :- nonvar(S), S = class(_, _, _, _), !, cpp_lk_class_friend(S, N).
%% ... A FRIEND'S NAME IS ONE OF ITS CLASS'S NAMESPACE where another namespace has the name: its pair beside those of the namespaces' items (cpp_ns_resolve/2)
cpp_lk_friend_pairs(Flat, Ps0, Ps) :- findall(N-NP, ( member(in(P, I), Flat), P \== c, cpp_lk_friend_name(I, N), cpp_ns_named_path(P, NP) ), Fr9), sort(Fr9, Fr8), findall(N-NP, ( member(N-NP, Fr8), \+ cpp_lib_declares(N) ), Fr0), Fr = Fr0,   % (a name that a library header declares keeps the older roads, `swap')
    cpp_reset('$cpp_lk_fr'/2), forall(( member(N-NP, Fr), NP \== [] ), assertz('$cpp_lk_fr'(N, NP))),   % (a name that only a friend has keeps its bare name, cpp_ics_arg_key/4)
    ( Fr == [] -> Ps = Ps0 ; cpp_reset('$lk_nm'/1), forall(( member(N, Fr0), N = M-_, \+ '$lk_nm'(M) ), assertz('$lk_nm'(M))), findall(N-NP, ( member(N-NP, Ps0), '$lk_nm'(N) ), Fs), cpp_reset('$lk_nm'/1),
      findall(N-NP, ( member(N-NP, Fr), \+ memberchk(N-NP, Fs), once(( ( member(N-NP2, Fs) ; member(N-NP2, Fr) ), NP2 \== NP )) ), New), append(Ps0, New, Ps) ).
%% THE ITEMS OF A SCOPE, in their order
cpp_lk_items([], _, []).
cpp_lk_items([I|Is], P, [J|Js]) :- cpp_lk_item(I, P, J), cpp_lk_items(Is, P, Js).
%% (... a class's member defined out of it, `int n::s = 3;' after `struct n' of a namespace n, stands as a namespace's block of the class's name, and is none, 1.6.300)
cpp_lk_item(namespace(L, N, Is), P, namespace(L, N, Js)) :- is_list(Is), !, cpp_ns_path(P, N, P1), ( '$lk_ns'(P1) -> true ; atom(N), '$lk_tag'(N, P) -> true ; assertz('$lk_ns'(P1)), assertz('$lk_nl'(P1, L)) ), cpp_lk_items(Is, P1, Js).
cpp_lk_item(include(L, S, file(F, raw, unit(Is))), P, include(L, S, file(F, raw, unit(Js)))) :- is_list(Is), !, cpp_lk_items(Is, P, Js).
cpp_lk_item(extern_c(L, Is), P, extern_c(L, Js)) :- is_list(Is), !, cpp_lk_items(Is, P, Js).
cpp_lk_item(using(L, alias(N, T)), P, _) :- atom(N), cpp_lk_note_tag(using(L, alias(N, T)), P), fail.
cpp_lk_item(using(L, U), P, using(L, U)) :- !, ( cpp_lk_using(U, e(P, [], [], no), R) -> cpp_lk_note_using(R, P) ; U = namespace(Q), cpp_lk_no_space(Q, P) -> assertz('$cpp_lk_nons'(L, Q)) ; true ).
cpp_lk_item(I, P, I) :- \+ '$lk_nm'(_), !, cpp_lk_note_tag(I, P).
cpp_lk_item(I, P, J) :- cpp_lk_note_tag(I, P), cpp_lk_note(I, P), ( cpp_lk_hits(I) -> cpp_lk_term(I, e(P, [], [], no), J) ; J = I ).
%% ... a class, an enumeration or a typedef that has a namespace's name hides it from its place on, in its scope ([basic.lookup.qual]/1): `p8::f()' after `struct p8 { static int f(); };' is the class's (cpp_lk_path/3)
cpp_lk_note_tag(I, P) :- ( cpp_lk_type_name(I, N), catch('$cpp_ns_names'(Ns), _, fail), memberchk(N, Ns), \+ '$lk_tag'(N, P) -> assertz('$lk_tag'(N, P)) ; true ).
cpp_lk_type_name(template(_, _, I), N) :- !, cpp_lk_type_name(I, N).
cpp_lk_type_name(declaration(_, _, B, _), N) :- cpp_lk_tag_name(B, N).
cpp_lk_type_name(declare(_, B), N) :- cpp_lk_tag_name(B, N).
cpp_lk_type_name(typedef(_, Vs), N) :- is_list(Vs), member(var(N, _, _), Vs), atom(N).
cpp_lk_type_name(using(_, alias(N, _)), N) :- atom(N).
%% ... a using-directive whose namespace is declared further down, or nowhere that its place sees ([namespace.udir]/1): `expected namespace name' (cpp_item_fault/4)
cpp_lk_no_space(Q, P) :- cpp_using_ns_segs(Q, Segs), Segs \== [], \+ ( member(S, Segs), ( \+ atom(S) ; S \== global, cpp_lk_lib_space(S) ) ), \+ cpp_foreign_header, \+ cpp_lk_path(Segs, e(P, [], [], no), _).
%% ... an item that has no use of such a name is as it was
cpp_lk_hits(T) :- compound(T), ( T = id(A) -> atom(A), cpp_lk_written(A, N), '$lk_nm'(N) ; T = scoped(_, A), atom(A), '$lk_nm'(A) -> true ; T = friend(_, Fs), is_list(Fs), member(F0, Fs), nonvar(F0), ( F0 = template(_, _, F) -> true ; F = F0 ), F = method(_, _, _, N, _, _, _), atom(N), '$lk_nm'(N) -> true
    ; T = [X|Xs] -> ( cpp_lk_hits(X) ; cpp_lk_hits(Xs) ) ; T =.. [_|As], cpp_lk_hits(As) ), !.
%% ... a name that the read had not met yet is marked there
cpp_lk_written(N0, N) :- ( sub_atom(N0, B, _, 0, '-@late') -> sub_atom(N0, 0, B, _, N) ; N = N0 ).
%% what an item declares of the names
cpp_lk_note(I, P) :- forall(( cpp_lk_fn_name(I, N, L), '$lk_nm'(N) ), ( cpp_lk_at(I, N, P, L, A), ( '$lk_fn'(N, P, A) -> true ; assertz('$lk_fn'(N, P, A)) ) )), forall(( cpp_lk_arity(I, N, L, Mn, Mx), '$lk_nm'(N) ), ( cpp_lk_at(I, N, P, L, A), assertz('$lk_ar'(N, P, A, Mn, Mx)) )), forall(( cpp_lk_ob_name(I, N), '$lk_nm'(N), \+ '$lk_ob'(N, P) ), assertz('$lk_ob'(N, P))),
    forall(( cpp_lk_class_name(I, N), '$lk_nm'(N), \+ '$lk_cl'(N, P) ), assertz('$lk_cl'(N, P))).
%% ... WHICH OF A LINE'S FUNCTIONS OF THE NAME IT IS, since a line, a macro's use, may hold several: the place is the line for the first plain function, a thousandth more for each other one, and a half more for the templates; a header's
%% line of the same number counts as the same line. The call asks the same of its candidates (cpp_ics_fn_place/4, cpp_ics_tmpl_place/4)
cpp_lk_at(I, N, P, L, A) :- cpp_lk_sig(I, N, S), ( S = t(_, _) -> Kd = tmpl ; Kd = plain ), findall(S1-A1, ( '$lk_sg'(N, P, L, Kd-S1, A1) ), Es), ( member(S2-A2, Es), S2 =@= S -> A = A2 ; length(Es, J), cpp_lk_place(Kd, L, J, A), assertz('$lk_sg'(N, P, L, Kd-S, A)) ).
cpp_lk_place(plain, L, 0, L) :- !.
cpp_lk_place(plain, L, J, A) :- A is L + J / 1000.0.
cpp_lk_place(tmpl, L, J, A) :- A is L + 0.5 + J / 1000.0.
cpp_lk_line(A, L) :- ( integer(A) -> L = A ; L is truncate(A) ).
cpp_lk_sig(template(_, TPs, I), N, t(TPs, S)) :- !, cpp_lk_sig(I, N, S).
cpp_lk_sig(function(_, _, _, N, Ps, V, _), N, s(Ts, V)) :- !, cpp_lk_sig_types(Ps, Ts).
cpp_lk_sig(declaration(_, _, _, Vs), N, s(Ts, V)) :- is_list(Vs), member(var(N, fn(_, Ps, V), _), Vs), !, cpp_lk_sig_types(Ps, Ts).
cpp_lk_sig(_, _, none).
cpp_lk_sig_types(Ps, Ts) :- ( is_list(Ps) -> findall(T, ( member(P, Ps), cpp_param_type_of(P, T) ), Ts) ; Ts = Ps ).
cpp_lk_arity(template(_, _, I), N, L, Mn, Mx) :- cpp_lk_arity(I, N, L, Mn, Mx).
cpp_lk_arity(function(L, _, _, N, Ps, _, _), N, L, Mn, Mx) :- atom(N), cpp_lk_count(Ps, Mn, Mx).
cpp_lk_arity(declaration(L, _, _, Vs), N, L, Mn, Mx) :- is_list(Vs), member(var(N, fn(_, Ps, _), _), Vs), atom(N), cpp_lk_count(Ps, Mn, Mx).
cpp_lk_count(Ps, Mn, Mx) :- is_list(Ps), length(Ps, Mx), findall(x, ( member(param(T, _), Ps), T \= pack(_) ), Xs), length(Xs, Mn).
cpp_lk_ob_name(template(_, _, I), N) :- !, cpp_lk_ob_name(I, N).
cpp_lk_ob_name(declaration(_, _, _, Vs), N) :- is_list(Vs), member(var(N, T, _), Vs), T \= fn(_, _, _), atom(N).
cpp_lk_ob_name(typedef(_, Vs), N) :- is_list(Vs), member(var(N, _, _), Vs), atom(N).
cpp_lk_class_name(template(_, _, I), N) :- !, cpp_lk_class_name(I, N).
cpp_lk_class_name(declaration(_, _, B, _), N) :- cpp_lk_tag_name(B, N).
cpp_lk_class_name(declare(_, B), N) :- cpp_lk_tag_name(B, N).
cpp_lk_tag_name(base(_, [S]), N) :- compound(S), ( S = class(_, N, _, _) -> true ; arg(1, S, N) ), atom(N).
%% A USING-DECLARATION'S, A USING-DIRECTIVE'S OR AN ALIAS'S MEANING AT ITS PLACE
cpp_lk_using(namespace(Q), E, dir(T)) :- cpp_using_ns_segs(Q, Segs), cpp_lk_path(Segs, E, T).
cpp_lk_using(name(scoped(Q, N)), E, use(N, Ds)) :- atom(N), '$lk_nm'(N), is_list(Q), cpp_lk_path(Q, E, T), cpp_lk_qual(N, T, fns(Ds)).
cpp_lk_using(namespace_alias(A, Q), E, al(A, T)) :- cpp_using_ns_segs(Q, Segs), cpp_lk_path(Segs, E, T).
cpp_lk_note_using(dir(T), P) :- ( '$lk_dir'(P, T) -> true ; assertz('$lk_dir'(P, T)) ).
cpp_lk_note_using(use(N, Ds), P) :- assertz('$lk_use'(N, P, Ds)).
cpp_lk_note_using(al(A, T), P) :- assertz('$lk_al'(P, A, T)).
%% THE NAMESPACE THAT A PATH NAMES: its first segment from the place outwards, the others in what stands before them; a block's aliases first
cpp_lk_path(Q, _, _) :- member(S, Q), atom(S), S \== global, cpp_lk_lib_space(S), !, fail.   % (the library has names there too)
cpp_lk_path([global|Segs], _, T) :- !, cpp_lk_down(Segs, [], T).
cpp_lk_path([S|Segs], e(P, Hs, Bs, _), T) :- atom(S), \+ memberchk('$ns'(S), Hs), (   % (a class's own class, or a function's, hides the namespace, [basic.lookup.unqual]/8; 1.6.300: `n::f()' in an X with a class n of its own called the namespace's f, with no word)
    member(b(_, _, As), Bs), member(al(S, T0), As) -> true ; cpp_lk_scopes(P, Ss), cpp_lk_head(Ss, S, P, Bs, T0) ), cpp_lk_down(Segs, T0, T).
cpp_lk_head([Sc|Ss], S, P, Bs, T0) :- cpp_lk_sees(Sc, P, Bs, Ts), ( member(T1, Ts), cpp_lk_child(T1, S, T2) -> T0 = T2 ; member(T1, Ts), '$lk_tag'(S, T1) -> fail ; cpp_lk_head(Ss, S, P, Bs, T0) ).
cpp_lk_lib_space(S) :- cpp_library_namespace(S), ( S == std -> true ; \+ ( '$lk_ns'(P), last(P, X), ( X == S ; X = inline(S) ) ) ).
cpp_lk_down([], T, T).
cpp_lk_down([S|Segs], T0, T) :- atom(S), cpp_lk_nests(T0, [], S, T1), !, cpp_lk_down(Segs, T1, T).
cpp_lk_nests(T0, _, S, T1) :- cpp_lk_child(T0, S, T1), !.
cpp_lk_nests(T0, Seen, S, T1) :- cpp_lk_in(T0, D), '$lk_dir'(D, T2), \+ memberchk(T2, Seen), cpp_lk_nests(T2, [T2|Seen], S, T1), !.
cpp_lk_child(T, S, C) :- cpp_lk_in(T, D), ( '$lk_al'(D, S, C) ; member(X, [S, inline(S)]), append(D, [X], C), '$lk_ns'(C) ).
%% ... the namespace and the inline ones in it, whose names are its own ([namespace.def.general]/5)
cpp_lk_in(T, T).
cpp_lk_in(T, D) :- '$lk_ns'(D), D \== T, append(T, Is, D), \+ ( member(I, Is), I \= inline(_) ).
%% ... the scopes around a place, the innermost first
cpp_lk_scopes(P, Ss) :- findall(S, append(S, _, P), Ss0), reverse(Ss0, Ss).
%% ... the namespaces whose names appear in a scope: itself, and those that a using-directive around the place nominates, as if in the nearest namespace that holds both ([namespace.udir]/2, /4)
cpp_lk_sees(Sc, P, Bs, [Sc|Ts]) :- findall(T, ( cpp_lk_directive(P, Bs, X, T), cpp_lk_common(X, T, C), cpp_lk_anchor(C, P, Sc) ), Ts0), sort(Ts0, Ts1), findall(T, ( member(T, Ts1), T \== Sc ), Ts).
cpp_lk_directive(P, Bs, X, T) :- findall(X0-T0, ( member(b(_, Ds, _), Bs), member(T0, Ds), X0 = P ; append(X1, _, P), cpp_lk_in(X1, X0), '$lk_dir'(X0, T0) ), XTs0), sort(XTs0, XTs), cpp_lk_closure(XTs, [], Cs), member(X-T, Cs).
cpp_lk_closure([], Cs, Cs).
cpp_lk_closure([X-T|XTs], Cs0, Cs) :- ( memberchk(X-T, Cs0) -> cpp_lk_closure(XTs, Cs0, Cs) ; findall(X-U, ( cpp_lk_in(T, D), '$lk_dir'(D, U) ), Us), append(XTs, Us, XTs1), cpp_lk_closure(XTs1, [X-T|Cs0], Cs) ).
cpp_lk_common([X|Xs], [Y|Ys], [X|Cs]) :- X == Y, !, cpp_lk_common(Xs, Ys, Cs).
cpp_lk_common(_, _, []).
cpp_lk_anchor(C, P, Sc) :- ( append(C, _, P) -> Sc = C ; cpp_lk_common(C, P, Sc) ).
%% WHAT A SCOPE DECLARES OF A NAME: its functions so far, those that its using-declarations brought, and whether something else has the name
cpp_lk_direct(N, T, Ds, Ob) :- findall(D-L, ( cpp_lk_in(T, D), '$lk_fn'(N, D, L) ; cpp_lk_in(T, D0), '$lk_use'(N, D0, Ds1), member(D-L, Ds1) ), Ds0), sort(Ds0, Ds), ( cpp_lk_in(T, D2), '$lk_ob'(N, D2) -> Ob = yes ; Ds == [], cpp_lk_in(T, D2), '$lk_cl'(N, D2) -> Ob = yes ; Ob = no ).   % (a class or an enumeration is hidden by the functions of its name in its scope, [basic.scope.hiding]/2: `using a::Q; Q(3)' was `use of undeclared identifier' in 1.6.299)
%% ... of several namespaces together: fns(Declarations), object where something else has the name, alone or beside them, or none
cpp_lk_found(N, Ts, R) :- findall(d(Ds, Ob), ( member(T, Ts), cpp_lk_direct(N, T, Ds, Ob) ), Xs), ( memberchk(d(_, yes), Xs) -> R = object ; findall(D, ( member(d(Ds1, _), Xs), member(D, Ds1) ), Ds0), sort(Ds0, Ds2), ( Ds2 == [] -> R = none ; R = fns(Ds2) ) ).
%% THE QUALIFIED LOOKUP ([namespace.qual]/2): the namespace's own, else of each namespace that its using-directives nominate what that one's lookup finds, each asked once
cpp_lk_qual(N, T, R) :- cpp_lk_found(N, [T], R0), ( R0 \== none -> R = R0 ; cpp_lk_nominated(T, [T], Us), cpp_lk_quals(Us, [T|Us], N, [], R) ).
cpp_lk_quals([], _, _, Rs, R) :- ( Rs == [] -> R = none ; memberchk(object, Rs) -> R = object ; findall(D, ( member(fns(Ds), Rs), member(D, Ds) ), Ds0), sort(Ds0, Ds1), R = fns(Ds1) ).
cpp_lk_quals([T|Ts], Seen, N, Rs, R) :- cpp_lk_found(N, [T], R0), ( R0 \== none -> cpp_lk_quals(Ts, Seen, N, [R0|Rs], R) ; cpp_lk_nominated(T, Seen, Us), append(Ts, Us, Ts1), append(Us, Seen, Seen1), cpp_lk_quals(Ts1, Seen1, N, Rs, R) ).
cpp_lk_nominated(T, Seen, Us) :- findall(U, ( cpp_lk_in(T, D), '$lk_dir'(D, U), \+ memberchk(U, Seen) ), Us0), sort(Us0, Us).
%% THE UNQUALIFIED LOOKUP ([basic.lookup.unqual]/1): the blocks' using-declarations, the innermost first, then the namespaces outwards; the first scope that has the name ends it
cpp_lk_unq(N, e(P, _, Bs, _), R) :- ( member(b(Us, _, _), Bs), memberchk(N-Ds, Us) -> R = fns(Ds) ; cpp_lk_scopes(P, Ss), cpp_lk_out(Ss, N, P, Bs, R) ).
cpp_lk_out([], _, _, _, none).
cpp_lk_out([S|Ss], N, P, Bs, R) :- cpp_lk_sees(S, P, Bs, Ts), cpp_lk_found(N, Ts, R0), ( R0 \== none -> R = R0 ; cpp_lk_out(Ss, N, P, Bs, R) ).
%% THE WALK OF AN ITEM: E is e(Path, Hidden, Blocks, InTemplate), a block b(Uses, Directives, Aliases); Hidden the names that a function, a class or a lambda around declares itself, which are left
cpp_lk_term(T, _, T) :- \+ compound(T), !.
cpp_lk_term([X|Xs], E, [Y|Ys]) :- !, cpp_lk_term(X, E, Y), cpp_lk_term(Xs, E, Ys).
cpp_lk_term(call(F, As), E, call(F1, As1)) :- !, cpp_lk_term(As, E, As1), ( is_list(As) -> length(As, NA) ; NA = 0 ), ( nonvar(F), cpp_lk_callee(F, E, NA, F1) -> true ; cpp_lk_term(F, E, F1) ).
cpp_lk_term(id(N0), E, V) :- !, ( atom(N0), cpp_lk_asked(N0, E, N), cpp_lk_unq(N, E, R), cpp_lk_value(R, N, E, id, V) -> true ; V = id(N0) ).
cpp_lk_term(scoped(Q, N), E, V) :- atom(N), is_list(Q), '$lk_nm'(N), cpp_lk_path(Q, E, T), cpp_lk_qual(N, T, R), cpp_lk_value(R, N, E, path(Q), V), !.
cpp_lk_term(scoped(Q, N), E, V) :- cpp_lk_headless(Q, N, E, V), !.
cpp_lk_term(friend(L, Fs), E, friend(L, Gs)) :- is_list(Fs), !, cpp_lk_friends(Fs, E, Gs).
cpp_lk_term(block(Ss), E, block(Ts)) :- is_list(Ss), !, E = e(P, Hs, Bs, Tm), cpp_lk_stmts(Ss, e(P, Hs, [b([], [], [])|Bs], Tm), Ts).
cpp_lk_term(tmpl(N, As), e(P, Hs, Bs, Tm), tmpl(N, As1)) :- !, ( Tm = targ(_) -> Tm1 = Tm ; Tm1 = targ(Tm) ), cpp_lk_term(As, e(P, Hs, Bs, Tm1), As1).   % (a template's argument names its function by its key alone)
cpp_lk_term(template(L, TPs, I), e(P, Hs0, Bs, _), template(L, TPs1, I1)) :- !, ( is_list(TPs) -> findall(N, ( member(tparam(_, N, _), TPs), atom(N), '$lk_nm'(N) ), Hs1) ; Hs1 = [] ), append(Hs1, Hs0, Hs), E = e(P, Hs, Bs, yes), cpp_lk_term(TPs, E, TPs1),   % (its parameters' names hide the functions', [basic.scope.temp])
    cpp_lk_term(I, E, I1).
cpp_lk_term(T, E, T1) :- T =.. [F|As], E = e(P, Hs, Bs, Tm), ( cpp_lk_hides(F, As, T, P, Hs1), Hs1 \== [] -> append(Hs1, Hs, Hs2) ; Hs2 = Hs ), cpp_lk_term(As, e(P, Hs2, Bs, Tm), As1), T1 =.. [F|As1].
cpp_lk_asked(N0, e(_, Hs, _, _), N) :- cpp_lk_written(N0, N), '$lk_nm'(N), \+ memberchk(N, Hs), \+ memberchk('$unknown', Hs).   % (in a class with a base that is not told here the older roads have the name, 1.6.300: `print(4)' of a class over `H<B>::type' was `use of undeclared identifier')
%% ... a name as a value: one namespace's functions by its key or its path, several namespaces' as a set, whose function the target chooses (cpp_uj_pick/3), and a name that the place does not find is none
cpp_lk_value(none, N, E, id, '$lkno'(N, Sg)) :- cpp_lk_sug(N, E, value, none, Sg).
cpp_lk_value(none, N, E, path(Q), scoped(Q, '$lkno'(N, Sg))) :- cpp_lk_sug(N, E, value, Q, Sg).
cpp_lk_value(fns(Ds), N, e(_, _, _, Tm), K, V) :- cpp_lk_paths(Ds, Ps), ( Ps = [D1] -> ( Tm = targ(_) -> Es = all ; Es = Ds ), cpp_lk_put(v(K, N, D1, Es), V) ; \+ Tm = targ(_), cpp_lk_put(s(N, Ps), V) ).
cpp_lk_hides(F, As, T, P, Hs) :- ( memberchk(F, [function, method, ctor, ctor_def, dtor, dtor_def, lambda, class, struct, requires_expr]) -> true ; F == var, As = [scoped(_, _)|_] ), !,   % (a static member's initializer out of its class is in the class's scope)
    cpp_lk_own(As, As1), cpp_declared_list(As1, [], Ds), cpp_ns_named_path(P, NP), ( nb_current('$cpp_nsrw_at', At0) -> true ; At0 = none ), nb_setval('$cpp_nsrw_at', at(NP)),
    ( catch(cpp_rename_class_names(T, [], Cs), _, fail) -> true ; Cs = [] ), nb_setval('$cpp_nsrw_at', At0), append(Ds, Cs, Hs0), findall(N, ( member(N, Hs0), atom(N), ( '$lk_nm'(N) -> true ; N == '$unknown' ) ), Hs1),
    findall('$ns'(H), ( ( X = T ; member(X, As), nonvar(X), X = block(_) ), cpp_path_hiders(X, Hs2), member(H, Hs2) ), Hs3), append(Hs1, Hs3, Hs).   % (and a class of a namespace's name, which a path may begin with, 1.6.300; no object of it, [basic.lookup.qual.general]/1)
%% ... a friend is no member
cpp_lk_own([], []).
cpp_lk_own([A|As], [B|Bs]) :- ( is_list(A), \+ \+ ( member(M, A), nonvar(M), cpp_lk_friend_member(M) ) -> findall(M, ( member(M, A), \+ cpp_lk_friend_member(M) ), B) ; B = A ), cpp_lk_own(As, Bs).
cpp_lk_friend_member(M) :- ( M = friend(_, _) ; M = template(_, _, friend(_, _)) ), !.
%% ... a friend's own name is its namespace's
cpp_lk_friends([], _, []).
cpp_lk_friends([F0|Fs], E, [G|Gs]) :- ( nonvar(F0), F0 = template(L, TPs, F1) -> cpp_lk_friend(F1, E, G1), cpp_lk_term(TPs, E, TPs1), G = template(L, TPs1, G1) ; cpp_lk_friend(F0, E, G) ), cpp_lk_friends(Fs, E, Gs).
cpp_lk_friend(F, E, G) :- cpp_lk_term(F, E, G0), ( G0 = method(L, Q, R, N, Ps, V, B), atom(N), '$lk_nm'(N) -> E = e(P, _, _, _), cpp_lk_key(N, P, K), G = method(L, Q, R, K, Ps, V, B) ; G = G0 ).
%% ... the statements of a block: a using's names are in force after it, and a function that the block declares hides the names for the older roads
cpp_lk_stmts([], _, []).
cpp_lk_stmts([S|Ss], E, [S|Ts]) :- nonvar(S), S = using(_, U), !, ( cpp_lk_using(U, E, R) -> cpp_lk_enter(R, E, E1) ; U = name(scoped(_, N)), atom(N), '$lk_nm'(N) -> E = e(P, Hs, Bs, Tm), E1 = e(P, [N|Hs], Bs, Tm) ; E1 = E ), cpp_lk_stmts(Ss, E1, Ts).   % (one of no function hides the functions of the name, 1.6.300)
cpp_lk_stmts([S|Ss], E, [T|Ts]) :- E = e(P, Hs, Bs, Tm), ( nonvar(S), S = declaration(_, _, _, Vs), is_list(Vs), findall(N, ( member(var(N, fn(_, _, _), _), Vs), atom(N), '$lk_nm'(N) ), Hs1), Hs1 \== [] -> append(Hs1, Hs, Hs2), E1 = e(P, Hs2, Bs, Tm) ; E1 = E ), cpp_lk_term(S, E1, T), cpp_lk_stmts(Ss, E1, Ts).
cpp_lk_enter(dir(T), e(P, Hs, [b(Us, Ds, As)|Bs], Tm), e(P, Hs, [b(Us, [T|Ds], As)|Bs], Tm)).
cpp_lk_enter(al(A, T), e(P, Hs, [b(Us, Ds, As)|Bs], Tm), e(P, Hs, [b(Us, Ds, [al(A, T)|As])|Bs], Tm)).
cpp_lk_enter(use(N, Xs), e(P, Hs0, [b(Us, Ds, As)|Bs], Tm), e(P, Hs, [b([N-Zs|Us1], Ds, As)|Bs], Tm)) :- findall(H, ( member(H, Hs0), H \== N ), Hs),   % (the block's name hides the class's member and the parameter)
    ( selectchk(N-Ys, Us, Us1) -> append(Xs, Ys, Zs0), sort(Zs0, Zs) ; Us1 = Us, Zs = Xs ).
%% A CALL'S CALLEE: what its name finds, with the arguments' namespaces, and what a path finds, or a name in parentheses, alone ([basic.lookup.argdep]/1)
cpp_lk_callee(id(N0), E, NA, V) :- atom(N0), cpp_lk_asked(N0, E, N), cpp_lk_unq(N, E, R), ( R = fns(Ds) -> Sg = none ; R == none, Ds = [], cpp_lk_sug(N, E, call(NA), none, Sg) ), findall(D-L, '$lk_fn'(N, D, L), All), cpp_lk_used(N, Us), E = e(_, _, _, Tm0), ( Tm0 = targ(Tm) -> true ; Tm = Tm0 ), cpp_lk_put(u(N, Ds, Tm, All, Sg, Us), V).
cpp_lk_callee(paren_callee(id(N0)), E, _, V) :- atom(N0), cpp_lk_asked(N0, E, N), cpp_lk_unq(N, E, R), ( R = fns(Ds) -> cpp_lk_put(q(N, Ds), V) ; R == none, cpp_lk_sug(N, E, value, none, Sg), V = '$lkno'(N, Sg) ).
cpp_lk_callee(scoped(Q, N), E, _, V) :- atom(N), is_list(Q), '$lk_nm'(N), cpp_lk_path(Q, E, T), !,   % (a local or a member of the name hides no path's, [basic.lookup.qual])
    cpp_lk_qual(N, T, R), ( R = fns(Ds) -> cpp_lk_put(q(N, Ds), V) ; R == none, cpp_lk_sug(N, E, value, Q, Sg), V = scoped(Q, '$lkno'(N, Sg)) ).
cpp_lk_callee(scoped(Q, N), E, _, V) :- cpp_lk_headless(Q, N, E, V).
%% ... a path whose first name no namespace around its place has, nor one that a using-directive there brings, where one elsewhere does: `b::f(t)' of an a::b, which the flattened names found
cpp_lk_headless(Q, N, E, scoped(Q, '$lkno'(N, Sg))) :- atom(N), is_list(Q), '$lk_nm'(N), Q = [S|R], atom(S), '$lk_hd'(S), \+ cpp_lk_lib_space(S), \+ cpp_lk_path([S], E, _), E = e(P, _, _, _),
    findall(K-c(D, T0), ( '$lk_ns'(D), append(D0, [X], D), ( X == S ; X = inline(S) ), cpp_lk_far(P, none, D0, K, T0) ), Cs0), keysort(Cs0, Cs), Cs = [_|_],
    (   Cs = [K1-c(D1, T1)|More], \+ member(K1-_, More), atom_length(S, NL), ( NL // K1 >= 3 -> true ; NL < 3, K1 =< NL ) -> atom_concat(T1, S, T), ( '$lk_nl'(D1, L) -> true ; L = 0 ), cpp_lk_plain_path(D1, D2), append([global|D2], R, Q2), ( cpp_lk_callee(scoped(Q2, N), E, 0, V2) -> true ; V2 = none ), Sg = hd(S, T, L, V2)
    ;   Sg = hd(S, none, 0, none) ).
%% CLANG'S CORRECTION OF A NAME THAT ITS PLACE OR ITS PATH DOES NOT FIND AND ANOTHER NAMESPACE HAS (Sema::CorrectTypo, NamespaceSpecifierSet): the name alone where the place finds it, else with the path that changes the fewest
%% names, the only one of that count; an unqualified call's by a function that takes as many arguments (FunctionCallFilterCCC). s(Text, Line, Key, How), and the call goes on with that function, whose own fault is a second error
cpp_lk_sug(N, E, How, Q, s(simply(N), L, K, How)) :- Q \== none, cpp_lk_unq(N, E, fns(Ds)), cpp_lk_viable(N, Ds, How, D-L), !, cpp_lk_key(N, D, K).
cpp_lk_sug(N, E, How, Q, s(T, L, K, How)) :- \+ nb_current('$dr_no_spell', yes), E = e(P, _, _, _), findall(K0-c(Ds, T0), ( '$lk_ns'(D), ( D == [] -> true ; last(D, X), atom(X), \+ cpp_anon_seg(X) ), cpp_lk_qual(N, D, fns(Ds)), cpp_lk_viable(N, Ds, How, _), cpp_lk_far(P, Q, D, K0, T0) ), Cs0), keysort(Cs0, [K1-c(Ds1, T1)|More]), \+ member(K1-_, More),
    atom_length(N, NL), ED is (K1 * 110 + 50) // 100, ( ED =:= 0 -> true ; NL // ED >= 3 -> true ; NL < 3, ED =< NL ), !, atom_concat(T1, N, T), cpp_lk_viable(N, Ds1, How, D1-L), cpp_lk_key(N, D1, K).
cpp_lk_sug(_, _, _, _, none).
cpp_lk_viable(N, Ds, How, D-L) :- findall(L0-D0, member(D0-L0, Ds), Es0), keysort(Es0, Es), member(A-D, Es), ( How = call(NA) -> '$lk_ar'(N, D, A, Mn, Mx), Mn =< NA, Mx >= NA ; true ), !, cpp_lk_line(A, L).
%% ... how far a namespace is, and how its path is written: what the place's own does not begin with, from the file's scope where nothing is left or an enclosing namespace has the name; against the names of a written path
cpp_lk_far(P, Q, D, K, T) :- cpp_lk_plain_path(P, P1), cpp_lk_plain_path(D, D1), ( Q == none -> W = [] ; findall(S, ( member(S, Q), S \== global ), W) ),
    ( cpp_lk_rest(D1, P1, R), R = [S1|_], \+ memberchk(S1, P1), \+ ( W \== [], R == W ) -> New = R, Pre = '' ; New = D1, Pre = '::' ), ( W == [] -> ( D1 == [] -> K = 1 ; length(New, K) ) ; cpp_lk_edits(W, New, K) ),
    ( New == [] -> T = '::' ; atomic_list_concat(New, '::', T0), atomic_list_concat([Pre, T0, '::'], T) ).
cpp_lk_plain_path(P, Q) :- findall(S, ( member(S, P), atom(S), \+ cpp_anon_seg(S) ), Q).
cpp_lk_rest([X|Xs], [Y|Ys], R) :- X == Y, !, cpp_lk_rest(Xs, Ys, R).
cpp_lk_rest(R, _, R).
cpp_lk_edits(A, B, K) :- length(A, LA), length(B, LB), ( LA =:= 0 -> K = LB ; LB =:= 0 -> K = LA ; A = [X|As], B = [Y|Bs], ( X == Y -> cpp_lk_edits(As, Bs, K) ; cpp_lk_edits(As, B, K1), cpp_lk_edits(A, Bs, K2), cpp_lk_edits(As, Bs, K3), K is min(K1, min(K2, K3)) + 1 ) ).
cpp_lk_put(R0, '$lk'(I)) :- term_to_atom(R0, A), ( '$lk_r'(I0, r(A, _)) -> I = I0 ; nb_getval('$lk_n', I), I1 is I + 1, nb_setval('$lk_n', I1), assertz('$lk_r'(I, r(A, R0))) ).
%% A ROW AT THE UNIT'S END: a namespace whose every function of the name stands before the use is its key, or its path; where some stand after it, or where a using-declaration brought only those before
%% itself ([namespace.udecl]/11), the set holds which functions the use does not see, by their lines: '$cpp_lk_late'(Set, Road, Key, Lines), the road own for what the name finds and adl for the
%% arguments' namespaces, whose functions a template's dependent call finds at its instance ([temp.dep.candidate]), '$cpp_lk_dep'(Set)
cpp_lk_close(r(_, R), I, V) :- cpp_lk_row(R, I, V).
cpp_lk_row(v(Rd, N, D, Ds), I, '$lkf'(K, Ls1, V)) :- Ds \== all, cpp_lk_lates(N, [D], Ds, Ls), Ls \== [], !, cpp_lk_key(N, D, K), findall(L, member(_-L, Ds), Ls1), cpp_lk_row(v(Rd, N, D, all), I, V).   % (the declarations that the place sees, cpp_lk_seen_fn/3)
cpp_lk_row(v(id, N, D, _), _, id(K)) :- cpp_lk_key(N, D, K).
cpp_lk_row(v(path(_), N, D, _), _, V) :- ( ( cpp_lk_brought_to(N, D) ; cpp_lk_tagged(D) ) -> cpp_lk_key(N, D, K), V = id(K) ; cpp_lk_named(D, P), V = scoped(P, N) ).
cpp_lk_row(s(N, Ps), I, id(K)) :- cpp_lk_set('$uj', N, Ps, [], []-[], I, K).
cpp_lk_row(q(N, Ds), I, V) :- cpp_lk_paths(Ds, Ps), cpp_lk_lates(N, Ps, Ds, Ls), ( Ls == [], cpp_lk_keys(N, Ps, [_]), Ps = [D|_], \+ cpp_lk_brought_to(N, D), \+ cpp_lk_tagged(D) -> cpp_lk_named(D, P), V = scoped(P, N) ; cpp_lk_set('$ujq', N, Ps, Ls, []-[], I, K), V = id(K) ).
cpp_lk_row(u(N, Ds, Tm, All, Sg, Us), I, id(K)) :- cpp_lk_paths(Ds, Ps), cpp_lk_used(N, Us1), ( Tm == yes -> UL = [] ; findall(U, ( member(U, Us1), \+ memberchk(U, Us) ), UL) ), cpp_lk_lates(N, Ps, Ds, Ls), findall(D, '$lk_fn'(N, D, _), As0), sort(As0, As), cpp_lk_lates(N, As, All, Zs),
    ( Ls == [], UL == [], ( Zs == [] ; Tm == yes ), cpp_lk_keys(N, Ps, [K1]) -> K = K1 ; ( Sg == none -> Pre = '$uj' ; atomic_list_concat(['$uj~s', I], Pre) ), cpp_lk_set(Pre, N, Ps, Ls, Zs-UL, I, K), ( Sg == none -> true ; assertz('$cpp_lk_sug'(K, Sg)) ), ( Tm == yes, ( Ls \== [] ; Zs \== [] ) -> assertz('$cpp_lk_dep'(K)) ; true ) ).
%% ... a namespace that a using-declaration brings functions of the name to, anywhere in the unit: its path names those too for the older roads
cpp_lk_brought_to(N, D) :- cpp_lk_in(D, D1), '$lk_use'(N, D1, _), !.
cpp_lk_paths(Ds, Ps) :- findall(D, member(D-_, Ds), Ps0), sort(Ps0, Ps).
cpp_lk_keys(N, Ps, Ks) :- findall(K, ( member(D, Ps), cpp_lk_key(N, D, K) ), Ks0), sort(Ks0, Ks).
cpp_lk_lates(N, Ps, Ds, Ls) :- cpp_lk_keys(N, Ps, Ks), findall(K-L, ( '$lk_fn'(N, D, L), \+ memberchk(D-L, Ds), cpp_lk_key(N, D, K), memberchk(K, Ks) ), Ls0), sort(Ls0, Ls).   % (an inline namespace's and its enclosing one's have one key)
cpp_lk_set(Pre, N, Ps, Ls, Zs-UL, I, SN) :- cpp_lk_keys(N, Ps, Ks), ( Ls == [], Zs == [], UL == [] -> Pre1 = Pre ; atomic_list_concat([Pre, '~', I], Pre1) ), atomic_list_concat([Pre1|Ks], '+', X), atomic_list_concat([X, '.', N], SN),
    forall(member(K, Ks), ( '$cpp_using_join'(SN, K) -> true ; assertz('$cpp_using_join'(SN, K)) )), cpp_lk_late_notes(Ls, SN, own), cpp_lk_late_notes(Zs, SN, adl), forall(( member(NP-D, UL), cpp_lk_key(N, D, K) ), assertz('$cpp_lk_unbrought'(SN, NP, K))).
%% ... the namespaces that a using-declaration brings functions of the name to, so far
cpp_lk_used(N, Us) :- findall(NP-D, ( '$lk_use'(N, P, Ds), cpp_ns_named_path(P, NP), member(D-_, Ds) ), Us0), sort(Us0, Us).
cpp_lk_late_notes(Ls, SN, Rd) :- findall(K, member(K-_, Ls), Ks0), sort(Ks0, Ks), forall(member(K, Ks), ( findall(L, member(K-L, Ls), Lns), assertz('$cpp_lk_late'(SN, Rd, K, Lns)) )).
cpp_lk_key(N, D, K) :- nb_getval('$lk_qs', Qs), cpp_ns_named_path(D, NP), cpp_ns_final_name(N, NP, Qs, K).
cpp_lk_named(D, P) :- cpp_ns_named_path(D, NP), ( NP == [] -> P = [global] ; P = NP ).
%% ... a namespace whose name a class or a typedef has somewhere: its path would name that (`::p::f()' where a namespace has a `typedef S p;')
cpp_lk_tagged(D) :- cpp_ns_named_path(D, NP), member(S, NP), '$lk_tag'(S, _), !.
%% ... the names written, once the walk of the other names is done
cpp_lk_finish(Us0, Us) :- ( '$lk_nm'(_) -> cpp_reset('$lk_it'/3), ( '$lk_v'(_, '$lkf'(_, _, _)) -> forall(( member(unit(Is), Us0), cpp_own_flat([], Is, Fl), member(in(_, I), Fl), cpp_lk_fn_type(I, K, L, T) ), cpp_lk_it_note(K, L, T)) ; true ), cpp_lk_done(Us0, Us) ; Us = Us0 ).
%% A FUNCTION'S NAME AS A VALUE WHERE A LATER DECLARATION OVERLOADS IT ([over.over]): the one function that its place sees, by its type, `static_cast<int (&)(long)>(f)'; several are the key's set, by its path where a path names it (1.6.300): `int (*k)(int) = &n::k;' in a class read the class's own k
cpp_lk_seen_fn(K, Ls, W, V) :- findall(T, ( member(L, Ls), '$lk_it'(K, L, T) ), Ts0), sort(Ts0, Ts), ( Ts = [T1], T1 \== tmpl, length(Ls, N), length(Ts0, N) -> V = ccast(static, ref([], T1), W) ; V = W ).
%% ... each by its place on its line (cpp_lk_at/5)
cpp_lk_it_note(K, L, T) :- ( T == tmpl -> Kd = tmpl ; Kd = plain ), findall(T1, ( '$lk_it'(K, A1, T1), cpp_lk_line(A1, L), ( T1 == tmpl -> Kd == tmpl ; Kd == plain ) ), Ts), ( Kd == plain, member(T2, Ts), T2 =@= T -> true ; length(Ts, J), cpp_lk_place(Kd, L, J, A), assertz('$lk_it'(K, A, T)) ).
cpp_lk_fn_type(function(L, _, R, K, Ps, V, _), K, L, fn(R, Qs, V)) :- atom(K), cpp_lk_bare_params(Ps, Qs).
cpp_lk_fn_type(declaration(L, _, _, Vs), K, L, fn(R, Qs, V)) :- is_list(Vs), member(var(K, fn(R, Ps, V), _), Vs), atom(K), cpp_lk_bare_params(Ps, Qs).
cpp_lk_fn_type(template(_, _, I), K, L, tmpl) :- cpp_lk_fn_type(I, K, L, _).
cpp_lk_bare_params(Ps, Qs) :- findall(param(T, anon), ( member(P, Ps), cpp_param_type_of(P, T) ), Qs).
cpp_lk_done(T, T) :- \+ compound(T), !.
cpp_lk_done('$lk'(I), V) :- !, '$lk_v'(I, V0), ( V0 = '$lkf'(K, Ls, W) -> cpp_lk_seen_fn(K, Ls, W, V) ; V = V0 ).
cpp_lk_done([X|Xs], [Y|Ys]) :- !, cpp_lk_done(X, Y), cpp_lk_done(Xs, Ys).
cpp_lk_done(T, T1) :- T =.. [F|As], cpp_lk_done(As, Bs), T1 =.. [F|Bs].
%% WHAT A SET SEES OF A KEY'S FUNCTIONS, asked where the call is resolved: a function whose every line stands after the use, on each road that leads to its key, is hidden
cpp_lk_hidden(F, K, Rds, Ls) :- Ls \== [], \+ ( member(Rd, Rds), \+ cpp_lk_late_all(F, Rd, K, Ls) ).
cpp_lk_late_all(F, Rd, K, Ls) :- \+ ( Rd == adl, catch('$cpp_lk_dep'(F), _, fail) ), catch('$cpp_lk_late'(F, Rd, K, Zs), _, fail), \+ ( member(L, Ls), \+ memberchk(L, Zs) ), !.
%% THE WORDS OF A NAME THAT NOTHING FINDS, with clang++'s correction, and those of the corrected call after them: of the one function that a path's name is corrected to, or of the set; the reader's word of the name, which knows no correction, goes
cpp_lk_none(Ctx, _, _, hd(S, T, DL, V), As, _) :- !, ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( T == none -> W = undeclared_use(S) ; atomic_list_concat(['use of undeclared identifier ''', S, '''; did you mean ''', T, '''?'], W1), W = with_notes(fault([W1]), [n(DL, ['''', T, ''' declared here'])]) ),
    ( V \== none, is_list(As), catch(( cpp_call_adl(Ctx, V, As, _), fail ), error(not_lowered(W2), _), true) -> ( W2 = faults(Fs) -> cpp_refuse_prog(faults([L-W|Fs])) ; cpp_refuse_prog(faults([L-W, L-W2])) ) ; cpp_refuse_prog(W) ).
cpp_lk_none(_, none, N, Sg, As, _) :- nb_current('$cpp_line', L), cpp_lk_none_word(none, N, Sg, W), cpp_lk_reword(N, L, W), !,   % ... the read's words of the name, each in its place, with the correction (1.6.300): `walk(walk(a)) + Wren' said one of the three, and out of its order
    ( Sg = s(_, DL, K, How), is_list(As), catch(cpp_lk_fault(How, K, DL, As, W2), _, fail) -> cpp_refuse_prog(W2) ; cpp_refuse_prog(undeclared_use('$rc')) ).
cpp_lk_none(_, P, N, Sg, As, _) :- cpp_lk_none_word(P, N, Sg, W), ( nb_current('$cpp_line', L) -> true ; L = 0 ), ( P == none -> cpp_lk_unsay(N, L) ; true ),
    ( Sg = s(_, DL, K, How), is_list(As), catch(cpp_lk_fault(How, K, DL, As, W2), _, fail) -> cpp_refuse_prog(faults([L-W, L-W2])) ; cpp_refuse_prog(W) ).
cpp_lk_fault(value, K, DL, As, W) :- findall(Ps0-V0, ( '$cpp_fn_at'(K, _, Ps0, V0, DL), \+ ( once(catch('$cpp_friend_inst'(_, _), _, fail)), cpp_ics_friend_alone(K, Ps0, []) ) ), PVs), PVs = [Ps-V|_], !, length(As, M), ( cpp_count_words(callee(K), Ps, V, M, W0) -> cpp_noted(W0, [n(fn(K, DL), ['''', N, ''' declared here'])], W), cpp_bare_name(K, N) ; cpp_one_said(Ps, K, DL, As, W) ).   % (the first function of the line)
cpp_lk_fault(call(_), K, DL, As, W) :- catch(( cpp_call_adl(none, id(K), As, _), fail ), error(not_lowered(W0), _), true), ( catch(cpp_lk_fault(value, K, DL, As, W1), _, fail) -> W = W1 ; W = W0 ).   % (where no function of the set takes the arguments, clang calls the one that it names, 1.6.300)
cpp_lk_unsay(N, L) :- atomic_list_concat(['use of undeclared identifier ''', N, ''''], M), ( nb_current('$ccl_soft', Es) -> findall(E, ( member(E, Es), \+ cpp_lk_says(E, M, L) ), Fs), ( length(Es, K), length(Fs, K) -> true ; nb_setval('$ccl_soft', Fs) ) ; true ),
    ( nb_current('$ir_pend', Ps) -> findall(P, ( member(P, Ps), \+ ( P = pe(_, _, _, _, E1, _), cpp_lk_says(E1, M, L) ) ), Qs), ( length(Ps, K2), length(Qs, K2) -> true ; nb_setval('$ir_pend', Qs) ) ; true ).
cpp_lk_reword(N, L, W) :- atomic_list_concat(['use of undeclared identifier ''', N, ''''], M), ( nb_current('$ccl_soft', Es) -> true ; Es = [] ), ( nb_current('$ir_pend', Ps) -> true ; Ps = [] ), \+ \+ ( member(E, Es), cpp_lk_reworded(E, M, L, W, _) ; member(pe(_, _, _, _, E, _), Ps), cpp_lk_reworded(E, M, L, W, _) ),
    findall(E1, ( member(E0, Es), ( cpp_lk_reworded(E0, M, L, W, E2) -> E1 = E2 ; E1 = E0 ) ), Es1), findall(P1, ( member(P0, Ps), ( P0 = pe(A, B, C, D, E3, G), cpp_lk_reworded(E3, M, L, W, E4) -> P1 = pe(A, B, C, D, E4, G) ; P1 = P0 ) ), Ps1), nb_setval('$ccl_soft', Es1), nb_setval('$ir_pend', Ps1),
    ( W = with_notes(fault([M1]), [n(DL, Ws)]) -> forall(( ( member(E5, Es1) ; member(pe(_, _, _, _, E5, _), Ps1) ), E5 = error(refusal(M2, here(F, L2)), _), M2 == M1 ), ( nb_current('$ccl_ref_notes', Ns), member(r(M3, F1, L3, _), Ns), M3 == M1, F1 == F, L3 == L2 -> true ; ccl_ref_note(F, L2, [M1], [n(F, DL, Ws)]) )) ; true ).
cpp_lk_reworded(E, M, L, W, E1) :- cpp_lk_says(E, M, L), E = error(refusal(_, H), P), ( W = with_notes(fault([M1]), _) -> E1 = error(refusal(M1, H), P) ; E1 = E ).
cpp_lk_says(E, M, L) :- nonvar(E), E = error(R, _), nonvar(R), ( R = refusal(M0, here(_, L0)) ; R = refusal2(M0, _, here(_, L0)) ; R = said([err(_, L0, _, [M0|_])|_]) ), L0 == L, atom(M0), sub_atom(M0, 0, _, _, M), !.
cpp_lk_none_word(none, N, Sg, W) :- !, ( Sg = s(T0, DL, _, _) -> ( T0 = simply(T) -> true ; T = T0 ), atomic_list_concat(['use of undeclared identifier ''', N, '''; did you mean ''', T, '''?'], W1), W = with_notes(fault([W1]), [n(DL, ['''', T, ''' declared here'])]) ; W = undeclared_use(N) ).
cpp_lk_none_word(P, N, Sg, W) :- cpp_ns_words(P, NS), ( Sg = s(T, DL, _, _) -> ( T = simply(T1) -> true ; T1 = T ), W = with_notes(no_member_but(N, NS, T), [n(DL, ['''', T1, ''' declared here'])]) ; W = no_member_in(N, NS) ).
%% THE ORDER OF THE FUNCTIONS THAT A NAME FINDS, clang's (1.6.300; Sema::CppLookupName, LookupResult::resolveKind): the notes of a set that is given no target stand in it, and those of a call's candidates of
%% another count of parameters, which the sort of the candidates leaves as the set had them. A scope that is open at the use gives its functions first, the last declared first and a using-declaration's
%% in its place; then its namespace gives them all, and each namespace that a using-directive brings there, in the order of their first declarations; of a function found twice the second goes, and the
%% list's last one takes its place. A path's are its namespace's alone. The scopes are read from the file's words, where such notes are made and nowhere else.
%% cpp_so_order(+Es, -Fs): Es the set's functions e(Key, Signature), Fs the same in the lookup's order; it fails where the use is not found
cpp_so_order(Es, Fs) :- Es = [_, _|_], Es = [e(K0, _)|_], cpp_bare_name(K0, N), nb_current('$cpp_line', L0), integer(L0), cpp_so_line(L0, F, U), catch(dr_en_toks(F, Ts), _, fail), cpp_so_scan(Ts, N, U, no, [], so([], [], [], []), St), St = at(Q, so(Ws, P, NUs0, NDs0)), reverse(NUs0, NUs), reverse(NDs0, NDs),
    findall(K, ( member(e(K, _), Es) ; '$cpp_using_join'(_, K), cpp_bare_name(K, N) ), Ks0), sort(Ks0, Ks), cpp_so_entities(Ks, F, U, Xs), Db = db(Xs, NUs, NDs, U),
    ( Q = [_|_] -> cpp_so_resolve(Q, P, T), cpp_so_qual(T, Db, As) ; cpp_so_noms(Ws, P, NDs, Ms), cpp_so_out(Ws, P, Db, Ms, As) ), As \== [],
    findall(E, ( member(E, As), memberchk(E, Es) ), Fs0), Fs0 \== [], findall(E, ( member(E, Es), \+ memberchk(E, Fs0) ), Fs1), append(Fs0, Fs1, Fs).
cpp_so_line(L, F, U) :- ( ccl_line_plain(L, F, U) -> true ; nb_current('$ccl_src_file', F), U = L ).
%% ... a declaration's place in the use's file; another file's functions come before it
cpp_so_pos(L, F, P) :- ( ccl_line_plain(L, F1, P1) -> ( F1 == F -> P = P1 ; P = 0 ) ; P = L ).
%% the words up to the use: the open scopes, a block w(b, Line, Uses, Directives) and a namespace's w(Path, Line, [], []), the innermost first, and each namespace's using-declarations of the name and
%% its directives, the last first; Sg the path's segments before the word, Fl whether `::' stands there
cpp_so_scan([], _, _, _, _, St, at([], St)).
cpp_so_scan([tok(K, V, L)|R], N, U, Fl, Sg, St, At) :-
    (   K == id, V == N, L >= U, Fl \== id, Fl \== ty -> ( Fl == sep -> reverse(Sg, Q) ; Q = [] ), At = at(Q, St)   % (not where a type stands before it, a declaration)
    ;   L > U + 40 -> At = at([], St)
    ;   K == id -> ( Fl == sep -> Sg1 = [V|Sg] ; Sg1 = [V] ), cpp_so_scan(R, N, U, id, Sg1, St, At)
    ;   K == p -> ( V == '::' -> ( Fl == id -> Sg1 = Sg ; Sg1 = [global] ), cpp_so_scan(R, N, U, sep, Sg1, St, At) ; V == '{' -> St = so(Ws, P, Us, Ds), cpp_so_scan(R, N, U, no, [], so([w(b, L, [], [])|Ws], P, Us, Ds), At)
        ;   V == '}' -> cpp_so_close(St, St1), cpp_so_scan(R, N, U, no, [], St1, At) ; cpp_so_scan(R, N, U, no, [], St, At) )
    ;   K == kw, cpp_so_word(V, L, R, N, St, St1, R1) -> cpp_so_scan(R1, N, U, no, [], St1, At)
    ;   K == kw, \+ memberchk(V, [return, else, do, case, throw, sizeof, co_return, co_await, co_yield, and, or, not]) -> cpp_so_scan(R, N, U, ty, [], St, At)
    ;   cpp_so_scan(R, N, U, no, [], St, At) ).
cpp_so_close(so([w(_, _, _, _)|Ws], _, Us, Ds), so(Ws, P1, Us, Ds)) :- !, ( member(w(P1, _, _, _), Ws), P1 \== b -> true ; P1 = [] ).
cpp_so_close(St, St).
cpp_so_word(namespace, L, R, _, so(Ws, P, Us, Ds), so([w(P1, L, [], [])|Ws], P1, Us, Ds), R1) :- cpp_so_segs(R, Q, [tok(p, '{', _)|R1]), append(P, Q, P1).
cpp_so_word(extern, L, [tok(K, _, _), tok(p, '{', _)|R], _, so(Ws, P, Us, Ds), so([w(P, L, [], [])|Ws], P, Us, Ds), R) :- K \== p, K \== id, K \== kw.
cpp_so_word(using, L, [tok(kw, namespace, _)|R], _, St, St1, R1) :- cpp_so_segs(R, Q, R1), Q \== [], cpp_so_add(St, d, L, Q, St1).
cpp_so_word(using, L, R0, N, St, St1, R1) :- ( R0 = [tok(kw, typename, _)|R] -> true ; R = R0 ), cpp_so_segs(R, Q0, R1), append(Q, [N], Q0), Q \== [], R1 = [tok(p, X, _)|_], memberchk(X, [';', ',']), cpp_so_add(St, u, L, Q, St1).
cpp_so_add(so([w(b, B, Us, Ds)|Ws], P, NUs, NDs), K, L, Q, so([w(b, B, Us1, Ds1)|Ws], P, NUs, NDs)) :- !, ( K == u -> Us1 = [L-Q|Us], Ds1 = Ds ; Us1 = Us, Ds1 = [L-Q|Ds] ).
cpp_so_add(so(Ws, P, NUs, NDs), K, L, Q, so(Ws, P, NUs1, NDs1)) :- ( K == u -> NUs1 = [g(P, L, Q)|NUs], NDs1 = NDs ; NUs1 = NUs, NDs1 = [g(P, L, Q)|NDs] ).
cpp_so_segs([tok(p, '::', _)|R], [global|Q], R1) :- !, cpp_so_segs(R, Q, R1).
cpp_so_segs([tok(id, X, _), tok(p, '::', _)|R], [X|Q], R1) :- !, cpp_so_segs(R, Q, R1).
cpp_so_segs([tok(id, X, _)|R], [X], R) :- !.
cpp_so_segs(R, [], R).
%% ... the namespace that a path names from a place, the nearest one's first
cpp_so_resolve([global|T], _, T) :- !.
cpp_so_resolve(Q, P, T) :- findall(S, append(S, _, P), Ss0), reverse(Ss0, Ss), member(S, Ss), append(S, Q, T), catch('$cpp_ns_path'(T), _, fail), !.
%% ... the functions: x(Path, First, Last, Number, e(Key, Signature)), First and Last the places of the first and the last of its declarations before the use
cpp_so_entities(Ks, F, U, Xs) :- findall(r(K, S, P), ( member(K, Ks), ( catch('$cpp_fn_at'(K, PK, _, V, L), _, fail), S = f(PK, V) ; catch('$cpp_tmpl'(K, _, I), _, fail), cpp_fn_item(I, function(L, _, _, _, _, _, _)), integer(L), S = t(L) ), cpp_so_pos(L, F, P) ), Rs0),
    findall(J-R, nth1(J, Rs0, R), Rs), findall(x(NP, P1, P2, J1, e(K, S)), ( member(J1-r(K, S, P1), Rs), \+ ( member(J2-r(K, S, _), Rs), J2 < J1 ), P1 =< U, findall(P3, ( member(_-r(K, S, P3), Rs), P3 =< U ), Ps3), max_list(Ps3, P2), ( catch('$cpp_type_ns'(K, NP), _, fail) -> true ; NP = [] ) ), Xs).
%% ... a namespace's, in the order of their first declarations
cpp_so_direct(T, Db, Es) :- Db = db(_, _, _, U), cpp_so_direct(T, Db, U, [T], Es).
cpp_so_direct(T, Db, U, Seen, Es) :- Db = db(Xs, NUs, _, _), findall(k(P, J)-[E], ( member(x(T, P, _, J, E), Xs), P =< U ), As),
    findall(k(L, 0)-Es1, ( member(g(T, L, Q), NUs), L =< U, cpp_so_resolve(Q, T, T1), \+ memberchk(T1, Seen), cpp_so_direct(T1, Db, L, [T1|Seen], Es1) ), Bs), append(As, Bs, Cs0), keysort(Cs0, Cs), findall(E, ( member(_-Es2, Cs), member(E, Es2) ), Es3), cpp_so_once(Es3, [], Es).
cpp_so_once([], _, []).
cpp_so_once([E|Es], Seen, Fs) :- ( memberchk(E, Seen) -> Fs = Fs1 ; Fs = [E|Fs1] ), cpp_so_once(Es, [E|Seen], Fs1).
%% ... an open scope's: a namespace's block's from its line on, a block's using-declarations
cpp_so_open(w(b, _, Us, _), P, Db, Es) :- !, reverse(Us, Vs), findall(E, ( member(L-Q, Vs), cpp_so_resolve(Q, P, T), cpp_so_direct(T, Db, L, [T], Es1), member(E, Es1) ), Es2), cpp_so_last_first(Es2, Es).
cpp_so_open(w(P, B, _, _), _, Db, Es) :- Db = db(Xs, NUs, _, U), findall(k(P2, J)-[E], ( member(x(P, _, P2, J, E), Xs), P2 >= B ), As), findall(k(L, 0)-Es1, ( member(g(P, L, Q), NUs), L >= B, L =< U, cpp_so_resolve(Q, P, T), cpp_so_direct(T, Db, L, [T], Es1) ), Bs),
    append(As, Bs, Cs0), keysort(Cs0, Cs), findall(E, ( member(_-Es2, Cs), member(E, Es2) ), Es3), cpp_so_last_first(Es3, Es).
cpp_so_last_first(Es0, Es) :- reverse(Es0, Es1), cpp_so_once(Es1, [], Es).
%% ... outwards from the use: the first scope that finds one ends the lookup
cpp_so_out(Ws, P, Db, Ms, Es) :- member(W, Ws), W = w(K, _, _, _), cpp_so_open(W, P, Db, As), ( K == b -> Es0 = As ; cpp_so_whole(K, Db, Ms, As, Es0) ), Es0 \== [], !, Es = Es0.
cpp_so_out(_, P, Db, Ms, Es) :- cpp_so_open(w([], 0, [], []), P, Db, As), cpp_so_whole([], Db, Ms, As, Es).
cpp_so_whole(T, Db, Ms, As, Es) :- cpp_so_direct(T, Db, Bs), findall(E, ( member(M-T, Ms), cpp_so_direct(M, Db, Es1), member(E, Es1) ), Cs), append([As, Bs, Cs], Es0), findall(I, ( nth1(I, Es0, E1), nth1(J, Es0, E2), J < I, E1 == E2 ), Is0), sort(Is0, Is1), reverse(Is1, Is), cpp_so_moved(Is, Es0, Es).
cpp_so_moved([], Es, Es).
cpp_so_moved([I|Is], Es0, Es) :- append(Es1, [X], Es0), !, findall(Y, ( nth1(J, Es1, Y0), ( J =:= I -> Y = X ; Y = Y0 ) ), Es2), cpp_so_moved(Is, Es2, Es).
%% ... the namespaces that the directives nominate, each with the one whose scope its names appear in
cpp_so_noms(Ws, P, NDs, Ms) :- cpp_so_noms(Ws, P, NDs, [], Seen, [], Ms1), ( memberchk([], Seen) -> Ms2 = Ms1 ; cpp_so_dirs([[]], [], NDs, [[]|Seen], _, Ms1, Ms2) ), reverse(Ms2, Ms).
cpp_so_noms([], _, _, Seen, Seen, Ms, Ms).
cpp_so_noms([w(K, _, _, Ds)|Ws], P, NDs, Seen0, Seen, Ms0, Ms) :-
    ( K == b -> reverse(Ds, Ds1), cpp_so_block_dirs(Ds1, P, NDs, Seen0, Seen1, Ms0, Ms1) ; memberchk(K, Seen0) -> Seen1 = Seen0, Ms1 = Ms0 ; cpp_so_dirs([K], K, NDs, [K|Seen0], Seen1, Ms0, Ms1) ), cpp_so_noms(Ws, P, NDs, Seen1, Seen, Ms1, Ms).
cpp_so_block_dirs([], _, _, Seen, Seen, Ms, Ms).
cpp_so_block_dirs([_-Q|Ds], P, NDs, Seen0, Seen, Ms0, Ms) :- ( cpp_so_resolve(Q, P, T), \+ memberchk(T, Seen0) -> cpp_lk_common(T, P, A), cpp_so_dirs([T], P, NDs, [T|Seen0], Seen1, [T-A|Ms0], Ms1) ; Seen1 = Seen0, Ms1 = Ms0 ), cpp_so_block_dirs(Ds, P, NDs, Seen1, Seen, Ms1, Ms).
cpp_so_dirs([], _, _, Seen, Seen, Ms, Ms).
cpp_so_dirs([D|Qu], P, NDs, Seen0, Seen, Ms0, Ms) :- findall(T, ( member(g(D, _, Q), NDs), cpp_so_resolve(Q, D, T) ), Ts), cpp_so_new(Ts, P, Seen0, Seen1, Ms0, Ms1, Qu, Qu1), cpp_so_dirs(Qu1, P, NDs, Seen1, Seen, Ms1, Ms).
cpp_so_new([], _, Seen, Seen, Ms, Ms, Qu, Qu).
cpp_so_new([T|Ts], P, Seen0, Seen, Ms0, Ms, Qu0, Qu) :- ( memberchk(T, Seen0) -> cpp_so_new(Ts, P, Seen0, Seen, Ms0, Ms, Qu0, Qu) ; cpp_lk_common(T, P, A), cpp_so_new(Ts, P, [T|Seen0], Seen, [T-A|Ms0], Ms, [T|Qu0], Qu) ).
%% ... a path's: the namespace's own, else its directives', the last one's first, and through those that have none of the name
cpp_so_qual(T, Db, Es) :- cpp_so_direct(T, Db, Es0), ( Es0 \== [] -> Es = Es0 ; cpp_so_quals([T], Db, [T], Es1), cpp_so_once(Es1, [], Es) ).
cpp_so_quals([], _, _, []).
cpp_so_quals([D|Qu], Db, Seen0, Es) :- Db = db(_, _, NDs, _), cpp_so_direct(D, Db, Es0), ( Es0 \== [] -> Qu1 = Qu, Seen = Seen0 ; findall(T, ( member(g(D, _, Q), NDs), cpp_so_resolve(Q, D, T) ), Ts), cpp_so_new(Ts, [], Seen0, Seen, [], _, Qu, Qu1) ), cpp_so_quals(Qu1, Db, Seen, Es1), append(Es0, Es1, Es).
%% ... and the candidates of a call and a set's in it
cpp_so_keyed(Cs, KNs0, KNs) :- findall(I, member(k(4, _, _, I)-_, KNs0), Is), Is = [_, _|_], \+ ( member(I9, Is), \+ integer(I9) ), findall(I-e(K, f(PK, V)), ( member(I, Is), nth1(I, Cs, cand(fn(K, _), _, Ps, V, fn)), catch(cpp_params_key(Ps, PK), _, fail) ), IEs), length(Is, LI), length(IEs, LI), findall(E, member(_-E, IEs), Es), cpp_so_order(Es, Fs), !,
    findall(K1-X, ( member(K0-X, KNs0), ( K0 = k(4, D, S, I) -> memberchk(I-E1, IEs), nth1(J, Fs, E2), E2 == E1, K1 = k(4, D, S, J) ; K1 = K0 ) ), KNs).
cpp_so_keyed(_, KNs, KNs).
%% ... of functions and templates, each with its key: those of a count that misfits alike, the functions before the templates
cpp_so_mixed(F, Cs, Ws0, Ws) :- findall(W-E, ( member(W, Ws0), W = (k(1, _, _)-_)-C, cpp_so_cand(C, F, Cs, E) ), WEs), WEs = [_, _|_], findall(E, member(_-E, WEs), Es), cpp_so_order(Es, Fs), !,
    findall(W1, ( member(W, Ws0), ( memberchk(W-E, WEs) -> W = (S-_)-C, nth1(J, Fs, E1), E1 == E, ( E = e(_, t(_)) -> R = 1 ; R = 0 ), W1 = (S-r(R, J))-C ; W1 = W ) ), Ws).
cpp_so_mixed(_, _, Ws, Ws).
cpp_so_cand(C, F, Cs, e(F, S)) :- arg(1, C, P), ( P = at(L) -> S = t(L) ; P = nth(I), nth1(I, Cs, _-c(Ps, _)), catch(cpp_params_key(Ps, PK), _, fail), once(catch('$cpp_fn_at'(F, PK, _, V, _), _, fail)), S = f(PK, V) ).
cpp_so_set(Cs, Ds) :- findall(E-C, ( member(C, Cs), ( C = c(K, L, Ps, V), ( Ps == tmpl -> S = t(L) ; catch(cpp_params_key(Ps, PK), _, fail), S = f(PK, V) ), E = e(K, S) ) ), ECs), length(Cs, N), length(ECs, N), findall(E, member(E-_, ECs), Es), cpp_so_order(Es, Fs), !, findall(C, ( member(E1, Fs), memberchk(E1-C, ECs) ), Ds).
cpp_so_set(Cs, Ds) :- reverse(Cs, Ds).
