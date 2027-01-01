%% ccl_alike.pl -- FORMS THAT THE LANGUAGE SAYS BY OTHERS: each rule writes one form of a program's words as another of the
%% same meaning, before the words are parsed. Written by the reasoning loop (coding/repo/mend.pl); no word of a rule's
%% clause is a program's: a form is known by its shape.
%%   tag          an unnamed type of an object may have a name where no other file sees it: in a function, in an unnamed class
%%   apart        a local that hides a name may have any other name ([basic.scope.block])
%%                ... a for's own name too
%%                ... and a parameter
%%   enum_apart   a block's enumeration is one of its own: its name and its enumerators' may be any others ([dcl.enum]/11, C 6.2.1)
%%   defined      a class defined in the declaration of its objects may be defined before it ([class.pre]/1)
%%                ... and is named after its key where an object has its name ([dcl.type.elab])
%%   function     a class may declare one static member function more, which nobody calls ([class.static.mfct])
%%                ... an unnamed one too
%%   key          an enumeration's name and that name after `enum' are the same type ([dcl.type.elab])
%%   tag_apart    a type may have any other name than an object beside it (C 6.2.3)
%%                ... in C++ in a function, where no symbol has it ([basic.scope.hiding]/2)
%%   alias        a namespace that has a member of its own name may be called by another name, an alias's ([namespace.alias])
%%   using        a using-declaration brings a namespace's name into a block ([namespace.udecl])
%%                ... and one of the file's own
%%   bare         `::' and a name that nothing else in the program has is that name ([basic.lookup.unqual])
%%   ref_init     a reference initialized in ( ) is one with = ([dcl.init.ref])
%%                ... or in { }
%%   value        a reference to const bound to a value is an object of its own with that value ([dcl.init.ref]/5)
%% A program that is refused after its words were changed is told of as it stands: the same command runs again without this
%% file's rules, and that is the answer (door/1, command/1). Any other answer says the program's names, not those made here.
%% A debugger is told the program's names (shown/2).
%% THE PASS IS OFF SINCE 1.6.211, by the owner's word (on/0): its rules changed programs that the compiler has right. Of 493 programs of a few
%% lines, most of them written to break it, 173 were clang 23's with it and 332 are without it; 234 were built wrong with it, with no word, and 38 are
%% (RULES.md, FORMS THAT THE LANGUAGE SAYS BY OTHERS). No word of a program is changed, and a command runs once.

:- use_module(library(process)).   % proc_run/4, for the command that runs again
%% is the pass on? `true' turns it on, with higher numbers of ccl_reader_version/1 and ccl_lowering_version/1: what the store keeps was made without it
ccl_alike_on :- fail.
ccl_alike_pass(Ts0, Ts) :-
    (   ccl_alike_on, ccl_alike_wanted(Ts0), \+ ccl_alike_spelled(Ts0), \+ getenv('CCL_ALIKE_OFF', _) ->
        ccl_alike_taken(Ts0), ccl_alike_rounds(3, Ts0, Ts), ( Ts == Ts0 -> true ; nb_setval('$ccl_alike_did', yes) )
    ;   Ts = Ts0 ).
%% the program's own names in the form of those made here
ccl_alike_taken(Ts) :-
    findall(W, ( member(tok(_, W, _), Ts), atom(W), once(sub_atom(W, _, _, _, '__')) ), Ws0), sort(Ws0, Ws),
    nb_setval('$ccl_alike_taken', Ws), nb_setval('$ccl_alike_fresh', 0), nb_setval('$ccl_alike_made', []).
%% a rule may have its place only after another: again while something changes, three times at most
ccl_alike_rounds(K, Ts0, Ts) :-
    ccl_alike_tree(Ts0, Ns0), ccl_alike_before(Ns0), ccl_alike_walk(Ns0, file, [], Ns), ccl_alike_flat(Ns, Ts1),
    ( ( Ts1 == Ts0 ; K =< 1 ) -> Ts = Ts1 ; K1 is K - 1, ccl_alike_rounds(K1, Ts1, Ts) ).
%% a program that asks how a type or a function is spelled keeps every name
ccl_alike_spelled(Ts) :- member(tok(_, W, _), Ts), memberchk(W, [typeid, '__PRETTY_FUNCTION__', '__FUNCSIG__']), !.
%% ... and one with a `using enum', whose names no word of the text shows (1.6.196)
ccl_alike_spelled(Ts) :- append(_, [tok(_, using, _), tok(_, enum, _)|_], Ts), !.
ccl_alike_wanted(Ts) :- member(tok(_, W, _), Ts), ccl_alike_key(W), !.
ccl_alike_tree(Ts, Ns) :- ccl_alike_nodes(Ts, end(file), Ns, _, _).
ccl_alike_nodes([], _, [], none, []).
ccl_alike_nodes([tok(K, W, L)|Ts], C, Ns, E, R) :-
    (   W == C -> Ns = [], E = tok(K, W, L), R = Ts
    ;   ccl_alike_bracket(W, C1) ->
        ccl_alike_nodes(Ts, C1, Is, E1, R1), Ns = [g(tok(K, W, L), Is, E1)|Ns1], ccl_alike_nodes(R1, C, Ns1, E, R)
    ;   Ns = [tok(K, W, L)|Ns1], ccl_alike_nodes(Ts, C, Ns1, E, R) ).
ccl_alike_bracket('(', ')').
ccl_alike_bracket('{', '}').
ccl_alike_bracket('[', ']').
ccl_alike_flat([], []).
ccl_alike_flat([g(O, Is, C)|Ns], [O|Ts]) :-
    !, ccl_alike_flat(Is, T1), ccl_alike_flat(Ns, T2), ( C == none -> append(T1, T2, Ts) ; append(T1, [C|T2], Ts) ).
ccl_alike_flat([T|Ns], [T|Ts]) :- ccl_alike_flat(Ns, Ts).
%% each list of nodes, from the outside in: its units by the rules of a scope, its places by the others
ccl_alike_walk(Ns0, Kind, Out, Ns) :-
    (   Kind == group -> Ns1 = Ns0, Out1 = Out
    ;   ccl_alike_units(Ns0, Us0), ccl_alike_unit_rules(Us0, Kind, Out, Us), append(Us, Ns1),
        findall(N, ( member(U, Us), ccl_alike_declared_in(U, N) ), Ds), append(Ds, Out, Out2),
        ( Kind == class -> Out1 = [vague(yes)|Out2] ; Out1 = Out2 ) ), ccl_alike_tails(Ns1, Ns2),
    ccl_alike_inside(Ns2, [], Out1, Ns).
ccl_alike_inside([], _, _, []).
ccl_alike_inside([g(O, Is, C)|Ns], P, Out, [g(O, Js, C)|Ms]) :-
    !, ccl_alike_kind(O, P, K), ( K == body -> ccl_alike_own_of(P, Out, Out1) ; Out1 = Out ),
    ccl_alike_walk(Is, K, Out1, Js), ccl_alike_inside(Ns, [g(O, Is, C)|P], Out, Ms).
ccl_alike_inside([T|Ns], P, Out, [T|Ms]) :-
    ( T = tok(_, ';', _) -> P1 = [] ; P1 = [T|P] ), ccl_alike_inside(Ns, P1, Out, Ms).
%% own(N): the list itself has an N already, as a parameter or by a unit before (unit_rules). vague(yes): other units may have
%% the function too, and its local types and static objects have one name in all of them ([basic.def.odr]/15)
ccl_alike_own_of(P, Out, Out1) :-
    findall(N, ( member(N, Out), ( atom(N) ; N = vague(_) ) ), Out9),
    (   \+ memberchk(vague(yes), Out9), ccl_alike_head_of(P, W),
        memberchk(W, [inline, constexpr, consteval, template]) -> Out0 = [vague(yes)|Out9]
    ;   Out0 = Out9 ),
    (   P = [G|_], G = g(tok(_, '(', _), _, _) ->
        ccl_alike_parameters(G, Ds), findall(own(N), member(N, Ds), Os), append(Ds, Out0, Out2),
        append(Os, Out2, Out1)
    ;   Out1 = Out0 ).
%% the words of a function's head, back to the body before it
ccl_alike_head_of(P, W) :- member(T, P), ( T = g(tok(_, '{', _), _, _) -> !, fail ; T = tok(_, W, _) ).
%% what a brace opens, by the words before it
ccl_alike_kind(tok(_, O, _), P, K) :-
    (   O \== '{' -> K = group
    ;   P = [g(tok(_, '(', _), _, _)|_] -> K = body
    ;   P = [tok(_, W, _)|_], memberchk(W, [struct, class, union]) -> K = unnamed
    ;   member(tok(_, W, _), P), memberchk(W, [struct, class, union, enum]) -> K = class
    ;   member(tok(_, W, _), P), memberchk(W, [namespace, extern]) -> K = space
    ;   P = [tok(_, W, _)|_], memberchk(W, ['=', ',', return]) -> K = group
    ;   ccl_alike_valued(P) -> K = group
    ;   K = body ).
%% ... values: after a name, a type or an array's brackets, where no function's `->' stands before
ccl_alike_valued([T|R]) :-
    (   T = tok(id, _, _)
    ;   T = tok(_, W, _), memberchk(W, ['>', int, char, short, long, double, float, unsigned, signed, bool])
    ;   T = g(tok(_, '[', _), _, _), R = [tok(id, _, _)|_] ), \+ member(tok(_, '->', _), R), !.
ccl_alike_tails([], []).
ccl_alike_tails(Ns0, Ns) :- ccl_alike_tail(_, Ns0, Ns1), Ns1 \== Ns0, !, ccl_alike_tails(Ns1, Ns).
ccl_alike_tails([T|Ns0], [T|Ns]) :- ccl_alike_tails(Ns0, Ns).
ccl_alike_unit_rules([], _, _, []).
ccl_alike_unit_rules([U|Us], K, Out, Vs) :-
    (   ccl_alike_unit(_, K, Out, U, Us, V, Us1), \+ ( V == [U], Us1 == Us ) ->
        append(V, Us1, Ws), ccl_alike_unit_rules(Ws, K, Out, Vs)
    ;   Vs = [U|Vs1],
        (   K == body -> ccl_alike_declares(U, Ds), findall(own(N), member(N, Ds), Os), append(Os, Out, Out1)
        ;   Out1 = Out ), ccl_alike_unit_rules(Us, K, Out1, Vs1) ).
