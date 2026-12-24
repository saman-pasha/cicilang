%% cicilang -- the reader's gate, as a cocolog program: one process, every
%% header parsed once, every check a Prolog goal over the AST. Run by
%% test/reader.sh, which sets CCL_TEST_ROOT and CICILI and adds, in the
%% shell, the checks that need a second process (the knowledge base as the
%% cache). Each check prints `ok   Name' or `FAIL Name'; the last line is
%% GREEN or RED.
%%
%%   CCL_TEST_ROOT=<this repo> cocolog --embed <the store> query "ensure_loaded('test/reader.pl'), reader_main"
%% (never `run test/reader.pl main': under a store, `run' consults the program into it)

:- use_module(library(cicilang)).
:- use_module(library(os)).
:- use_module(library(process)).

reader_main :-
    setup,
    t_checks, t_real,
    nb_getval('$t_fails', N),
    ( N =:= 0 -> write('GREEN: reader (one process)') ; write('RED: '), write(N), write(' failure(s)') ), nl.

%% setup/0 alone, then one check by name, runs it on its own:
%%   cocolog --local query "ensure_loaded('test/reader.pl'), setup, k72"
setup :-
    nb_setval('$t_fails', 0), nb_setval('$t_err', none),
    os_env('CCL_TEST_ROOT', Root), atom_concat(Root, '/test/c/', C), nb_setval('$t_cdir', C),
    ( once(catch(os_env('CCL_TEST_TMP', T), _, fail)), T \== '' -> true ; T = '/tmp/cicilang-reader-scratch', t_sh(mkdir, ['-p', T]) ),
    nb_setval('$t_tmp', T).

%% ---- the harness ------------------------------------------------------------
section(S) :- write('-- '), write(S), nl.
check(Name, Goal) :-
    nb_setval('$t_err', none),
    (   \+ \+ catch(Goal, E, (nb_setval('$t_err', E), fail))   % \+ \+: cocolog reclaims the heap on backtracking only, so a check's garbage goes here, not into the next check's peak
    ->  write('ok   '), write(Name), nl
    ;   nb_getval('$t_fails', N), N1 is N + 1, nb_setval('$t_fails', N1),
        write('FAIL '), write(Name), nl,
        ( nb_getval('$t_err', E), E \== none -> write('     error '), write(E), nl ; true ) ).
c(Name, Path) :- nb_getval('$t_cdir', C), atom_concat(C, Name, Path).
tmp(D) :- nb_getval('$t_tmp', D).                       % the wrapper's scratch directory, writable
%% a copy of a fixture, and a touch 50 ms later: time_file/2 answers a file's time to the nanosecond since cocolog
%% 2.12.2 (whole seconds before, and the wait was 1.1 s), and Linux stamps a file from its coarse clock, a tick a few ms
copy(From, To) :- t_sh(cp, [From, To]).
touch(F) :- proc_sleep(50), t_sh(touch, [F]).
%% a command's run, its words quoted: t_sh/2, never sh/2, which library(process) defines (1.6.11, cocolint's N1): one
%% namespace, so the two were one predicate, the library's clause first, and each call ran its command bare before it
t_sh(Cmd, Args) :- t_sh_line([Cmd|Args], Line), once(catch(proc_run(Line, 20000, _, 0), _, fail)).
t_sh_line([], '').
t_sh_line([A|As], L) :- t_sh_line(As, L0), atomic_list_concat(['\'', A, '\' ', L0], L).
%% a sample's unit, read once per process
%% a fixture read at C's own level (-std=c23), the read kept apart from the C17 one
unit_c(Name, Std, U) :-
    c(Name, P), atomic_list_concat(['$t_unit_c', Std, ':', P], K),
    (   once(nb_current(K, U0)) -> U = U0
    ;   nb_setval('$ccl_c_std', Std), cicilang_ast(P, U0), nb_setval('$ccl_c_std', 17), nb_setval(K, U0), U = U0 ).
unit(Name, U) :-
    c(Name, P), atom_concat('$t_unit:', P, K),
    (   once(nb_current(K, U0)) -> U = U0
    ;   cicilang_ast(P, U0), nb_setval(K, U0), U = U0 ).
fn_body(Name, F, B) :- unit(Name, unit(Is)), member(function(_, _, _, F, _, _, block(B)), Is).
codes_atom(S, A) :- atom_codes(A, S).

%% ---- the checks --------------------------------------------------------------
%% EACH CHECK IS ITS OWN CLAUSE, so its variables are its own: two checks in
%% one clause would share a variable of the same name, and the second would
%% have to unify one file's AST with the first's. (Clauses, not facts driven
%% by findall/3: consulting 71 goal-carrying facts into an embedded store
%% segfaults cocolog.)

k1 :- check('cicilang_ast/2 reads the file and answers a unit of 3 items',
    ( unit('hello.c', unit(Is)), length(Is, 3) )).

k2 :- check('a directive that is not an include is kept whole',
    ( unit('rich.c', unit(Is)), member(directive(5, '#define LIMIT 10'), Is) )).

k3 :- check('main is a function at its line, returning int, taking void',
    ( unit('hello.c', unit(Is)), member(function(5, none, base([], [int]), main, [], false, _), Is) )).

k4 :- check('its body: a call with a string (10 codes, ending in newline), then return 0',
    ( fn_body('hello.c', main, [expr(6, call(id(printf), [str(S), _])), return(7, int(0))]), length(S, 10), last(S, 10) )).

k5 :- check('cicilang_ast/3 leaves nothing when the whole file parses',
    ( c('hello.c', P), cicilang_ast(P, _, []) )).

k6 :- check('<stdio.h> resolves to a file on the toolchain\'s path and is read',
    ( unit('hello.c', unit([include(2, system('stdio.h'), file(P, How, unit(_)))|_])), sub_atom(P, _, _, 0, '/stdio.h'), memberchk(How, [raw, preprocessed]) )).

k7 :- check('and printf is declared somewhere under it',
    ( unit('hello.c', U), ccl_declares(U, printf, I), functor(I, declaration, _) )).

k8 :- check('and malloc under <stdlib.h>, as a function returning a pointer',
    ( unit('hello.c', U), ccl_declares(U, malloc, declaration(_, _, _, [var(malloc, fn(ptr(_, _), _, _), _)])) )).

