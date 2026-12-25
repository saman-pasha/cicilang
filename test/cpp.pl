%% cicilang -- the C++ reader's gate (M5, cicilang++), as a cocolog program:
%% one process over the C++ knowledge base, every check a goal over the AST of
%% a sample in test/cpp/. Run by test/cpp.sh, which adds the command's checks.
%%
%%   CCL_TEST_ROOT=<this repo> cocolog --embed <the store> query "ensure_loaded('test/cpp.pl'), cpp_main"

:- use_module(library(cicilang)).
:- use_module(library(os)).
:- use_module(library(process)).

cpp_main :-
    setup,
    c_checks, c_real,
    nb_getval('$t_fails', N),
    ( N =:= 0 -> write('GREEN: cicilang++ (one process)') ; write('RED: '), write(N), write(' failure(s)') ), nl.

setup :-
    nb_setval('$t_fails', 0), nb_setval('$t_err', none),
    os_env('CCL_TEST_ROOT', Root), atom_concat(Root, '/test/cpp/', C), nb_setval('$t_cdir', C).

section(S) :- write('-- '), write(S), nl.
check(Name, Goal) :-
    nb_setval('$t_err', none),
    (   \+ \+ catch(Goal, E, (nb_setval('$t_err', E), fail))   % \+ \+: cocolog reclaims the heap on backtracking only, so a check's garbage goes here, not into the next check's peak
    ->  write('ok   '), write(Name), nl
    ;   nb_getval('$t_fails', N), N1 is N + 1, nb_setval('$t_fails', N1),
        write('FAIL '), write(Name), nl,
        ( nb_getval('$t_err', E), E \== none -> write('     error '), write(E), nl ; true ) ).
c(Name, Path) :- nb_getval('$t_cdir', C), atom_concat(C, Name, Path).
unit('cxx20.cpp', U) :- \+ nb_current('$ccl_std', 20), !, unit_at(20, 'cxx20.cpp', U).   % C++20's words are keywords at their level alone (1.6.217)
unit(Name, U) :-
    c(Name, P), atom_concat('$t_unit:', P, K),
    (   once(nb_current(K, U0)) -> U = U0
    ;   cicilang_ast(P, U0), nb_setval(K, U0), U = U0 ).
fn_body(Name, F, B) :- unit(Name, unit(Is)), member(function(_, _, _, F, _, _, block(B)), Is).
%% a fixture read at a language level (-std=c++NN): the level set for the read, 17 again after
unit_at(Std, Name, U) :- nb_setval('$ccl_std', Std), ( unit(Name, U) -> nb_setval('$ccl_std', 17) ; nb_setval('$ccl_std', 17), fail ).
%% a term anywhere inside another (a class's members, a block's items)
in(T, T).
in(T, X) :- compound(X), X =.. [_|As], member(A, As), in(T, A).

%% ---- the checks: each its own clause ---------------------------------------------------
c_checks :-
    section('names: namespaces, using, qualified names, extern C, bool, nullptr, references, auto'),
    c1, c2, c3, c4, c5, c6,
    section('classes: access, members, constructors, destructors, inheritance, this, new, operators, defaults'),
    c7, c8, c9, c10, c11,
    section('templates: functions, classes, template-id types, explicit arguments, aliases'),
    c12, c13, c14, c15, c16,
    section('statements and expressions: range-for, try/catch/throw, lambdas, enum class, casts'),
    c17, c18, c19, c20, c21,
    section('C++20: concepts and requires, <=>, consteval and constinit, char8_t, coroutines read, using enum, for with an initializer, designated initializers, an abbreviated template, a template lambda, if constexpr'),
    c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33,
    section('the Itanium mangler (0.73, 0.75): nine symbols of clang++ and the shipped library, spelled from the desugaring own terms -- substitutions, nested names, template instances, K, C1/D1, an operator, a prefix as a type'),
    c34,
    c50,
    c35,
    c36,
    c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48,
    section('the summary cache (0.259): a summary\'s long terms read from its clause file as text'),
    c49.

c1 :- check('namespace N { ... } is namespace(L, N, Items), nested, and anonymous',
    ( unit('names.cpp', unit(Is)), member(namespace(2, geo, Gs), Is), member(function(_, _, _, twice, _, _, _), Gs), member(namespace(_, inner, _), Gs), member(namespace(_, anon, _), Is) )).
c2 :- check('using namespace, using a name, using T = type (an alias is a typedef)',
    ( unit('names.cpp', unit(Is)), member(using(_, namespace(geo)), Is), member(using(_, name(scoped([geo], twice))), Is), member(typedef(_, [var(count_t, base([], [unsigned, long]), none)]), Is) )).
c3 :- check('extern C { ... } and extern C decl are extern_c(L, Items)',
    ( unit('names.cpp', unit(Is)), member(extern_c(_, [declaration(_, _, _, [var(c_add, fn(_, _, _), none)]), declaration(_, _, _, [var(c_hook, _, none)])]), Is), member(extern_c(_, [function(_, _, _, c_one, _, _, _)]), Is) )).
c4 :- check('bool, true, false and nullptr',
    ( unit('names.cpp', unit(Is)), member(declaration(_, _, _, [var(flag, base([], [bool]), bool(true))]), Is), member(declaration(_, _, _, [var(none, ptr([], base([], [int])), nullptr)]), Is) )).
c5 :- check('references: T &x is ref(Q, T), T &&x is rref(Q, T), a qualified type name is scoped(Path, N), a template-id in it tmpl(N, Args)',
    ( unit('names.cpp', unit(Is)), member(function(_, _, ref([], base([], [int])), alias, [param(ref([], base([], [int])), x)], false, _), Is),
      member(declaration(_, _, _, [var(take, fn(_, [param(ref([], base([const], [typedef(scoped([geo, inner], what))])), w), param(rref([], base([], [int])), r)], false), none)]), Is) )).