%% the line of a list's first word
ccl_alike_first_line([N|_], L) :- ( N = tok(_, _, L) ; N = g(tok(_, _, L), _, _) ), !.
%% The translator's command over one file goes through here once (mend.pl puts the call before the command's own predicate).
%% A program whose words the pass has changed and that is refused all the same is told of as it stands: the same command runs
%% again with the pass off, and what that one prints and ends with is the answer. So no program that was taken before is refused
%% for the pass, and a wrong one has the messages it had. Any other answer says the program's names, not those made here.
ccl_alike_door(P) :-
    ccl_alike_on, \+ nb_current('$ccl_alike_in', _), nb_setval('$ccl_alike_in', yes), current_prolog_flag(os_argv, As), last(As, Q),
    atom_concat(P, '(', C), sub_atom(Q, _, _, _, C), !.
ccl_alike_command(G) :-
    with_output_to(atom(T0), ccl_alike_held(G, R)),
    (   nb_current('$ccl_alike_did', yes), ( R = threw(_) -> true ; sub_atom(T0, _, _, _, 'error: ') -> true ),
        ccl_alike_as_it_stands(T, S) -> write(T), flush_output, halt(S)
    ;   ccl_alike_written(T0, T), write(T), ( R = threw(E) -> throw(E) ; R == yes ) ).
ccl_alike_held(G, R) :- catch((G -> R = yes ; R = no), E, R = threw(E)).
ccl_alike_as_it_stands(T, S) :-
    \+ getenv('CCL_ALIKE_OFF', _), current_prolog_flag(os_argv, As),
    findall(Q, ( member(A, As), ccl_alike_quoted(A, Q) ), Qs), atomic_list_concat(['CCL_ALIKE_OFF=1'|Qs], ' ', C),
    catch(proc_run(C, 3600000, Cs, S), _, fail), S =\= 124, atom_codes(T, Cs).
ccl_alike_quoted(A, Q) :-
    atomic_list_concat(Ps, '\'', A), atomic_list_concat(Ps, '\'\\\'\'', A1), atomic_list_concat(['\'', A1, '\''], Q).
%% each name made here that stands for one of the program's, where it stands as a whole word
ccl_alike_written(T0, T) :- ( nb_current('$ccl_alike_made', L) -> true ; L = [] ), ccl_alike_written_(L, T0, T).
ccl_alike_written_([], T, T).
ccl_alike_written_([M - N|L], T0, T) :-
    atomic_list_concat(Ps, M, T0),
    ( Ps = [P|Qs], Qs \== [] -> ccl_alike_put_back(Qs, P, M, N, Rs), atomic_list_concat([P|Rs], T1) ; T1 = T0 ),
    ccl_alike_written_(L, T1, T).
ccl_alike_put_back([], _, _, _, []).
ccl_alike_put_back([Q|Qs], P, M, N, [W, Q|Rs]) :-
    (   ( sub_atom(P, _, 1, 0, A), ccl_alike_word_char(A) ; sub_atom(Q, 0, 1, _, B), ccl_alike_word_char(B) ) ->
        W = M
    ;   W = N ), ccl_alike_put_back(Qs, Q, M, N, Rs).
ccl_alike_word_char(A) :- ( A == '_' ; A @>= a, A @=< z ; A @>= 'A', A @=< 'Z' ; A @>= '0', A @=< '9' ), !.
%% N is what the program calls M: where a name goes out by itself, as to a debugger
ccl_alike_shown(M, N) :- atom(M), nb_current('$ccl_alike_made', L), memberchk(M - N, L), !.
%% a declaration, a definition or a statement: up to its `;', or up to a body that nothing follows
ccl_alike_units([], []).
ccl_alike_units(Ns, [U|Us]) :- Ns = [_|_], ccl_alike_one_unit(Ns, [], U, R), ccl_alike_units(R, Us).
ccl_alike_one_unit([], A, U, []) :- reverse(A, U).
ccl_alike_one_unit([N|R], A, U, R1) :-
    (   ( N = tok(_, ';', _) ; N = g(tok(_, '{', _), _, _), ccl_alike_body_ends(A, R) ) -> reverse([N|A], U), R1 = R
    ;   ccl_alike_one_unit(R, [N|A], U, R1) ).
ccl_alike_body_ends(A, R) :-
    \+ ( R = [tok(_, N, _)|_], memberchk(N, [else, catch, ';', ',', ')', '=', '.', '->']) ),
    (   A == [] -> true
    ;   append(B, [tok(_, W, _)|_], A), memberchk(W, [struct, class, union, enum]),
        \+ member(g(tok(_, '(', _), _, _), B) -> fail
    ;   last(A, tok(_, F, _)), memberchk(F, [struct, class, union, enum, typedef, return]) -> fail
    ;   member(tok(_, '=', _), A) -> fail
    ;   A = [g(tok(_, '(', _), _, _)|_] -> true
    ;   member(tok(_, W1, _), A), memberchk(W1, [namespace, extern, else, do, try, const, noexcept, override, final]) ->
        true ).
ccl_alike_element([T|R], [T|E], Q) :- \+ ( T = tok(_, W, _), memberchk(W, [',', ';']) ), ccl_alike_element_(R, E, Q).
ccl_alike_element_([T|R], [T|E], Q) :- \+ ( T = tok(_, W, _), memberchk(W, [',', ';']) ), !, ccl_alike_element_(R, E, Q).
ccl_alike_element_(R, [], R).
ccl_alike_no_word(T, W) :- T \= tok(_, W, _).
%% what stands behind a class's body are its objects, up to a `;'. Where the body's own `;' is missing the next declaration
%% stands there, and the program is none: it must stay one that is refused
ccl_alike_objects(X, R) :-
    (   X = tok(id, _, _) -> \+ R = [tok(id, _, _)|_]
    ;   X = tok(_, W, _) -> memberchk(W, ['*', '&', '&&'])
    ;   X = g(tok(_, '(', _), _, _) ), last([X|R], tok(_, ';', _)).
%% a class that has one name for an object and for a function, or for two objects, is none ([class.mem.general]/5): the compiler
%% may have a word for it only by the form it stands in
ccl_alike_torn(g(_, Is, _)) :-
    ccl_alike_units(Is, Us), findall(N - K, ( member(U, Us), ccl_alike_member_as(U, N, K) ), NKs),
    append(_, [N - object|R], NKs), ( memberchk(N - function, NKs) ; memberchk(N - object, R) ), !.
ccl_alike_torn(g(_, Is, _)) :-
    append(_, [tok(_, K, _)|R], Is), memberchk(K, [struct, union, class]), ( R = [G|_] ; R = [tok(id, _, _), G|_] ),
    G = g(tok(_, '{', _), _, _), ccl_alike_torn(G), !.
ccl_alike_member_as(U, N, K) :-
    U = [T|_], ccl_alike_type_start(T, U), ccl_alike_declarator(U, N), once(append(_, [tok(id, N, _), X|_], U)),
    ( X = g(tok(_, '(', _), _, _) -> K = function ; K = object ).
%% a class that has a member of a class which the program only declares is refused, and the compiler's words for it may be those
%% of the form it stands in
ccl_alike_complete(B) :- nb_getval('$ccl_alike_declared', Ds), \+ ( member(D, Ds), \+ ccl_alike_no_name_in(B, D) ).
ccl_alike_find_declared(Ns) :-
    findall(D, ( ccl_alike_list_in(Ns, L), append(_, [tok(_, K, _), tok(id, D, _), tok(_, ';', _)|_], L), memberchk(K, [struct, union, class]) ), Ds0),
    sort(Ds0, Ds1),
    findall(D, ( member(D, Ds1), \+ ( ccl_alike_list_in(Ns, L), append(_, [tok(_, K, _), tok(id, D, _), g(tok(_, '{', _), _, _)|_], L), memberchk(K, [struct, union, class]) ) ), Ds),
    nb_setval('$ccl_alike_declared', Ds).
ccl_alike_list_in(Ns, Ns).
ccl_alike_list_in(Ns, L) :- member(g(_, Is, _), Ns), ccl_alike_list_in(Is, L).
%% the names that a unit of a body declares: its objects, a tag it defines, its enumerators; a for's own
ccl_alike_declares(U, Ns) :- findall(N, ccl_alike_declared(U, N), Ns0), sort(Ns0, Ns).
ccl_alike_declared(U, N) :-
    U = [T|_], ccl_alike_type_start(T, U), ( ccl_alike_declarator(U, N) ; ccl_alike_binding(U, N) ).
ccl_alike_declared(U, N) :-
    append(_, [tok(_, K, _)|R], U), memberchk(K, [enum, struct, union, class]),
    ( R = [tok(_, K1, _)|R0], memberchk(K1, [class, struct]) -> true ; R0 = R ), R0 = [tok(id, N, _)|R1],
    ( R1 = [G|_] ; R1 = [tok(_, ':', _)|R2], append(_, [G|_], R2) ), G = g(tok(_, '{', _), _, _).
ccl_alike_declared(U, N) :-
    append(_, [tok(_, enum, _)|R], U), \+ R = [tok(_, class, _)|_], \+ R = [tok(_, struct, _)|_],
    append(_, [g(tok(_, '{', _), Is, _)|_], R), !, ccl_alike_enumerator(Is, N).
ccl_alike_declared(U, N) :-
    append(_, [tok(_, union, _), g(tok(_, '{', _), Is, _), tok(_, ';', _)], U), ccl_alike_member_name(Is, N).
ccl_alike_declared([tok(_, using, _), tok(id, N, _), tok(_, '=', _)|_], N).
ccl_alike_declared([tok(_, using, _)|R], N) :- append(_, [tok(_, '::', _), tok(id, N, _), tok(_, ';', _)], R).
%% ... and what a namespace has, which a using may bring out
ccl_alike_declared_in(U, N) :- ccl_alike_declared(U, N).
ccl_alike_declared_in([tok(_, namespace, _), tok(id, _, _), g(_, Is, _)|_], N) :-
    ccl_alike_units(Is, Us), member(U, Us), ccl_alike_declared_in(U, N).
ccl_alike_enum_names(U, Ds) :-
    member(tok(_, enum, _), U), findall(N, ( ccl_alike_declared(U, N), \+ ccl_alike_declarator(U, N) ), Ds0),
    sort(Ds0, Ds).
ccl_alike_for_names(g(_, H, _), Ds) :-
    append(I, [tok(_, S, _)|_], H), memberchk(S, [';', ':']), !, ccl_alike_declares_as(I, Ds).
ccl_alike_parameters(g(_, Ps, _), Ds) :-
    ccl_alike_declares_as(Ps, Ds0),
    findall(N, ( append(_, [P, tok(id, N, _), tok(_, ',', _)|_], Ps), P \= tok(_, ',', _), ccl_alike_typed(P) ), Ds1),
    append(Ds0, Ds1, Ds2),
    findall(N, ( append(_, [tok(_, ',', _)|R], Ps), ccl_alike_declares_as(R, Ds3), member(N, Ds3) ), Ds4),
    append(Ds2, Ds4, Ds5), sort(Ds5, Ds).
ccl_alike_declares_as(I, Ds) :-
    (   I = [T|_], append(I, [tok(p, ';', _)], U), ccl_alike_type_start(T, U) ->
        findall(N, ( ccl_alike_declarator(U, N) ; ccl_alike_binding(U, N) ), Ds)
    ;   Ds = [] ).
ccl_alike_type_word(W) :-
    memberchk(W, [int, char, short, long, double, float, unsigned, signed, bool, void, auto, const, volatile, static, constexpr, struct, class, union, enum, wchar_t, char8_t, char16_t, char32_t, '_Bool', register, thread_local, typename, extern, inline, typedef, mutable, virtual, friend, template]).
ccl_alike_type_start(tok(_, W, _), _) :- ( W == decltype ; ccl_alike_type_word(W) ), !.
ccl_alike_type_start(tok(id, _, _), [_, T|_]) :-
    ( T = tok(id, _, _) ; T = tok(_, W, _), memberchk(W, ['::', '<', '*', '&', const]) ), !.
%% auto [a, b]
ccl_alike_binding(U, N) :-
    append(_, [tok(_, auto, _)|R], U), ( R = [G|_] ; R = [tok(_, A, _), G|_], memberchk(A, ['&', '&&']) ),
    G = g(tok(_, '[', _), Is, _), !, member(tok(id, N, _), Is).
%% what an unnamed union's body names, what is unnamed inside it too
ccl_alike_member_name(Is, N) :- append(_, [tok(id, N, _), X|_], Is), ccl_alike_ends_member(X).
ccl_alike_member_name(Is, N) :-
    append(_, [tok(_, K, _), g(tok(_, '{', _), Js, _), tok(_, ';', _)|_], Is), memberchk(K, [struct, union]),
    ccl_alike_member_name(Js, N).
%% what U declares as N is an object or a type of its own: no function, no unnamed union's member, no name of another place
ccl_alike_own_name(U, N) :-
    \+ append(_, [tok(_, union, _), g(_, _, _), tok(_, ';', _)], U),
    \+ ( U = [tok(_, W, _)|_], memberchk(W, [extern, using, friend]) ),
    \+ ( append(_, [tok(id, N, _), g(tok(_, '(', _), Ps, _)|_], U), ( Ps == [] ; Ps = [T|_], ccl_alike_type_start(T, Ps) ) ).
%% an object of U is one with other units' in a function that they may have too
ccl_alike_shared(U, Out) :- memberchk(vague(yes), Out), member(tok(_, W, _), U), memberchk(W, [static, thread_local]), !.
%% no other unit of the list declares an N, as a type or as an object
ccl_alike_once_here(Us, N, Out) :- \+ memberchk(own(N), Out), \+ ( member(V, Us), ccl_alike_declared(V, N) ).
%% a name's scope begins after its declarator, an enumerator's after its value: an N there is the one outside, and so is the
%% type of `N N;'
ccl_alike_names_outer(U, N) :-
    ( append(H, [tok(_, E, _)|_], U), memberchk(E, ['=', ';', ',']) -> true ; H = U ), append(_, [tok(id, N, _)|R], H),
    member(tok(id, N, _), R).