%% the program's own header is the file's text (1.6.196, pp_stream_include/5): its tokens are the file's run's, `preprocessed'
k9 :- check('a quoted include is found beside the file and read where its #include stands, its directives run',
    ( c('local.h', LH), unit('uses.c', unit([include(1, local('local.h'), file(LH, preprocessed, unit([typedef(1, _)])))|_])) )).

k10 :- check('and its typedef makes \'Parcel * p = 0;\' a declaration in the includer',
    ( fn_body('uses.c', f, [I|_]), functor(I, declaration, _) )).

k11 :- check('a header that is nowhere is missing, and the file still reads',
    unit('missing.c', unit([include(1, local('nope.h'), missing), declaration(2, _, _, _)]))).

k12 :- check('a cycle of headers with no include guard is refused at the two hundredth, in clang\'s words',
    ( c('a.h', AH), c('cyc.c', P), catch(( cicilang_ast(P, _), fail ), error(refusal('#include nested too deeply', here(AH, 1)), _), true) )).

k13 :- check('the toolchain\'s inclusion path comes from the SDK\'s and LLVM\'s conventional places, no tool run',
    ( ccl_include_path(Ds), length(Ds, N), N > 1 )).

k14 :- check('after hello.c, its headers are in the store, one clause per item',
    ( unit('hello.c', _), ccl_kb_ready, '$ccl_ast'(P, _, meta(included(_), N, _)), sub_atom(P, _, _, 0, '/stdio.h'), N > 0 )).

k15 :- check('and hello.c itself, read whole, keyed by its time and the reader\'s version',
    ( c('hello.c', P), '$ccl_ast'(P, key(st(T, F), V), meta(top, 3, Ds)), findall(H, member(H-key(_, _), Ds), [_, _]), time_file(P, T), ccl_file_fold(P, F), ccl_reader_version(RV), ( V == RV ; ccl_kb_key(P, key(_, V)), V \== RV ) )).   % ... the root's too where one is set, a Mac's $SDKROOT (1.6.176)

k16 :- check('a cached read is the same AST as a fresh one',
    ( c('rich.c', P), cicilang_ast(P, A), ccl_kb_forget_file(P), cicilang_ast(P, B), A == B )).

k17 :- check('a touched file is read again, not served stale',
    ( tmp(D), c('uses.c', U), c('local.h', H), atomic_list_concat([D, '/uses.c'], U2), copy(U, U2), copy(H, D),
            cicilang_ast(U2, _), '$ccl_ast'(U2, key(st(T0, F0), _), _), touch(U2), \+ ( ccl_kb_key(U2, K), '$ccl_ast'(U2, K, _) ), cicilang_ast(U2, _), '$ccl_ast'(U2, key(st(T1, F1), _), _), number(T0), T1 > T0, F1 == F0 )).   % the stamp is the time and the text's fold (1.6.193): the text is the same, the time alone makes the miss

k18 :- check('a changed macro file makes its includer\'s cached read a miss',
    ( tmp(D), c('macros.pl', M), c('uses_macros.c', UM), atomic_list_concat([D, '/uses_macros.c'], UM2), copy(M, D), copy(UM, UM2),
            cicilang_ast(UM2, _), ccl_kb_cached(UM2, top, _), atomic_list_concat([D, '/macros.pl'], M2), touch(M2), \+ ccl_kb_cached(UM2, top, _) )).

k19 :- check('the include node names the macro file and its predicates, DCG ones too',
    ( c('macros.pl', MP), unit('uses_macros.c', unit([include(1, local('macros.pl'), macros(MP, Ps))|_])),
            memberchk(macro(square, square, 2), Ps), memberchk(macro(swap, swap, 3), Ps), memberchk(macro(sum, sum, dcg), Ps) )).

k20 :- check('a macro at file scope: counter(hits); is a static int declaration',
    ( unit('uses_macros.c', unit(Is)), member(declaration(_, static, _, [var(hits, _, int(0))]), Is) )).

k21 :- check('a list result is spliced: pair(lo, hi); is two declarations',
    ( unit('uses_macros.c', unit(Is)), append(_, [declaration(_, _, _, [var(lo, _, int(1))]), declaration(_, _, _, [var(hi, _, int(2))])|_], Is) )).

k22 :- check('in an expression: square(a) is a * a',
    ( fn_body('uses_macros.c', f, B), member(return(_, bin('+', bin('*', id(a), id(a)), _)), B) )).

k23 :- check('a DCG macro parses its arguments: sum(a, 2, 3) folds to (a + 2) + 3',
    ( fn_body('uses_macros.c', f, B), member(return(_, bin('+', _, bin('+', bin('+', id(a), int(2)), int(3)))), B) )).

k24 :- check('as a statement: swap(a, b); is a block with a fresh temporary',
    ( fn_body('uses_macros.c', f, B), member(block([declaration(_, _, _, [var(T, _, id(a))]), expr(_, assign('=', id(a), id(b))), expr(_, assign('=', id(b), id(T)))]), B), sub_atom(T, 0, 4, _, tmp_) )).

k25 :- check('type inference: a parameter, the usual conversions, a member through a pointer and a typedef',
    ( fn_body('uses_macros.c', f, B),
            member(declaration(_, _, _, [var(t1, _, str(S1))]), B), codes_atom(S1, 'base([],[int])'),
            member(declaration(_, _, _, [var(t2, _, str(S2))]), B), codes_atom(S2, 'base([],[double])'),
            member(declaration(_, _, _, [var(t4, _, str(S4))]), B), codes_atom(S4, 'base([],[int])') )).

k26 :- check('and a call\'s return type combined with a long',
    ( fn_body('uses_macros.c', f, B), member(declaration(_, _, _, [var(t6, _, str(S))]), B), codes_atom(S, 'base([],[long])') )).

k27 :- check('the size of a struct, LP64: int + double = 16',
    ( fn_body('uses_macros.c', f, B), member(declaration(_, _, _, [var(sz, _, int(16))]), B) )).

k28 :- check('a macro that fails stops the read with its name and arguments',
    ( c('bad_macro.c', P), catch(cicilang_ast(P, _), error(E, _), true), E == macro_failed(boom, [int(1)]) )).

k29 :- check('a macro that throws reports the macro, its arguments and the ball',
    ( c('throwing_macro.c', P), catch(cicilang_ast(P, _), error(E, _), true), E == macro_error(bang, [int(1)], oops) )).

k79 :- check('a unit that expanded macros ends with what expanded where: swap(a, b) at line 12',
    ( unit('uses_macros.c', unit(Is)), append(_, ['$expansions'(Es)], Is), memberchk(expansion(12, swap, [id(a), id(b)]), Es) )).

k80 :- check('an error inside a macro names the call site and the macro: file, line 2, bang in throws.pl',
    ( c('throwing_macro.c', P), c('throws.pl', M), catch(cicilang_ast(P, _), error(macro_error(bang, [int(1)], oops), here(P, 2, in_macro(bang, M))), true) )).

k30 :- check('n := 42; is an int declaration with that initializer',
    ( fn_body('walrus.c', f, B), member(declaration(4, none, base([], [int]), [var(n, base([], [int]), int(42))]), B) )).

k31 :- check('d := n + 1.5; is a double, by the usual conversions',
    ( fn_body('walrus.c', f, B), member(declaration(_, _, _, [var(d, base([], [double]), _)]), B) )).

k32 :- check('q := &p; is a pointer to the typedef, and y := q->y; a double through it',
    ( fn_body('walrus.c', f, B), member(declaration(_, _, _, [var(q, ptr([], base([], [typedef(point_t)])), _)]), B), member(declaration(_, _, _, [var(y, base([], [double]), _)]), B) )).

k33 :- check('t := s; keeps the pointer type; c := k; drops the const: the new variable is its own',
    ( fn_body('walrus.c', f, B), member(declaration(_, _, _, [var(t, ptr([], base([], [char])), _)]), B), member(declaration(_, _, _, [var(c, base([], [int]), _)]), B) )).

k34 :- check('for (i := 0; ...) declares i in the for',
    ( fn_body('walrus.c', f, B), member(for(_, decl(base([], [int]), [var(i, base([], [int]), int(0))]), _, postinc(id(i)), _), B) )).

k35 :- check('g := 7; at file scope is a global int',
    ( unit('walrus.c', unit(Is)), member(declaration(2, none, base([], [int]), [var(g, _, int(7))]), Is) )).

k36 :- check('a right-hand side whose type is unknown is an error naming the variable, the file and the line',
    ( c('no_infer.c', P), catch(cicilang_ast(P, _), error(E, here(F, L)), true), E == cannot_infer(z, id(nothing)), F == P, L =:= 2 )).

k37 :- check('{ a, b } := p; binds the members by position, each a declaration by inference',
    ( fn_body('pattern.c', f, B), member(declaration(5, none, _, [var(a, base([], [int]), member(id(p), x))]), B), member(declaration(5, none, _, [var(b, base([], [double]), member(id(p), y))]), B) )).

k38 :- check('_ skips, field: name binds by name, a nested { } destructures a member, all through a pointer',
    ( fn_body('pattern.c', f, B), member(declaration(_, _, _, [var(x, base([], [int]), member(arrow(id(n), at), x))]), B),
            member(declaration(_, _, _, [var(nm, ptr([], base([const], [char])), arrow(id(n), name))]), B), \+ member(declaration(_, _, _, [var(next, _, _)]), B) )).

k39 :- check('a right-hand side that is not a variable is evaluated once, into a temporary',
    ( fn_body('pattern.c', f, B), append(_, [declaration(_, _, _, [var(T, base([], [typedef(point_t)]), call(id(make), []))]), declaration(_, _, _, [var(u, _, member(id(T), x))]), declaration(_, _, _, [var(v, _, member(id(T), y))])|_], B), sub_atom(T, 0, 4, _, tmp_) )).

k40 :- check('a pattern longer than the struct is an error naming the position',
    ( c('pattern_bad.c', P), catch(cicilang_ast(P, _), error(E, here(_, L)), true), E == no_member(position(3), base([], [typedef(point_t)])), L =:= 2 )).

k41 :- check('a field the struct has not is an error naming it',
    ( c('pattern_bad2.c', P), catch(cicilang_ast(P, _), error(E, _), true), E == no_member(zz, base([], [typedef(point_t)])) )).

k42 :- check('println: {} next, {name} by name, {0} by index, {p} a struct by its members, % kept, newline added',
    ( fn_body('fmt.c', main, B), member(expr(_, call(id(printf), [str(S), id(n), id(name), id(n), member(id(p), x), member(id(p), y)])), B),
            codes_atom(S, 'n = %d name = %s again %d p = point_t { x: %d, y: %g } 100%%\n') )).

k43 :- check('format is an expression of type char *: asprintf into a fresh buffer, in a statement expression',
    ( fn_body('fmt.c', main, B), member(declaration(_, _, _, [var(s, ptr([], base([], [char])), stmt_expr(block([declaration(_, _, _, [var(Buf, _, none)]), expr(_, call(id(asprintf), [addr(id(Buf)), str(S), int(1), int(2), int(3)])), expr(_, id(Buf))])))]), B),
            codes_atom(S, '%d + %d = %d') )).

k44 :- check('a struct inside a struct nests; unsigned long is %lu; {{ }} are braces',
    ( fn_body('fmt.c', main, B), member(expr(_, call(id(printf), [str(S), member(member(id(nd), at), x), member(member(id(nd), at), y), member(id(nd), name), member(id(nd), id)])), B),
            codes_atom(S, 'node { at: point_t { x: %d, y: %g }, name: %s, id: %lu } {braces}\n') )).

k45 :- check('a hole with no argument is an error with its place',
    ( c('fmt_bad.c', P), catch(cicilang_ast(P, _), error(macro_error(M, here(_, L)), _), true), M == no_argument(1), L =:= 1 )).

k46 :- check('a name not in scope cannot be formatted: clang\'s words of a name that nothing declares, at its line (1.6.72)',
    ( c('fmt_bad2.c', P), catch(cicilang_ast(P, _), error(refusal(M, here(F, L)), _), true), M == 'use of undeclared identifier \'nope\'', F == P, L =:= 1 )).

k47 :- check('point { int x; double y; } is the typedef of a struct with that tag and those members',
    unit('shorthand.c', unit([typedef(1, [var(point, base([], [struct(point, [member(base([], [int]), x, none), member(base([], [double]), y, none)])]), none)])|_]))).

k48 :- check('the name is a type inside its own members (node *next) and afterwards (point at); a trailing ; is fine',
    unit('shorthand.c', unit([_, typedef(2, [var(node, base([], [struct(node, [member(ptr([], base([], [typedef(node)])), next, none), member(base([], [typedef(point)]), at, none)])]), none)])|_]))).

k49 :- check('and the types serve a block: a declaration, and a pattern through them',
    ( fn_body('shorthand.c', f, B), member(declaration(_, _, base([], [typedef(point)]), [var(p, _, init(_))]), B), member(declaration(_, _, _, [var(a, base([], [int]), member(id(p), x))]), B) )).

k72 :- check('defer(f) { fclose(f); } is a statement over its named variables, with its block, where it stands',
    ( fn_body('defer.c', count_lines, B), member(defer(8, [id(f)], block([expr(8, call(id(fclose), [id(f)]))])), B),
            member(defer(12, [id(buf)], block([expr(12, call(id(free), [id(buf)]))])), B) )).

k73 :- check('and a call named defer without a block is still a call',
    ( fn_body('defer.c', g, [return(_, call(id(defer), [int(1), int(2)]))]) )).

k74 :- check('buf := malloc(max); is a void * -- malloc\'s prototype came from <stdlib.h>',
    ( fn_body('defer.c', count_lines, B), member(declaration(10, none, _, [var(buf, ptr([], base([], [void])), call(id(malloc), _))]), B) )).

k75 :- check('own char *b = move(a); -- own is a qualifier, move a node, in the reader',
    ( fn_body('run/owners.c', main, B), member(declaration(_, _, base([own], [char]), [var(b, ptr([], base([own], [char])), move(id(a)))]), B) )).

k76 :- check('an own parameter and an own return type',
    ( unit('run/owners.c', unit(Is)), member(function(_, static, _, take, [param(ptr([], base([own], [char])), s)], _, _), Is),
            member(function(_, static, ptr([], base([own], [char])), make, _, _, _), Is) )).

k77 :- check('every statement carries its line: the if, the while, the return in rich.c',
    ( fn_body('rich.c', main, B), member(while(32, _, _), B), member(if(Li, _, goto(Lg, done), none), B), Li =:= Lg, Li > 40, member(label(45, done, return(46, _)), B) )).

k78 :- check('a macro written in the short form gets the line of the call: swap(a, b); at line 12',
    ( fn_body('uses_macros.c', f, B), member(block([declaration(12, _, _, _), expr(12, assign('=', id(a), id(b))), _]), B) )).

k50 :- check('a typedef of a basic type',
    ( unit('rich.c', unit(Is)), member(typedef(_, [var(ulong, base([], [unsigned, long]), none)]), Is) )).

k51 :- check('a typedef of a struct with members',
    ( unit('rich.c', unit(Is)), member(typedef(_, [var(point_t, base([], [struct(point, Ms)]), none)]), Is), length(Ms, 2), Ms = [member(_, x, _)|_] )).

k52 :- check('an enum with a value',
    ( unit('rich.c', unit(Is)), member(declare(_, base([], [enum(color, Es)])), Is), member(enumerator('GREEN', int(5)), Es) )).

k53 :- check('a bitfield member and a self-pointer',
    ( unit('rich.c', unit(Is)), member(declare(_, base([], [struct(node, Ms)])), Is), member(member(ptr([], base([], [struct(node, none)])), next, none), Ms), member(member(_, flags, int(3)), Ms) )).

k54 :- check('a static function',
    ( unit('rich.c', unit(Is)), member(function(_, static, base([], [int]), square, [param(base([], [int]), n)], false, _), Is) )).

k55 :- check('a function-pointer parameter, inside out',
    ( unit('rich.c', unit(Is)), member(function(_, _, _, apply, [param(ptr([], fn(base([], [int]), [param(base([], [int]), anon)], false)), f), _], _, _), Is) )).

k56 :- check('a prototype is a declaration of a function type',
    ( unit('rich.c', unit(Is)), member(declaration(_, none, _, [var(apply, fn(_, _, _), none)]), Is) )).

k57 :- check('an array of pointers with a designated initializer',
    ( unit('rich.c', unit(Is)), member(declaration(_, none, base([const], [char]), [var(names, arr(int(4), ptr([], _)), init(L))]), Is), length(L, 3), last(L, item([at(int(3))], _)) )).   % the bound is one past the designator's index, taken at the read

k58 :- check('designators by field',
    ( unit('rich.c', unit(Is)), member(declaration(_, _, _, [var(origin, _, init([item([field(x)], int(0))|_]))]), Is) )).

k59 :- check('a float with an exponent, a hex integer, a char escape',
    ( unit('rich.c', unit(Is)), member(declaration(_, _, _, [var(ratio, _, float(1500.0))]), Is), member(declaration(_, _, _, [var(big, _, ulong(255))]), Is), member(declaration(_, _, _, [var(sep, _, chr(10))]), Is) )).

k60 :- check('the typedef name is a type from then on',
    ( fn_body('rich.c', main, B), member(declaration(_, none, base([], [typedef(point_t)]), _), B) )).

k61 :- check('for, if/else-if, continue, break, compound assignment',
    ( fn_body('rich.c', main, B), member(for(_, assign('=', id(i), int(0)), bin('<', id(i), int(10)), postinc(id(i)), block([if(_, _, continue(_), if(_, _, break(_), none)), expr(_, assign('+=', id(total), call(id(square), [id(i)])))])), B) )).   % LIMIT expanded

k62 :- check('while, do-while',
    ( fn_body('rich.c', main, B), member(while(_, bin('>', id(total), int(100)), expr(_, _)), B), member(do(_, block([expr(_, postinc(id(total)))]), bin('<', id(total), int(5))), B) )).

k63 :- check('switch with cases, a fallthrough and a default',
    ( fn_body('rich.c', main, B), member(switch(_, id(argc), block([case(_, int(1), expr(_, _)), break(_), case(_, int(2), default(_, expr(_, assign('=', id(total), neg(id(total))))))])), B) )).

k64 :- check('the conditional, casts, sizeof of a type and of an expression',
    ( fn_body('rich.c', main, B), member(expr(_, assign('=', id(total), cond(bin('>', id(argc), int(1)), cast(base([], [int]), id(ratio)), bin('+', cast(_, sizeof_type(base([], [typedef(point_t)]))), sizeof(member(id(p), x)))))), B) )).

k65 :- check('the operator levels: shift, or, and, unary not, xor',
    ( fn_body('rich.c', main, B), member(expr(_, assign('=', id(mask), bin('^', bin('&', bin('|', bin('<<', id(mask), int(2)), int(3)), bitnot(bin('<<', uint(1), int(4)))), int(15)))), B) )).

k66 :- check('member, address-of, arrow',
    ( fn_body('rich.c', main, B), member(expr(_, assign('=', arrow(member(id(n), next), flags), int(5))), B), member(expr(_, assign('=', member(id(n), next), addr(id(n)))), B) )).

k67 :- check('the comma operator, logical operators, goto and a label',
    ( fn_body('rich.c', main, B), member(expr(_, assign('=', id(i), comma(comma(id(total), id(mask)), int(3)))), B), member(if(_, not(bin('||', bin('&&', id(i), id(total)), not(id(mask)))), goto(_, done), none), B), member(label(_, done, return(_, _)), B) )).

k68 :- check('adjacent string literals are one string',
    ( fn_body('rich.c', main, B), member(expr(_, call(id(printf), [_, _, str(S)])), B), codes_atom(S, ab) )).

k69 :- check('cicilang_ast/3 answers the tokens from the first thing it could not read',
    ( c('bad.c', P), cicilang_ast(P, unit(Is), [tok(_, _, 3)|_]), length(Is, 2) )).

k70 :- check('cicilang_ast/2 makes that a syntax error naming the line, and where it gave up',
    ( c('bad.c', P), catch(cicilang_ast(P, _), error(E, _), true), E == syntax_error(cicilang_ast(P, line(3), near(3))) )).

k71 :- check('a lexical error names its line too',
    ( c('lex.c', P), catch(cicilang_ast(P, _), error(syntax_error(cicilang_ast(_, lexical, line(L))), _), true), L =:= 2 )).

k81 :- check('the tie, x tie y: on a member, a result, a parameter, a local, and after :=',
    ( unit('tie.c', unit(Is)),
      member(declare(_, base(_, [struct(list, Ms)])), Is), member(member(ptr([tie(head)|_], _), cur, none), Ms),
      member(declaration(_, _, _, [var(find, fn(ptr([tie(head)|_], _), _, _), none)]), Is),
      member(function(_, _, _, f, [param(_, head), param(ptr([tie(head)|_], _), cur)], _, block(B)), Is),
      member(declaration(_, _, _, [var(b, base([tie(a)|_], [double]), float(_))]), B),
      member(declaration(_, _, _, [var(c, base([tie(b)|_], [int]), id(a))]), B) )).

k82 :- check('#cocolog ... #end defines macros in place: a clause, a rule, a DCG rule, and the block stays an item',
    ( unit('cocolog.c', unit(Is)), member(cocolog(2, _), Is),
      fn_body('cocolog.c', f, B), member(return(_, bin('+', bin('*', id(a), int(2)), bin('*', id(a), id(a)))), B),
      fn_body('cocolog.c', g, B2), member(expr(_, call(id(puts), [str(S)])), B2), atom_codes(A, S), A == 'hi bob' )).

%% C TEXT (0.260; CCLLIB.md's phase 0.1): test/c/run/ctext.c over its ctext.pl, and test/c/uses_ctext.c, ctext_bad.c and
%% ctext_nohole.c over test/c/ctext.pl
k96 :- check('C text at file scope: vec_of(0); is the text\'s typedef and two functions, each at the call\'s line 4, @{N}_push a pasted name, own @T *data an own int pointer',
    ( unit('run/ctext.c', unit(Is)),
      append(_, [typedef(4, [var(vec_int, base([], [struct(vec_int, Ms)]), none)]),
                 function(4, static, base([], [void]), vec_int_push, [param(ptr([], base([], [typedef(vec_int)])), v), param(base([], [int]), x)], false, _),
                 function(4, static, base([], [int]), vec_int_at, [param(ptr([], base([const], [typedef(vec_int)])), v), param(base([], [typedef(size_t)]), i)], false, _)|_], Is),
      memberchk(member(ptr([], base([own], [int])), data, none), Ms) )).

k97 :- check('a type hole in sizeof(@T) is the type, and in a cast (@T *), and @T in the text\'s comment is no hole',
    ( unit('run/ctext.c', unit(Is)), member(function(_, _, _, vec_int_push, _, _, block(B)), Is), member(if(4, _, block(Then), none), B),
      member(expr(4, assign('=', arrow(id(v), data), cast(ptr([], base([], [int])), call(id(realloc), [arrow(id(v), data), bin('*', arrow(id(v), cap), sizeof_type(base([], [int])))])))), Then) )).

k98 :- check('C text as an expression: twice(a + 1) is (a + 1) * 2, the hole\'s AST in its place; quad(b), a text that calls twice twice, is b * 2 * 2',
    ( fn_body('run/ctext.c', main, B), member(expr(12, call(id(printf), As)), B),
      memberchk(bin('*', bin('+', id(a), int(1)), int(2)), As), memberchk(bin('*', bin('*', id(b), int(2)), int(2)), As) )).

k99 :- check('C text as statements: swap_any(a, b); is a block whose temporary is a fresh name (a name hole); repeat2(n++); is the statement hole twice',
    ( fn_body('run/ctext.c', main, B),
      member(block([declaration(9, none, base([], [int]), [var(T, base([], [int]), id(a))]), expr(9, assign('=', id(a), id(b))), expr(9, assign('=', id(b), id(T)))]), B), sub_atom(T, 0, 2, _, t_),
      member(block([expr(11, postinc(id(n))), expr(11, postinc(id(n)))]), B) )).

k100 :- check('the expansions that a text made name the program\'s arguments -- twice on b, and on b * 2 -- and no stand-in of a hole is left in the unit',
    ( unit('run/ctext.c', unit(Is)), append(_, ['$expansions'(Es)], Is),
      memberchk(expansion(12, twice, [id(b)]), Es), memberchk(expansion(12, twice, [bin('*', id(b), int(2))]), Es),
      findall(I, ( member(I, Is), I \= include(_, _, _) ), Own), term_to_atom(Own, A), \+ sub_atom(A, _, _, _, ccl_hole_) )).

k101 :- check('C text as a type name: const @T * over int * is a pointer to a const pointer to int, the qualifier joining the hole\'s type as a typedef\'s does (C17 6.7.8/3)',
    ( fn_body('uses_ctext.c', g, B), member(declaration(_, _, _, [var(t, _, str(S))]), B), codes_atom(S, 'ptr([],ptr([const],base([],[int])))') )).

k102 :- check('a hole in a literal is none ("@x and @{y}" with no hole bound), and the program\'s #define N 99 does not reach a text: @x + N is 1 + N',
    ( fn_body('uses_ctext.c', g, B), member(declaration(_, _, _, [var(s, _, str(S))]), B), codes_atom(S, '@x and @{y}'),
      member(return(_, bin('+', int(1), id('N'))), B) )).

k103 :- check('a text that does not read stops the read at the call, with the macro, its file and the text\'s own line: bad_items at line 2, the text\'s line 3',
    ( c('ctext_bad.c', P), c('ctext.pl', M), catch(cicilang_ast(P, _), error(macro_error(bad_items, [int(0)], error(ctext_error(T), _)), here(P, 2, in_macro(bad_items, M))), true),
      T == 'C text: the text does not read as file-scope items (its line 3)' )).

k104 :- check('a hole that Holes does not bind is refused by its name: C text: no hole @y',
    ( c('ctext_nohole.c', P), catch(cicilang_ast(P, _), error(macro_error(no_hole, [id(k)], error(ctext_error(T), _)), here(P, 2, _)), true), T == 'C text: no hole @y' )).

%% TYPE MACROS (0.261; CCLLIB.md's phases 0.2 to 0.4): test/c/run/tvector.c over its tvector.pl and tvhdr.h, and
%% tmacro_fail.c, tmacro_same.c and tmacro_typed.c over test/c/tmacro.pl
sub_t(X, X).
sub_t(X, T) :- compound(T), T =.. [_|As], member(A, As), sub_t(X, A).
top_items(Is, Ts) :- findall(T, ( member(I, Is), ( I = function(L, S, _, F, _, _, _) -> T = fn(L, S, F) ; I = typedef(L, [var(N, _, _)]) -> T = td(L, N) ) ), Ts).

k105 :- check('vector<T> in C: each instance -- its typedef and its functions -- stands at file scope before the first item that used it, once in the unit: vector<double> before sum, which main uses again; vector<point_t> and inplace<double, 8> before main',
    ( unit('run/tvector.c', unit(Is)), top_items(Is, Ts),
      Ts == [td(6, point_t), td(7, vector_double), fn(7, linkonce, vector_double_push), fn(7, linkonce, vector_double_at), fn(7, linkonce, vector_double_len),
             fn(7, linkonce, vector_double_drop), fn(7, linkonce, vector_double_from), fn(7, static, sum),
             td(18, vector_point_t), fn(18, linkonce, vector_point_t_push), fn(18, linkonce, vector_point_t_at), fn(18, linkonce, vector_point_t_len), fn(18, linkonce, vector_point_t_drop), fn(18, linkonce, vector_point_t_from),
             td(22, inplace_double_8), fn(12, none, main)] )).

k106 :- check('an instance that a header made stands in the header\'s unit, its functions linkonce, and the unit that includes it names it alone: vector<int> in tvhdr.h',
    ( unit('run/tvector.c', unit(Is)), member(include(_, local('tvhdr.h'), file(_, _, unit(Hs))), Is), top_items(Hs, Ts),
      Ts == [td(3, vector_int), fn(3, linkonce, vector_int_push), fn(3, linkonce, vector_int_at), fn(3, linkonce, vector_int_len), fn(3, linkonce, vector_int_drop), fn(3, linkonce, vector_int_from), fn(3, static, ivec_sum)],
      \+ member(typedef(_, [var(vector_int, _, _)]), Is) )).

k107 :- check('a value argument, inplace<double, 8>, is an array\'s bound; sizeof(vector<int>) and the cast (vector<int> *)0 name the instance made',
    ( unit('run/tvector.c', unit(Is)), member(typedef(_, [var(inplace_double_8, base([], [struct(inplace_double_8, Ms)]), none)]), Is),
      memberchk(member(arr(int(8), base([], [double])), a, none), Ms), fn_body('run/tvector.c', main, B),
      sub_t(sizeof_type(base([], [typedef(vector_int)])), B), sub_t(cast(ptr([], base([], [typedef(vector_int)])), int(0)), B) )).

k108 :- check('explicit types for a function macro: max<double>(3, 2.5) is the macro called with types([double]) first; max(4, 7) its other clause',
    ( fn_body('run/tvector.c', main, B), D = base([], [double]),
      sub_t(cond(bin('>', cast(D, int(3)), cast(D, float(2.5))), cast(D, int(3)), cast(D, float(2.5))), B), sub_t(cond(bin('>', int(4), int(7)), int(4), int(7)), B) )).

k109 :- check('a read that made or met an instance is kept in neither cache, the header\'s nor the file\'s, where a header that met none is',
    ( c('run/tvector.c', P), c('run/tvhdr.h', H), unit('run/tvector.c', _), ccl_kb_ready,
      \+ '$ccl_ast'(P, _, _), \+ '$ccl_ast'(H, _, _), \+ ccl_unit_cached(H, _, _), '$ccl_ast'(S, _, meta(included(_), _, _)), sub_atom(S, _, _, 0, '/stdlib.h') )).

k111 :- check('a header that the raw read does not take whole is read preprocessed, and its unit holds the instance that the raw attempt made and dropped: vector<long> in tvhdr2.h, once in the program',
    ( unit('run/tvector.c', unit(Is)), member(include(_, local('tvhdr2.h'), file(_, preprocessed, U)), Is), ( U = unit(Hs) ; U = partial(unit(Hs), _, _) ), !,
      member(typedef(_, [var(vector_long, _, _)]), Hs), findall(x, ( sub_t(T, Is), nonvar(T), T = typedef(_, [var(vector_long, _, _)]) ), Xs), length(Xs, 1) )).

%% AUTODROP (0.262; CCLLIB.md's phase 0.5): test/c/run/autodrop.c over its autodrop.pl, and test/c/run/tvector.c
k112 :- check('an instance\'s drop, <name>_drop(<name> *) among its items, has its parameter\'s pointee marked dying, as a C++ destructor\'s this',
    ( unit('run/tvector.c', unit(Is)), member(function(_, linkonce, base([], [void]), vector_double_drop, [param(ptr([], base([dying], [typedef(vector_double)])), v)], false, _), Is),
      member(function(_, linkonce, _, vector_point_t_drop, [param(ptr([], base([dying], [typedef(vector_point_t)])), v)], false, _), Is) )).

k113 :- check('a block\'s object of a type that has a drop is given zero where it has no initializer, and a defer of its drop follows its declaration, the object its mark',
    ( fn_body('run/tvector.c', main, B), V = base([], [typedef(vector_int)]),
      append(_, [declaration(13, none, V, [var(v, V, init([item([], int(0))]))]), defer(13, ['$autodrop'(v)], block([expr(13, call(id(vector_int_drop), [addr(id(v))]))]))|_], B),
      \+ ( member(D, B), D = defer(_, ['$autodrop'(b)], _) ) )).

k114 :- check('a parameter by value of a type that has a drop is the callee\'s: a defer of its drop at the body\'s head',
    ( fn_body('run/autodrop.c', take, [defer(_, ['$autodrop'(t)], block([expr(_, call(id(track_int_drop), [addr(id(t))]))]))|_]) )).

k115 :- check('an object named whole by value moves: an initializer, a call\'s argument and a return\'s value are move(...); a member read off it is not',
    ( fn_body('run/autodrop.c', main, B), fn_body('run/autodrop.c', pass, P),
      sub_t(var(n, _, move(id(m))), B), sub_t(call(id(take), [move(id(k))]), B), sub_t(return(_, move(id(t))), P),
      \+ sub_t(move(id(x)), B), sub_t(member(id(x), val), B) )).

k116 :- check('a for\'s object of a type that has a drop is a block\'s declaration around the loop, dropped where the loop ends',
    ( fn_body('run/autodrop.c', main, B), member(block([declaration(_, none, _, [var(f, _, _)]), defer(_, ['$autodrop'(f)], _), for(_, none, _, _, _)]), B) )).

k117 :- check('a later declaration of the name hides an autodropped object from the walk of the moves: an int named like it is not moved',
    ( unit('adshadow.c', unit(Is)), member(function(_, _, _, main, _, _, block(B)), Is),
      member(block(In), B), sub_t(call(id(use), [id(a)]), In), sub_t(call(id(take), [move(id(a))]), B) )).

%% LIST AND MAP LITERALS (0.263; CCLLIB.md's phase 0.6): test/c/run/literal.c over its literal.pl, and test/c/lit_*.c
k118 :- check('a literal at := with its types named is vector<T>: a call of vector_int_from over the compound literal of its elements and their count',
    ( fn_body('run/literal.c', main, B), I = base([], [int]),
      sub_t(call(id(vector_int_from), [compound_lit(arr(int(3), I), init([item([], int(5)), item([], int(3)), item([], int(9))])), int(3)]), B) )).

k119 :- check('a literal takes a declaration\'s declared type, its elements converted to the element type: [1, 2.5] of a vector<double>',
    ( fn_body('run/literal.c', main, B), D = base([], [double]),
      sub_t(call(id(vector_double_from), [compound_lit(arr(int(2), D), init([item([], int(1)), item([], float(2.5))])), int(2)]), B) )).

k120 :- check('a key: value literal at := with its types K:V named is map<K, V>: a call of map_int_double_from over its keys and its values',
    ( fn_body('run/literal.c', main, B), I = base([], [int]), D = base([], [double]),
      sub_t(call(id(map_int_double_from), [compound_lit(arr(int(2), I), init([item([], int(5)), item([], int(3))])), compound_lit(arr(int(2), D), init([item([], float(1.25)), item([], float(2.5))])), int(2)]), B) )).

k121 :- check('an empty literal is the empty object of the type its place gives: [] and [int;] of a vector<int>',
    ( fn_body('run/literal.c', main, B), V = base([], [typedef(vector_int)]), E = compound_lit(V, init([item([], int(0))])),
      sub_t(var(e, _, E), B), sub_t(var(e2, _, E), B) )).

k122 :- check('a literal takes the type of a call\'s parameter, of the left side of =, and of a return\'s function',
    ( fn_body('run/literal.c', main, B), fn_body('run/literal.c', halves, H),
      sub_t(call(id(count), [call(id(vector_int_from), _)]), B), sub_t(assign('=', id(x), call(id(vector_long_from), _)), B),
      sub_t(return(_, call(id(vector_double_from), _)), H) )).

k123 :- check('a key given twice, one of the two no constant, is taken -- the map keeps the first at run time, as std::map does -- and so is a trailing comma',
    ( fn_body('run/literal.c', main, B), sub_t(call(id(map_int_int_from), [compound_lit(arr(int(3), _), init([item([], id(k)), item([], int(1)), item([], int(2))])), _, int(3)]), B) )).

lit_refused(F, L, M) :- c(F, P), catch(cicilang_ast(P, _), error(list_literal(M0), here(P, L0)), true), L0 == L, M0 == M.
k124 :- check('a literal is refused at its line in clang\'s manner: narrowing, two equal constant keys, no types to name, map types with a comma, mixed items, a type that is no instance, no common type, a variadic argument, other types than the declared one, no type macro',
    ( lit_refused('lit_narrow.c', 6, 'narrowing conversion of an element of the literal from double to int'),
      lit_refused('lit_narrow2.c', 6, 'narrowing conversion of an element of the literal from long to int'),
      lit_refused('lit_char.c', 6, 'narrowing conversion of an element of the literal from int to char'),
      lit_refused('lit_keys.c', 6, 'two equal keys in a map literal: 1'),
      lit_refused('lit_empty.c', 6, 'an empty literal names its types: [int;] or [int:double;]'),
      lit_refused('lit_comma.c', 6, 'a map literal\'s types are written with a colon: [K:V; k: v]'),
      lit_refused('lit_mixed.c', 6, 'a literal\'s items are all elements or all key: value pairs'),
      lit_refused('lit_target.c', 6, 'a list literal makes a type macro\'s instance, not int'),
      lit_refused('lit_common.c', 6, 'the elements of a literal with no types have no common type: name its types'),
      lit_refused('lit_vararg.c', 7, 'a list literal as an argument takes its parameter\'s type, and this argument has no parameter'),
      lit_refused('lit_types.c', 6, 'the literal\'s types are not those of the type it makes'),
      lit_refused('lit_nomacro.c', 4, 'a list literal needs the type macro vector (its macro file included)') )).

%% ARGUMENTS READ AFTER THE MACRO (0.264; CCLLIB.md's phase 0.7): test/c/run/unread.c over its unread.pl, unread_*.c over
%% unread_bad.pl, forscope.c
k125 :- check('a clause head\'s unread(_) marks its place: the macro file\'s entries hold unread(Name, Arity, Places) beside its macro/3',
    ( unit('run/unread.c', unit(Is)), member(include(_, local('unread.pl'), macros(_, Ps)), Is),
      memberchk(unread(loop, 4, [3]), Ps), memberchk(unread(each, 4, [3]), Ps), memberchk(unread(sum_by, 4, [3]), Ps),
      memberchk(unread(sort_by, 5, [4]), Ps), memberchk(macro(loop, loop, 4), Ps), \+ memberchk(unread(ur_elem, _, _), Ps) )).

k126 :- check('an argument taken unread is read where the macro\'s C text puts it, after the text declares its names: println in loop\'s body formats the loop\'s int m',
    ( fn_body('run/unread.c', main, B), atom_codes('m = %d\n', S1),
      sub_t(for(_, decl(base([], [int]), [var(m, base([], [int]), int(0))]), bin(<, id(m), int(3)), postinc(id(m)), block([expr(_, call(id(printf), [str(S1), id(m)]))])), B) )).

k127 :- check('the loop\'s m hides the block\'s double m in the body alone: inner m by %d, outer m by %g after the loop, and a plain for\'s k too',
    ( fn_body('run/unread.c', main, B), atom_codes('inner m = %d\n', S1), atom_codes('outer m = %g\n', S2), atom_codes('k = %g\n', S3),
      sub_t(call(id(printf), [str(S1), id(m)]), B), sub_t(call(id(printf), [str(S2), id(m)]), B), sub_t(call(id(printf), [str(S3), id(k)]), B) )).

k128 :- check('an unread argument holds a macro that takes its own unread -- a loop in a loop\'s body -- and a block with := in it',
    ( fn_body('run/unread.c', main, B), atom_codes('%d %d\n', S1), atom_codes('y = %g\n', S2),
      sub_t(call(id(printf), [str(S1), id(i), id(j)]), B), sub_t(var(y, base([], [double]), _), B), sub_t(call(id(printf), [str(S2), id(y)]), B) )).

k129 :- check('the record of an expansion names an unread argument by its text',
    ( unit('run/unread.c', unit(Is)), append(_, ['$expansions'(Es)], Is), memberchk(expansion(_, loop, [id(m), int(3), unread('println("m = {}", m)')]), Es) )).

k130 :- check('a type that the reader\'s tables hold through a C text\'s type hole is its type in the AST: := of an instance\'s at, each\'s element, no ccl_hole_ name left',
    ( unit('run/unread.c', unit(Is)), fn_body('run/unread.c', main, B), sub_t(var(w, base([], [int]), _), B), sub_t(var(x, base([], [int]), _), B),
      \+ ( member(I, Is), I \= include(_, _, _), sub_t(typedef(H), I), atom(H), atom_concat(ccl_hole_, _, H) ) )).

k131 :- check('a for is a block: the name its init declares ends with it, and := after the loop takes the outer double',
    ( fn_body('forscope.c', main, B), sub_t(var(x, base([], [double]), id(m)), B) )).

k132 :- check('a macro that gives back an argument it took unread, and an unread argument that does not read where the text puts it, are refused at the call',
    ( c('unread_back.c', P1), catch(cicilang_ast(P1, _), error(macro_error(M1, here(P1, 3)), _), true),
      M1 == 'the macro keep gives back an argument that it took unread: a C text reads it, `@x\' with x = the argument',
      c('unread_place.c', P2), c('unread_bad.pl', MF),
      catch(cicilang_ast(P2, _), error(macro_error(plus_one, [unread('int z')], error(ctext_error(M2), _)), here(P2, 3, in_macro(plus_one, MF))), true),
      M2 == 'C text: an argument taken unread does not read where the text puts it, in an expression' )).