c6 :- check('geo::twice(3) + ::g + inner::one, !false, auto z = y + 1 inferred, int &r = y',
    ( fn_body('names.cpp', main, B),
      member(declaration(_, _, _, [var(y, _, bin('+', bin('+', call(scoped([geo], twice), [int(3)]), scoped([global], g)), scoped([inner], one)))]), B),
      member(declaration(_, _, _, [var(ok, base([], [bool]), not(bool(false)))]), B),
      member(declaration(_, _, _, [var(z, base([], [int]), bin('+', id(y), int(1)))]), B),
      member(declaration(_, _, _, [var(r, ref([], base([], [int])), id(y))]), B) )).
c7 :- check('struct Shape: fields, a constructor with its initializers, a virtual const method, a prototype, a virtual destructor, this->w',
    ( unit('classes.cpp', unit(Is)), member(declare(_, base([], [class(struct, 'Shape', [], Ms)])), Is),
      member(member(base([], [double]), w, none), Ms), member(member(base([], [double]), h, none), Ms),
      member(ctor(_, [], [param(_, w0), param(_, h0)], [init(w, [id(w0)]), init(h, [id(h0)])], block([])), Ms),
      member(method(_, [virtual, const], base([], [double]), area, [], false, block([return(_, bin('*', arrow(this, w), arrow(this, h)))])), Ms),
      member(method(_, [virtual], base([], [void]), scale, [param(base([], [double]), by)], false, none), Ms),
      member(dtor(_, [virtual], block([])), Ms) )).
c8 :- check('struct Square : public Shape, a base initializer, override',
    ( unit('classes.cpp', unit(Is)), member(declare(_, base([], [class(struct, 'Square', [base(public, 'Shape')], Ms)])), Is),
      member(ctor(_, [], [param(_, side)], [init('Shape', [id(side), id(side)])], block([])), Ms), member(method(_, [const, override], _, area, [], false, _), Ms) )).
c9 :- check('class Counter: access labels, explicit, a default argument, a static member, operator+= and operator[], a default member initializer',
    ( unit('classes.cpp', unit(Is)), member(declare(_, base([], [class(class, 'Counter', [], Ms)])), Is),
      member(access(public), Ms), member(access(private), Ms),
      member(ctor(_, [], [], [init(n, [int(0)])], _), Ms), member(ctor(_, [explicit], [param(_, start)], _, _), Ms), member(dtor(_, [], none), Ms),
      member(method(_, [const], base([], [int]), get, [], false, _), Ms), member(method(_, [], _, add, [param(base([], [int]), k, int(1))], false, _), Ms),
      member(member(base([static], [int]), made, none), Ms),
      member(method(_, [], ref([], base([], [typedef('Counter')])), operator('+='), [param(_, k)], false, _), Ms), member(method(_, [const], _, operator('[]'), [param(_, i)], false, _), Ms),
      member(member(_, limit, none), Ms), member(default_init(limit, int(100)), Ms) )).
c10 :- check('out of the class: Counter::made, Counter::~Counter, Shape::scale, and a free operator+',
    ( unit('classes.cpp', unit(Is)), member(declaration(_, _, _, [var(scoped(['Counter'], made), base([], [int]), int(0))]), Is),
      member(dtor_def(_, 'Counter', [], block(_)), Is), member(function(_, _, base([], [void]), scoped(['Shape'], scale), [param(_, by)], false, _), Is),
      member(function(_, _, base([], [typedef('Counter')]), operator('+'), [param(ref([], base([const], [typedef('Counter')])), a), param(_, b)], false, _), Is) )).
c11 :- check('Shape s(2, 3), Square q{4}, new Square(5), new int[8], delete p, delete[] xs',
    ( fn_body('classes.cpp', main, B),
      member(declaration(_, _, _, [var(s, base([], [typedef('Shape')]), ctor([int(2), int(3)]))]), B),
      member(declaration(_, _, _, [var(q, base([], [typedef('Square')]), init([item([], int(4))]))]), B),
      member(declaration(_, _, _, [var(p, ptr([], base([], [typedef('Shape')])), new(base([], [typedef('Square')]), [int(5)]))]), B),
      member(declaration(_, _, _, [var(xs, ptr([], base([], [int])), new_array(base([], [int]), int(8)))]), B),
      member(expr(_, delete(id(p))), B), member(expr(_, delete_array(id(xs))), B) )).
c12 :- check('template <typename T> T max2(T a, T b): template(L, [tparam(type, T, none)], function), T a type inside',
    ( unit('templates.cpp', unit(Is)), member(template(_, [tparam(type, 'T', none)], function(_, _, base([], [typedef('T')]), max2, [param(base([], [typedef('T')]), a), param(_, b)], false, _)), Is) )).
c13 :- check('template <typename T, int N> struct Buf { T d[N]; ... }: a non-type parameter, the class in the template',
    ( unit('templates.cpp', unit(Is)), member(template(_, [tparam(type, 'T', none), tparam(base([], [int]), 'N', none)], declare(_, base([], [class(struct, 'Buf', [], Ms)]))), Is),
      member(member(arr(id('N'), base([], [typedef('T')])), d, none), Ms), member(method(_, [const], base([], [int]), size, [], false, _), Ms) )).
c14 :- check('a defaulted type parameter, and using Ints = Buf<int, 8> is a typedef of a template-id',
    ( unit('templates.cpp', unit(Is)), member(template(_, [tparam(type, 'K', none), tparam(type, 'V', base([], [int]))], declare(_, base([], [class(class, 'Map', [], _)]))), Is),
      member(typedef(_, [var('Ints', base([], [typedef(tmpl('Buf', [base([], [int]), int(8)]))]), none)]), Is) )).
c15 :- check('a template inside a namespace (a struct of fields alone stays C''s struct)',
    ( unit('templates.cpp', unit(Is)), member(namespace(_, std, Ss), Is), member(template(_, _, declare(_, base([], [struct(vector, [member(_, p, none), member(_, n, none)])]))), Ss) )).