ccl_alike_names_outer(U, N) :- append(_, [tok(id, N, _)|R], U), ccl_alike_in_dimensions(R, N).
ccl_alike_names_outer(U, N) :-
    append(_, [tok(_, enum, _)|R], U), member(g(tok(_, '{', _), Is, _), R), append(P, [tok(id, N, _)|Q], Is),
    ( ccl_alike_mentions(P, N) ; Q = [tok(_, '=', _)|V], ccl_alike_element(V, E, _), ccl_alike_mentions(E, N) ).
ccl_alike_in_dimensions([g(tok(_, '[', _), Is, _)|R], N) :-
    ( ccl_alike_mentions(Is, N) ; ccl_alike_in_dimensions(R, N) ), !.
ccl_alike_mentions(Is, N) :- member(tok(id, N, _), Is).
ccl_alike_mentions(Is, N) :- member(g(_, Js, _), Is), ccl_alike_mentions(Js, N).
%% no path through U's enumeration names N after it
ccl_alike_by_itself(U, Us, N) :-
    \+ ( append(_, [tok(_, enum, _), tok(id, E, _)|_], U), member(V, [U|Us]), ccl_alike_path_by(V, E, N) ).
ccl_alike_path_by(U, E, N) :- append(_, [tok(id, E, _), tok(_, '::', _), tok(id, N, _)|_], U).
ccl_alike_path_by(U, E, N) :- member(g(_, Is, _), U), ccl_alike_path_by(Is, E, N).
%% U defines a type N, some object is an N too, and an N stands bare in the units after: which of the two it is, C and C++
%% do not agree (C 6.2.3)
ccl_alike_two_kinds(U, Us, N) :-
    append(_, [tok(_, K, _), tok(id, N, _)|R], U), memberchk(K, [enum, struct, union, class]),
    member(g(tok(_, '{', _), _, _), R), nb_getval('$ccl_alike_things', Ts), memberchk(N, Ts),
    nb_setval('$ccl_alike_tag', none), member(V, Us), ccl_alike_says(V, [], N), !.
%% an object, a function or a parameter of the program is an N
ccl_alike_a_thing(N) :-
    (   nb_getval('$ccl_alike_things', Ts), memberchk(N, Ts)
    ;   nb_getval('$ccl_alike_parameters', Ps), memberchk(N, Ps) ), !.
ccl_alike_find_things(Ns) :-
    findall(N, ccl_alike_thing_of(Ns, N), Ts0), sort(Ts0, Ts), nb_setval('$ccl_alike_things', Ts).
ccl_alike_thing_of(Ns, N) :-
    ccl_alike_units(Ns, Us), member(U, Us), U = [T|_], ccl_alike_type_start(T, U), ccl_alike_declarator(U, N).
ccl_alike_thing_of(Ns, N) :- member(g(_, Is, _), Ns), ccl_alike_thing_of(Is, N).
%% N is the name of a type that U defines, or not: kept for ccl_alike_bare/3
ccl_alike_a_tag(U, N) :-
    (   append(_, [tok(_, K, _), tok(id, N, _)|R], U), memberchk(K, [enum, struct, union, class]),
        member(g(tok(_, '{', _), _, _), R) -> T = N
    ;   T = none ), nb_setval('$ccl_alike_tag', T).
%% each declarator's name, before its `=': a type, a `*' or a `,' stands before it, and what follows a declarator after it;
%% where a class is defined, after its body
ccl_alike_declarator(U, N) :-
    append(H, [tok(_, decltype, _), _|R], U), \+ member(tok(_, '=', _), H), !,
    ccl_alike_declarator_(R, tok(kw, auto, 0), N).
ccl_alike_declarator(U, N) :-
    ( append(H, [G|R], U), G = g(tok(_, B, _), _, _), memberchk(B, ['{', '(']) -> true ; H = [], R = U ),
    (   B == '{', member(tok(_, K, _), H), memberchk(K, [struct, class, union, enum]), \+ member(tok(_, '=', _), H) ->
        ccl_alike_declarator_(R, G, N)
    ;   ccl_alike_declarator_(U, none, N) ).
ccl_alike_declarator_([tok(_, '=', _)|R], _, N) :-
    !, append(_, [tok(_, ',', _)|R1], R), !, ccl_alike_declarator_(R1, tok(p, ',', 0), N).
ccl_alike_declarator_([tok(_, '<', _)|R], P, N) :-
    P = tok(id, _, _), ccl_alike_angle(R, 1, G, R1), !, ccl_alike_declarator_(R1, G, N).
ccl_alike_declarator_([T|R], P, N) :-
    T = tok(K, W, _), K == id, \+ ccl_alike_reserved(W), ccl_alike_typed(P), R = [X|_],
    ( X = g(_, _, _) ; X = tok(_, E, _), memberchk(E, [';', '=', ',', ':']) ), N = W.
ccl_alike_declarator_([G, X|_], P, N) :-
    G = g(tok(_, '(', _), [tok(_, A, _)|Is], _), memberchk(A, ['&', '&&', '*']), ccl_alike_typed(P), X = g(_, _, _),
    last(Is, tok(id, N, _)).