k133 :- check('in C++ too a macro reads an argument that it takes unread where its C text puts it: loop(m, 2, f(m)) is a for whose body calls f with the loop\'s m (0.270)',
    ( fn_body('../cpp/unread_cpp.cpp', main, B),
      sub_t(for(_, decl(_, [var(m, _, int(0))]), bin(<, id(m), int(2)), postinc(id(m)), block([expr(_, call(id(f), [id(m)]))])), B) )).

%% OPERATORS ON INSTANCES (0.266; CCLLIB.md's phase 0.9): test/c/run/operators.c over its topers.pl, op_ptr.c and the
%% refusals op_*.c
k134 :- check('+ and - over an instance are the calls of its type macro\'s _add and _sub, by value as their parameters are, and a + b + c chains on the value',
    ( fn_body('run/operators.c', main, B),
      sub_t(var(c, _, call(id(pt_double_add), [id(a), id(b)])), B), sub_t(var(d, _, call(id(pt_double_sub), [id(c), id(a)])), B),
      sub_t(var(e, _, call(id(pt_double_add), [call(id(pt_double_add), [id(a), id(b)]), id(c)])), B) )).

k135 :- check('the comparisons over an instance are its _eq and _lt by address, as their parameters are: != the negated _eq, > _lt of the operands swapped, <= and >= the negated _lt',
    ( fn_body('run/operators.c', main, B), A = addr(id(a)), Y = addr(id(b)),
      sub_t(call(id(printf), [_, call(id(pt_double_eq), [A, Y]), _, not(call(id(pt_double_eq), [A, Y])), call(id(pt_double_lt), [A, Y]),
          call(id(pt_double_lt), [Y, A]), call(id(pt_double_lt), [Y, A]), not(call(id(pt_double_lt), [A, A])), not(call(id(pt_double_lt), [Y, A]))]), B) )).

k136 :- check('v[i] over an instance is *<name>_index(&v, i), an lvalue -- assigned, compound-assigned, incremented, its address kept -- and an array member\'s [] stays C\'s',
    ( fn_body('run/operators.c', main, B), M = deref(call(id(dict_int_int_index), [addr(id(m)), int(3)])),
      sub_t(assign('=', deref(call(id(ring_int_4_index), [addr(id(r)), id(i)])), _), B),
      sub_t(assign('+=', deref(call(id(ring_int_4_index), [addr(id(r)), int(1)])), int(5)), B),
      sub_t(var(q, _, addr(deref(call(id(ring_int_4_index), [addr(id(r)), int(2)])))), B),
      sub_t(postinc(M), B), sub_t(var(slot, _, addr(M)), B), sub_t(index(member(id(r), a), int(0)), B) )).

k137 :- check('out << x is <name>_shl_<word>(out, x), the word of x\'s type, and chains on the pointer it answers; in >> x is <name>_shr_<word>(in, &x)',
    ( fn_body('run/operators.c', main, B), atom_codes('a = ', S1),
      sub_t(call(id(tbuf_char_shl_int), [call(id(tbuf_char_shl_ptr_char), [addr(id(out)), str(S1)]), int(3)]), B),
      sub_t(call(id(tbuf_char_shl_double), [_, float(2.5)]), B),
      sub_t(call(id(tbuf_char_shr_int), [call(id(tbuf_char_shr_int), [addr(id(in)), addr(id(p))]), addr(id(n))]), B) )).

k138 :- check('s + t over a text whose _add takes pointers is its call over the operands\' addresses, and the new text is dropped where its scope ends',
    ( fn_body('run/operators.c', main, B),
      sub_t(var(st, _, call(id(tbuf_char_add), [addr(id(s)), addr(id(t))])), B), sub_t(defer(_, ['$autodrop'(st)], _), B) )).

k139 :- check('+ over a pointer to an instance is C\'s pointer arithmetic, == and > over two such pointers C\'s comparisons, + over ints C\'s',
    ( fn_body('op_ptr.c', main, B), sub_t(var(pq, _, bin('+', id(pp), int(1))), B), sub_t(bin('==', id(pq), bin('+', id(pp), int(1))), B),
      sub_t(bin('>', id(pq), id(pp)), B), sub_t(var(k, _, bin('+', int(2), int(3))), B) )).

op_refused(F, L, M) :- c(F, P), catch(cicilang_ast(P, _), error(macro_error(M0, here(P, L0)), _), true), L0 == L, M0 == M.
%% a file refused by the reader by name (ccl_refuse/1) at its line L with the words M
refusal_at(F, L, M) :- c(F, P), catch(cicilang_ast(P, _), error(refusal(M0, here(P, L0)), _), true), L0 == L, M0 == M.
k140 :- check('an instance\'s operator is refused at its line by name: one its type macro does not define, an rvalue where its address goes, an operand of another type, no instance on the left, >> into no lvalue, a type whose word names no function',
    ( op_refused('op_undefined.c', 5, 'the operator * of pt_double is not defined: its type macro defines no pt_double_mul'),
      op_refused('op_rvalue.c', 6, 'the operator ++ of tally_int takes the address of its operand, which is no lvalue: name it first'),
      op_refused('op_type.c', 6, 'the operator == of pt_double takes an object of pt_double, which its operand is not'),
      op_refused('op_left.c', 5, 'the operator + of pt_double takes the object on its left: its type macro defines no pt_double_radd_int'),
      op_refused('op_shr.c', 9, 'the operator >> of tbuf_char reads into its right operand, which is no lvalue'),
      op_refused('op_word.c', 9, 'the operator << of tbuf_char is not defined: its type macro defines no tbuf_char_shl_ptr_int') )).

%% THE PROGRAM'S OWN HEADER IN C++ (0.268): test/cpp/run/hdrmacro.cpp over hdrmacro.h, read raw whole before, and
%% hdrmacro2.h, which reads only through the preprocessor and was read flattened
k141 :- check('in C++ the program\'s own header is read as its file is: its function holds its own macro\'s expansion, and one that reads only through the preprocessor is its own items, its object declared through its own macro',
    ( c('../cpp/run/hdrmacro.cpp', P), nb_getval('$ccl_lang', L0), nb_setval('$ccl_lang', cpp),
      ( catch(cicilang_ast(P, U), _, fail) -> nb_setval('$ccl_lang', L0) ; nb_setval('$ccl_lang', L0), fail ), U = unit(Is),
      member(include(_, local('hdrmacro.h'), file(_, raw, unit(H1))), Is), member(function(_, _, _, twice_h, _, _, B1), H1),
      sub_t(int(2), B1), \+ sub_t(id('TWICE'), B1),
      member(include(_, local('hdrmacro2.h'), file(_, raw, unit(H2))), Is), member(function(_, _, _, plain_h, _, _, _), H2),
      sub_t(var(hcount, _, int(3)), H2) )).

%% LIST AND MAP LITERALS IN C++ (0.269): test/cpp/lit_cpp.cpp, literals beside a lambda's introducer
k142 :- check('in C++ a [ whose ] no lambda\'s introducer would have after it is a list or map literal, the lambdas beside them read as lambdas, and an attribute\'s [[ after a declarator holds no literal',
    ( unit('../cpp/lit_cpp.cpp', U), \+ sub_t(list_lit(_, _, _), U), fn_body('../cpp/lit_cpp.cpp', main, B),
      sub_t(var(v, _, call(id(vector_int_from), [compound_lit(arr(int(3), _), init(_)), int(3)])), B),
      sub_t(var(w, _, call(id(vector_double_from), [compound_lit(arr(int(2), _), init(_)), int(2)])), B),
      sub_t(var(e, _, compound_lit(_, init([item([], int(0))]))), B), sub_t(var(m, _, call(id(map_int_double_from), _)), B),
      sub_t(var(f, _, lambda(_, [param(_, a)], _, _)), B), sub_t(var(g, _, lambda(_, [], _, _)), B) )).

%% OPERATORS ON INSTANCES IN C++ (0.270): test/cpp/run/opcpp.cpp over test/c/run/topers.pl
k143 :- check('in C++ an instance\'s operator is its type macro\'s where the macro defines the function, an operand of a reference type the object it refers to, and C++\'s own where the macro defines none or the instance is on the right alone',
    ( fn_body('../cpp/run/opcpp.cpp', main, B), fn_body('../cpp/run/opcpp.cpp', same, S),
      sub_t(var(c, _, call(id(pt_double_add), [id(a), id(b)])), B), sub_t(var(d, _, bin(*, id(a), _)), B), sub_t(var(e, _, bin(*, _, id(b))), B),
      sub_t(deref(call(id(ring_int_4_index), [addr(id(r)), int(1)])), B),
      sub_t(call(id(pt_double_eq), [addr(id(p)), addr(id(q))]), S) )).

%% AN INSTANCE'S FUNCTIONS MADE AT THEIR FIRST CALL, AND ITS CALL BY NAME (0.274; CCLLIB.md's phase 1a): test/c/run/lazy.c
%% over lazy.pl, whose fn_stack/3 gives one function at a time, and lazy.pl.h, the macro file's header
k144 :- check('an instance\'s functions are made at their first call, each before the item that called it, and the unit holds no other: stack<int>\'s size before count, its inner helper before its push, stack_int_never and stack_double_size nowhere',
    ( unit('run/lazy.c', unit(Is)), top_items(Is, Ts),
      Ts == [td(11, stack_double), fn(11, linkonce, stack_double_drop), fn(11, static, size),
             td(12, stack_int), fn(12, linkonce, stack_int_drop), fn(12, linkonce, stack_int_size), fn(12, static, count),
             fn(15, static, stack_int__room), fn(15, linkonce, stack_int_push), fn(18, linkonce, stack_int_top), fn(19, linkonce, stack_int_fill),
             fn(20, linkonce, stack_int_pop), fn(20, linkonce, stack_int_index), fn(21, linkonce, stack_int_fill3), fn(22, linkonce, stack_int_clone),
             fn(23, static, stack_double__room), fn(23, linkonce, stack_double_push), fn(23, linkonce, stack_double_from),
             fn(24, linkonce, stack_int_eq), fn(24, linkonce, stack_double_pop), fn(13, none, main)] )).