c16 :- check('Buf<int, 4> b, Map<char> m, std::vector<int> v, std::vector<std::vector<int>> vv, Ints buf8, max2<int>(1, 2)',
    ( fn_body('templates.cpp', main, B),
      member(declaration(_, _, _, [var(b, base([], [typedef(tmpl('Buf', [base([], [int]), int(4)]))]), none)]), B),
      member(declaration(_, _, _, [var(m, base([], [typedef(tmpl('Map', [base([], [char])]))]), none)]), B),
      member(declaration(_, _, _, [var(v, base([], [typedef(scoped([std], tmpl(vector, [base([], [int])])))]), none)]), B),
      member(declaration(_, _, _, [var(vv, base([], [typedef(VV)]), none)]), B), VV = scoped([std], tmpl(vector, [Inner])),
      Inner = base([], [typedef(scoped([std], tmpl(vector, [base([], [int])])))]),
      member(declaration(_, _, _, [var(buf8, base([], [typedef('Ints')]), none)]), B),
      member(declaration(_, _, _, [var(x, _, call(tmpl(max2, [base([], [int])]), [int(1), int(2)]))]), B),
      member(declaration(_, _, _, [var(y, _, call(id(max2), [int(3), int(4)]))]), B) )).
c17 :- check('enum class Color : int { Red, Green = 3 }: the UNDERLYING TYPE first among the members, which is what tells an empty scoped enum from a struct',
    ( unit('control.cpp', unit(Is)), member(declare(_, base([], [enum_class('Color', [enum_base(base([], [int])), enumerator('Red', none), enumerator('Green', int(3))])])), Is) )).
c18 :- check('for (int x : xs) and for (auto &x : xs) are for_each(L, Decl, Range, S)',
    ( fn_body('control.cpp', main, B), member(for_each(_, var(x, base([], [int]), none), id(xs), expr(_, assign('+=', id(t), id(x)))), B),
      member(for_each(_, var(x, ref([], base([], [auto])), none), id(xs), _), B) )).