ccl_alike_declarator_([T|R], _, N) :- ccl_alike_declarator_(R, T, N).
%% a word of the compiler's own, `__attribute__' or `_BitInt': no name that a program declares ([lex.name]/3, C 7.1.3)
ccl_alike_reserved(W) :-
    ( sub_atom(W, 0, 2, _, '__') ; sub_atom(W, 0, 1, _, '_'), sub_atom(W, 1, 1, _, C), C @>= 'A', C @=< 'Z' ), !.
%% to the end of a template's arguments
ccl_alike_angle([T|R], D, G, R1) :-
    \+ T = tok(_, ';', _),
    (   T = tok(_, '<', _) -> E is D + 1
    ;   T = tok(_, '>', _) -> E is D - 1
    ;   T = tok(_, '>>', _) -> E is D - 2
    ;   E = D ), ( E =< 0 -> G = T, R1 = R ; ccl_alike_angle(R, E, G, R1) ).
ccl_alike_typed(g(tok(_, '{', _), _, _)).
ccl_alike_typed(tok(K, P, _)) :-
    (   K == kw,
        \+ memberchk(P, [return, goto, new, delete, throw, case, sizeof, enum, struct, union, class, namespace, using])
    ;   K == id
    ;   memberchk(P, ['*', '&', '&&', '>', ',']) ), !.
ccl_alike_enumerator([tok(id, N, _)|_], N).
ccl_alike_enumerator(Is, N) :- append(_, [tok(_, ',', _), tok(id, N, _)|_], Is).
%% a name hides another: a path names it in the units after; or a list around declares it; or the program declares it
%% at two places
ccl_alike_hides(Us, N, Out) :- ( ccl_alike_path_in(Us, N) ; memberchk(N, Out) ), !.
ccl_alike_again(Us, N, Out) :- ( ccl_alike_hides(Us, N, Out) ; nb_getval('$ccl_alike_twice', Ds), memberchk(N, Ds) ), !.
ccl_alike_path_in(Us, N) :-
    nb_getval('$ccl_alike_paths', Ps), memberchk(N, Ps), member(U, Us), ccl_alike_path_of(U, N), !.
ccl_alike_path_of(U, N) :- append(_, [tok(_, '::', _), tok(id, N, _)|_], U).
ccl_alike_path_of(U, N) :- member(g(_, Is, _), U), ccl_alike_path_of(Is, N).
ccl_alike_paths(Ns) :- findall(N, ccl_alike_path_of(Ns, N), Ps0), sort(Ps0, Ps), nb_setval('$ccl_alike_paths', Ps).
%% some path to N names nothing that the program has: `::N' where no unit of the file declares an N, `A::N' where the program's
%% namespace A has none. Such a text is no program, or the name is a header's, which is not read here: what it names stays as it is
ccl_alike_lost_path(N) :- nb_getval('$ccl_alike_lost', Ls), memberchk(N, Ls).
ccl_alike_find_lost_paths(Ns) :-
    findall(A - N, ccl_alike_path_to(Ns, none, A, N), Ps0), sort(Ps0, Ps),
    (   Ps == [] -> Ls = []
    ;   findall(A, member(A - _, Ps), As0), sort(As0, As),
        findall(D, ( member(A, As), ccl_alike_scope_name(Ns, A, D) ), Ds0), sort(Ds0, Ds),
        findall(N, ( member(A - N, Ps), memberchk(space(A), Ds), \+ memberchk(A - N, Ds) ), Ls) ),
    nb_setval('$ccl_alike_lost', Ls).
%% each path A::N, with the name before the `::', or `::' where none is
ccl_alike_path_to([tok(_, '::', _), tok(id, N, _)|_], P, A, N) :- ( P = name(A) -> true ; P \== '>', A = '::' ).
ccl_alike_path_to([g(_, Is, _)|_], _, A, N) :- ccl_alike_path_to(Is, none, A, N).
ccl_alike_path_to([T|Ns], P, A, N) :-
    ( T = tok(id, W, _) -> Q = name(W) ; T = tok(_, W, _) -> Q = W ; P == decltype -> Q = '>' ; Q = none ),
    ccl_alike_path_to(Ns, Q, A, N).
%% what the file has, and what each namespace A of the program has where no type is an A too
ccl_alike_scope_name(Ns, '::', D) :- !, ( D = space('::') ; ccl_alike_file_name(Ns, N), D = '::' - N ).
ccl_alike_scope_name(Ns, A, D) :-
    \+ ccl_alike_a_type_named([Ns], A), ccl_alike_list_in(Ns, L),
    append(_, [tok(_, namespace, _), tok(id, A, _), g(tok(_, '{', _), Is, _)|_], L),
    ( D = space(A) ; ccl_alike_file_name(Is, N), D = A - N ).
ccl_alike_file_name(Ns, N) :- ccl_alike_units(Ns, Us), member(U, Us), ccl_alike_unit_name(U, N).
%% a unit's names, a namespace's own, a class's that is only declared, and what an extern "C", an unnamed or an inline namespace
%% holds
ccl_alike_unit_name(U, N) :- ccl_alike_declared(U, N).
ccl_alike_unit_name(U, N) :-
    append(H, [tok(_, K, _), tok(id, N, _)|R], U), memberchk(K, [namespace, struct, union, class]),
    \+ member(tok(_, using, _), H), ( K == namespace ; R = [tok(_, ';', _)] ).
ccl_alike_unit_name(U, N) :-
    append(H, [g(tok(_, '{', _), Is, _)|_], U),
    ( H = [tok(_, extern, _)|_] ; H = [tok(_, namespace, _)] ; H = [tok(_, inline, _), tok(_, namespace, _)|_] ), !,
    ccl_alike_file_name(Is, N).
ccl_alike_twice(Ns) :-
    ccl_alike_all_declared(Ns, Ds, []), msort(Ds, Es), findall(N, append(_, [N, N|_], Es), Ts), sort(Ts, Us),
    nb_setval('$ccl_alike_twice', Us).
ccl_alike_all_declared(Ns, Ds, R) :-
    ccl_alike_units(Ns, Us), findall(N, ( member(U, Us), ccl_alike_declared(U, N) ), Ms), append(Ms, D1, Ds),
    ccl_alike_all_inner(Ns, D1, R).
ccl_alike_all_inner([], R, R).
ccl_alike_all_inner([g(_, Is, _)|Ns], Ds, R) :- !, ccl_alike_all_declared(Is, Ds, D1), ccl_alike_all_inner(Ns, D1, R).
ccl_alike_all_inner([_|Ns], Ds, R) :- ccl_alike_all_inner(Ns, Ds, R).
%% N is M where it stands bare; P are the nodes before, the nearest first, back to a `;'. After a using that brings an N
%% the name is that one, to the end of its block
ccl_alike_rename([], _, _, _, []).
ccl_alike_rename([T|Ns], _, N, _, [T|Ns]) :- T = tok(_, using, _), ccl_alike_brings(Ns, N), !.
ccl_alike_rename([G|Ns], P, N, M, [G1|Ms]) :-
    G = g(O, Is, C), !,
    ( ccl_alike_has_own(G, P, N) -> G1 = G ; ccl_alike_rename(Is, [], N, M, Js), G1 = g(O, Js, C) ),
    ccl_alike_rename(Ns, [g(O, [], C)|P], N, M, Ms).
ccl_alike_rename([T|Ns], P, N, M, [T1|Ms]) :-
    T = tok(K, W, L), ( W == N, ccl_alike_bare(P, N, Ns) -> T1 = tok(K, M, L) ; T1 = T ), ccl_alike_nearer(T, P, P1),
    ccl_alike_rename(Ns, P1, N, M, Ms).
ccl_alike_brings([tok(_, '::', _), tok(id, N, _), tok(_, ';', _)|_], N).
ccl_alike_brings([T|Ns], N) :- T \= tok(_, ';', _), ccl_alike_brings(Ns, N).
ccl_alike_rename_units([], _, _, []).
ccl_alike_rename_units([U|Us], N, M, [V|Vs]) :- ccl_alike_rename(U, [], N, M, V), ccl_alike_rename_units(Us, N, M, Vs).
ccl_alike_nearer(T, P, P1) :- ( T = tok(_, ';', _) -> P1 = [] ; P1 = [T|P] ).
%% no member, no label; after struct and its like, and before `::', only where N is a type
ccl_alike_bare(P, N, Ns) :-
    \+ ( P = [tok(_, W, _)|_], ( memberchk(W, ['::', '.', '->', goto]) ; memberchk(W, [struct, class, union, enum]), \+ nb_getval('$ccl_alike_tag', N) ) ),
    \+ ( Ns = [tok(_, '::', _)|_], \+ nb_getval('$ccl_alike_tag', N) ), \+ ( P == [], Ns = [tok(_, ':', _)|_] ).
%% a class whose member N is, or a scoped enumeration that has an N: the name there is another
ccl_alike_has_own(g(O, Is, _), P, N) :-
    O = tok(_, '{', _), ccl_alike_kind(O, P, K), memberchk(K, [class, unnamed]),
    (   member(tok(_, enum, _), P) ->
        member(tok(_, C, _), P), memberchk(C, [class, struct]), ccl_alike_enumerator(Is, N)
    ;   ccl_alike_units(Is, Us), member(U, Us), ccl_alike_declared(U, N) ), !.
ccl_alike_ends_member(X) :- ( X = g(tok(_, '[', _), _, _) ; X = tok(_, W, _), memberchk(W, [';', ',', '=', ':']) ), !.
%% the types the program defines or names; a type before a declarator is known by its last word
ccl_alike_find_types(Ns) :- ccl_alike_types_in(Ns, Ts0, []), sort(Ts0, Ts), nb_setval('$ccl_alike_types', Ts).
ccl_alike_types_in([], R, R).
ccl_alike_types_in([g(_, Is, _)|Ns], Ts, R) :- !, ccl_alike_types_in(Is, Ts, T1), ccl_alike_types_in(Ns, T1, R).
ccl_alike_types_in([tok(_, K, _)|Ns], Ts, R) :-
    memberchk(K, [struct, class, union, enum]),
    ( Ns = [tok(_, K1, _), tok(id, N, _)|_], memberchk(K1, [class, struct]) ; Ns = [tok(id, N, _)|_] ), !, Ts = [N|T1],
    ccl_alike_types_in(Ns, T1, R).