k145 :- check('a call whose first argument is an instance\'s object or a pointer to one is the instance\'s function of that name: the object by its address, the pointer as it is, the form by the count of the arguments; clone, an operator and a literal ask for theirs; the program\'s own function of that name over the instance is the one called for it',
    ( unit('run/lazy.c', unit(Is)),
      sub_t(call(id(stack_int_push), [addr(id(s)), int(5)]), Is), sub_t(call(id(stack_int_size), [id(p)]), Is), sub_t(call(id(stack_int_size), [addr(id(s))]), Is),
      sub_t(call(id(stack_int_fill), [addr(id(s)), int(7)]), Is), sub_t(call(id(stack_int_fill3), [addr(id(s)), int(4), int(1)]), Is),
      sub_t(call(id(stack_int_clone), [addr(id(s))]), Is), sub_t(deref(call(id(stack_int_index), [addr(id(s)), int(0)])), Is),
      sub_t(call(id(stack_int_eq), [addr(id(s)), addr(id(c))]), Is), sub_t(call(id(stack_double_from), [compound_lit(_, _), int(2)]), Is),
      sub_t(call(id(size), [addr(id(d))]), Is), \+ sub_t(call(id(stack_double_size), _), Is),
      \+ sub_t(call(id(push), _), Is), \+ sub_t(call(id(fill), _), Is) )).
k146 :- check('a macro file\'s NAME.pl.h is included with it, before it: lazy.c, which names no <stdlib.h>, holds lazy.pl.h, which brings realloc and free',
    ( unit('run/lazy.c', unit(Is)), findall(S, member(include(_, S, _), Is), Ss), Ss = [system('stdio.h'), local(H), local('lazy.pl')],
      atom_concat(_, 'run/lazy.pl.h', H) )).
k147 :- check('in C a name that neither the instance nor the program has is refused at its line, by name',
    op_refused('lazy_nofn.c', 5, 'stack_int has no function pusj: its type macro defines no stack_int_pusj')).

%% OPERATORS ON INSTANCES, PART 2 (0.284; what 0.266 left): test/c/run/operators2.c over its topers2.pl, and the
%% refusals op_assign.c, op_unary.c, op_bit.c, op_item.c and op_item_set.c
k148 :- check('& | ^ and % over an instance are its type macro\'s _and, _or, _xor and _mod, and the unary ~ and - its _compl and _neg',
    ( fn_body('run/operators2.c', main, B),
      sub_t(var(c, _, call(id(bits_12_and), [id(a), id(b)])), B), sub_t(var(d, _, call(id(bits_12_or), [id(a), id(b)])), B),
      sub_t(var(e, _, call(id(bits_12_xor), [id(a), id(b)])), B), sub_t(var(f, _, call(id(bits_12_compl), [id(a)])), B),
      sub_t(var(z, _, call(id(num_int_mod), [id(x), id(y)])), B), sub_t(var(w, _, call(id(num_int_neg), [id(x)])), B) )).

k149 :- check('a shift of an instance by a number is its plain _shl and _shr, the right operand of >> by its value where the parameter is no pointer, and the shifts chain',
    ( fn_body('run/operators2.c', main, B),
      sub_t(var(g, _, call(id(bits_12_shl), [id(a), int(6)])), B), sub_t(var(h, _, call(id(bits_12_shr), [id(a), int(2)])), B),
      sub_t(var(k, _, call(id(bits_12_shr), [call(id(bits_12_shl), [call(id(bits_12_or), [id(a), id(b)]), int(1)]), int(3)])), B),
      sub_t(call(id(bits_12_shr), [id(a), id(n)]), B) )).

k150 :- check('a compound assignment over an instance is the call of its own function over the object\'s address: a &= b, a <<= 4, x *= y, x %= y',
    ( fn_body('run/operators2.c', main, B), A = addr(id(a)), X = addr(id(x)),
      sub_t(call(id(bits_12_and_assign), [A, id(b)]), B), sub_t(call(id(bits_12_or_assign), [A, id(d)]), B),
      sub_t(call(id(bits_12_xor_assign), [A, id(b)]), B), sub_t(call(id(bits_12_shl_assign), [A, int(4)]), B),
      sub_t(call(id(bits_12_shr_assign), [A, int(1)]), B), sub_t(call(id(num_int_sub_assign), [X, id(y)]), B),
      sub_t(call(id(num_int_mul_assign), [X, id(y)]), B), sub_t(call(id(num_int_div_assign), [X, id(t)]), B),
      sub_t(call(id(num_int_mod_assign), [X, id(y)]), B), \+ sub_t(assign(_, id(a), _), B), \+ sub_t(assign(_, id(x), _), B) )).

k151 :- check('the function named with the word of the right operand\'s type goes before the plain one: x + 3 is _add_int, x == 1 _eq_int and x != 1 its negation, x += 10 _add_assign_int; x + y, x == y and x += y are the plain ones',
    ( fn_body('run/operators2.c', main, B), X = addr(id(x)),
      sub_t(var(t, _, call(id(num_int_add_int), [id(x), int(3)])), B), sub_t(var(s, _, call(id(num_int_add), [id(x), id(y)])), B),
      sub_t(call(id(printf), [_, _, call(id(num_int_eq_int), [X, int(1)]), not(call(id(num_int_eq_int), [X, int(1)])), call(id(num_int_eq), [X, addr(id(y))]), _]), B),
      sub_t(call(id(num_int_add_assign_int), [X, int(10)]), B), sub_t(call(id(num_int_add_assign), [X, id(y)]), B),
      sub_t(call(id(num_double_add_assign_int), [addr(id(p)), int(2)]), B) )).

k152 :- check('b[i] over an instance whose type macro defines _item and no _index is the item\'s value, and b[i] = x the call of its _set_item',
    ( fn_body('run/operators2.c', main, B), O = addr(id(b)),
      sub_t(call(id(bits_12_set_item), [O, int(0), int(1)]), B), sub_t(call(id(bits_12_set_item), [O, int(5), int(0)]), B),
      sub_t(call(id(bits_12_set_item), [O, int(11), call(id(bits_12_item), [O, int(2)])]), B),
      sub_t(call(id(printf), [_, _, call(id(bits_12_item), [O, int(0)]), _, _]), B), sub_t(call(id(peek_8_item), [addr(id(q)), int(2)]), B) )).

k153 :- check('refused at its line by name: a compound assignment, a unary operator and & that the type macro does not define; a compound assignment of an element that [] gives as a value where the macro defines no _set_item; an assignment of one there',
    ( op_refused('op_assign.c', 5, 'the operator += of pt_double is not defined: its type macro defines no pt_double_add_assign'),
      op_refused('op_unary.c', 5, 'the operator - of pt_double is not defined: its type macro defines no pt_double_neg'),
      op_refused('op_bit.c', 5, 'the operator & of pt_double is not defined: its type macro defines no pt_double_and'),
      op_refused('op_item.c', 7, 'the operator |= of an element of peek_8 is not defined: v[i] is a value there, and v[i] = x writes one'),
      op_refused('op_item_set.c', 6, 'an element of peek_8 is not assigned: its type macro defines no peek_8_set_item') )).

%% AN INSTANCE'S BIRTH (0.285): test/c/run/born.c over its tborn.pl, and the refusals born_no_of.c and born_assign.c
k154 :- check('an automatic object of an instance\'s type declared with no initializer is given zero: one of a type with no drop, a for\'s object, and one of a type with a drop, which is dropped where its scope ends',
    ( fn_body('run/born.c', born, B0), Z = init([item([], int(0))]), sub_t(var(a, _, Z), B0),
      fn_body('run/born.c', main, B), sub_t(var(a, _, Z), B), sub_t(for(_, decl(_, [var(m, _, Z)]), _, _, _), B),
      sub_t(var(p, _, Z), B), sub_t(defer(_, ['$autodrop'(p)], _), B), \+ sub_t(defer(_, ['$autodrop'(a)], _), B) )).

k155 :- check('T a = x, where x has another type than the instance, is its type macro\'s _of(x), the name with the word of x\'s type first; a value of the instance\'s own type is C\'s copy',
    ( fn_body('run/born.c', main, B), atom_codes('1010', S),
      sub_t(var(b, _, call(id(mask_12_of), [int(240)])), B), sub_t(var(c, _, call(id(mask_12_of_ptr_char), [str(S)])), B),
      sub_t(var(d, _, id(b)), B), sub_t(var(q, _, call(id(box_int_of), [int(42)])), B),
      sub_t(var(r, _, call(id(box_double_of), [float(2.5)])), B), sub_t(var(s, _, call(id(box_double_of), [int(3)])), B) )).

k156 :- check('a = x, where x has another type than the instance, assigns the type macro\'s _of(x)',
    ( fn_body('run/born.c', main, B), atom_codes('11', S),
      sub_t(assign('=', id(a), call(id(mask_12_of), [int(15)])), B), sub_t(assign('=', id(d), call(id(mask_12_of_ptr_char), [str(S)])), B) )).

k157 :- check('in C an instance whose type macro defines no _of is not made of a value of another type: refused at its line by name, in a declaration and in an assignment',
    ( op_refused('born_no_of.c', 4, 'a pt_double is not made of a value of the type int: its type macro defines no pt_double_of'),
      op_refused('born_assign.c', 5, 'a pt_double is not made of a value of the type int: its type macro defines no pt_double_of') )).

%% THE ADDRESS OF AN ELEMENT (0.286): operators.c's `&r[2]' over a place, op_item_addr.c's `&b[1]' over a value
k158 :- check('the address of an element that [] gives as a place is the place\'s, and the address of one that [] gives as a value is refused at its line by name',
    ( fn_body('run/operators.c', main, B), sub_t(var(q, _, addr(deref(call(id(F), [addr(id(r)), int(2)])))), B), F == ring_int_4_index,
      op_refused('op_item_addr.c', 7, 'the address of an element of bits_12 is not taken: v[i] is a value there, with no place of its own') )).

%% OPERATORS ON INSTANCES, PART 3 (1.6.130): test/c/run/operators3.c over its topers3.pl, and the refusals op_step.c and
%% op_post_step.c
k174 :- check('the truth value of an instance is its type macro\'s _bool: the condition of an if, a while, a do and a for, the first operand of ?:, each operand of && and ||, the operand of !, and an object through a pointer',
    ( fn_body('run/operators3.c', main, B), A = call(id(tally_int_bool), [addr(id(a))]), Z = call(id(tally_int_bool), [addr(id(z))]),
      sub_t(if(_, A, _, none), B), sub_t(if(_, Z, _, expr(_, _)), B), sub_t(if(_, not(Z), _, none), B),
      sub_t(bin('&&', A, Z), B), sub_t(bin('||', A, Z), B), sub_t(cond(A, int(1), int(2)), B), sub_t(cond(Z, int(1), int(2)), B),
      sub_t(while(_, A, _), B), sub_t(do(_, _, not(Z)), B), sub_t(do(_, _, Z), B), sub_t(for(_, _, call(id(tally_int_bool), [addr(id(i))]), _, _), B),
      sub_t(cond(call(id(tally_double_bool), [addr(id(f))]), int(1), int(0)), B),
      fn_body('run/operators3.c', twice, T), sub_t(cond(call(id(tally_int_bool), [addr(deref(id(t)))]), _, _), T) )).

k175 :- check('!a over an instance is its type macro\'s _not where it defines one, and the negation of its _bool where it does not; a scalar\'s ! and a pointer\'s stay C\'s',
    ( fn_body('run/operators3.c', main, B), G = addr(id(g)),
      sub_t(var(x, _, call(id(toggle_not), [G])), B), sub_t(if(_, call(id(toggle_not), [G]), _, none), B),
      sub_t(bin('&&', call(id(toggle_bool), [G]), call(id(tally_int_bool), [addr(id(a))])), B),
      \+ sub_t(not(call(id(toggle_bool), _)), B), sub_t(not(id(k)), B), sub_t(not(id(p)), B) )).

k176 :- check('++a and --a over an instance are its _inc and _dec, a++ and a-- its _post_inc and _post_dec, each over the object\'s address; a scalar\'s steps stay C\'s; a type macro that defines none is refused at its line by the function\'s name',
    ( fn_body('run/operators3.c', main, B), A = addr(id(a)),
      sub_t(var(b, _, call(id(tally_int_inc), [A])), B), sub_t(var(c, _, call(id(tally_int_post_inc), [A])), B),
      sub_t(var(d, _, call(id(tally_int_dec), [A])), B), sub_t(var(e, _, call(id(tally_int_post_dec), [A])), B),
      sub_t(for(_, _, _, call(id(tally_int_dec), [addr(id(i))]), _), B), sub_t(expr(_, call(id(tally_double_post_inc), [addr(id(f))])), B),
      sub_t(postinc(id(k)), B), sub_t(preinc(id(k)), B), sub_t(predec(id(p)), B), sub_t(postinc(id(p)), B),
      op_refused('op_step.c', 5, 'the operator ++ of plain is not defined: its type macro defines no plain_inc'),
      op_refused('op_post_step.c', 5, 'the operator -- of plain is not defined: its type macro defines no plain_post_dec') )).

