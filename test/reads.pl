%% test/reads.pl -- HOW EACH HEADER OF A FILE WAS READ (1.6.166), run by test/reads.sh.
%%
%%   CCL_READS_FILE=prog.c cocolog --local query "ensure_loaded('test/reads.pl'), rd_main"
%%
%% The file is read by the door, cicilang_ast/3, and each #include of its tree is a line, a header inside a header under it: the
%% header's path, the read that the tree holds -- raw (its text as it stands, no directive run), preprocessed, a C++ summary,
%% unreadable, cyclic --, whole or partial with the line where the read stopped, and what it declares: its typedefs, functions
%% and objects counted, and the first names of each. A header read raw holds its conditionals' every arm; one read preprocessed
%% holds the text of the headers that it includes. The Mac's gate keeps these lines for a C fixture that the compile gate failed
%% (test/mac.sh, MAC_KEEP): a name that a build did not find is then seen in its header's line, or not in it -- `intmax_t' over
%% Apple's <stdint.h> was a typedef of a name that no run expanded, in a header read raw (the mac job over 1.6.163).
:- use_module(library(cicilang)).

rd_main :- os_env('CCL_READS_FILE', F), catch(cicilang_ast(F, unit(Is), Rest), E, ( format("== ~w: the read threw ~q~n", [F, E]), fail )), !,
    ( Rest == [] -> W = whole ; Rest = [tok(_, _, L)|_] -> W = stopped(L) ; W = stopped ),
    format("== ~w: ~w~n", [F, W]), rd_items(Is, 1).
rd_main.
rd_items(Is, D) :- forall(member(I, Is), rd_item(I, D)).
rd_item(include(L, Spec, X), D) :- !, rd_spec(Spec, S), rd_indent(D), rd_file(L, S, X, D).
rd_item('$splice'(Is), D) :- !, rd_items(Is, D).
rd_item(extern_c(_, Is), D) :- !, rd_items(Is, D).
rd_item(_, _).
rd_file(L, S, file(P, How, U), D) :- !, rd_unit(U, W, Is), rd_counts(Is, Td, Fn, Ob, Names),
    format("~w:~w ~w ~w ~w -- ~w typedefs, ~w functions, ~w objects~w~n", [L, S, P, How, W, Td, Fn, Ob, Names]), D1 is D + 1, rd_items(Is, D1).
rd_file(L, S, X, _) :- format("~w:~w ~q~n", [L, S, X]).
rd_unit(unit(Is), whole, Is) :- !.
rd_unit(partial(unit(Is), line(L), near(F)), partial(stopped(L), farthest(F)), Is) :- !.
rd_unit(summary(F), summary(F), []) :- !.
rd_unit(U, W, []) :- ( atom(U) -> W = U ; functor(U, W, _) ).
rd_spec(system(N), S) :- !, atomic_list_concat(['<', N, '>'], S).
rd_spec(local(N), S) :- !, atomic_list_concat(['"', N, '"'], S).
rd_spec(next(X), S) :- !, rd_spec(X, S0), atom_concat('next ', S0, S).
rd_spec(X, X).
rd_indent(D) :- forall(between(1, D, _), write('  ')).
%% the header's own declarations: no item of a header inside it
rd_counts(Is, Td, Fn, Ob, Names) :-
    findall(N, ( member(typedef(_, Vs), Is), is_list(Vs), member(var(N, _, _), Vs), atom(N) ), Ts), length(Ts, Td),
    findall(N, ( member(function(_, _, _, N, _, _, _), Is), atom(N) ; member(declaration(_, _, _, Vs), Is), member(var(N, T, _), Vs), atom(N), rd_fn_type(T) ), Fs), length(Fs, Fn),
    findall(N, ( member(declaration(_, _, _, Vs), Is), member(var(N, T, _), Vs), atom(N), \+ rd_fn_type(T) ), Os), length(Os, Ob),
    rd_first(Ts, 6, T6), rd_first(Fs, 6, F6),
    ( T6 == [], F6 == [] -> Names = '' ; format(atom(Names), " (~w; ~w)", [T6, F6]) ).
rd_fn_type(T) :- compound(T), T = fn(_, _, _).
rd_first(L, N, F) :- length(L, K), ( K =< N -> F = L ; length(F, N), append(F, _, L) ).