ccl_alike_types_in([tok(_, using, _), tok(id, N, _), tok(_, '=', _)|Ns], [N|Ts], R) :- !, ccl_alike_types_in(Ns, Ts, R).
ccl_alike_types_in([tok(_, typedef, _)|Ns], Ts, R) :-
    append(H, [tok(_, ';', _)|_], Ns), last(H, tok(id, N, _)), !, Ts = [N|T1], ccl_alike_types_in(Ns, T1, R).
ccl_alike_types_in([_|Ns], Ts, R) :- ccl_alike_types_in(Ns, Ts, R).
ccl_alike_a_type(tok(K, W, _)) :-
    ( K == id -> nb_getval('$ccl_alike_types', Ts), memberchk(W, Ts) ; ccl_alike_type_word(W) ), !.
ccl_alike_type_last(A) :- last(A, T), ccl_alike_a_type(T), !.
%% a name that the program declares and that is no type, alone or at a path's end
ccl_alike_find_objects(Ns) :- ccl_alike_all_declared(Ns, Ds0, []), sort(Ds0, Ds), nb_setval('$ccl_alike_objects', Ds).
ccl_alike_an_object(E) :-
    last(E, tok(id, N, _)), \+ ( member(T, E), \+ ( T = tok(id, _, _) ; T = tok(_, '::', _) ) ),
    nb_getval('$ccl_alike_objects', Ds), memberchk(N, Ds), \+ ccl_alike_a_type(tok(id, N, 0)).
%% a const type of integers: the object is a constant expression by its name, as the reference is
ccl_alike_only_const(A) :-
    member(tok(_, const, _), A),
    \+ ( member(tok(_, W, _), A), \+ memberchk(W, [const, auto, static, constexpr, int, unsigned, signed, long, short, char, bool]) ).
%% a number, or an enumerator that nothing else in the program is
ccl_alike_find_enumerators(Ns) :-
    ccl_alike_all_declared(Ns, Ds0, []), msort(Ds0, Ds),
    ccl_alike_doubled(Ds, Ts), findall(N, ccl_alike_enumerator_in(Ns, N), Es0), sort(Es0, Es1), ccl_ord_minus(Es1, Ts, Es),
    nb_setval('$ccl_alike_enumerators', Es).
%% ... the names that are declared twice, of the sorted ones (1.6.196): the declared names were searched for a pair of each enumerator,
%% 16 million steps for 4,000 of them
ccl_alike_doubled([N, N1|Ns], Ts) :- !, ( N == N1 -> Ts = [N|Ts1] ; Ts = Ts1 ), ccl_alike_doubled([N1|Ns], Ts1).
ccl_alike_doubled(_, []).
ccl_alike_enumerator_in(Ns, N) :-
    append(_, [tok(_, enum, _)|R], Ns), \+ ( R = [tok(_, C, _)|_], memberchk(C, [class, struct]) ),
    append(H, [G|_], R), G = g(tok(_, '{', _), Is, _), !, \+ member(tok(_, ';', _), H), ccl_alike_enumerator(Is, N).
ccl_alike_enumerator_in(Ns, N) :- ccl_alike_last_unit(Ns, Ns, R), member(g(_, Is, _), R), ccl_alike_enumerator_in(Is, N).
%% ... what stands after a list's last `;' (1.6.196): the list was searched for an `enum' again from each `;' of it on
ccl_alike_last_unit([], R, R).
ccl_alike_last_unit([T|Ns], R0, R) :- ( T = tok(_, ';', _) -> R1 = Ns ; R1 = R0 ), ccl_alike_last_unit(Ns, R1, R).
%% ... each name that an enumerator without a scope has: it hides a type of that name ([basic.scope.hiding]/2)
ccl_alike_an_enumerator(N) :- nb_getval('$ccl_alike_all_enumerators', Es), memberchk(N, Es).
ccl_alike_find_all_enumerators(Ns) :-
    findall(N, ( ccl_alike_list_in(Ns, L), append(_, [tok(_, enum, _)|R], L), \+ ( R = [tok(_, C, _)|_], memberchk(C, [class, struct]) ), append(H, [g(tok(_, '{', _), Is, _)|_], R), \+ member(tok(_, ';', _), H), \+ member(g(tok(_, '{', _), _, _), H), ccl_alike_enumerator(Is, N) ), Es0),
    sort(Es0, Es), nb_setval('$ccl_alike_all_enumerators', Es).
ccl_alike_a_value(E) :-
    ( E = tok(int, _, _) -> true ; E = tok(id, N, _), nb_getval('$ccl_alike_enumerators', Es), memberchk(N, Es) ).
%% the type a unit defines by a name
ccl_alike_defines(U, N) :-
    append(_, [tok(_, K, _)|R], U), memberchk(K, [enum, struct, union, class]),
    ( R = [tok(_, K1, _)|R0], memberchk(K1, [class, struct]) -> true ; R0 = R ), !, R0 = [tok(id, N, _)|R1],
    R1 = [X|_], ( X = g(tok(_, '{', _), _, _) ; X = tok(_, ':', _) ).
ccl_alike_union_end(U) :- append(_, [tok(_, union, _), g(_, _, _), tok(_, ';', _)], U).
%% the type T is M in each unit: every T up to the object's declaration, after it where a type alone may stand
ccl_alike_retag([], _, _, []).
ccl_alike_retag([U|Us], T, M, [V|Vs]) :-
    nb_setval('$ccl_alike_tag', T),
    (   ccl_alike_declarator(U, T) ->
        (   append(A, [D|R], U), D = tok(id, T, _), last(A, P), ccl_alike_typed(P) ->
            ccl_alike_rename(A, [], T, M, A1), ccl_alike_tag_in(R, T, T, M, R1), append(A1, [D|R1], V)
        ;   ccl_alike_tag_in(U, none, T, M, V) ), ccl_alike_tagged(Us, T, M, Vs)
    ;   ccl_alike_rename(U, [], T, M, V), ccl_alike_retag(Us, T, M, Vs) ).
ccl_alike_tagged([], _, _, []).
ccl_alike_tagged([U|Us], T, M, [V|Vs]) :- ccl_alike_tag_in(U, none, T, M, V), ccl_alike_tagged(Us, T, M, Vs).
ccl_alike_tag_in([], _, _, _, []).
ccl_alike_tag_in([g(O, Is, C)|Ns], _, T, M, [g(O, Js, C)|Ms]) :-
    !, ccl_alike_tag_in(Is, none, T, M, Js), ccl_alike_tag_in(Ns, none, T, M, Ms).
ccl_alike_tag_in([tok(K, W, L)|Ns], P, T, M, [tok(K, V, L)|Ms]) :-
    (   W == T, ( memberchk(P, [struct, class, union, enum]) ; P \== '::', Ns = [tok(_, '::', _)|_] ) -> V = M
    ;   V = W ), ccl_alike_tag_in(Ns, W, T, M, Ms).
%% a namespace that has a member of its own name, and its name in the units after it
ccl_alike_has_name(Is, N) :- ccl_alike_units(Is, Us), member(U, Us), ccl_alike_declared(U, N), !.
%% a path inside it begins at the member where that is a type, else at the namespace
%% each path from the namespace N goes by its alias M, declared before them; none, no alias. Inside the namespace, opened again,
%% its member is what N names, and so is a type N of any scope there
ccl_alike_aliased(Us, N, M, [[tok(kw, namespace, L), tok(id, M, L), tok(p, '=', L), tok(id, N, L), tok(p, ';', L)]|Vs]) :-
    Us = [U|_], ccl_alike_first_line(U, L), \+ ccl_alike_a_type_named(Us, N), ccl_alike_alias_units(Us, N, M, Vs),
    Vs \== Us.
ccl_alike_a_type_named(Us, N) :-
    member(U, Us),
    (   append(_, [tok(_, K, _), tok(id, N, _)|_], U), memberchk(K, [struct, class, union, enum, typename])
    ;   member(g(_, Is, _), U), ccl_alike_a_type_named([Is], N) ), !.
ccl_alike_alias_units([], _, _, []).
ccl_alike_alias_units([U|Us], N, M, [V|Vs]) :-
    ( U = [tok(_, namespace, _), tok(id, N, _), g(_, _, _)|_] -> V = U ; ccl_alike_alias_in(U, none, N, M, V) ),
    ccl_alike_alias_units(Us, N, M, Vs).
ccl_alike_alias_in([], _, _, _, []).
ccl_alike_alias_in([g(O, Is, C)|Ns], _, N, M, [g(O, Js, C)|Ms]) :-
    !, ccl_alike_alias_in(Is, none, N, M, Js), ccl_alike_alias_in(Ns, ')', N, M, Ms).
ccl_alike_alias_in([tok(K, W, L)|Ns], P, N, M, [tok(K, V, L)|Ms]) :-
    ( W == N, P \== '::', Ns = [tok(_, '::', _)|_] -> V = M ; V = W ), ccl_alike_alias_in(Ns, W, N, M, Ms).
ccl_alike_name_word(W) :-
    atom(W),
    \+ memberchk(W, ['(', ')', '{', '}', '[', ']', ',', ';', '=', '+', '-', '*', '/', '&', '|', !, '<', '>', '?', ':', return, '&&', '||', '==', '!=', '<<', '>>']).