%% A MACRO FILE'S CLAUSE FOR A PREDICATE THAT EXISTS ALREADY (1.6.130): mclash_builtin.c, mclash_library.c and
%% mclash_compiler.c, each over its macro file
k177 :- check('a macro file\'s clause for a predicate that exists already is refused at its #include\'s line by name, with the cure: a builtin of cocolog\'s, a predicate of cocolog\'s library, a predicate of the compiler\'s library',
    ( op_refused('mclash_builtin.c', 3, 'the macro file mclash_builtin.pl defines atom_length/2, a builtin of cocolog\'s, which no clause replaces: it takes another name, and a macro of that name is written ccl_macro_atom_length'),
      op_refused('mclash_library.c', 2, 'the macro file mclash_library.pl defines append/3, a predicate of cocolog\'s library, which its clauses would join: it takes another name, and a macro of that name is written ccl_macro_append'),
      op_refused('mclash_compiler.c', 2, 'the macro file mclash_compiler.pl defines ccl_type_word/2, a predicate of the compiler\'s library, which its clauses would join: it takes another name, and a macro of that name is written ccl_macro_ccl_type_word') )).

%% TWO MACRO FILES THAT DEFINE ONE PREDICATE (1.6.130): mfiles_two.c, one unit over both, and mfiles_after.c, a unit over
%% the second file read after the first file took the predicate
k178 :- check('two macro files of one unit that define one predicate are refused at the second one\'s #include by name; a later unit over the second file meets that file\'s clauses, read again',
    ( op_refused('mfiles_two.c', 5, 'the macro files vector.pl and tvector.pl of one unit define type_vector/3: a predicate is one file\'s'),
      c('mfiles_after.c', P), cicilang_ast(P, unit(Is)), sub_t(call(id(vector_int_push), [addr(id(v)), int(5)]), Is),
      sub_t(function(_, _, _, vector_int_from, _, _, _), Is) )).

%% C++'S ANONYMOUS UNION AT NAMESPACE AND AT BLOCK SCOPE (1.6.131): test/cpp/run/anonunions.cpp
k179 :- check('in C++ an anonymous union at namespace scope and in a block is an object under a name of its own and a reference a member, each declared with its member\'s base type: a scalar\'s, a pointer\'s pointee\'s, an array\'s element\'s',
    ( c('../cpp/run/anonunions.cpp', P), nb_getval('$ccl_lang', L0), nb_setval('$ccl_lang', cpp),
      ( catch(cicilang_ast(P, U), _, fail) -> nb_setval('$ccl_lang', L0) ; nb_setval('$ccl_lang', L0), fail ), U = unit(Is),
      member(declaration(9, static, base(_, [union(anon, _)]), [var(O, _, none)]), Is), atom(O),
      member(declaration(9, static, base([], [int]), [var(gi, ref([], base([], [int])), member(id(O), gi))]), Is),
      member(declaration(10, static, base([const], [char]), [var(text, ref([], ptr([], base([const], [char]))), member(id(_), text))]), Is),
      sub_t(declaration(17, none, base([], [unsigned, char]), [var(b, ref([], arr(int(4), base([], [unsigned, char]))), member(id(_), b))]), Is),
      sub_t(declaration(13, static, base([], [char]), [var(raw, ref([], arr(int(4), base([], [char]))), member(id(_), raw))]), Is) )).

%% CALLS BY NAME TOLD BY AN ARGUMENT'S TYPE (0.288): test/c/run/typednames.c over its tnames.pl
k159 :- check('a call by name asks the function named with the word of an argument\'s type before the plain one: a text, a literal, an array of char, a pointer to const char, a character; a form told by the count, and by the count with the word; the third argument\'s word',
    ( fn_body('run/typednames.c', main, B), atom_codes(ef, S1),
      sub_t(call(id(text_char_append), [addr(id(a)), addr(id(b))]), B),
      sub_t(call(id(text_char_append_ptr_const_char), [addr(id(a)), str(S1)]), B),
      sub_t(call(id(text_char_append_ptr_const_char), [addr(id(a)), id(buf)]), B),
      sub_t(call(id(text_char_append_ptr_const_char), [addr(id(a)), id(q)]), B),
      sub_t(call(id(text_char_append3), [addr(id(a)), int(2), _]), B),
      sub_t(call(id(text_char_append3_ptr_const_char), [addr(id(a)), _, int(2)]), B),
      sub_t(call(id(text_char_insert_ptr_const_char), [addr(id(a)), int(2), _]), B),
      sub_t(call(id(text_char_insert), [addr(id(a)), int(0), addr(id(b))]), B),
      sub_t(call(id(text_char_find_int), [addr(id(a)), _]), B),
      sub_t(call(id(text_char_find_char), [addr(id(a)), id(c)]), B) )).

k160 :- check('an operator\'s typed name and _of ask each word that the type asks: C\'s literal, a char *, takes the function named for the pointer to const, and a typedef of the instance asks the instance\'s names',
    ( fn_body('run/typednames.c', main, B), atom_codes(ab, S1), atom_codes(cd, S2),
      sub_t(var(a, _, call(id(text_char_of_ptr_const_char), [str(S1)])), B),
      sub_t(var(b, _, call(id(text_char_of_ptr_const_char), [str(S2)])), B),
      sub_t(call(id(text_char_add_assign_ptr_const_char), [addr(id(a)), _]), B),
      sub_t(call(id(text_char_add_assign), [addr(id(a)), addr(id(b))]), B),
      sub_t(call(id(text_char_add_assign_ptr_const_char), [addr(id(b)), id(buf)]), B),
      sub_t(call(id(text_char_eq_ptr_const_char), [addr(id(a)), _]), B) )).

%% A CALL BY NAME'S ARGUMENT WHERE THE FUNCTION TAKES A POINTER TO THE INSTANCE, AND ITS COUNT OF ARGUMENTS (0.288):
%% name_arg_ok.c, and the refusals name_arg_num.c, name_arg_text.c, name_arg_ptr.c, name_arg_other.c and name_arg_count.c
k161 :- check('where a function called by name takes a pointer to the instance, an object goes by its address and a pointer to the instance, a pointer to void and a conditional of two pointers as they are written; a number, a C text, a pointer to another type and an object of another instance are refused at their lines by name, and so is a call with another count of arguments than its function takes',
    ( fn_body('name_arg_ok.c', main, B),
      sub_t(call(id(text_char_append), [addr(id(a)), addr(id(b))]), B),
      sub_t(call(id(text_char_append), [addr(id(a)), id(pb)]), B),
      sub_t(call(id(text_char_append), [addr(id(a)), id(vp)]), B),
      sub_t(call(id(text_char_insert), [addr(id(a)), int(1), cond(_, id(pb), addr(id(b)))]), B),
      sub_t(call(id(text_char_find), [addr(id(a)), id(pb)]), B),
      op_refused('name_arg_num.c', 8, 'append of text_char takes an object of text_char, which its argument of the type int is not: its type macro defines no text_char_append_int'),
      op_refused('name_arg_text.c', 7, 'eq of stack_int takes an object of stack_int, which its argument of the type ptr_char is not: its type macro defines no stack_int_eq_ptr_char'),
      op_refused('name_arg_ptr.c', 9, 'append of text_char takes an object of text_char, which its argument of the type ptr_long is not: its type macro defines no text_char_append_ptr_long'),
      op_refused('name_arg_other.c', 10, 'append of text_char takes an object of text_char, which its argument of the type stack_int is not: its type macro defines no text_char_append_stack_int'),
      op_refused('name_arg_count.c', 9, 'insert of text_char takes 3 argument(s), and the call has 2') )).

%% `own' USED AS A NAME (0.290): own_name.c
k162 :- check('the word own where only a name can stand is refused at its line by name, and a parameter named so is not read as a name',
    ( c('own_name.c', P), catch(cicilang_ast(P, _), error(refusal(M, here(P, L)), _), true), L == 5,
      M == '`own\' is the owner\'s word and names no object: a parameter written `T *own\' is an own pointer with no name (write `T *own NAME\', or another name for a plain pointer)' )).

%% OPERATORS WHOSE LEFT OPERAND IS NO INSTANCE (0.291): test/c/run/mirror.c over tmirror.pl -- a relation is the
%% instance's own with the operands exchanged, `>' and `<=' over a text take the typed `_gt', `+' with a text or a
%% character on its left is `_radd'; and test/c/op_mirror_none.c, where the type macro has no form for an int
k163 :- check('an operator whose left operand is no instance is the instance\'s own relation with the operands exchanged, or its r function; > and <= take a typed _gt first; and one with no form is refused by the name of its function',
    ( fn_body('run/mirror.c', main, B),
      sub_t(call(id(tag_char_eq_ptr_const_char), [addr(id(t)), str([97,98,99])]), B),
      sub_t(not(call(id(tag_char_eq_ptr_const_char), [addr(id(t)), str([97,98,99])])), B),
      sub_t(call(id(tag_char_gt_ptr_const_char), [addr(id(t)), str([97,98,98])]), B),
      sub_t(call(id(tag_char_lt_ptr_const_char), [addr(id(t)), str([97,98,100])]), B),
      sub_t(not(call(id(tag_char_lt_ptr_const_char), [addr(id(t)), str([97,98,99])])), B),
      sub_t(not(call(id(tag_char_gt_ptr_const_char), [addr(id(t)), str([97,98,99])])), B),
      sub_t(var(u, _, call(id(tag_char_radd_ptr_const_char), [str([60]), addr(id(t))])), B),
      sub_t(var(w, _, call(id(tag_char_radd_int), [chr(40), addr(id(v))])), B),
      op_refused('op_mirror_none.c', 6, 'the operator == of tag_char takes the object on its left: its type macro defines no tag_char_eq_int') )).

%% A NAME THAT C'S FILE SCOPE DECLARES AGAIN AS ANOTHER KIND OF SYMBOL (0.298; C17 6.7/3-4): test/c/kind_*.c, each
%% refused at its line with clang's words -- the finding of a program over 0.284 is kind_hdr.c, a function after a
%% header's table of its name, whose calls read the function's code as the table -- and test/c/run/samenames.c, the
%% names declared again that C takes, read whole
k164 :- check('a name that C\'s file scope declares again as another kind of symbol is refused at its line with clang\'s words: an object after a function, a function after an extern object, an object after a prototype, a function after a typedef, a typedef after an object, a function after a header\'s object, two kinds in the program\'s own header; the names declared again that C takes are read',
    ( kind_refused('kind_fn_obj.c', 3), kind_refused('kind_ext_fn.c', 3), kind_refused('kind_proto_obj.c', 3),
      kind_refused('kind_typedef_fn.c', 3), kind_refused('kind_obj_typedef.c', 3), kind_refused('kind_hdr.c', 5),
      kind_refused('kind_in_hdr.c', 'kind_in_hdr.h', 3),
      c('run/samenames.c', P), cicilang_ast(P, unit(_)) )).
kind_refused(F, L) :- kind_refused(F, F, L).
kind_refused(F, In, L) :- c(F, P), catch(cicilang_ast(P, _), error(refusal(M, here(H, L0)), _), true), L0 == L, atom(H), sub_atom(H, _, _, 0, In),
    M == 'redefinition of \'t\' as different kind of symbol'.

%% THE PROGRAM'S OWN HEADER'S DIRECTIVES RUN IN THE FILE'S RUN (0.298): its #error under a condition that holds there
%% is the build's, at the header's line with its words, where the build had read the header and ended `cicilang: ok';
%% the same header under the file's `#define CFG 1' is read
k165 :- check('the program\'s own header\'s #error is refused at the header\'s line with its words where the file\'s run meets it, and the header is read where its condition is defined',
    ( c('pperr_own.c', P1), catch(cicilang_ast(P1, _), error(refusal(M, here(H, L)), _), true), M == '"CFG is needed"', L == 5,
      atom(H), sub_atom(H, _, _, 0, 'pperr_own.h'),
      c('pperr_own_ok.c', P2), cicilang_ast(P2, unit(_)) )).

%% `<=' AND `>=' OVER AN INSTANCE ARE ITS TYPE MACRO'S OWN FUNCTIONS (0.304; [expr.spaceship], [container.reqmts]/43,
%% [optional.relops]): test/c/relops.c over <vector.pl> and <optional.pl>, each `<=' and `>=' the call of `_le' or `_ge',
%% the one named with the word of the right operand's type first, and with the instance on the right the other one's --
%% `3.0 <= o' is `o >= 3.0'; no negation is left. k135's `<=' over topers.pl, whose macro defines no `_le', is the
%% negation of `_lt' still. test/ccllib/relations.c runs the relations of every module over a NaN
k166 :- check('<= and >= over an instance are its type macro\'s own _le and _ge, the one named with the word of the right operand\'s type first, and with the instance on the right the other one\'s; no negation is left',
    ( fn_body('relops.c', main, B),
      sub_t(call(id(vector_double_le), [addr(id(a)), addr(id(b))]), B),
      sub_t(call(id(vector_double_ge), [addr(id(a)), addr(id(b))]), B),
      \+ sub_t(call(id(vector_double_lt), _), B), \+ sub_t(not(_), B),
      Lv = call(id(optional_double_le_double), [addr(id(o)), float(3.0)]),
      Gv = call(id(optional_double_ge_double), [addr(id(o)), float(3.0)]),
      sub_t(assign(+=, id(r), bin(+, bin(+, bin(+, Lv, Gv), Gv), Lv)), B),
      sub_t(call(id(optional_double_le), [addr(id(o)), addr(id(o))]), B),
      sub_t(call(id(optional_double_ge), [addr(id(o)), addr(id(o))]), B),
      Ln = call(id(optional_double_le_nullopt_t), [addr(id(o)), id(nullopt)]),
      Gn = call(id(optional_double_ge_nullopt_t), [addr(id(o)), id(nullopt)]),
      sub_t(assign(+=, id(r), bin(+, bin(+, bin(+, Ln, Gn), Gn), Ln)), B) )).

%% A TYPED CALL BY NAME (0.305; what std::get needs): test/c/typedcall.c over <tuple.pl> and <pair.pl> -- `get<0>(t)'
%% and `get<double>(t)' the instance's functions `_get_0' and `_get_double', dereferenced by the module's fact
%% place_tuple_get; a pointer to the instance as it is; one call in another; a declared name's `lo<0>(x)' C's own
%% relations -- and test/c/typedcall_none.c, refused by the name of the function that the module has not
k167 :- check('a typed call by name over an instance is the call of its function named with the words of its < > list, dereferenced where the module names it a place; a pointer goes as it is, one call reads in another, a declared name keeps C\'s relations, and a name that the module has not is refused by the function\'s name',
    ( fn_body('typedcall.c', main, B),
      sub_t(assign(=, deref(call(id(tuple_int_double_get_0), [addr(id(t))])), int(3)), B),
      sub_t(assign(+=, deref(call(id(tuple_int_double_get_double), [addr(id(t))])), int(1)), B),
      sub_t(deref(call(id(tuple_int_double_get_1), [id(pt)])), B),
      sub_t(deref(call(id(pair_int_int_get_1), [addr(deref(call(id(tuple_pair_int_int_int_get_0), [addr(id(n))])))])), B),
      sub_t(return(_, bin(>, bin(<, id(lo), int(0)), id(x))), B),
      op_refused('typedcall_none.c', 5, 'tuple_int_double has no function get<2>: its type macro defines no tuple_int_double_get_2') )).

%% `own' IS A KEYWORD, AND NO NAME THAT A PROGRAM DECLARES (0.306; the Ambitious session's finding 37): test/c/own_decl.c,
%% the finding's `int own = 1;' -- `syntax error: could not read this item' at the function's first line --, and
%% own_*.c, each other place of a name in C: an object at file scope, a member, a parameter, a function, an enumerator,
%% a name of `:=', a pointer after `*', a second declarator, a typedef's name, a label, a struct's tag, an enum's tag, a
%% pattern's name and the name of `name { }', each refused at its line in one set of words; test/c/run/ownwords.c
%% builds the word where it is the owner's, and own_name.c (k162) keeps the words of a use. k169: test/cpp/own_*.cpp,
%% the places of a name that C++ adds, read as C++ by their extension
k168 :- check('own, a keyword, is refused at its line wherever a C program gives it as a name: a local, an object at file scope, a member, a parameter, a function, an enumerator, a name of :=, a pointer, a second declarator, a typedef, a label, a struct\'s and an enum\'s tag, a pattern\'s name and the name of name { }; the owner\'s word reads as it did',
    ( own_words(W),
      forall(member(F-L, ['own_decl.c'-5, 'own_global.c'-3, 'own_member.c'-3, 'own_param.c'-3, 'own_fn.c'-3, 'own_enum.c'-3,
                          'own_walrus.c'-4, 'own_ptr.c'-5, 'own_second.c'-4, 'own_typedef.c'-3, 'own_label.c'-5,
                          'own_tag.c'-3, 'own_enumtag.c'-3, 'own_pattern.c'-6, 'own_form.c'-3]),
             refusal_at(F, L, W)),
      fn_body('run/ownwords.c', main, B), sub_t(var(b, ptr([own], _), _), B) )).
k169 :- check('in C++ own is refused at its line as a class, an alias, a namespace, a template\'s type and value parameter, a structured binding, an init-capture, a concept, a scoped enumeration and a function parameter pack',
    ( own_words(W),
      forall(member(F-L, ['own_class.cpp'-3, 'own_alias.cpp'-3, 'own_namespace.cpp'-3, 'own_tparam.cpp'-3,
                          'own_vtparam.cpp'-3, 'own_binding.cpp'-6, 'own_capture.cpp'-5, 'own_concept.cpp'-3,
                          'own_enumclass.cpp'-3, 'own_pack.cpp'-3]),
             ( atom_concat('../cpp/', F, P), refusal_at(P, L, W) )) )).
