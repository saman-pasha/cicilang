%% cicilang -- library(ccl_format): format, print and println, the global
%% macros: in every file, without an include, like `:=' (the parser
%% registers this file at the start of every unit, ccl_standard_macros/0).
%%
%%   println("n = {} name = {name} again {0} p = {p}", n);
%%   s := format("{} + {} = {}", 1, 2, 3);
%%
%% The format string has Rust's holes: `{}' is the next argument, `{0}' the
%% argument at that index (from 0), `{name}' the variable of that name in
%% scope; `{{' and `}}' are braces. Each hole becomes the printf conversion
%% for the inferred type of its argument -- %d %u %ld %lu %lld %llu for the
%% integers, %c for a char, %g for a float or double, %s for a char pointer
%% or array, %p for another pointer -- and a struct (or a typedef of one) is
%% printed as `point_t { x: 1, y: 2.5 }', its members by their own types,
%% nested structs the same way. An argument whose type cannot be inferred or
%% formatted stops the read with cannot_format(Expr).
%%
%%   print(Fmt, Args...)    printf(Fmt', Args')                 a statement
%%   println(Fmt, Args...)  the same with a newline appended
%%   format(Fmt, Args...)   ({ char *b; asprintf(&b, Fmt', Args'); b; })
%%                          an expression of type char *, malloc'd
%%
%% These are DCG macros: the arguments are the list they parse. A predicate
%% named ccl_macro_X is the macro X, so `format' can be a macro although
%% format/2,3 is a builtin.
%%
%%   f(clone(p))            f(({ own T *c = malloc(sizeof(T)); *c = *p; c; }))
%%
%% clone(p), for `own T *p' (or any pointer): a fresh copy of what p points
%% to, a new owner, so a function with an own parameter takes the copy and p
%% stays the caller's (owner's rule). malloc must be declared (stdlib.h). A
%% struct with an own member is refused -- the copy would own the same memory
%% twice -- and so is anything that is not a pointer: cannot_clone(Expr).

ccl_macro_print(call(id(printf), [str(F)|Args])) --> [str(Fmt)], ccl_fmt_args(As), { ccl_fmt_compile(Fmt, As, F, Args) }.
ccl_macro_println(call(id(printf), [str(F)|Args])) --> [str(Fmt)], ccl_fmt_args(As), { ccl_fmt_compile(Fmt, As, F0, Args), append(F0, [10], F) }.
ccl_macro_format(stmt_expr(block([declaration(0, none, base([], [char]), [var(B, ptr([], base([], [char])), none)]),
                                  expr(0, call(id(asprintf), [addr(id(B)), str(F)|Args])),
                                  expr(0, id(B))]))) -->
    [str(Fmt)], ccl_fmt_args(As), { ccl_fmt_compile(Fmt, As, F, Args), ccl_gensym(fmt, B) }.
ccl_fmt_args([A|As]) --> [A], !, ccl_fmt_args(As).
ccl_fmt_args([]) --> [].

%% the format string -> pieces: lit(Codes) | next | index(N) | name(Atom)
ccl_fmt_compile(Fmt, As, F, Args) :-
    ccl_fmt_pieces(Fmt, Pieces),
    ccl_fmt_holes(Pieces, As, 0, F, Args).
ccl_fmt_pieces([], []).
ccl_fmt_pieces([0'{, 0'{|T], [lit([0'{])|Ps]) :- !, ccl_fmt_pieces(T, Ps).
ccl_fmt_pieces([0'}, 0'}|T], [lit([0'}])|Ps]) :- !, ccl_fmt_pieces(T, Ps).
ccl_fmt_pieces([0'{|T], [H|Ps]) :- !, ccl_fmt_hole(T, H, T1), ccl_fmt_pieces(T1, Ps).
ccl_fmt_pieces([0'%|T], [lit([0'%, 0'%])|Ps]) :- !, ccl_fmt_pieces(T, Ps).       % a literal % is %% to printf
ccl_fmt_pieces([C|T], [lit([C])|Ps]) :- ccl_fmt_pieces(T, Ps).
ccl_fmt_hole([0'}|T], next, T) :- !.
ccl_fmt_hole(T, H, Rest) :-
    ccl_fmt_upto_close(T, Inner, Rest),
    ( Inner \== [], ccl_fmt_digits(Inner) -> number_codes(N, Inner), H = index(N) ; atom_codes(A, Inner), H = name(A) ).
ccl_fmt_upto_close([0'}|T], [], T) :- !.
ccl_fmt_upto_close([C|T], [C|Cs], R) :- ccl_fmt_upto_close(T, Cs, R).
ccl_fmt_upto_close([], _, _) :- ccl_macro_error(unclosed_hole).
ccl_fmt_digits([]).
ccl_fmt_digits([D|Ds]) :- D >= 0'0, D =< 0'9, ccl_fmt_digits(Ds).

%% the holes -> conversions and arguments; Next counts the `{}'s
ccl_fmt_holes([], _, _, [], []).
ccl_fmt_holes([lit(Cs)|Ps], As, N, F, Args) :- !, ccl_fmt_holes(Ps, As, N, F1, Args), append(Cs, F1, F).
ccl_fmt_holes([next|Ps], As, N, F, Args) :- !,
    ( ccl_fmt_nth(N, As, E) -> true ; ccl_macro_error(no_argument(N)) ),
    N1 is N + 1, ccl_fmt_conv(E, C, A1), ccl_fmt_holes(Ps, As, N1, F1, Args1), append(C, F1, F), append(A1, Args1, Args).
ccl_fmt_holes([index(I)|Ps], As, N, F, Args) :- !,
    ( ccl_fmt_nth(I, As, E) -> true ; ccl_macro_error(no_argument(I)) ),
    ccl_fmt_conv(E, C, A1), ccl_fmt_holes(Ps, As, N, F1, Args1), append(C, F1, F), append(A1, Args1, Args).
ccl_fmt_holes([name(V)|Ps], As, N, F, Args) :-
    ccl_fmt_conv(id(V), C, A1), ccl_fmt_holes(Ps, As, N, F1, Args1), append(C, F1, F), append(A1, Args1, Args).
ccl_fmt_nth(0, [X|_], X) :- !.
ccl_fmt_nth(N, [_|T], X) :- N > 0, N1 is N - 1, ccl_fmt_nth(N1, T, X).

%% one argument -> its conversion (codes) and the C arguments it needs
ccl_fmt_conv(E, C, Args) :- ccl_fmt_typed(E, T), ( T == unknown -> ccl_fmt_unknown(E) ; ccl_fmt_conv_t(E, T, C, Args) ).
%% the argument's type, a class's data member in a member's body among them (1.6.73; ccl_cls_member_type/2, which the flag
%% '$ccl_fmt_cls' opens to the inference here alone)
ccl_fmt_typed(E, T) :- ( nb_current('$ccl_fmt_cls', F0) -> true ; F0 = no ), nb_setval('$ccl_fmt_cls', yes),
    ( catch(ccl_type_of(E, T0), X, ( nb_setval('$ccl_fmt_cls', F0), throw(X) )) -> nb_setval('$ccl_fmt_cls', F0), T = T0 ; nb_setval('$ccl_fmt_cls', F0), T = unknown ).
%% AN ARGUMENT THAT NAMES WHAT NOTHING DECLARES YET, IN C++ (1.6.70; [basic.lookup.unqual]/4): a value or a call of a name that
%% no declaration in scope, enumerator, member of the class or type names, outside a template's body, is clang++'s `use of
%% undeclared identifier 'later'' at its line -- the macro asks its type before the file's end, where a later declaration
%% of the name is read; in C a library function that nothing declares has clang's words of its own, and the macro's stay
ccl_fmt_unknown(E) :- ccl_lang(cpp), ( E = id(N) ; E = call(id(N), _) ), atom(N), \+ sub_atom(N, 0, _, _, '__builtin'), \+ ccl_use_in_tmpl, \+ ccl_use_known(N), !,
    ccl_here(F, L), atomic_list_concat(['use of undeclared identifier \'', N, '\''], M), throw(error(refusal(M, here(F, L)), _)).
%% ... AND IN C (1.6.72; C17 6.5.1/2, 6.5.2.2): the lowering's words of a name that nothing declares, `call to undeclared function
%% 'later'; ISO C99 and later do not support implicit function declarations', at C23 `use of undeclared identifier', a library
%% function's by the driver's table (dr_lib_fn/3), where the macro said `macro: cannot_format(call(id(later),[int(1)]))'
ccl_fmt_unknown(E) :- ccl_lang(c), ( E = id(N), K = value ; E = call(id(N), _), K = call ), atom(N), \+ sub_atom(N, 0, _, _, '__builtin'), \+ ccl_use_known(N), !,
    ccl_here(F, L), ( K == call, ( \+ ccl_c_at_least(23) ; dr_lib_fn(N, _, _) ) -> W = undeclared_call(N) ; W = undeclared_use(N) ),
    ( W = undeclared_call(_), dr_lib_fn(N, Ty, _) -> ccl_implicit_tail(Tl), Ps = ['call to undeclared library function \'', N, '\' with type ', Ty, Tl] ; dr_call_text(W, Ps) ),
    dr_parts_text(Ps, M),
    ( W = undeclared_call(_), dr_lib_fn(N, _, H) -> atomic_list_concat(['include the header <', H, '> or explicitly provide a declaration for \'', N, '\''], Nt), throw(error(refusal_noted(M, Nt, here(F, L)), _)) ; throw(error(refusal(M, here(F, L)), _)) ).   % ... with clang's note of its header (1.6.196)
ccl_fmt_unknown(E) :- ccl_macro_error(cannot_format(E)).
ccl_fmt_conv_t(E, T, "%s", [E]) :- ccl_fmt_string(T), !.
ccl_fmt_conv_t(E, T, "%c", [E]) :- ccl_resolve_type(T, base(_, [char])), !.
ccl_fmt_conv_t(E, T, "%g", [E]) :- ccl_is_float(T), !.
ccl_fmt_conv_t(E, T, C, [E]) :- ccl_is_integer(T), !, ccl_int_rank(T, R, U),
    ( R =< 3 -> ( U == true -> C = "%u" ; C = "%d" ) ; R == 4 -> ( U == true -> C = "%lu" ; C = "%ld" ) ; U == true -> C = "%llu" ; C = "%lld" ).
ccl_fmt_conv_t(E, T, "%p", [E]) :- ccl_is_pointer(T), !.
ccl_fmt_conv_t(E, T, C, Args) :- ccl_members_of(T, Ms), !,
    ccl_fmt_type_name(T, Name), atom_codes(Name, NC),
    ccl_fmt_members(Ms, E, MC, Args),
    append(NC, " { ", C0), append(C0, MC, C1), append(C1, " }", C).
ccl_fmt_conv_t(E, _, _, _) :- ccl_macro_error(cannot_format(E)).
ccl_fmt_string(T) :- ccl_resolve_type(T, T1), ( T1 = ptr(_, Q) ; T1 = arr(_, Q) ), ccl_resolve_type(Q, base(_, S)), memberchk(char, S), !.
ccl_fmt_type_name(base(_, [typedef(N)]), N) :- !.
ccl_fmt_type_name(base(_, [struct(N, _)]), N) :- N \== anon, !.
ccl_fmt_type_name(base(_, [union(N, _)]), N) :- N \== anon, !.
ccl_fmt_type_name(_, struct).
ccl_fmt_members([], _, [], []).
ccl_fmt_members([member(_, anon, _)|Ms], E, C, Args) :- !, ccl_fmt_members(Ms, E, C, Args).
ccl_fmt_members([member(MT, M, _)|Ms], E, C, Args) :-
    atom_codes(M, MC), ccl_fmt_conv_t(member(E, M), MT, C1, A1),
    ccl_fmt_members(Ms, E, C2, A2),
    ( C2 == [] -> Sep = [] ; Sep = ", " ),
    append(MC, ": ", C0), append(C0, C1, C01), append(C01, Sep, C012), append(C012, C2, C), append(A1, A2, Args).

%% ---- clone --------------------------------------------------------------------
%% an instance's object is cloned by its instance's `<name>_clone' (0.274): `w := clone(v);' over a vector<int>
ccl_macro_clone(E, R) :- ccl_inst_call(clone, E, [], R), !.
%% an instance's object that has no _clone is refused by the name of the function, in C++ too (0.309), where the
%% call by name leaves a name to the desugaring and the clone was `cannot_clone(E)' -- a unique_ptr is not copied
ccl_macro_clone(E, _) :- catch(ccl_inst_call_type(E, TN), _, fail), !,
    ccl_iop_fail([TN, ' has no function clone: its type macro defines no ', TN, '_clone']).
ccl_macro_clone(E, stmt_expr(block([declaration(0, none, Base, [var(C, ptr([own], PT), call(id(malloc), [sizeof_type(PT)]))]),
                                    expr(0, assign('=', deref(id(C)), deref(E))),
                                    expr(0, id(C))]))) :-
    ccl_type_of(E, T),
    ( ccl_resolve_type(T, ptr(_, PT0)) -> true ; ccl_macro_error(cannot_clone(E)) ),
    ( ccl_has_own_member(PT0) -> ccl_macro_error(cannot_clone_own_members(E)) ; true ),
    ( ccl_declared(malloc, _) -> true ; ccl_macro_error(clone_needs_malloc) ),
    ccl_clone_pointee(PT0, PT), ccl_base_of(PT, Base), ccl_gensym(clone, C).
ccl_clone_pointee(base(Q0, S), base(Q, S)) :- !, ccl_clone_del(own, Q0, Q).       % the copy is own on the pointer
ccl_clone_pointee(T, T).
ccl_clone_del(_, [], []).
ccl_clone_del(X, [X|T], T1) :- !, ccl_clone_del(X, T, T1).
ccl_clone_del(X, [Y|T], [Y|T1]) :- ccl_clone_del(X, T, T1).