%% the words Ws with a `&' before them that takes their address
ccl_alike_addressed(U, Ws) :-
    append(P, [tok(_, '&', _)|R], U),
    \+ ( last(P, T), ( T = tok(id, _, _) ; T = tok(int, _, _) ; T = tok(_, W, _), ccl_alike_type_word(W) ; T = g(_, _, _) ) ),
    ccl_alike_begins(Ws, R), !.
ccl_alike_addressed(U, Ws) :- member(g(_, Is, _), U), ccl_alike_addressed(Is, Ws), !.
ccl_alike_begins([], _).
ccl_alike_begins([W|Ws], [tok(_, W, _)|R]) :- ccl_alike_begins(Ws, R).
%% ... or a decltype asks what they are, or stands before the object they make, or an index follows them
ccl_alike_asked(U, Ws) :- ccl_alike_addressed(U, Ws), !.
ccl_alike_asked(U, Ws) :-
    append(_, [tok(_, decltype, _), g(_, Is, _)|R], U), ( ccl_alike_within(Is, Ws) ; ccl_alike_within(R, Ws) ), !.
ccl_alike_asked(U, Ws) :-
    append(P, R, U), ccl_alike_begins(Ws, R), length(Ws, K), length(Bs, K), append(Bs, [g(tok(_, '[', _), _, _)|_], R),
    \+ last(P, tok(_, '::', _)), !.
ccl_alike_asked(U, Ws) :- member(g(_, Is, _), U), ccl_alike_asked(Is, Ws), !.
ccl_alike_within(Is, Ws) :- append(_, R, Is), ccl_alike_begins(Ws, R), !.
ccl_alike_within(Is, Ws) :- member(g(_, Js, _), Is), ccl_alike_within(Js, Ws), !.
%% the namespaces the program has
ccl_alike_find_spaces(Ns) :-
    findall(N, append(_, [tok(_, namespace, _), tok(id, N, _), g(tok(_, '{', _), _, _)|_], Ns), Ss0), sort(Ss0, Ss),
    nb_setval('$ccl_alike_spaces', Ss).
%% each N::M in U, a namespace's member; each ::M, the file's
ccl_alike_path_of_space(U, N, M) :-
    \+ U = [tok(_, using, _)|_], \+ U = [tok(_, namespace, _)|_], nb_getval('$ccl_alike_spaces', Ss), Ss \== [],
    ccl_alike_path_at(U, Ss, N, M).
ccl_alike_path_at(U, Ss, N, M) :-
    append(P, [tok(id, N, _), tok(_, '::', _), tok(id, M, _)|R], U), memberchk(N, Ss),
    \+ ( last(P, tok(_, Q, _)), memberchk(Q, ['::', using, namespace]) ), \+ R = [tok(_, '::', _)|_].
ccl_alike_path_at(U, Ss, N, M) :- member(g(_, Is, _), U), ccl_alike_path_at(Is, Ss, N, M).
ccl_alike_path_of_file(U, M) :- \+ U = [tok(_, using, _)|_], ccl_alike_file_path(U, M).
ccl_alike_file_path(U, M) :-
    append(P, [tok(_, '::', _), tok(id, M, _)|R], U),
    \+ ( last(P, tok(_, Q, _)), ( ccl_alike_name_word(Q) ; memberchk(Q, ['>', using, namespace]) ) ),
    \+ append(_, [tok(_, decltype, _), g(_, _, _)], P), \+ R = [tok(_, '::', _)|_].
ccl_alike_file_path(U, M) :- member(g(_, Is, _), U), ccl_alike_file_path(Is, M).
%% M is a name of the file that no list, no parameter and no class of the program has too
ccl_alike_only_there(M, Out) :-
    memberchk(M, Out), \+ memberchk(own(M), Out), nb_getval('$ccl_alike_twice', Ds), \+ memberchk(M, Ds),
    nb_getval('$ccl_alike_parameters', Ps), \+ memberchk(M, Ps).
ccl_alike_find_parameters(Ns) :-
    findall(N, ( ccl_alike_round(Ns, G), ccl_alike_parameters(G, Ds), member(N, Ds) ), Ps0), sort(Ps0, Ps),
    nb_setval('$ccl_alike_parameters', Ps).
ccl_alike_round(Ns, G) :- member(G1, Ns), G1 = g(tok(_, O, _), Is, _), ( O == '(', G = G1 ; ccl_alike_round(Is, G) ).
%% no unit says M bare
ccl_alike_unused(Us, M) :- nb_setval('$ccl_alike_tag', M), \+ ( member(U, Us), ccl_alike_says(U, [], M) ).
ccl_alike_says([g(_, Is, _)|_], _, M) :- ccl_alike_says(Is, [], M).
ccl_alike_says([tok(_, M, _)|Ns], P, M) :- ccl_alike_bare(P, M, Ns).
ccl_alike_says([T|Ns], P, M) :- ccl_alike_nearer(T, P, P1), ccl_alike_says(Ns, P1, M).
%% how much of a path's uses a rule takes: where an address is taken, where a type is asked too, or all
ccl_alike_mode(K, K).
ccl_alike_fits(addressed, U, Ws) :- ccl_alike_addressed(U, Ws).
ccl_alike_fits(asked, U, Ws) :- ccl_alike_asked(U, Ws).
ccl_alike_fits(any, _, _).
%% the units that fit, with the bare name; the path stays right in the others
ccl_alike_off_paths([], _, _, _, []).
ccl_alike_off_paths([U|Us], K, N, M, [V|Vs]) :-
    ( ccl_alike_fits(K, U, [N, '::', M]) -> ccl_alike_off(U, none, N, M, V) ; V = U ),
    ccl_alike_off_paths(Us, K, N, M, Vs).
ccl_alike_off_files([], _, _, []).
ccl_alike_off_files([U|Us], K, M, [V|Vs]) :-
    ( ccl_alike_fits(K, U, ['::', M]) -> ccl_alike_offf(U, ';', M, V) ; V = U ), ccl_alike_off_files(Us, K, M, Vs).
ccl_alike_off([], _, _, _, []).
ccl_alike_off([g(O, Is, C)|Ns], _, N, M, [g(O, Js, C)|Ms]) :-
    !, ccl_alike_off(Is, none, N, M, Js), ccl_alike_off(Ns, none, N, M, Ms).
ccl_alike_off([tok(_, N, _), tok(_, '::', _), T|Ns], P, N, M, [T|Ms]) :-
    T = tok(_, M, _), P \== '::', \+ Ns = [tok(_, '::', _)|_], !, ccl_alike_off(Ns, M, N, M, Ms).
ccl_alike_off([T|Ns], _, N, M, [T|Ms]) :- T = tok(_, W, _), ccl_alike_off(Ns, W, N, M, Ms).
ccl_alike_offf([], _, _, []).
ccl_alike_offf([g(O, Is, C)|Ns], P, M, [g(O, Js, C)|Ms]) :-
    !, ccl_alike_offf(Is, ';', M, Js), ( P == decltype -> Q = P ; Q = ')' ), ccl_alike_offf(Ns, Q, M, Ms).
ccl_alike_offf([tok(_, '::', _), T|Ns], P, M, [T|Ms]) :-
    T = tok(_, M, _), \+ ccl_alike_name_word(P), \+ P == '>', \+ Ns = [tok(_, '::', _)|_], !,
    ccl_alike_offf(Ns, M, M, Ms).
ccl_alike_offf([T|Ns], _, M, [T|Ms]) :- T = tok(_, W, _), ccl_alike_offf(Ns, W, M, Ms).
%% a class's body with a member function
ccl_alike_functions(g(_, Is, _)) :-
    append(_, [tok(id, _, _), g(tok(_, '(', _), _, _), X|_], Is),
    ( X = g(tok(_, '{', _), _, _) ; X = tok(_, W, _), memberchk(W, [const, noexcept, ';', override, '->']) ), !.
%% ... or with a class inside it that has one
ccl_alike_inner_functions(g(_, Is, _)) :-
    append(_, [tok(_, K, _)|R], Is), memberchk(K, [struct, union, class]), ( R = [G|_] ; R = [tok(id, _, _), G|_] ),
    G = g(tok(_, '{', _), _, _), ( ccl_alike_functions(G) ; ccl_alike_inner_functions(G) ), !.
%% the enumeration that U defines by a name
ccl_alike_enum_tag(U, N) :-
    append(_, [tok(_, enum, _)|R0], U), ( R0 = [tok(_, K, _)|R1], memberchk(K, [class, struct]) -> true ; R1 = R0 ),
    R1 = [tok(id, N, _)|R2], member(g(tok(_, '{', _), _, _), R2), !.
%% N is `enum N' where it stands as a type: nothing that it could be an object of before it, and after it a name, a `*' or
%% its like, or the end of a cast
ccl_alike_keyed([], _, []).
ccl_alike_keyed([U|Us], N, [V|Vs]) :- ccl_alike_key_in(U, [], N, V), ccl_alike_keyed(Us, N, Vs).
ccl_alike_key_in([], _, _, []).
ccl_alike_key_in([T|Ns], _, N, [T|Ns]) :- T = tok(_, using, _), ccl_alike_brings(Ns, N), !.
ccl_alike_key_in([G|Ns], P, N, [G1|Ms]) :-
    G = g(O, Is, C), !, ( ccl_alike_has_own(G, P, N) -> G1 = G ; ccl_alike_key_in(Is, [], N, Js), G1 = g(O, Js, C) ),
    ccl_alike_key_in(Ns, [g(O, [], C)|P], N, Ms).
ccl_alike_key_in([T|Ns], P, N, Ms) :-
    T = tok(_, W, L),
    ( W == N, ccl_alike_bare(P, N, Ns), ccl_alike_as_type(P, Ns) -> Ms = [tok(kw, enum, L), T|Ms1] ; Ms = [T|Ms1] ),
    ccl_alike_nearer(T, P, P1), ccl_alike_key_in(Ns, P1, N, Ms1).
ccl_alike_as_type(P, Ns) :-
    \+ ( P = [tok(K, W, _)|_], ( K == id ; memberchk(W, ['*', '&', '&&', '>', int, char, long, short, unsigned, signed, float, double, bool, void, auto, operator, typename, goto]) ) ),
    (   Ns == []
    ;   Ns = [tok(K1, W1, _)|_], ( K1 == id ; memberchk(W1, ['*', '&', '&&', '>', ',', const, volatile]) ) ), !.