own_words('`own\' is a keyword, the owner\'s word, and cannot name a variable, a function, a type or any other thing that the program declares: write another name').

%% A SECOND DEFINITION AT FILE SCOPE IS REFUSED IN C (1.6.7; C17 6.9/5, 6.9.2/1, 6.7/3, 6.7.2.3/1, 6.7.2.2/3; C23
%% 6.7.2.3/1): test/c/redef_*.c, each refused at the second definition's line with clang's words -- a function, an
%% object, an extern object's initializer, a struct at C17 and one of other content at C23, an enum of other values at
%% C23, a tag of another kind, a struct defined in a member, an enumerator, a typedef of another type, a struct of no tag
%% under one typedef name, a function that two headers define, a header with no guard included two times, a header's
%% object defined in the file, and one in a header's arm that only the file's second run keeps, after a late header.
%% A typedef's enum of no tag defined again has its enumerators' words too (1.6.168): the item could not be read.
%% Each is read two times, the second over the reads of its headers that the store keeps:
%% both roads refuse it. A struct defined again with the same content reads whole at C23, as clang takes it
k170 :- check('a second definition at file scope is refused at its line with clang\'s words, on the cold road and the served one: a function, an object, an extern object\'s initializer, a struct at C17 and one of other content at C23, an enum of other values at C23, a tag of another kind, a struct defined in a member, an enumerator, a typedef of another type, a struct of no tag under one typedef name, a function of two headers, a header of no guard included two times, a header\'s object defined in the file, one in an arm that only the second run of the file keeps; a struct of the same content reads whole at C23',
    ( forall(member(r(F, In, L, Std, M), [
          r('redef_fn.c', 'redef_fn.c', 4, 17, 'redefinition of \'f\''),
          r('redef_obj.c', 'redef_obj.c', 4, 17, 'redefinition of \'x\''),
          r('redef_extern.c', 'redef_extern.c', 4, 17, 'redefinition of \'w\''),
          r('redef_tag.c', 'redef_tag.c', 3, 17, 'redefinition of \'s\''),
          r('redef_tag23.c', 'redef_tag23.c', 4, 23, 'type \'struct s\' has incompatible definitions'),
          r('redef_enum23.c', 'redef_enum23.c', 3, 23, 'type \'enum e\' has incompatible definitions'),
          r('redef_kind.c', 'redef_kind.c', 3, 17, 'use of \'s\' with tag type that does not match previous declaration'),
          r('redef_nested.c', 'redef_nested.c', 4, 17, 'redefinition of \'in\''),
          r('redef_enumerator.c', 'redef_enumerator.c', 4, 17, 'redefinition of enumerator \'X\''),
          r('redef_tdenum.c', 'redef_tdenum.c', 4, 17, 'redefinition of enumerator \'A\''),
          r('redef_typedef.c', 'redef_typedef.c', 3, 17, 'typedef redefinition with different types (\'long\' vs \'int\')'),
          r('redef_anon.c', 'redef_anon.c', 4, 17, 'typedef redefinition with different types (\'struct S\' vs \'struct S\')'),
          r('redef_hdr.c', 'redef_h2.h', 1, 17, 'redefinition of \'twice\''),
          r('redef_noguard.c', 'redef_noguard.h', 1, 17, 'redefinition of \'once_only\''),
          r('redef_hobj.c', 'redef_hobj.c', 4, 17, 'redefinition of \'shared\''),
          r('redef_late.c', 'redef_late.c', 7, 17, 'redefinition of \'f\'')]),
             ( redef_refused(F, In, L, Std, M), redef_refused(F, In, L, Std, M) )),
      c('redef_tag.c', P), redef_read(P, 23, R), var(R) )).
redef_refused(F, In, L, Std, M) :- c(F, P), redef_read(P, Std, R), nonvar(R), R = error(refusal(M0, here(H, L0)), _), M0 == M, L0 == L, atom(H), sub_atom(H, _, _, 0, In).
%% a read at C's level Std, the level set back to C17 whatever the read does; R the error it threw, unbound where it read
redef_read(P, Std, R) :- nb_setval('$ccl_c_std', Std), ( catch(cicilang_ast(P, _), E, true) -> R = E ; R = failed ), nb_setval('$ccl_c_std', 17).
%% GCC's cleanup and mode attributes (1.6.8): each refusal at its object's line, read two times as k170's
k171 :- check('GCC\'s cleanup attribute is refused at its object\'s line with clang\'s words, on the cold road and the served one: the name of an object or of a pointer to a function, a name that nothing declares or a function declared after the object, a function of two parameters or of none, a parameter that points to another type, that is no pointer or that is no pointer to the array, no argument and two; and GCC\'s mode attribute, by name',
    forall(member(r(F, L, M), [
          r('cleanup_not_fn.c', 3, '\'cleanup\' argument \'k\' is not a function'),
          r('cleanup_fnptr.c', 4, '\'cleanup\' argument \'fp\' is not a function'),
          r('cleanup_undeclared.c', 3, 'use of undeclared identifier \'nowhere\''),
          r('cleanup_later.c', 3, 'use of undeclared identifier \'later\''),
          r('cleanup_two.c', 4, '\'cleanup\' function \'two\' must take 1 parameter'),
          r('cleanup_none.c', 4, '\'cleanup\' function \'none\' must take 1 parameter'),
          r('cleanup_type.c', 4, '\'cleanup\' function \'byed\' parameter has type \'double *\' which is incompatible with type \'int *\''),
          r('cleanup_value.c', 4, '\'cleanup\' function \'val\' parameter has type \'int\' which is incompatible with type \'int *\''),
          r('cleanup_array.c', 5, '\'cleanup\' function \'bye\' parameter has type \'int *\' which is incompatible with type \'int (*)[2]\''),
          r('cleanup_noarg.c', 3, '\'cleanup\' attribute takes one argument'),
          r('cleanup_twoargs.c', 4, '\'cleanup\' attribute takes one argument'),
          r('mode_attr.c', 3, 'not lowered yet: the \'mode\' attribute, a type of a machine mode\'s size')]),
        ( redef_refused(F, F, L, 17, M), redef_refused(F, F, L, 17, M) ))).
%% A _BitInt'S WIDTH (1.6.57; C23 6.7.2.1/3): at least 1 unsigned and 2 signed, at most BITINT_MAXWIDTH -- 8388608 on
%% x86-64, 128 on arm64, where bitint_arm.c is read for the machine and refused, and read whole for x86-64; each file read for
%% the machine of its limit, whatever the host, arm64's first: the process serves a whole read again, a refused one not (1.6.160)
k173 :- check('a _BitInt\'s width is refused past its limits, in clang\'s words at its line: a signed one of one bit, an unsigned one of none in a cast, one past 8388608 bits by an enumerator, and one past 128 bits for arm64 alone',
    ( c('bitint_arm.c', P0), ccl_kb_forget_file(P0), pp_arch(A0), nb_setval('$pp_arch', arm64),   % arm64's refusal first: a read that is refused keeps nothing, and the process keeps a whole one
      ( redef_refused('bitint_arm.c', 'bitint_arm.c', 3, 23, 'unsigned _BitInt of bit sizes greater than 128 not supported') -> R = yes ; R = no ),
      nb_setval('$pp_arch', x86_64),   % x86-64's limits by name: an arm64 host's stop at 128 bits first (the mac job, 1.6.158)
      ( forall(member(r(F, L, M), [
            r('bitint_narrow.c', 3, 'signed _BitInt must have a bit size of at least 2'),
            r('bitint_zero.c', 3, 'unsigned _BitInt must have a bit size of at least 1'),
            r('bitint_wide.c', 3, 'signed _BitInt of bit sizes greater than 8388608 not supported')]),
          redef_refused(F, F, L, 23, M)),
        c('bitint_arm.c', P), redef_read(P, 23, RX), var(RX) -> R1 = yes ; R1 = no ),
      nb_setval('$pp_arch', A0), R1 == yes, R == yes )).