c19 :- check('lambdas: [](int a, int b) { ... }, [k, &t](int a) mutable -> int, [=], [&]',
    ( fn_body('control.cpp', main, B),
      member(declaration(_, _, _, [var(add, base([], [auto]), lambda([at(_, _)], [param(base([], [int]), a), param(_, b)], none, block([return(_, bin('+', id(a), id(b)))])))]), B),
      member(declaration(_, _, _, [var(addk, _, lambda([cap(val, k), cap(ref, t), mutable, at(_, _)], [param(_, a)], base([], [int]), _))]), B),   % `mutable' is kept after the captures (0.117), the lambda's place last (0.236)
      member(declaration(_, _, _, [var(all, _, lambda([cap(default, '='), at(_, _)], [], none, _))]), B),
      member(declaration(_, _, _, [var(refs, _, lambda([cap(default, '&'), at(_, _)], [], none, _))]), B) )).
c20 :- check('try { ... } catch (Err e) { ... } catch (...) { ... }, throw Err{t}, throw 3',
    ( fn_body('control.cpp', main, B), member(try(_, block(Ts), [catch(param(base([], [typedef('Err')]), e), block(_)), catch(any, block(_))]), B),
      member(if(_, _, expr(_, throw(braced_temp(call(id('Err'), [id(t)])))), none), Ts), member(expr(_, throw(int(3))), Ts) )).   % `Err{t}' is a braced_temp since 0.117 (a class with an initializer_list constructor takes the list first)
c21 :- check('Color::Green, static_cast<long>(t), unsigned(k)',
    ( fn_body('control.cpp', main, B), member(declaration(_, _, _, [var(c, base([], [typedef('Color')]), scoped(['Color'], 'Green'))]), B),
      member(declaration(_, _, _, [var(big, base([], [long]), ccast(static, base([], [long]), id(t)))]), B),
      member(declaration(_, _, _, [var(u, base([], [unsigned]), ccast(functional, base([], [unsigned]), id(k)))]), B) )).

c22 :- check('template <typename T> concept Number = requires (T a, T b) { a + b; { a < b } -> Boolean; }: a concept item under its template, its requires-expression',
    ( unit('cxx20.cpp', unit(Is)), member(template(_, [tparam(type, 'T', none)], concept(_, 'Number', requires_expr([param(_, a), param(_, b)], Rs))), Is),
      member(at(_, expr(bin('+', id(a), id(b)))), Rs), member(at(_, compound(bin('<', id(a), id(b)), id('Boolean'))), Rs),   % each requirement at its line
      member(template(_, _, concept(_, 'Boolean', requires_expr([param(_, x)], [at(_, expr(not(id(x))))]))), Is) )).
c23 :- check('template <typename T> requires Number<T> T twice(T x): the requires-clause kept with the parameters',
    ( unit('cxx20.cpp', unit(Is)), member(template(_, [tparam(type, 'T', none), requires(tmpl('Number', [base([], [typedef('T')])]))], function(_, _, _, twice, _, _, _)), Is) )).
c24 :- check('(a <=> b) < 0: the three-way comparison, below the relational; consteval, constinit and char8_t are specifiers',
    ( fn_body('cxx20.cpp', order, [return(_, cond(bin('<', bin('<=>', id(a), id(b)), int(0)), _, _))]),
      unit('cxx20.cpp', unit(Is)), member(function(_, _, base([consteval], [int]), cube, _, _, _), Is),
      member(declaration(_, _, base([constinit], [int]), [var(limit, _, int(100))]), Is), member(declaration(_, _, base([], [char8_t]), [var(glyph, _, _)]), Is) )).
c25 :- check('co_return is read as co_return(L, E), to be refused by name',
    ( fn_body('cxx20.cpp', count, [co_return(_, none)]) )).
c26 :- check('using enum Mode; for (int k = 2; int x : xs) is a block of the initializer and the range-for; Point p = { .x = 3, .y = 4 }',
    ( fn_body('cxx20.cpp', main, B), member(using(_, enum('Mode')), B),
      member(block([declaration(_, _, _, [var(k, _, int(2))]), for_each(_, var(x, base([], [int]), none), id(xs), _)]), B),
      member(declaration(_, _, _, [var(p, _, init([item([field(x)], int(3)), item([field(y)], int(4))]))]), B) )).
c27 :- check('auto add(auto a, auto b) is a function with auto parameters (an abbreviated template); []<typename T>(T a, T b) a lambda with its parameters among the captures',
    ( unit('cxx20.cpp', unit(Is)), member(function(_, _, base([], [auto]), add, [param(base([], [auto]), a), param(base([], [auto]), b)], _, _), Is),
      fn_body('cxx20.cpp', main, B), member(declaration(_, _, _, [var(pick, _, lambda([tparams([tparam(type, 'T', none)]), at(_, _)], [param(_, a), param(_, b)], none, _))]), B) )).
c28 :- check('if constexpr (sizeof(int) == 4) is if_constexpr(L, C, T, E); [[likely]] before a statement is dropped',
    ( fn_body('cxx20.cpp', main, B), member(if_constexpr(_, bin('==', sizeof_type(base([], [int])), int(4)), _, _), B), member(if(_, bin('>', id(t), int(0)), _, none), B) )).
%% C++23 (the twelfth step), read at -std=c++23
c29 :- check('if consteval { } else { } is if_consteval(L, no, T, E), the branches blocks',
    ( unit_at(23, 'cxx23.cpp', unit(Is)), member(function(_, _, _, pick, _, _, block([if_consteval(_, no, block([return(_, id(x))]), block([return(_, bin('+', id(x), int(1)))]))])), Is) )).
c30 :- check('int sum(this const Grid &self): the explicit object parameter is param(this(T), self), first; operator[](int r, int c) has two; a static operator()',
    ( unit('cxx23.cpp', unit(Is)), member(declare(_, base(_, [class(struct, 'Grid', _, Ms)])), Is),
      member(method(_, _, _, sum, [param(this(ref(_, base(_, [typedef('Grid')]))), self)], _, _), Ms),
      member(method(_, _, _, operator('[]'), [param(_, r), param(_, c)], _, _), Ms),
      member(declare(_, base(_, [class(struct, 'Twice', _, Ts)])), Is), member(method(_, Qs, _, operator('()'), [param(_, x)], _, _), Ts), memberchk(static, Qs) )).
c31 :- check('g[1, 2] = 5 is index(g, args([1, 2])) at -std=c++23; 4uz is ulong(4); the escapes \\x{41}\\u{43} are AC',
    ( fn_body('cxx23.cpp', main, B), member(expr(_, assign('=', index(id(g), args([int(1), int(2)])), int(5))), B),
      member(declaration(_, _, _, [var(n, _, ulong(4))]), B), member(declaration(_, _, _, [var(s, _, str([65, 67]))]), B) )).
c32 :- check('[](this auto self, int n) -> int has the closure as its explicit object parameter; [] mutable -> int { } reads without parentheses',
    ( fn_body('cxx23.cpp', main, B), member(declaration(_, _, _, [var(fact, _, lambda([at(_, _)], [param(this(base([], [auto])), self), param(base([], [int]), n)], base([], [int]), _))]), B),
      member(declaration(_, _, _, [var(sq, _, lambda([mutable, at(_, _)], [], base([], [int]), block([return(_, int(49))])))]), B) )).   % ... `mutable' kept (0.117), the place last (0.236)
c33 :- check('auto(k) is decay_copy(k); if (using T = long; true) is a block of the alias and the if; { copy = 1; done: } ends with label(L, done, empty)',
    ( fn_body('cxx23.cpp', main, B), member(declaration(_, _, _, [var(copy, _, decay_copy(id(k)))]), B),
      member(block([typedef(_, [var('T', base([], [long]), none)]), if(_, bool(true), block([declaration(_, _, base(_, [typedef('T')]), [var(x, _, int(40))]), _]), none)]), B),
      member(block([expr(_, assign('=', id(copy), int(1))), label(_, done, empty)]), B) )).

%% ---- the Itanium mangler (0.73): the six shapes clang++ was asked to spell (scratch mg.cpp, nm on its object) ----
%% The facts a real run would have left: each class's namespace path and the template instances the parameters name;
%% cleared after, so no later check meets them.
ita_facts :-
    ccl_ensure_globals, ita_clear,
    assertz('$cpp_encl'('loc2.fac', loc2)), assertz('$cpp_encl'('bis.sentry', bis)), assertz('$cpp_encl'('bos.sentry', bos)),
    ita_ns([ios_base, ct2, loc2, basic_string, char_traits, allocator, tw, basic_istream, basic_ostream]),
    assertz('$cpp_inst'(bis, inst(basic_istream, [base([], [char]), base([], [typedef(ctc)])]))),
    assertz('$cpp_inst'(bos, inst(basic_ostream, [base([], [char]), base([], [typedef(ctc)])]))),
    assertz('$cpp_inst'('ct2.char', inst(ct2, [base([], [char])]))),
    assertz('$cpp_inst'(ctc, inst(char_traits, [base([], [char])]))),
    assertz('$cpp_inst'(alc, inst(allocator, [base([], [char])]))),
    assertz('$cpp_inst'(bsc, inst(basic_string, [base([], [char]), base([], [typedef(ctc)]), base([], [typedef(alc)])]))).
ita_ns([]).
ita_ns([N|Ns]) :- assertz('$cpp_hdr_ns'(N, [std, '__1'])), ita_ns(Ns).
ita_clear :-
    dynamic('$cpp_hdr_ns'/2), dynamic('$cpp_hdr_ast_ns'/2), dynamic('$cpp_inst'/2), dynamic('$cpp_encl'/2),
    retractall('$cpp_hdr_ns'(_, _)), retractall('$cpp_inst'(_, _)), retractall('$cpp_encl'(_, _)).
ita_name(Chain, F, Qs, Ps, Want) :-
    cpp_ita_function([std, '__1'], Chain, F, Qs, Ps, false, Got),
    (   Got == Want -> true
    ;   write('     mangled '), write(F), write(' as '), write(Got), write(' where clang++ has '), write(Want), nl, fail ).
c35 :- check('C++20 and C++23 (0.93): operator== and operator<=> read `= default\'; [[assume(n > 0)]]; is assume(L, E); `Small auto s\' keeps its concept as the qualifier constrained(Small, []); 1.5f16 is a float',
    ( unit_at(20, 'run/cxx20cmp.cpp', unit(Is)), member(declare(_, base(_, [class(struct, 'P', _, Ms)])), Is),
      member(method(_, _, _, operator('=='), [param(ref(_, _), _)], _, default), Ms), member(method(_, _, _, operator('<=>'), _, _, default), Ms),
      unit_at(23, 'run/cxx23b.cpp', unit(Js)), member(function(_, _, _, main, _, _, block(B)), Js),
      member(assume(_, bin('>', id(n), int(0))), B),
      member(declaration(_, none, base(Q, [auto]), [var(s, _, int(7))]), B), memberchk(constrained('Small', []), Q),
      member(declaration(_, none, _, [var(d, _, E)]), B), in(float(1.5), E) )).
c36 :- check('C++26 (0.93, 0.257): Ts...[0] is pack_index(Ts, 0) in a type and args...[1] in an expression; = delete("why") is a deleted body with its reason, deleted(why); a second `_\' is renamed; if (auto [code] = e) is a block of the temporary, the binding and the test; pre/post and the relocation words are dropped',
    ( unit_at(26, 'run/cxx26.cpp', unit(Is)),
      in(class(struct, 'First', _, FMs), Is), in(pack_index('Ts', int(0)), FMs),
      member(template(_, _, function(_, _, _, second, _, _, block(SB))), Is), member(return(_, pack_index(id(args), int(1))), SB),
      member(declare(_, base(_, [class(struct, 'NoCopy', _, NMs)])), Is), member(ctor(_, _, [param(ref(_, _), _)], _, deleted('no copies')), NMs),
      in(class(struct, 'Friendly', _, _), Is),
      member(function(_, _, _, inc, [param(_, x)], _, block(_)), Is),
      member(function(_, _, _, main, _, _, block(B)), Is),
      member(declaration(_, none, base([], [int]), [var('_', _, int(1))]), B), member(declaration(_, none, base([], [int]), [var(N2, _, int(2))]), B), N2 \== '_',
      member(block([declaration(_, none, base([], [auto]), [var(Tmp, _, call(id(get), [int(5)]))]), bindings(_, yes, [code], id(Tmp)), if(_, id(Tmp), _, _)]), B) )).
c34 :- check('the Itanium mangler spells clang++ and the shipped library nine symbols: a static method over two pointers and a const reference (S1_, NS_...E), a const method of a template instance (K, IcE), a nested class destructor (D1), two strings by value (S5_), a reference and a pointer to one class (S0_, S2_), a static member of an instance over two instances (S3_), the stream sentries constructors taking their own instance (RS3_, the prefix as a type), and operator>> (rs)',
    ( ita_facts,
      ita_name([plain(npb2)], ipad, [], [param(ptr([], base([], [char])), a), param(ptr([], base([], [char])), b), param(ref([], base([const], [typedef(ios_base)])), c)], '_ZNSt3__14npb24ipadEPcS1_RKNS_8ios_baseE'),
      ita_name([inst(ct2, [base([], [char])])], nar, [const], [param(base([], [char]), a), param(base([], [char]), b)], '_ZNKSt3__13ct2IcE3narEcc'),
      ita_name([plain(loc2), plain(fac)], '$dtor', [], [], '_ZNSt3__14loc23facD1Ev'),
      ita_name([], ff, [], [param(base([], [typedef(bsc)]), a), param(base([], [typedef(bsc)]), b)], '_ZNSt3__12ffENS_12basic_stringIcNS_11char_traitsIcEENS_9allocatorIcEEEES5_'),
      ita_name([], gg, [], [param(ref([], base([const], [typedef(ios_base)])), a), param(ptr([], base([], [typedef(ios_base)])), b), param(ref([], base([const], [typedef(ios_base)])), c)], '_ZNSt3__12ggERKNS_8ios_baseEPS0_S2_'),
      ita_name([inst(tw, [base([], [char])])], two, [], [param(base([], [typedef('ct2.char')]), a), param(base([], [typedef('ct2.char')]), b)], '_ZNSt3__12twIcE3twoENS_3ct2IcEES3_'),
      ita_name([inst(basic_istream, [base([], [char]), base([], [typedef(ctc)])]), plain(sentry)], '$ctor', [], [param(ref([], base([], [typedef(bis)])), a), param(base([], [bool]), b)], '_ZNSt3__113basic_istreamIcNS_11char_traitsIcEEE6sentryC1ERS3_b'),
      ita_name([inst(basic_ostream, [base([], [char]), base([], [typedef(ctc)])]), plain(sentry)], '$ctor', [], [param(ref([], base([], [typedef(bos)])), a)], '_ZNSt3__113basic_ostreamIcNS_11char_traitsIcEEE6sentryC1ERS3_'),
      ita_name([inst(basic_istream, [base([], [char]), base([], [typedef(ctc)])])], operator('>>'), [], [param(ref([], base([], [int])), a)], '_ZNSt3__113basic_istreamIcNS_11char_traitsIcEEErsERi'),
      ita_clear )).

c50 :- check('the Itanium mangler spells a library namespace\'s keyed type that no table holds as its bare name\'s type (1.6.174, the mac job over 1.6.171): over Apple\'s SDK libc++\'s size_t is noted by its bare name and __next_prime(size_t) names it std.size_t, whose symbol was _ZNSt3__112__next_primeENS_10std.size_tE; a keyed name that a typedef holds keeps its own',
    ( ita_facts, ccl_note_typedef(lkz_t, base([], [unsigned, long])), ccl_note_typedef('std.lkd_t', base([], [long])), ccl_note_typedef(lkd_t, base([], [int])),
      ita_name([], '__next_prime', [], [param(base([], [typedef('std.lkz_t')]), n)], '_ZNSt3__112__next_primeEm'),
      ita_name([], pd, [], [param(base([], [typedef('std.lkd_t')]), n)], '_ZNSt3__12pdEl'),
      forall(member(N, [lkz_t, 'std.lkd_t', lkd_t]), ccl_tab_del('$ccl_typedefs', N)), ccl_tables_changed, ita_clear )).

c37 :- check('the Itanium mangler spells a function type, an array and the substitutions among them (0.117): void (*)(int, ...) is PFvizE, int (&)[4] is RA4_i, and two void (*)() are PFvvE and S1_ -- the symbols std::set_terminate(void (*)()) is shipped under; volatile is V before K, the group one candidate: const volatile void * is PVKv and its second use S1_ (libc++\'s __cxx_atomic_notify_one)',
    ( ita_facts,
      ita_name([], hh, [], [param(ptr([], fn(base([], [void]), [param(base([], [int]), a)], true)), f)], '_ZNSt3__12hhEPFvizE'),
      ita_name([], ii, [], [param(ref([], arr(int(4), base([], [int]))), a)], '_ZNSt3__12iiERA4_i'),
      ita_name([], jj, [], [param(ptr([], fn(base([], [void]), [], false)), a), param(ptr([], fn(base([], [void]), [], false)), b)], '_ZNSt3__12jjEPFvvES1_'),
      ita_name([], kk, [], [param(ptr([], base([const, volatile], [void])), p)], '_ZNSt3__12kkEPVKv'),
      ita_name([], ll, [], [param(ptr([], base([const, volatile], [void])), a), param(ptr([], base([const, volatile], [void])), b)], '_ZNSt3__12llEPVKvS1_'),
      ita_name([], mm, [], [param(ptr([], base([volatile], [int])), a), param(ptr([], base([const], [int])), b), param(ptr([], base([volatile], [int])), c)], '_ZNSt3__12mmEPViPKiS1_'),
      ita_clear )).

c44 :- check('the Itanium mangler spells the rest of the builtin types (0.136): _Complex double is Cd and a substitution candidate (S0_), _Float16 DF16_, _BitInt(37) DB37_ and unsigned _BitInt(7) DU7_, const _Complex float * PKCf, _Complex long double Ce -- as clang++ 18 spells them',
    ( ita_facts,
      ita_name([], nn, [], [param(base([], ['_Complex', double]), a), param(base([], ['_Complex', double]), b)], '_ZNSt3__12nnECdS0_'),
      ita_name([], oo, [], [param(base([], ['_Float16']), a)], '_ZNSt3__12ooEDF16_'),
      ita_name([], pp, [], [param(base([], [bitint(int(37))]), a), param(base([], [unsigned, bitint(int(7))]), b)], '_ZNSt3__12ppEDB37_DU7_'),
      ita_name([], qq, [], [param(ptr([], base([const], ['_Complex', float])), a), param(base([], ['_Complex', long, double]), b)], '_ZNSt3__12qqEPKCfCe'),
      ita_clear )).

c45 :- check('the Itanium mangler spells a VALUE template argument (0.137): L, the parameter\'s type, the number (n before a negative one), E -- ratio<1, 1000000000> is 5ratioILl1ELl1000000000EE, the template name a substitution candidate, a bool Lb1E -- as clang++ 18 spells them',
    ( ita_facts, ita_ns([ratio, flag]),   % the template through the registry's door, its light record beside it (0.241)
      cpp_template_put(ratio, [tparam(base([], [long]), '_Num', none), tparam(base([], [long]), '_Den', none)], none),
      assertz('$cpp_inst'('ratio.1.1000000000', inst(ratio, [int(1), int(1000000000)]))), assertz('$cpp_inst'('ratio.m1.2', inst(ratio, [int(-1), int(2)]))),
      assertz('$cpp_inst'('flag.1', inst(flag, [bool(true)]))), assertz('$cpp_inst'('flag.0', inst(flag, [bool(false)]))),
      (   ita_name([], rr, [], [param(base([], [typedef('ratio.1.1000000000')]), a), param(base([], [typedef('ratio.m1.2')]), b)], '_ZNSt3__12rrENS_5ratioILl1ELl1000000000EEENS0_ILln1ELl2EEE'),
          ita_name([], ss, [], [param(base([], [typedef('flag.1')]), a), param(base([], [typedef('flag.0')]), b)], '_ZNSt3__12ssENS_4flagILb1EEENS0_ILb0EEE')
      ->  R = true ; R = false ),
      retractall('$cpp_tmpl'(ratio, _, _)), retractall('$cpp_tmplh'(ratio, _, _, _)), ita_clear, R == true )).

c46 :- check('the Itanium mangler spells a VECTOR type (0.162): Dv, its lanes, _ and its element, a substitution candidate -- a vector_size(16) of int Dv4_i, an ext_vector_type(2) of float Dv2_f, a bool ext_vector_type(8) Dv8_b -- as clang++ 18 spells them',
    ( ita_facts,
      ita_name([], ww, [], [param(base([], [vec(size, 4, base([], [int]))]), a), param(base([], [vec(size, 4, base([], [int]))]), b)], '_ZNSt3__12wwEDv4_iS0_'),
      ita_name([], xx, [], [param(base([], [vec(ext, 2, base([], [float]))]), a), param(ref([], base([const], [vec(ext, 2, base([], [float]))])), b)], '_ZNSt3__12xxEDv2_fRKS0_'),
      ita_name([], yy, [], [param(ptr([], base([], [vec(ext, 8, base([], [bool]))])), a)], '_ZNSt3__12yyEPDv8_b'),
      ita_clear )).

c47 :- check('the Itanium mangler spells a function template\'s instance by its parameters (0.221): a value of a placeholder\'s parameter after its declaration, TnDa for auto, TnDc for decltype(auto), TpTnDa before an auto pack; TnT_ for a value of a parameter\'s type, its code a candidate; a value of a plain type L...E, a type pack J...E -- as clang++ 18 and 21 spell them',
    ( ita_facts, ita_ns([a, b, c, d, e, f, h, k, n]), dynamic('$cpp_cname'/1),   % the mangler asks the C names' table, which no desugaring filled here
      I = base([], [int]), A = base([], [auto]),
      (   ita_inst(e, [tparam(A, 'N', none)], ['N'-int(5)], I, [], '_ZNSt3__11eITnDaLi5EEEiv'),
          ita_inst(k, [tparam(base([decltype_auto], [auto]), 'N', none)], ['N'-int(7)], I, [], '_ZNSt3__11kITnDcLi7EEEiv'),
          ita_inst(h, [tparam(base([const], [auto]), 'B', none)], ['B'-bool(true)], I, [], '_ZNSt3__11hITnDaLb1EEEiv'),
          ita_inst(n, [tparam(A, 'N', none)], ['N'-long(-3)], I, [], '_ZNSt3__11nITnDaLln3EEEiv'),
          ita_inst(f, [tparam(vpack(A), 'Ns', none)], ['Ns'-vpack([int(1), chr(120)])], I, [], '_ZNSt3__11fITpTnDaJLi1ELc120EEEEiv'),
          ita_inst(a, [tparam(type, 'T', none), tparam(base([], [typedef('T')]), 'V', none)], ['T'-I, 'V'-int(3)], I,
                   [param(base([], [typedef('T')]), t), param(base([], [typedef('T')]), u)], '_ZNSt3__11aIiTnT_Li3EEEiS1_S1_'),
          ita_inst(d, [tparam(I, 'N', none)], ['N'-int(5)], I, [], '_ZNSt3__11dILi5EEEiv'),
          ita_inst(b, [tparam(pack, 'Ts', none)], ['Ts'-pack([I, base([], [double])])], I, [], '_ZNSt3__11bIJidEEEiv'),
          ita_inst(c, [tparam(A, 'N', none), tparam(type, 'T', none)], ['N'-int(4), 'T'-base([], [long])], I, [param(base([], [typedef('T')]), t)], '_ZNSt3__11cITnDaLi4ElEEiT0_')
      ->  R = true ; R = false ),
      ita_clear, R == true )).
ita_inst(F, TPs, B, Ret, Ps, Want) :-
    (   cpp_ita_fn_instance(F, TPs, B, Ret, Ps, false, Got) -> true ; Got = none ),
    (   Got == Want -> true
    ;   write('     mangled '), write(F), write(' as '), write(Got), write(' where clang++ has '), write(Want), nl, fail ).

c48 :- check('the Itanium mangler spells what a program\'s type information shows (0.236): a class\'s ABI tags B, a closure\'s Ul sig with its invented T_, Ty and Dp, a local name\'s entity with its discriminator, $_N and Ut, a function\'s encoding in a local name (L for internal linkage, a C name alone), a decltype in a pattern\'s words DT with fp_, an address argument XadL_Z -- as clang++ 18 spells them',
    ( ita_clear, dynamic('$cpp_cname'/1), dynamic('$cpp_own_ns'/2), dynamic('$cpp_own_ns_full'/2),
      I = base([], [int]), A = base([], [auto]), TT = base([], [typedef('T')]),
      (   ita_same(cpp_ita_src(single_view, [llvm18_nua], X1), X1, '11single_viewB10llvm18_nua'),
          ita_same(cpp_ita_src('Q2', [a, q], X2), X2, '2Q2B1aB1q'),
          ita_same(cpp_lsig([param(A, x)], [], [], X3, _), X3, 'T_'),
          ita_same(cpp_lsig([param(TT, x)], [tparam(type, 'T', none)], [], X4, _), X4, 'TyT_'),
          ita_same(cpp_lsig([param(pack(A), x)], [], [], X5, _), X5, 'DpT_'),
          ita_same(cpp_lsig([param(I, a), param(ref([], base([const], [auto])), b)], [], [], X6, _), X6, 'iRKT_'),
          ita_same(cpp_lsig([], [], [], X7, _), X7, v),
          ita_same(cpp_lent(c, named('L', 1), [], X8, _), X8, '1L_0'),
          ita_same(cpp_lent(c, ul([param(I, a)], [], i, 1), [], X9, _), X9, 'UliE0_'),
          ita_same(cpp_lent(c, anon(3), [], X10, _), X10, '3$_3'),
          ita_same(cpp_lent(c, ut(1), [], X11, _), X11, 'Ut0_'),
          ita_same(cpp_lenc(fsig(free, none, g1, none, [param(I, a), param(base([], [double]), b)], false, [], none), [], X12, _), X12, '2g1id'),
          ita_same(cpp_lenc(fsig(free, none, sf, none, [], false, [static], none), [], X13, _), X13, 'L2sfv'),
          ita_same(cpp_lenc(fsig(free, none, cf, none, [param(I, a)], false, [c_link], none), [], X14, _), X14, '2cf'),
          ita_same(cpp_lenc_with_pattern(['T'-'T_'], [param(TT, t)], cpp_ita_type(base([], [decltype(bin(+, id(t), int(1)))]), [], _, X15, _)), X15, 'DTplfp_Li1EE'),
          ita_same(cpp_lenc_with_pattern(['T'-'T_'], [param(TT, t)], cpp_ita_type(base([], [decltype(id(t))]), [], _, X16, _)), X16, 'Dtfp_E'),
          ita_same(cpp_ita_value(addr(id(g)), none, [], X17, _, _), X17, 'XadL_Z1gEE')
      ->  R = true ; R = false ),
      ita_clear, R == true )).
ita_same(Goal, Got0, Want) :-
    (   catch(Goal, _, fail) -> Got = Got0 ; Got = none ),
    (   Got == Want -> true
    ;   write('     spelled '), write(Got), write(' where clang++ has '), write(Want), nl, fail ).

c38 :- check('the access control\'s reader forms (0.117): friend class Auditor; is friend(L, [friend_class(Auditor)]), a lambda\'s mutable stays among its captures, and the access markers stay among a class\'s members',
    ( unit('run/accessctl.cpp', unit(Is)),
      in(class(class, 'Account', _, AMs), Is), member(friend(_, [friend_class('Auditor')]), AMs), member(access(protected), AMs), member(access(public), AMs),
      unit('run/lambdamutable.cpp', unit(Js)),
      in(lambda(Caps, _, _, _), Js), memberchk(mutable, Caps) )).

c39 :- check('a range-for over a braced list is a local array of the items and a for_each over it (0.117): int v : {4, 9, 1, 7} declares an int[4]',
    ( unit('run/rangeforbraced.cpp', unit(Is)), member(function(_, _, _, main, _, _, block(B)), Is),
      member(block([declaration(_, none, base(_, [int]), [var(_, arr(int(4), _), init([_, _, _, _]))]), for_each(_, _, id(_), _)]), B) )).

c40 :- check('a user-defined literal is udl(Suffix, Literal) (0.117): 5_km, 1.5_twice, "hello"_len and \'a\'_up read as the literal and its suffix, and operator"" _km is a function named operator(literal(_km))',
    ( unit('run/userliteral.cpp', unit(Is)), member(function(_, _, _, main, _, _, block(B)), Is),
      member(declaration(_, _, _, [var(a, _, udl('_km', int(5)))]), B),
      member(declaration(_, _, _, [var(b, _, udl('_twice', ldbl('1.5')))]), B),   % a floating one keeps its text, a long double's (0.160)
      member(declaration(_, _, _, [var(s, _, udl('_len', str(_)))]), B),
      member(declaration(_, _, _, [var(c, _, udl('_up', chr(97)))]), B),
      member(function(_, _, _, operator(literal('_km')), [param(_, v)], false, _), Is) )).

c41 :- check('a conversion function defined out of its class is a function named scoped(Path, operator(conv(T))) with T as its result, for a class and a class template (0.117); constexpr friend reads as a friend; a value parameter hides the typedef _Size',
    ( unit('run/convout.cpp', unit(Is)),
      member(function(_, const(none), base([], [long]), scoped(['P'], operator(conv(base([], [long])))), [], false, _), Is),
      member(template(_, _, function(_, const(none), base([], [typedef('T')]), scoped([tmpl('S', [base([], [typedef('T')])])], operator(conv(base([], [typedef('T')])))), [], false, _)), Is),
      unit('run/friendprefix.cpp', unit(Js)), in(class(struct, 'A', _, AMs), Js), member(friend(_, [method(_, Qs, _, operator('-'), _, _, _)]), AMs), memberchk(constexpr, Qs),
      unit('run/valueparam.cpp', unit(Ks)),
      member(template(_, [tparam(_, '_Size', none)], function(_, _, _, scoped([tmpl(bs, [id('_Size')])], count), _, _, _)), Ks) )).

c42 :- check('a parenthesized functional cast is the call of the temporary, not a cast to a type (0.117, reader 114): (std::vector<int>(n)) and (T()) read as calls; using typename Base<T>::type; in a class is its typedef type',
    ( unit('run/parencast.cpp', unit(Is)),
      member(function(_, _, _, main, _, _, block(B)), Is),
      member(declaration(_, _, _, [var(v, _, call(scoped([std], tmpl(vector, [base([], [int])])), [id(n)]))]), B),
      member(function(_, _, _, f, _, _, block(FB)), Is), member(declaration(_, _, _, [var(a, _, call(id('T'), []))]), FB),
      unit('run/usingtypename.cpp', unit(Js)),
      in(class(struct, 'Derived', _, DMs), Js), member(typedef(_, [var(type, base([], [typedef(scoped([tmpl('Base', _)], type))]), none)]), DMs) )).

c43 :- check('a using-declaration over a pack is using(L, pack(Q)) (0.121, reader 115): `using Ts::operator()...;\' in a class template that derives from a pack, as C++17\'s overloaded idiom writes it',
    ( unit('run/overloaded.cpp', unit(Is)),
      member(template(_, [tparam(pack, 'Ts', none)], declare(_, base(_, [class(struct, overloaded, [base(_, pack('Ts'))], Ms)]))), Is),
      member(using(_, pack(scoped(['Ts'], operator('()')))), Ms) )).

%% A SUMMARY'S LONG TERMS ARE READ FROM ITS CLAUSE FILE AS TEXT (0.259; ccl_sum_bigs_in/3, ccl_big_terms/2): two summaries
%% of two lines each, the second `big(0)', in the check's own directory. The first one's clause names the summary by
%% another path, as a ~/.cicilang moved since it was written does: ensure_loaded/1 matched none and left `big(0)'. The
%% second one's clause file is written again after a read, and the summary read again in the process: ensure_loaded/1
%% never read the new file, and the old term came back.
c49 :- check('a summary\'s long term comes from its clause file, read as text (0.259): a clause that names the summary by another path (a moved ~/.cicilang) is served, and a clause file written again in the process gives its new term when the summary is read again',
    ( os_env('CCL_TEST_TMP', D), ccl_reader_version(V),
      c49_sum(D, 'sumbig-1-2', V, '/elsewhere/sumbig-1-2.sum', t(old), F1), ccl_sum_terms(F1, [_, T1]), T1 == t(old),
      c49_sum(D, 'sumbig-3-4', V, own, t(old), F2), ccl_sum_terms(F2, [_, T2]), T2 == t(old),
      c49_sum(D, 'sumbig-3-4', V, own, t(new), _), ccl_sum_terms(F2, [_, T3]), T3 == t(new) )).
%% c49_sum(Dir, Name, V, Key, T, F): Dir/Name.sum, its lines `sum(...)' at the reader's version V and `big(0)', and its
%% clause file Dir/Name.big.pl, whose one clause holds T under Key (`own': the summary's path); forgotten, so the next
%% read parses it
c49_sum(D, N, V, K, T, F) :-
    atomic_list_concat([D, '/', N, '.sum'], F), atomic_list_concat([D, '/', N, '.big.pl'], B), ( K == own -> P = F ; P = K ),
    term_to_atom(sum('/x/sumbig', key(V, cpp(17))), L1), atomic_list_concat([L1, '.\nbig(0).\n'], S), atom_codes(S, SC), write_file_from_codes(F, SC),
    term_to_atom('$ccl_sum_big'(P, 0, T), C0), atom_concat(C0, '.\n', C), atom_codes(C, CC), write_file_from_codes(B, CC),
    ccl_sum_forget(F).

%% ---- real C++ from the neighbours: Cicili's emitted C++, read entirely ----------------------
c_real :-
    section('real C++ from the neighbours, read entirely'),
    os_env('CICILI', Cicili),
    real_file(Cicili, 'test/cpp/objects.cpp'), real_file(Cicili, 'test/cpp/emit_report.cpp'),
    real_file(Cicili, 'test/cpp/specialise.cpp'), real_file(Cicili, 'test/cpp/syntax.cpp'),
    real_file(Cicili, 'test/cpp/torch.cpp'), real_file(Cicili, 'test/cpp/torch-fragment.cpp').
real_file(Cicili, Rel) :-
    atomic_list_concat([Cicili, '/', Rel], P),
    (   exists_file(P)
    ->  check(Rel, ( cicilang_ast(P, unit(_), Rest), ( Rest == [] -> true ; Rest = [tok(_, _, L)|_], ccl_farthest(F), write('     stopped at '), write(L), write(' near '), write(F), nl, fail ) ))
    ;   write('SKIP '), write(Rel), write(' (not here)'), nl ).