%% ... and none of that name
ccl_alike_no_name_in(g(_, Is, _), N) :- \+ member(tok(id, N, _), Is).
ccl_alike_no_typedef(P) :- \+ member(tok(_, typedef, _), P).
%% a name that no program has: one with `__' in it is the implementation's ([lex.name]/3)
ccl_alike_fresh(N, M) :-
    ( nb_current('$ccl_alike_fresh', I0) -> true ; I0 = 0 ), I is I0 + 1, nb_setval('$ccl_alike_fresh', I),
    atomic_list_concat([N, I], '__', M1),
    ( nb_current('$ccl_alike_taken', Ws), memberchk(M1, Ws) -> ccl_alike_fresh(N, M) ; M = M1 ).
%% ... that stands for the program's N: whoever is told of it is told of N (written/2, shown/2)
ccl_alike_other(N, M) :-
    ccl_alike_fresh(N, M), ( nb_current('$ccl_alike_made', L) -> true ; L = [] ),
    ( memberchk(N - N0, L) -> N1 = N0 ; N1 = N ), nb_setval('$ccl_alike_made', [M - N1|L]).
ccl_alike_before(Ns) :-
    ccl_alike_twice(Ns), ccl_alike_paths(Ns), ccl_alike_find_spaces(Ns), ccl_alike_find_types(Ns),
    ccl_alike_find_objects(Ns), ccl_alike_find_enumerators(Ns), ccl_alike_find_parameters(Ns),
    ccl_alike_find_things(Ns), ccl_alike_find_declared(Ns), ccl_alike_find_all_enumerators(Ns),
    ccl_alike_find_lost_paths(Ns).
ccl_alike_unit(tag, body, Out, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), B, X|R], Ns), memberchk(K, [struct, union, class]),
    B = g(tok(p, '{', _), _, _), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P), \+ ccl_alike_torn(B),
    \+ memberchk(vague(yes), Out), ccl_alike_fresh(t, T), append(P, [tok(kw, K, L), tok(id, T, L), B, X|R], Ms).
ccl_alike_unit(tag, unnamed, Out, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), B, X|R], Ns), memberchk(K, [struct, union, class]),
    B = g(tok(p, '{', _), _, _), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P), \+ ccl_alike_torn(B),
    \+ memberchk(vague(yes), Out), ccl_alike_fresh(t, T), append(P, [tok(kw, K, L), tok(id, T, L), B, X|R], Ms).
ccl_alike_unit(apart, body, Out, U, Us, [U1], Us1) :-
    ccl_alike_declares(U, Ds), member(N, Ds), ccl_alike_own_name(U, N), \+ ccl_alike_lost_path(N),
    ccl_alike_once_here(Us, N, Out), \+ ccl_alike_names_outer(U, N), ccl_alike_by_itself(U, Us, N),
    \+ ccl_alike_two_kinds(U, Us, N), \+ ccl_alike_shared(U, Out), ccl_alike_path_in([U|Us], N), ccl_alike_other(N, M),
    ccl_alike_a_tag(U, N), ccl_alike_rename(U, [], N, M, U1), ccl_alike_rename_units(Us, N, M, Us1).
ccl_alike_unit(apart, body, _, [tok(kw, for, L), H|S], Us, [[tok(kw, for, L), H1|S1]], Us) :-
    H = g(tok(p, '(', _), _, _), ccl_alike_for_names(H, Ds), member(N, Ds), \+ ccl_alike_lost_path(N),
    ccl_alike_path_in([[H|S]], N), ccl_alike_other(N, M), ccl_alike_a_tag([], N),
    ccl_alike_rename([H], [], N, M, [H1]), ccl_alike_rename(S, [], N, M, S1).
ccl_alike_unit(apart, file, _, Ns, Us, [Ms], Us) :-
    append(A, [P, g(tok(p, '{', L), B, tok(p, '}', _))], Ns), P = g(tok(p, '(', _), _, _), ccl_alike_parameters(P, Ds),
    member(N, Ds), \+ ccl_alike_lost_path(N), ccl_alike_path_in([[P|B]], N), ccl_alike_other(N, M),
    ccl_alike_a_tag([], N), ccl_alike_rename([P], [], N, M, [P1]), ccl_alike_rename(B, [], N, M, B1),
    append(A, [P1, g(tok(p, '{', L), B1, tok(p, '}', L))], Ms).
ccl_alike_unit(apart, space, _, Ns, Us, [Ms], Us) :-
    append(A, [P, g(tok(p, '{', L), B, tok(p, '}', _))], Ns), P = g(tok(p, '(', _), _, _), ccl_alike_parameters(P, Ds),
    member(N, Ds), \+ ccl_alike_lost_path(N), ccl_alike_path_in([[P|B]], N), ccl_alike_other(N, M),
    ccl_alike_a_tag([], N), ccl_alike_rename([P], [], N, M, [P1]), ccl_alike_rename(B, [], N, M, B1),
    append(A, [P1, g(tok(p, '{', L), B1, tok(p, '}', L))], Ms).
ccl_alike_unit(apart, class, _, Ns, Us, [Ms], Us) :-
    append(A, [P, g(tok(p, '{', L), B, tok(p, '}', _))], Ns), P = g(tok(p, '(', _), _, _), ccl_alike_parameters(P, Ds),
    member(N, Ds), \+ ccl_alike_lost_path(N), ccl_alike_path_in([[P|B]], N), ccl_alike_other(N, M),
    ccl_alike_a_tag([], N), ccl_alike_rename([P], [], N, M, [P1]), ccl_alike_rename(B, [], N, M, B1),
    append(A, [P1, g(tok(p, '{', L), B1, tok(p, '}', L))], Ms).
ccl_alike_unit(enum_apart, body, Out, U, Us, [U1], Us1) :-
    ccl_alike_enum_names(U, Ds), member(N, Ds), \+ ccl_alike_lost_path(N), ccl_alike_again([U|Us], N, Out),
    \+ memberchk(vague(yes), Out), ccl_alike_once_here(Us, N, Out), ccl_alike_by_itself(U, Us, N),
    \+ ccl_alike_names_outer(U, N), \+ ccl_alike_two_kinds(U, Us, N), ccl_alike_other(N, M), ccl_alike_a_tag(U, N),
    ccl_alike_rename(U, [], N, M, U1), ccl_alike_rename_units(Us, N, M, Us1).
ccl_alike_unit(defined, body, _, Ns, Us, [[tok(kw, K, L), tok(id, T, L), B, tok(p, ';', L)]], [Ms|Us]) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), tok(id, T, _), B, X|R], Ns),
    memberchk(K, [struct, union, class]), B = g(tok(p, '{', _), _, _), ccl_alike_objects(X, R),
    ccl_alike_no_typedef(P), \+ ccl_alike_a_thing(T), \+ ccl_alike_torn(B), ccl_alike_complete(B),
    append(P, [tok(id, T, L), X|R], Ms).
ccl_alike_unit(defined, file, _, Ns, Us, [[tok(kw, K, L), tok(id, T, L), B, tok(p, ';', L)]], [Ms|Us]) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), tok(id, T, _), B, X|R], Ns),
    memberchk(K, [struct, union, class]), B = g(tok(p, '{', _), _, _), ccl_alike_objects(X, R),
    ccl_alike_no_typedef(P), \+ ccl_alike_a_thing(T), \+ ccl_alike_torn(B), ccl_alike_complete(B),
    append(P, [tok(id, T, L), X|R], Ms).
ccl_alike_unit(defined, space, _, Ns, Us, [[tok(kw, K, L), tok(id, T, L), B, tok(p, ';', L)]], [Ms|Us]) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), tok(id, T, _), B, X|R], Ns),
    memberchk(K, [struct, union, class]), B = g(tok(p, '{', _), _, _), ccl_alike_objects(X, R),
    ccl_alike_no_typedef(P), \+ ccl_alike_a_thing(T), \+ ccl_alike_torn(B), ccl_alike_complete(B),
    append(P, [tok(id, T, L), X|R], Ms).
ccl_alike_unit(defined, body, Out, Ns, Us, [[tok(kw, K, L), tok(id, T, L), B, tok(p, ';', L)]], [Ms|Us]) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), tok(id, T, _), B, X|R], Ns),
    memberchk(K, [struct, union, class]), B = g(tok(p, '{', _), _, _), ccl_alike_objects(X, R),
    ccl_alike_no_typedef(P), ccl_alike_a_thing(T), \+ memberchk(vague(yes), Out), \+ ccl_alike_torn(B),
    ccl_alike_complete(B), append(P, [tok(kw, K, L), tok(id, T, L), X|R], Ms).
ccl_alike_unit(defined, file, Out, Ns, Us, [[tok(kw, K, L), tok(id, T, L), B, tok(p, ';', L)]], [Ms|Us]) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), tok(id, T, _), B, X|R], Ns),
    memberchk(K, [struct, union, class]), B = g(tok(p, '{', _), _, _), ccl_alike_objects(X, R),
    ccl_alike_no_typedef(P), ccl_alike_a_thing(T), \+ memberchk(vague(yes), Out), \+ ccl_alike_torn(B),
    ccl_alike_complete(B), append(P, [tok(kw, K, L), tok(id, T, L), X|R], Ms).
ccl_alike_unit(defined, space, Out, Ns, Us, [[tok(kw, K, L), tok(id, T, L), B, tok(p, ';', L)]], [Ms|Us]) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), tok(id, T, _), B, X|R], Ns),
    memberchk(K, [struct, union, class]), B = g(tok(p, '{', _), _, _), ccl_alike_objects(X, R),
    ccl_alike_no_typedef(P), ccl_alike_a_thing(T), \+ memberchk(vague(yes), Out), \+ ccl_alike_torn(B),
    ccl_alike_complete(B), append(P, [tok(kw, K, L), tok(id, T, L), X|R], Ms).
ccl_alike_unit(function, body, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(P, [tok(kw, K, L), tok(id, T, _), g(tok(p, '{', _), B, tok(p, '}', _))|R], Ns),
    memberchk(K, [struct, union, class]), \+ ccl_alike_functions(g(none, B, none)),
    ccl_alike_inner_functions(g(none, B, none)), \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), tok(id, T, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L))|R], Ms).
ccl_alike_unit(function, file, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(P, [tok(kw, K, L), tok(id, T, _), g(tok(p, '{', _), B, tok(p, '}', _))|R], Ns),
    memberchk(K, [struct, union, class]), \+ ccl_alike_functions(g(none, B, none)),
    ccl_alike_inner_functions(g(none, B, none)), \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), tok(id, T, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L))|R], Ms).
ccl_alike_unit(function, space, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(P, [tok(kw, K, L), tok(id, T, _), g(tok(p, '{', _), B, tok(p, '}', _))|R], Ns),
    memberchk(K, [struct, union, class]), \+ ccl_alike_functions(g(none, B, none)),
    ccl_alike_inner_functions(g(none, B, none)), \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), tok(id, T, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L))|R], Ms).
ccl_alike_unit(function, class, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(P, [tok(kw, K, L), tok(id, T, _), g(tok(p, '{', _), B, tok(p, '}', _))|R], Ns),
    memberchk(K, [struct, union, class]), \+ ccl_alike_functions(g(none, B, none)),
    ccl_alike_inner_functions(g(none, B, none)), \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), tok(id, T, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L))|R], Ms).
ccl_alike_unit(function, body, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), g(tok(p, '{', _), B, tok(p, '}', _)), X|R], Ns),
    memberchk(K, [struct, union, class]), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P),
    \+ ccl_alike_functions(g(none, B, none)), ccl_alike_inner_functions(g(none, B, none)),
    \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L)), X|R], Ms).
ccl_alike_unit(function, file, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), g(tok(p, '{', _), B, tok(p, '}', _)), X|R], Ns),
    memberchk(K, [struct, union, class]), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P),
    \+ ccl_alike_functions(g(none, B, none)), ccl_alike_inner_functions(g(none, B, none)),
    \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L)), X|R], Ms).
ccl_alike_unit(function, space, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), g(tok(p, '{', _), B, tok(p, '}', _)), X|R], Ns),
    memberchk(K, [struct, union, class]), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P),
    \+ ccl_alike_functions(g(none, B, none)), ccl_alike_inner_functions(g(none, B, none)),
    \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L)), X|R], Ms).
ccl_alike_unit(function, class, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), g(tok(p, '{', _), B, tok(p, '}', _)), X|R], Ns),
    memberchk(K, [struct, union, class]), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P),
    \+ ccl_alike_functions(g(none, B, none)), ccl_alike_inner_functions(g(none, B, none)),
    \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L)), X|R], Ms).
ccl_alike_unit(function, unnamed, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(P, [tok(kw, K, L), g(tok(p, '{', _), B, tok(p, '}', _)), X|R], Ns),
    memberchk(K, [struct, union, class]), ccl_alike_no_word(X, ';'), ccl_alike_no_typedef(P),
    \+ ccl_alike_functions(g(none, B, none)), ccl_alike_inner_functions(g(none, B, none)),
    \+ ccl_alike_torn(g(none, B, none)), ccl_alike_fresh(f, F),
    append(P, [tok(kw, K, L), g(tok(p, '{', L), [tok(kw, static, L), tok(kw, void, L), tok(id, F, L), g(tok(p, '(', L), [], tok(p, ')', L)), tok(p, ';', L)|B], tok(p, '}', L)), X|R], Ms).
ccl_alike_unit(key, body, Out, U, Us, [U], Us1) :-
    nb_current('$ccl_lang', cpp), ccl_alike_enum_tag(U, N), ccl_alike_once_here(Us, N, Out), \+ ccl_alike_a_thing(N),
    \+ ccl_alike_an_enumerator(N), ccl_alike_a_tag([], N), ccl_alike_keyed(Us, N, Us1).
ccl_alike_unit(tag_apart, body, Out, U, Us, [U1], Us1) :-
    nb_current('$ccl_lang', cpp), \+ memberchk(vague(yes), Out), ccl_alike_defines(U, T), \+ ccl_alike_lost_path(T),
    member(V, Us), \+ ccl_alike_union_end(V), ccl_alike_declarator(V, T), ccl_alike_other(T, M),
    ccl_alike_retag([U|Us], T, M, [U1|Us1]).
ccl_alike_unit(alias, file, _, [tok(kw, namespace, L), tok(id, N, _), g(tok(p, '{', _), Is, tok(p, '}', _))], Us, [[tok(kw, namespace, L), tok(id, N, L), g(tok(p, '{', L), Is, tok(p, '}', L))]], Us1) :-
    nb_current('$ccl_lang', cpp), ccl_alike_has_name(Is, N), ccl_alike_other(N, M), ccl_alike_aliased(Us, N, M, Us1).
ccl_alike_unit(using, body, Out, U, Us, [[tok(kw, using, L), tok(id, N, L), tok(p, '::', L), tok(id, M, L), tok(p, ';', L)]], [U1|Us1]) :-
    nb_current('$ccl_lang', cpp), ccl_alike_first_line(U, L), ccl_alike_path_of_space(U, N, M),
    \+ ccl_alike_lost_path(M), ccl_alike_mode(K, asked), ccl_alike_fits(K, U, [N, '::', M]), \+ memberchk(own(M), Out),
    ccl_alike_unused([U|Us], M), ccl_alike_off_paths([U|Us], K, N, M, [U1|Us1]).
ccl_alike_unit(using, body, Out, U, Us, [[tok(kw, using, L), tok(p, '::', L), tok(id, M, L), tok(p, ';', L)]], [U1|Us1]) :-
    nb_current('$ccl_lang', cpp), ccl_alike_first_line(U, L), ccl_alike_path_of_file(U, M), \+ ccl_alike_lost_path(M),
    ccl_alike_mode(K, asked), ccl_alike_fits(K, U, ['::', M]), \+ memberchk(own(M), Out), ccl_alike_unused([U|Us], M),
    ccl_alike_off_files([U|Us], K, M, [U1|Us1]).
ccl_alike_unit(bare, body, Out, U, Us, [U1], Us) :-
    nb_current('$ccl_lang', cpp), ccl_alike_path_of_file(U, M), ccl_alike_only_there(M, Out),
    \+ ccl_alike_lost_path(M), ccl_alike_mode(K, asked), ccl_alike_fits(K, U, ['::', M]),
    ccl_alike_off_files([U], K, M, [U1]).
ccl_alike_unit(ref_init, body, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(A, [tok(p, '&', L), tok(id, R, _), g(tok(p, '(', _), Ns1, tok(p, ')', _)), tok(p, ';', _)], Ns),
    ccl_alike_element(Ns1, E, []), ccl_alike_type_last(A), ccl_alike_an_object(E), append(E, [tok(p, ';', L)], Ms1),
    append(A, [tok(p, '&', L), tok(id, R, L), tok(p, '=', L)|Ms1], Ms).
ccl_alike_unit(ref_init, file, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(A, [tok(p, '&', L), tok(id, R, _), g(tok(p, '(', _), Ns1, tok(p, ')', _)), tok(p, ';', _)], Ns),
    ccl_alike_element(Ns1, E, []), ccl_alike_type_last(A), ccl_alike_an_object(E), append(E, [tok(p, ';', L)], Ms1),
    append(A, [tok(p, '&', L), tok(id, R, L), tok(p, '=', L)|Ms1], Ms).
ccl_alike_unit(ref_init, space, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(A, [tok(p, '&', L), tok(id, R, _), g(tok(p, '(', _), Ns1, tok(p, ')', _)), tok(p, ';', _)], Ns),
    ccl_alike_element(Ns1, E, []), ccl_alike_type_last(A), ccl_alike_an_object(E), append(E, [tok(p, ';', L)], Ms1),
    append(A, [tok(p, '&', L), tok(id, R, L), tok(p, '=', L)|Ms1], Ms).
ccl_alike_unit(ref_init, body, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(A, [tok(p, '&', L), tok(id, R, _), g(tok(p, '{', _), Ns1, tok(p, '}', _)), tok(p, ';', _)], Ns),
    ccl_alike_element(Ns1, E, []), ccl_alike_type_last(A), ccl_alike_an_object(E), append(E, [tok(p, ';', L)], Ms1),
    append(A, [tok(p, '&', L), tok(id, R, L), tok(p, '=', L)|Ms1], Ms).
ccl_alike_unit(ref_init, file, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(A, [tok(p, '&', L), tok(id, R, _), g(tok(p, '{', _), Ns1, tok(p, '}', _)), tok(p, ';', _)], Ns),
    ccl_alike_element(Ns1, E, []), ccl_alike_type_last(A), ccl_alike_an_object(E), append(E, [tok(p, ';', L)], Ms1),
    append(A, [tok(p, '&', L), tok(id, R, L), tok(p, '=', L)|Ms1], Ms).
ccl_alike_unit(ref_init, space, _, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp),
    append(A, [tok(p, '&', L), tok(id, R, _), g(tok(p, '{', _), Ns1, tok(p, '}', _)), tok(p, ';', _)], Ns),
    ccl_alike_element(Ns1, E, []), ccl_alike_type_last(A), ccl_alike_an_object(E), append(E, [tok(p, ';', L)], Ms1),
    append(A, [tok(p, '&', L), tok(id, R, L), tok(p, '=', L)|Ms1], Ms).
ccl_alike_unit(value, body, Out, Ns, Us, [Ms], Us) :-
    nb_current('$ccl_lang', cpp), append(A, [tok(p, '&', L), tok(id, R, _), tok(p, '=', _), E, tok(p, ';', _)], Ns),
    ccl_alike_type_last(A), ccl_alike_only_const(A), ccl_alike_a_value(E), \+ ccl_alike_shared(A, Out),
    append(A, [tok(id, R, L), tok(p, '=', L), E, tok(p, ';', L)], Ms).
ccl_alike_key('&').
ccl_alike_key(class).
ccl_alike_key(for).
ccl_alike_key(namespace).
ccl_alike_key(struct).
ccl_alike_key(union).
ccl_alike_key('{').
ccl_alike_tail(_, _, _) :- fail.
ccl_alike_inner(_, _, _, _) :- fail.