%% A READ IS KEPT BY THE MACROS IT BEGINS WITH (1.6.161, a report of another program's author; ccl_kb_macros_key/2): one file read
%% through the library's door under no command-line macro, then under -DWITH_FNS, then under none again -- each read its own,
%% where the second was the first's, `[main]' for `[f1, f2, main]', in one process and in the next
k180 :- check('a read is kept by the command line\'s macros: a file read under no -D, then under -DWITH_FNS, then under none, each its own functions',
    once(( c('dkey.c', P), dkey_fns(P, F0), ccl_pp_cmdline([define('WITH_FNS')]), dkey_fns(P, F1), ccl_pp_cmdline([]), dkey_fns(P, F2),
      F0 == [main], F1 == [f1, f2, main], F2 == [main] ))).   % once: a read leaves choices, and the gate's later checks ran again behind its last
dkey_fns(P, Fs) :- once(cicilang_ast(P, unit(Is))), findall(N, member(function(_, _, _, N, _, _, _), Is), Fs).
%% THE DOORS' ERROR TERMS ARE AT #line'S PLACE (1.6.162): a syntax error, an #error and a check's error after `#line 40
%% "orig.c"' name orig.c and 40, and after `#line 40' alone the line 40; a unit read before another file whose run the store
%% serves not keeps its places; a
%% file read again under no -DWITH_LINE drops the mapping of its read under it; a refusal's here(F, L) is mapped too
k181 :- check('the doors\' error terms are at #line\'s place: a syntax error, an #error and a check\'s error after #line 40 "orig.c" name orig.c and 40, after #line 40 alone the line 40, a unit read before another file keeps them, and a read again under no -D drops its old mapping',
    once(( c('lineterm.c', P1), catch(cicilang_ast(P1, _), error(E1, _), true), E1 == syntax_error(cicilang_ast('orig.c', line(40), near(40))),
      c('lineerr.c', P2), catch(cicilang_ast(P2, _), error(E2, W2), true), E2 == pp_error('stop here'), W2 == here('orig.c', 40),
      c('linewhere.c', P3), cicilang_ast(P3, A3), catch(cicilang_ir([A3], _), error(_, W3), true), W3 == where(bad, here('orig.c', 40)),
      c('linewhere_same.c', P4), cicilang_ast(P4, A4), catch(cicilang_ir([A4], _), error(_, W4), true), W4 == where(bad, line(40)),
      cicilang_ast(P3, A5), catch(cicilang_ast(P1, _), _, true), catch(cicilang_ir([A5], _), error(_, W5), true), W5 == where(bad, here('orig.c', 40)),
      c('linedrop.c', P6), ccl_pp_cmdline([define('WITH_LINE')]), catch(cicilang_ast(P6, _), error(E6, _), true), ccl_pp_cmdline([]),
      E6 == syntax_error(cicilang_ast('orig.c', line(41), near(41))), catch(cicilang_ast(P6, _), error(E7, _), true), E7 == syntax_error(cicilang_ast(P6, line(5), near(5))),
      c('lineown.c', P8), catch(cicilang_ast(P8, _), error(refusal(_, W8), _), true), W8 == here('orig.c', 41) ))).
%% THE TREE'S LINES ARE #line'S (1.6.162, the owner's decision): the doors' tree carries the presumed lines, a header's by its
%% own #line, as clang's dump -- hok at 70, ok at 3, bad at 40 and its return at 41, last at 10 --; cicilang_ast/3's tokens
%% left unread carry them too, and the tree read before a syntax error; cicilang_ir/2 lowers the read's own tree
k182 :- check('the tree that the doors answer carries #line\'s lines, a header\'s by its own #line, as clang\'s tree dump, and the tokens left unread too; cicilang_ir/2 lowers it',
    once(( c('linetree.c', P), cicilang_ast(P, unit(Is)), member(include(2, _, file(_, _, unit(Hs))), Is), memberchk(function(70, static, _, hok, _, _, _), Hs),
      memberchk(function(3, _, _, ok, _, _, _), Is), memberchk(function(40, _, _, bad, _, _, block([return(41, int(1))])), Is),
      memberchk(function(10, _, _, last, _, _, _), Is), cicilang_ir([unit(Is)], _),
      c('lineterm.c', P1), cicilang_ast(P1, unit(Ks), [tok(_, _, 40)|_]), memberchk(function(2, _, _, ok, _, _, _), Ks),
      c('lineterm2.c', P2), catch(cicilang_ast(P2, _), error(_, cicilang_ast(_, unit(Gs))), true), memberchk(function(40, _, _, good, _, _, _), Gs) ))).
%% A LONG FILE UNDER #line GOES THROUGH THE DOORS OVER THE STORE (1.6.166): the door kept such a file's own tree as a clause, a
%% clause of this process is the store's, and the store's clause has 65,338 characters -- a file of 1,200 functions was
%% `resource_error(clause_length)'. The tree is a global of the process (ccl_door_tree/3). The file is written here: its
%% text is the count's, and no fixture of half a megabyte stands in the tree
k183 :- check('a long file under #line goes through the doors over the store: 1,200 functions, their lines #line\'s, lowered',
    once(( tmp_file(cicilang, T), atom_concat(T, '.c', P),
      setup_call_cleanup(open(P, write, St),
        ( format(St, '#line 100 "orig.c"~n', []),
          forall(between(1, 1200, I), format(St, 'int f~d(int a, int b) { int c = a * ~d + b; if (c > ~d) { c = c - a; } else { c = c + b * 2; } return c + ~d; }~n', [I, I, I, I])),
          format(St, 'int main(void) { return f1(1, 2) - f1(1, 2); }~n', []) ),
        close(St)),
      catch(( cicilang_ast(P, unit(Is)), cicilang_ir([unit(Is)], IR) ), E, true), catch(delete_file(P), _, true),
      var(E), memberchk(function(100, _, _, f1, _, _, _), Is), memberchk(function(1299, _, _, f1200, _, _, _), Is), memberchk(function(1300, _, _, main, _, _, _), Is),
      sub_atom(IR, _, _, _, 'define i32 @f1200('), \+ ( catch(clause('$ccl_lm_raw'(_, _, _), true), _, fail) ) ))).
%% A LIBRARY HEADER THAT DEFINES A __STDC_WANT_* NAME GIVES NO LATER #include A CONFIGURATION OF ITS OWN (1.6.166, pp_ftm_lib_table/1):
%% the program's own header after it was read a second time, in the file's parse, under the key of a configuration that only
%% Apple's <sys/cdefs.h> made. It is the file's text now (1.6.196), and no key of it stands in the process's unit cache. The library header is test/c/syslib's,
%% which the gate's run names as a library directory
k184 :- check('a library header that defines a __STDC_WANT_* name gives no later #include a configuration of its own: the program\'s own header after it is the file\'s text, no read of its own, and the unit\'s #pragma weak names stand',
    once(( c('syslib_weak.c', P), c('syslib_weak.h', H), cicilang_ast(P, unit(Is)),
      nb_getval('$ccl_unit_paths', Ks), atom_concat(H, '@', Pre), findall(K, ( member(K, Ks), sub_atom(K, _, _, _, Pre) ), Hs0), Hs0 == [],
      member(function(_, _, _, lk_want_fn, _, _, _), Is),
      member(declaration(_, _, _, Vs), Is), memberchk(var(twice_alias, _, _), Vs) ))).
%% AN UNUSED DEFINITION OF THE PROGRAM'S OWN HEADER LEAVES NOTHING IN THE MODULE (1.6.196, ir_item('$hdr_trial'(I))): it is lowered for
%% its words alone and the module's state is put back, so the IR holds no function, object, string or declaration of hu3.h's
k184b :- check('an unused static function and object of the program\'s own header are lowered for their words and leave nothing in the IR',
    once(( c('group196/A/hu3.c', P), cicilang_ast(P, U), cicilang_ir([U], IR),
      \+ ( member(N, ['@conv', '@fmt', '@lanes', '@twice', '@leak', '@table', '@ini', '@calls', '@wc', '@nowhere', 'c"zero']), sub_atom(IR, _, _, _, N) ),
      sub_atom(IR, _, _, _, '@main') ))).
%% THE TABLES OF THE HEADERS OF A LIBRARY PATH (1.6.199, lib1.c over syslib/include's lk_lp.h, lk_lpop.h, lk_lg.h, lk_l1.h and lk_l2.h;
%% the preprocessor's pp_lib_pack/6, pp_table_void/4 and pp_macro_place/3): the sizes and the value are clang's; -isystem's headers
%% are the file's text, so no program over them reads a table
k184c :- check('headers of a library path: a cap that one leaves is its includer\'s, once where a guard holds the header, a guarded header gives its macros once, and the note of a macro defined again names the header that gives its value',
    once(( c('group196/A/lib1.c', P), cicilang_ast(P, U), nb_getval('$pp_warnings', Ws), term_to_atom(Ws, WA), sub_atom(WA, _, _, _, 'lk_l2.h'), \+ sub_atom(WA, _, _, _, 'lk_l1.h'),
      cicilang_ir([U], IR), sub_atom(IR, _, _, _, '[i32 5, i32 5, i32 8, i32 10, i32 8, i32 2]') ))).
%% ... AND A __STDC_WANT_* NAME THAT ONE OF THEM DEFINES AND THE NEXT ASKS IN ITS OWN TEXT (1.6.214, group196/C/libwant1.c over lk_want.h and
%% lk_ask1.h; the preprocessor's pp_ftm_asked/2): the second is read with the name defined, `typedef long', as clang reads it
k184d :- check('headers of a library path: a __STDC_WANT_* name that one defines and the next asks in its own text is defined there',
    once(( c('group196/C/libwant1.c', P), cicilang_ast(P, U), cicilang_ir([U], IR), sub_atom(IR, _, _, _, '[i32 8, i32 1]') ))).
%% A LIBRARY HEADER'S READ IS RAW WHERE THE RAW READ IS ITS TEXT, AND PREPROCESSED WHERE IT IS NOT (1.6.166, ccl_read_unit/3): the
%% raw read runs no directive and expands no macro, so it is the header's text where the include guard is its one conditional and
%% no item names a macro (lk_guard.h, and lk_want.h, whose conditionals hold directives alone) -- a rule that sent every guarded
%% header to its preprocessed read would pass every build --; an item in a conditional's arm, an #include in one, a predefined
%% macro, a macro of an included header or of the header's own lines, a first conditional that is no guard (lk_half.h) and a
%% header that its includer alone may read are each read preprocessed
k185 :- check('a library header whose raw read is its text stays raw -- its guard alone, directives in its arms --, and one with an item in an arm or a macro in an item is read preprocessed',
    once(( c('syslib.c', P), cicilang_ast(P, unit(Is)),
      findall(N-How, ( member(include(_, system(N), file(_, How, _)), Is), sub_atom(N, 0, _, _, lk_) ), Rs0), msort(Rs0, Rs),
      Rs == ['lk_guard.h'-raw, 'lk_half.h'-preprocessed, 'lk_machine.h'-preprocessed, 'lk_once.h'-preprocessed, 'lk_outer.h'-preprocessed, 'lk_own.h'-preprocessed,
             'lk_plain.h'-preprocessed, 'lk_tab.h'-preprocessed, 'lk_types/lk_intmax.h'-preprocessed, 'lk_use.h'-preprocessed],
      c('syslib_weak.c', P2), cicilang_ast(P2, unit(Js)), memberchk(include(_, system('lk_want.h'), file(_, raw, _)), Js) ))).
%% A HEADER'S TABLE KEEPS EACH MACRO'S PLACE (1.6.167, pp_place_note/2, pp_place_groups/3, pp_macro_place/3): the file and the
%% line of its #define, one text a file under `#at:0', `#at:1' ..., 200 names a text -- an object-like and a function-like
%% macro of lk_defs.h, the first, the 200th, the 201st and the last of lk_many.h's 450, no row a macro; the file's own macro
%% and its own header's by the run's place; a name that nothing defines has none
k186 :- check('a library header\'s table keeps each macro\'s place, 200 names a text, and the run keeps the file\'s own and its own header\'s',
    once(( c('places.c', P), ccl_kb_forget_file(P), cicilang_ast(P, _),   % read now: a store that an earlier run of the gate filled serves the file with no run of the preprocessor (1.6.194)
     
      pp_macro_place('LK_TINY', F1, 15), sub_atom(F1, _, _, 0, '/lk_defs.h'), pp_macro_place('LK_NOT', F1, 18), pp_macro_place('LK_LIMIT', F1, 6),
      pp_macro_place('LK_M000', F2, 4), sub_atom(F2, _, _, 0, '/lk_many.h'), pp_macro_place('LK_M199', F2, 203), pp_macro_place('LK_M200', F2, 204), pp_macro_place('LK_M449', F2, 453),
      pp_macro_place('OWN_PLACE', P, 6), pp_macro_place('HVAL', F3, 8), sub_atom(F3, _, _, 0, '/macrowords.h'),
      \+ pp_macro_place('LK_NO_SUCH', _, _),
      nb_getval('$pp_hdrs', Hs), member(hk(_, HP, Kind), Hs), sub_atom(HP, _, _, 0, '/lk_many.h'),
      pp_header_macro_in(Kind, HP, '#at:0', _, A0), sub_atom(A0, _, _, _, ' LK_M000:4 '), \+ sub_atom(A0, _, _, _, ' LK_M200:'),
      pp_header_macro_in(Kind, HP, '#at:2', _, A2), sub_atom(A2, _, _, _, ' LK_M449:453 '), \+ pp_header_macro_in(Kind, HP, '#at:LK_M000', _, _) ))).
%% A LINUX TARGET'S DIRECTORIES ARE NO MAC'S (1.6.176; ccl_local_dirs/1, ccl_sdk_dirs/1): on a Mac, a Linux target read the Mac
%% SDK's <string.h> and searched Homebrew's /opt/homebrew/include, where clang searches neither for it; a Darwin target with
%% no root keeps both. The target is set for the check and put back after it
k187 :- check('a Linux target\'s local and library directories are no Mac\'s, and a Darwin target\'s with no root are',
    once(( ( nb_current('$ccl_target', T0) -> true ; T0 = '$none' ),
      setup_call_cleanup(true,
        ( nb_setval('$ccl_target', target(x86_64, linux, 'x86_64-unknown-linux-gnu')), \+ ccl_root(_),
          ccl_local_dirs(L1), L1 == ['/usr/local/include'], ccl_sdk_dirs(S1), \+ ( member(D1, S1), sub_atom(D1, _, _, _, 'MacOSX.sdk') ),
          nb_setval('$ccl_target', target(arm64, darwin, 'arm64-apple-macosx13.0.0')),
          ( ccl_root(_) -> true ; ccl_local_dirs(L2), memberchk('/opt/homebrew/include', L2), ccl_sdk_dirs(S2), member(D2, S2), sub_atom(D2, _, _, _, 'MacOSX.sdk') ) ),
        ( T0 == '$none' -> nb_delete('$ccl_target') ; nb_setval('$ccl_target', T0) )) ))).
%% A CONSTRUCTOR'S AND A DESTRUCTOR'S SYMBOL (1.6.177; ir_ita_cdtor/1, Itanium 5.1.4): C1, C2, D1 and D2 as the nested name's last
%% part -- after template arguments, an unnamed namespace, an inline namespace, a local class's function, a substitution, a
%% constructor template's own arguments --, and not a deleting destructor, a thunk, an operator, a conversion or a C3; the symbols
%% are clang++'s for arm64-apple-macos13
k188 :- check('a constructor\'s and a destructor\'s Itanium symbol, C1, C2, D1 and D2, a thunk\'s of one too, is told from every other',
    ( forall(member(S, ['_ZN12_GLOBAL__N_12AnC1Ev', '_ZN12_GLOBAL__N_12AnD1Ev', '_ZN1DC1ERKS_', '_ZN1DC1Ei', '_ZN1DD1Ev', '_ZN1PIJidEEC1Ev',
                         '_ZN1XIiEC1Ev', '_ZN1XIiEC1IdEET_', '_ZN1XIiED1Ev', '_ZN1YILi5EEC1Ev', '_ZN1n2v12InC1Ev', '_ZN1n2v12InD1Ev', '_ZN2FnIFviEEC1Ev',
                         '_ZZ3usevEN1LC1Ev', '_ZZ3usevEN1LC2Ev', '_ZZ3usevEN1LD2Ev', '_ZNSt3__16vectorIiNS_9allocatorIiEEEC2Ev',
                         '_ZNSt3__16vectorIiNS_9allocatorIiEEED1Ev', '_ZN1A1BC2Ev',
                         '_ZThn8_N1DD1Ev', '_ZTv0_n24_N3LowD1Ev', '_ZThn16_N1DD2Ev', '_ZTvn8_n24_N3LowD1Ev']), ir_ita_cdtor(S)),
      forall(member(S, ['_ZN1DcvbEv', '_ZN1DplERKS_', '_Z3usev', '_ZN1DD0Ev', '_ZThn8_N1DD0Ev', '_ZTv0_n24_N3LowD0Ev', '_ZTV3Low', '_ZTI3Low', '_ZTh_N1DD1Ev', '_ZNK5Shape4areaEv', '_ZN1AC3Ev', main]),
             \+ ir_ita_cdtor(S)) )).
%% A CLASS'S NAMES LEAVE WITH ITS READ (1.6.9): in C++ a class's member names stand in a frame while its body is read,
%% and a read that a macro's refusal stops inside a member's body leaves them to no later read of the process --
%% the println of `ownglobal_next.cpp', read after `ownglobal_left.cpp', is the global macro's, a call of printf
k172 :- check('a class\'s member names leave with its read: a C++ read refused inside a member\'s body leaves them to no later read, whose println is the global macro\'s',
    ( c('../cpp/ownglobal_left.cpp', P1), catch(cicilang_ast(P1, _), error(E1, _), true), nonvar(E1), E1 = macro_failed(print, _),
      c('../cpp/ownglobal_next.cpp', P2), cicilang_ast(P2, unit(Is)), member(function(_, _, _, main, _, _, block(B)), Is),
      memberchk(expr(_, call(id(printf), _)), B) )).

k110 :- check('a type macro that fails, two instances that one name names, and a typed call of a macro with no typed form are refused at the use',
    ( c('tmacro_fail.c', P1), c('tmacro.pl', M), catch(cicilang_ast(P1, _), error(E1, here(P1, 3, in_macro(type_none, M))), true), E1 == macro_failed(none, [base([], [int])]),
      c('tmacro_same.c', P2), catch(cicilang_ast(P2, _), error(macro_error(pair, _, error(ctext_error(T2), _)), here(P2, 7, _)), true),
      T2 == 'the instance\'s type is the type of pair<a_b, c>\'s instance',
      c('tmacro_typed.c', P3), catch(cicilang_ast(P3, _), error(macro_error(T3, here(P3, 3)), _), true), T3 == 'the macro twice takes no types before its 1 argument(s)' )).

k83 :- check('pp_defs.h is preprocessed (its false group is not C): #if/#elif/#else, defined, __has_include, ##, #, __VA_ARGS__, a continuation, __LINE__',
    ( unit('pp.c', unit([include(1, local('pp_defs.h'), file(_, preprocessed, unit(Is)))|_])),
      member(typedef(_, [var(mytype, base([], [int]), none)]), Is),
      member(declaration(_, static, _, [var(pp_text, _, str(S))]), Is), atom_codes(A, S), A == 'hello world',
      member(declare(_, base(_, [enum(_, Es)])), Is),
      member(enumerator('PP_AREA', int(12)), Es), member(enumerator('PP_CAT', int(42)), Es),   % C folds an enumerator at the read (0.195)
      member(enumerator('PP_TAKEN', int(1)), Es), member(enumerator('PP_HAS', int(1)), Es), member(enumerator('PP_BITS', int(64)), Es),
      member(enumerator('PP_ZERO', int(7)), Es), member(enumerator('PP_LINE', int(40)), Es) )).

%% the native lexer (module/cicilang.cicili) against the DCG (ccl_lex//2), on
%% the corners fixture in every mode and both languages, the real fixtures,
%% and the SDK's headers: the same tokens, the same rest; the preprocessor's
%% marked mode (0.209, ccl_lex_marked//2) its marks of white space too -- the
%% DCG's mark of a name's spelling aside, '$ucn' (0.228): a line that writes
%% one is the DCG's alone (ccl_lex_atom_marked/4)
k84 :- check('the native lexer gives the DCG\'s tokens and rest on lexer.c (line/punct/punctsp, c/cpp), rich.c, cocolog.c, btree_del.c, classes.cpp, cdefs.h, math.h',
    ( c('lexer.c', Lex), c('rich.c', Rich), c('cocolog.c', Coc), c('run/btree_del.c', Bt), c('../cpp/classes.cpp', Cls),
      lex_same(Lex, line, c), lex_same(Lex, punct, c), lex_same(Lex, line, cpp), lex_same(Lex, punct, cpp),
      lex_same(Lex, punctsp, c), lex_same(Lex, punctsp, cpp), lex_same(Cls, punctsp, cpp),
      lex_same(Rich, line, c), lex_same(Coc, line, c), lex_same(Bt, line, c), lex_same(Cls, line, cpp),
      lex_sdk('sys/cdefs.h', line, c), lex_sdk('sys/cdefs.h', punct, c), lex_sdk('math.h', punct, c), lex_sdk('math.h', punctsp, c) )).
k85 :- check('and the native lexer is the one the reader runs',
    ( nb_getval('$ccl_lexer', native) )).
%% ... numbers with a fault, which both lexers leave alike (1.6.196): an exponent with no digit is no part of the number, and the dot
%% before a digit is then a punctuator -- the native lexer gave an integer of no digits there for good --; a hex number with a point
%% and no exponent, and `0x' alone, end the text's tokens
k190 :- check('the native lexer gives the DCG\'s tokens and rest on numbers with a fault, `.5e;\' and `1.5e+\' among them, and ends (1.6.196)',
    ( forall(( member(Md, [line, punct]), member(A, ['x = .5e;', 'x = 1.5e;', '1.e+ y', '.5e+x', '1ex', '..5e-', '.5e', '1.5e+', '0x;', '0b2', '0x.p1', '0x1.8;', '0x1p;', '1..5e', '.5E+-1']) ), lex_fault(Md, A, _, _)),
      lex_fault(line, 'x = .5e;', [_, _, tok(p, '.', 1), tok(int, 5, 1), tok(id, e, 1), tok(p, ';', 1)], []),
      lex_fault(line, '0x1.8;', [], [_|_]), lex_fault(punct, '0x1.8;', [tok(num, _, 1), tok(p, ';', 1)], []) )).
lex_fault(Md, A, T, R) :-
    ccl_ensure_globals, nb_getval('$ccl_hash', M0), nb_setval('$ccl_hash', Md), atom_codes(A, Cs), ccl_lex_lang(Lg),
    ( phrase(ccl_lex(1, T1), Cs, R1), ccl_lex_native(A, 1, Md, Lg, T2, R2) -> Ok = true ; Ok = false ),
    nb_setval('$ccl_hash', M0), Ok == true, T1 == T2, R1 == R2, T = T1, R = R1.
k94 :- check('an identifier\'s characters past ASCII by the language and its level, and the white space past ASCII (0.221): the native lexer gives the DCG\'s tokens -- a, the euro sign and b one name in C17 and C11, a name, tok(other, 8364) and a name in C23 and C++; a middle dot first a name in C17 and tok(other, 183) in C++; a combining acute after x one name in C11 and the name x and tok(other, 769) in C99; a no-break space two names',
    ( lex_both([105,110,116,32,97,8364,98,59], c, 17, T1), T1 = [tok(kw, int, 1), tok(id, A1, 1), tok(p, ';', 1)], atom_codes(A1, [97,8364,98]),
      lex_both([105,110,116,32,97,8364,98,59], c, 11, T1),
      lex_both([105,110,116,32,97,8364,98,59], c, 23, T2), T2 = [tok(kw, int, 1), tok(id, a, 1), tok(other, 8364, 1), tok(id, b, 1), tok(p, ';', 1)],
      lex_both([105,110,116,32,97,8364,98,59], cpp, 17, T2),
      lex_both([105,110,116,32,183,120,59], c, 17, T3), T3 = [tok(kw, int, 1), tok(id, A3, 1), tok(p, ';', 1)], atom_codes(A3, [183,120]),
      lex_both([105,110,116,32,183,120,59], cpp, 23, T4), T4 = [tok(kw, int, 1), tok(other, 183, 1), tok(id, x, 1), tok(p, ';', 1)],
      lex_both([105,110,116,32,120,769,59], c, 11, T5), T5 = [tok(kw, int, 1), tok(id, A5, 1), tok(p, ';', 1)], atom_codes(A5, [120,769]),
      lex_both([105,110,116,32,120,769,59], c, 99, T6), T6 = [tok(kw, int, 1), tok(id, x, 1), tok(other, 769, 1), tok(p, ';', 1)],
      lex_both([105,110,116,32,97,160,98,59], c, 23, T7), T7 = [tok(kw, int, 1), tok(id, a, 1), tok(id, b, 1), tok(p, ';', 1)],
      lex_both([105,110,116,32,97,12288,98,59], cpp, 17, T7) )).
%% the codes lexed by both lexers in the preprocessor's mode, in the language at the C level: the same tokens, all of the text
k189 :- check('a literal past 64 bits keeps its whole value, the native lexer\'s token the DCG\'s, a hexadecimal, binary or octal one `0x\' and its digits, a decimal one its digits, a suffix\'s kind and the separators among them (1.6.188, ccl_lx_bigtext)',
    ( ccl_ensure_globals, nb_getval('$ccl_hash', M0), nb_getval('$ccl_lang', L0), ( nb_current('$ccl_c_std', S0) -> true ; S0 = 17 ),
      nb_setval('$ccl_hash', line), nb_setval('$ccl_lang', c), nb_setval('$ccl_c_std', 23),
      findall(S, ( member(S-K-A, ["0x1ffffffffffffffff"-int-'0x1ffffffffffffffff', "0x10000000000000001"-int-'0x10000000000000001',
                                  "0b11111111111111111111111111111111111111111111111111111111111111111"-int-'0x1ffffffffffffffff',
                                  "0777777777777777777777777"-int-'0xffffffffffffffffff', "99999999999999999999"-int-'99999999999999999999',
                                  "0x1FFFFFFFFFFFFFFFFull"-ullong-'0x1ffffffffffffffff', "0x1'0000'0000'0000'0000"-int-'0x10000000000000000',
                                  "1'8446'7440'7370'9551'616"-int-'18446744073709551616', "0xffffffffffffffff"-int-'0xffffffffffffffff'] ),
                   \+ ( string_codes(S, Cs), phrase(ccl_lex(1, T1), Cs, []), atom_codes(At, Cs), ccl_lex_lang(Lg), ccl_lex_native(At, 1, line, Lg, T2, []), T1 == T2, T1 = [tok(K, big(A), 1)] ) ), Bad),
      nb_setval('$ccl_hash', M0), nb_setval('$ccl_lang', L0), nb_setval('$ccl_c_std', S0), Bad == [] )).
lex_both(Cs, Lang, Std, T) :-
    ccl_ensure_globals, nb_getval('$ccl_hash', M0), nb_getval('$ccl_lang', L0), ( nb_current('$ccl_c_std', S0) -> true ; S0 = 17 ),
    nb_setval('$ccl_hash', punct), nb_setval('$ccl_lang', Lang), nb_setval('$ccl_c_std', Std),
    ( phrase(ccl_lex(1, T1), Cs, R1), atom_codes(A, Cs), ccl_lex_lang(Lg), ccl_lex_native(A, 1, punct, Lg, T2, R2) -> Ok = true ; Ok = false ),
    nb_setval('$ccl_hash', M0), nb_setval('$ccl_lang', L0), nb_setval('$ccl_c_std', S0),
    Ok == true, T1 == T2, R1 == [], R2 == [], T = T1.
lex_sdk(Name, Mode, Lang) :- ( ccl_include_path(Ds), member(D, Ds), atom(D), atomic_list_concat([D, '/', Name], F), exists_file(F) -> lex_same(F, Mode, Lang) ; true ).
lex_same(File, Mode, Lang) :-
    nb_getval('$ccl_hash', M0), nb_getval('$ccl_lang', L0),
    ( Mode == punctsp -> H = punct, G = ccl_lex_marked(1, T1) ; H = Mode, G = ccl_lex(1, T1) ),
    nb_setval('$ccl_hash', H), nb_setval('$ccl_lang', Lang),
    read_file_to_codes(File, Cs), phrase(G, Cs, R1), atom_codes(A, Cs), ccl_lex_native(A, 1, Mode, Lang, T2, R2),
    nb_setval('$ccl_hash', M0), nb_setval('$ccl_lang', L0),
    lex_no_ucn(T1, T1a), T1a == T2, R1 == R2, T1 = [_|_], ( Mode == punctsp -> memberchk(h(_, ['$sp']), T1), memberchk(tok(_, _, _), T1) ; true ).
lex_no_ucn([], []).
lex_no_ucn([h(T, Ms)|Xs], [Y|Ys]) :- !, findall(M, ( member(M, Ms), M \= '$ucn'(_) ), Ms1), ( Ms1 == [] -> Y = T ; Y = h(T, Ms1) ), lex_no_ucn(Xs, Ys).
lex_no_ucn([X|Xs], [X|Ys]) :- lex_no_ucn(Xs, Ys).
%% A NAME WRITTEN WITH A UNIVERSAL CHARACTER NAME in the marked mode (0.228): the token the name's, marked with its
%% spelling for `#x', `S(caf\u00e9) x' over codes, and the line the DCG's
k95 :- check('a name written with a universal character name is marked with its spelling in the preprocessor\'s marked mode, h(tok(id, N, L), [\'$ucn\'(Spelling)]), which #x spells (0.228); such a line is the DCG\'s',
    ( Cs = [83,40,99,97,102,92,117,48,48,101,57,41,32,120], atom_codes(A, Cs), ccl_ucn_text(A),
      ccl_ensure_globals, nb_getval('$ccl_hash', M0), nb_getval('$ccl_lang', L0), ( nb_current('$ccl_c_std', S0) -> true ; S0 = 17 ),
      nb_setval('$ccl_hash', punct), nb_setval('$ccl_lang', c), nb_setval('$ccl_c_std', 17),
      ( ccl_lex_atom_marked(A, 1, T, R) -> true ; T = none ), nb_setval('$ccl_hash', M0), nb_setval('$ccl_lang', L0), nb_setval('$ccl_c_std', S0),
      R == [], T = [h(tok(id, 'S', 1), ['$sp']), tok(p, '(', 1), h(tok(id, N, 1), ['$ucn'(Sp)]), tok(p, ')', 1), h(tok(id, x, 1), ['$sp'])],
      atom_codes(N, [99,97,102,233]), atom_codes(Sp, [99,97,102,92,117,48,48,101,57]) )).

k87 :- check('C23 (-std=c23): constexpr a constant that folds, enum : unsigned char, [[maybe_unused]], typeof, static_assert with and without a message, _Static_assert',
    ( unit_c('run/c23.c', 23, unit(Is)),
      member(declaration(_, none, base(Q, [int]), [var('K', _, int(7))]), Is), memberchk(const, Q),
      member(declare(_, base(_, [enum('Small', [enum_base(base([], [unsigned, char])), enumerator('A', int(1)), enumerator('B', none)])])), Is),
      member(static_assert(_, bin('==', id('K'), int(7)), str(_)), Is),
      member(static_assert(_, bin('>', id('K'), int(0)), none), Is),
      member(static_assert(_, bin('==', sizeof_type(_), int(4)), str(_)), Is),
      member(typedef(_, [var(kint, base([], [typeof(base(KQ, [int]))]), none)]), Is), memberchk(const, KQ) )).   % typeof(K) is K's type where it stands (1.6.2)
k89 :- check('C23: __VA_OPT__ keeps or drops its group, #embed puts the resource\'s bytes where it stood (limit, prefix, suffix, if_empty), __has_embed and __has_c_attribute answer',
    ( unit_c('run/c23pp.c', 23, unit(Is)),
      member(declaration(_, static, _, [var(data, _, init([item(_, int(104)), item(_, int(101)), item(_, int(108)), item(_, int(108)), item(_, int(111))]))]), Is),
      member(declaration(_, static, _, [var(part, _, init([item(_, int(1)), item(_, int(104)), item(_, int(101)), item(_, int(108)), item(_, int(99))]))]), Is),
      member(declaration(_, static, _, [var(none, _, init([item(_, int(7)), item(_, int(8))]))]), Is),
      member(directive(_, '#define E1 1'), Is), member(directive(_, '#define E2 1'), Is), member(directive(_, '#define E3 1'), Is), member(directive(_, '#define A1 1'), Is),
      member(function(_, _, _, main, _, _, block(B)), Is),
      member(expr(_, call(id(printf), [str(_)])), B),
      member(expr(_, call(id(printf), [str(_), int(1), int(2)])), B) )).
k91 :- check('C11 and C17: L"wide" is wstr, u"..." u16str, U"..." u32str, u8"..." a plain str, the chars alike; _Thread_local is the qualifier thread_local; int v[n] keeps its bound',
    ( unit('run/c17rest.c', unit(Is)),
      member(declaration(_, none, base(Q, [int]), [var(counter, _, int(5))]), Is), memberchk(thread_local, Q),
      member(declaration(_, static, base(Q2, [int]), [var(hidden, _, none)]), Is), memberchk(thread_local, Q2),
      member(function(_, _, _, main, _, _, block(B)), Is),
      member(declaration(_, none, _, [var(v, arr(id(n), base([], [int])), none)]), B),
      member(declaration(_, none, _, [var(w, _, wstr([119, 105, 100, 101]))]), B),
      member(declaration(_, none, _, [var(u, _, str([117, 116, 102, 56]))]), B),
      member(declaration(_, none, _, [var(s16, _, u16str([97, 98]))]), B),
      member(declaration(_, none, _, [var(s32, _, u32str([120, 121, 122, 195, 169]))]), B),
      member(expr(_, call(id(printf), [_, cast(_, sizeof(wchr(120)))|_])), B) )).
k92 :- check('GNU\'s __int128 is a type word: typedef __int128 i128 and typedef unsigned __int128 u128 read, struct W holds one, and a cast to it reads',
    ( unit('run/int128.c', unit(Is)),
      member(typedef(_, [var(i128, base(_, S1), none)]), Is), memberchk('__int128', S1), \+ memberchk(unsigned, S1),
      member(typedef(_, [var(u128, base(_, S2), none)]), Is), memberchk('__int128', S2), memberchk(unsigned, S2),
      member(declare(_, base(_, [struct('W', Ms)])), Is), member(member(base(_, S3), v, none), Ms), memberchk('__int128', S3),
      member(function(_, _, _, mul, _, _, _), Is) )).
k93 :- check('a float in a stored read comes back exactly, 17 digits and the largest double: cocolog writes a float with 15 (0.132)',
    ( c('floats.c', P), ccl_kb_forget_file(P), cicilang_ast(P, A), ccl_kb_cached(P, top, B), A == B,
      A = unit(Is), member(declaration(_, _, _, [var(b, _, float(F))]), Is), F =:= 1.7976931348623157e308,
      member(declaration(_, _, _, [var(a, _, float(G))]), Is), G =\= 0.3 )).
k90 :- check('C23: _BitInt(N) a specifier, _Generic chosen at the read, _Alignof and alignof, _Alignas kept as the qualifier aligned(E), nullptr_t and unreachable() from <stddef.h>',
    ( unit_c('run/c23b.c', 23, unit(Is)),
      member(declaration(_, none, base(_, [bitint(int(7))]), [var(small, _, int(60))]), Is),
      member(declaration(_, none, base(_, S12), [var(twelve, _, int(4000))]), Is), memberchk(bitint(int(12)), S12), memberchk(unsigned, S12),
      member(function(_, _, _, main, _, _, block(B)), Is),
      member(declaration(_, none, _, [var(np, base([], [typedef(nullptr_t)]), nullptr)]), B),
      member(declaration(_, none, base(QA, [int]), [var(aligned, _, int(5))]), B), memberchk(aligned(int(16)), QA),
      member(expr(_, call(id('__builtin_unreachable'), [])), B),
      member(expr(_, call(id(printf), [_, int(1), int(2), int(3), int(4), int(9), cast(_, alignof_type(_)), id(mut)])), B) )).
k88 :- check('C23: bool/true/false and nullptr are the language\'s, auto deduces, an array bound folds from a constexpr, 0b101010 and 1\'000\'000 are numbers',
    ( unit_c('run/c23.c', 23, unit(Is)), member(function(_, _, _, main, _, _, block(B)), Is),
      member(declaration(_, none, base([], [bool]), [var(t, _, bool(true))]), B),
      member(declaration(_, none, base([], [bool]), [var(f, _, bool(false))]), B),
      member(declaration(_, none, _, [var(p, ptr([], base([], [int])), nullptr)]), B),
      member(declaration(_, none, base([], [int]), [var(n, _, bin('+', id('K'), int(1)))]), B),
      member(declaration(_, none, _, [var(arr, arr(int(7), _), none)]), B),   % C folds a bound over a named constant at the read (0.195)
      member(expr(_, assign('=', index(id(arr), int(0)), int(42))), B),
      member(declaration(_, none, _, [var(big, _, int(1000000))]), B),
      member(declaration(_, none, _, [var(d, _, float(15.25))]), B) )).
k86 :- check('macros.c: SQ(a[i]) expanded, CAT(tw, o) a name, NULL the cast, the #if group gone, #define kept as a directive item',
    ( unit('macros.c', unit(Is)), member(directive(6, '#define SQ(x) ((x) * (x))'), Is), \+ member(directive(_, '#  define BITS 32'), Is),
      member(declaration(21, none, _, [var(two, _, int(2))]), Is),
      fn_body('macros.c', main, B), member(declaration(_, none, _, [var(a, arr(int(4), _), _)]), B),
      member(declaration(_, none, _, [var(p, _, cast(ptr([], base([], [void])), int(0)))]), B),
      member(for(_, _, _, _, expr(_, assign('+=', id(sum), bin('*', index(id(a), id(i)), index(id(a), id(i)))))), B) )).

t_checks :-
    section('hello.c, whole'),
    k1,
    k2,
    k3,
    k4,
    k5,
    section('includes: found on the inclusion path, read, and their typedefs known'),
    k6,
    k7,
    k8,
    k9,
    k10,
    k11,
    k12,
    k13,
    section('the knowledge base remembers what was read, by modification time'),
    k14,
    k15,
    k16,
    k17,
    k18,
    section('macros: a .pl included is a set of macro functions over ASTs'),
    k19,
    k20,
    k21,
    k22,
    k23,
    k24,
    k25,
    k26,
    k27,
    k28,
    k29,
    k79,
    k80,
    section(':= declares by inference'),
    k30,
    k31,
    k32,
    k33,
    k34,
    k35,
    k36,
    section('the left of := may be a pattern over a struct'),
    k37,
    k38,
    k39,
    k40,
    k41,
    section('format, print, println: global macros, Rust\'s holes, the symbol table\'s types'),
    k42,
    k43,
    k44,
    k45,
    k46,
    section('name { ... } at file scope is typedef struct name { ... } name;'),
    k47,
    k48,
    k49,
    section('defer(a, b) { ... }: scope-bound, like cleanup'),
    k72,
    k73,
    k74,
    section('the safe part, as read: own and move'),
    k75,
    k76,
    section('statement lines'),
    k77,
    k78,
    section('rich.c: the grammar, one construct at a time'),
    k50,
    k51,
    k52,
    k53,
    k54,
    k55,
    k56,
    k57,
    k58,
    k59,
    k60,
    k61,
    k62,
    k63,
    k64,
    k65,
    k66,
    k67,
    k68,
    section('the tie'),
    k81,
    section('a #cocolog block'),
    k82,
    section('C text: a macro writes C with holes, which the reader reads (0.260)'),
    k96,
    k97,
    k98,
    k99,
    k100,
    k101,
    k102,
    k103,
    k104,
    section('type macros: vector<int> in C, its instance made once in the unit, linkonce (0.261)'),
    k105,
    k106,
    k107,
    k108,
    k109,
    k110,
    k111,
    section('autodrop: an object of a type that has a drop, dropped where its scope ends (0.262)'),
    k112,
    k113,
    k114,
    k115,
    k116,
    k117,
    section('list and map literals: [int; 5, 3, 9], [int:double; 5: 1.25] (0.263)'),
    k118,
    k119,
    k120,
    k121,
    k122,
    k123,
    k124,
    section('arguments read after the outer macro: loop(m, 3, println("{}", m)) (0.264)'),
    k125,
    k126,
    k127,
    k128,
    k129,
    k130,
    k131,
    k132,
    k133,
    section('operators on instances: a + b, a == b, v[i], out << x, in >> x (0.266)'),
    k134,
    k135,
    k136,
    k137,
    k138,
    k139,
    k140,
    section('in C++ the program\'s own header is read as its file is (0.268)'),
    k141,
    section('list and map literals in C++, beside a lambda\'s introducer (0.269)'),
    k142,
    section('operators on instances in C++ (0.270)'),
    k143,
    section('an instance\'s functions made at their first call, and its call by name (0.274)'),
    k144,
    k145,
    k146,
    k147,
    section('operators on instances, part 2: % & | ^, the unary - and ~, the compound assignments, the right operand\'s word, [] as a value (0.284)'),
    k148,
    k149,
    k150,
    k151,
    k152,
    k153,
    section('an instance\'s birth: an object with no initializer given zero, an object made of a value of another type (0.285)'),
    k154,
    k155,
    k156,
    k157,
    section('the address of an element: a place\'s is taken, a value\'s refused (0.286)'),
    k158,
    section('operators on instances, part 3: the truth value, !, and the steps (1.6.130)'),
    k174,
    k175,
    k176,
    section('a macro file\'s clause for a predicate that exists already (1.6.130)'),
    k177,
    section('two macro files that define one predicate (1.6.130)'),
    k178,
    section('C++\'s anonymous union at namespace and at block scope (1.6.131)'),
    k179,
    section('calls by name told by an argument\'s type; each word that a type asks (0.288)'),
    k159,
    k160,
    k161,
    k162,
    k163,
    section('a name declared again at file scope as another kind of symbol (0.298)'),
    k164,
    section('the program\'s own header\'s directives in the file\'s run (0.298)'),
    k165,
    section('<= and >= over an instance by its type macro\'s own functions (0.304)'),
    k166,
    section('a typed call by name over an instance (0.305)'),
    k167,
    section('the word own where only a name can stand (0.306)'),
    k168,
    k169,
    section('a second definition at file scope (1.6.7)'),
    k170,
    section('GCC\'s cleanup and mode attributes (1.6.8)'),
    k171,
    section('a program\'s own names and the global macros (1.6.9)'),
    k172,
    section('a _BitInt\'s width (1.6.57)'),
    k173,
    k180,
    k181,
    k182,
    k183,
    k184,
    k184b,
    k184c,
    k184d,
    k185,
    k186,
    k187,
    k188,
    k189,
    section('the preprocessor, in cocolog: a header raw cannot take'),
    k83,
    section('the lexer, native: ccl_lex_native/6 token for token with the DCG'),
    k84,
    k85,
    k190,
    k94,
    k95,
    section('the user\'s file through the preprocessor: its macros, and the headers\' macros'),
    k86,
    k87,
    k88,
    k89,
    k90,
    k91,
    k92,
    k93,
    section('where it stops'),
    k69,
    k70,
    k71.

%% ---- real C from the neighbours ----------------------------------------------
%% not chk/3 facts: each file is checked only if the neighbour checkout has it
t_real :-
    section('real C from the neighbours, read entirely'),
    os_env('CICILI', Cicili),
    real_file(Cicili, 'test/c/main.c'), real_file(Cicili, 'test/c/shared.c'), real_file(Cicili, 'test/c/macro.c'),
    real_file(Cicili, 'example/cimath.c'), real_file(Cicili, 'example/numpy_example.c').
real_file(Cicili, Rel) :-
    atomic_list_concat([Cicili, '/', Rel], P),
    (   exists_file(P)
    ->  check(Rel, ( cicilang_ast(P, unit(_), Rest), ( Rest == [] -> true ; Rest = [tok(_, _, L)|_], ccl_farthest(F), write('     stopped at '), write(L), write(' near '), write(F), nl, fail ) ))
    ;   write('SKIP '), write(Rel), write(' (not here)'), nl ).
