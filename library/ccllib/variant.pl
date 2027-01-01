%% ccllib's <variant.pl> (0.308; CCLLIB.md's phase 1b): std::variant and std::visit for cicilang's C, and for cicilang++
%% beside libc++'s.
%%
%%   #include <variant.pl>
%%   variant<int, double, char> v;                  born zero: the first alternative, holding 0
%%   v = 2.5;  variant<int, double, char> w = (char)'x';    of a value of one alternative's type, by the type's _of
%%   if (holds_alternative<double>(v)) get<1>(v) += 1;  x := get<double>(v);  if (get_if<int>(&w)) ...
%%   index(v);  emplace<0>(v, 4);  swap(v, w);  if (v == w || v < w) ...
%%   r := visit<show>(v);                           show_int(x), show_double(x) or show_char(x), by v's alternative
%%
%% type_variant/3 gives the instance's type, `variant_int_double_char', a struct of a union of the alternatives, _0, _1
%% ..., and the index of the one that it holds: a value with no heap and no drop, so `u := v' and `f(v)' copy, as
%% std::variant's do -- one whose alternative owns has a drop and moves (1.6.142). fn_variant/3 gives ONE function of the instance at its first use, a call's, an operator's or a
%% typed call's (the reader's typed call by name, 0.305): `get<1>(v)' is `*variant_int_double_char_get_1(&v)', the
%% alternative's place (the fact place_variant_get). What differs from C++:
%%   each alternative holds no pointer or owns what it points to (CCLLIB.md's decision 2, 1.6.142), no array and no void; a variant
%%     has one alternative at least, as in C++, and 255 at most;
%%   a variant is made of a value whose type is exactly one alternative's, by its _of of that type's word, or
%%     converts to one alternative alone with no narrowing, a short to its int, a text to its string (1.6.214), and
%%     C's character constant is an int, so `v = 'c'' makes the int alternative where C++ makes the char one --
%%     `(char)'c'' makes the char one in both; in_place_index and in_place_type are C++'s in cicilang++ (1.6.214), and
%%     emplace<I>(v, x) in both; no variant is made of another;
%%   get<I>(v) and get<T>(v) of an alternative that v does not hold stop the program (abort), where C++ throws
%%     bad_variant_access; get<I> past the end, and a type that the variant holds twice or not at all, make no function,
%%     and the reader refuses the call by the name of the function that the module has not;
%%   visit<f>(v) calls f_<word> for its alternative -- f_int, f_double, f_monostate -- each
%%     declared before the visit, taking the alternative by value or by a pointer to it, and all giving one type: C has
%%     no overloaded function; visit<f>(v, w) calls f_<word>_<word>, and in cicilang++ visit(callable, v) takes a lambda or a function
%%     object (1.6.214);
%%   variant_size(v) is the count of v's alternatives (1.6.130), a function of the object where C++'s is a type's
%%     trait, and variant_npos the index of no alternative; variant_alternative<I, V> names an alternative's type (1.6.214);
%%     valueless_by_exception is false: C has no exception;
%%   the relations are C++20's: two variants that hold different alternatives are ordered by the index, and two that
%%     hold one by its own relation, so that a NaN makes `==', `<', `<=', `>' and `>=' false; two monostates are
%%     equal, and monostate has no relation of its own;
%%   the place that get or get_if gives is the variant's storage, and a store of another alternative leaves it so, where
%%     C++ ends the alternative's object;
%%   hash(v) is the alternative's own hash mixed with the index (1.6.130); an alternative that is a struct has none,
%%     and is refused by name.
:- ensure_loaded(library(ccllib/ccllib)).
type_variant([], _, _) :- !, ccl_macro_error('a variant takes one type at least, its first alternative''s').
type_variant(Ts, base([], [typedef(N)]), Items) :-
    length(Ts, K), ( K > 255 -> ccl_macro_error('a variant holds 255 alternatives at most') ; true ),
    ccl_instance_name(variant, Ts, N), forall(member(T, Ts), ccllib_element('a variant''s alternative', T, N)),
    ( member(T, Ts), catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> ccl_macro_error('a variant''s alternative is no array') ; true ),
    ( member(T, Ts), catch(ccl_resolve_type(T, base(_, [void])), _, fail) -> ccl_macro_error('a variant''s alternative is no void') ; true ),
    ccllib_variant_holes(Ts, N, Hs), ccllib_variant_indices(Ts, Is),
    findall(M, ( member(I, Is), atomic_list_concat(['@T', I, ' _', I, '; '], M) ), Ms),
    atomic_list_concat(['typedef struct @N { union { '|Ms], S0), atomic_list_concat([S0, '} u; unsigned char index; } @N;'], Text0),
    findall(C, ( nth0(I, Ts, T), atomic_list_concat(['v->u._', I], X), ccllib_edrop_stmt(T, X, D), D \== '', atomic_list_concat(['case ', I, ': ', D, ' break; '], C) ), Cs),
    (   Cs == [] -> Text = Text0
    ;   atomic_list_concat(Cs, CT), atomic_list_concat([Text0, ' void @{N}_drop(@N *v) { switch (v->index) { ', CT, 'default: break; } }'], Text) ),
    ccl_c_items(Text, Hs, Items).
%% VISIT<F>(V, W, ...) OF SEVERAL VARIANTS (1.6.214; [variant.visit]): the typed call's name carries the other variants' names after
%% the family's, `visit_show_variant_int_double', and the family's functions are named by a word of each, show_int_double
fn_variant(Name, Ts, Items) :- atom(Name), atom_concat(visit_, R0, Name), ccllib_visit_split(R0, F, Ns, Tss), Ns = [_|_], !,
    ccllib_visit_cases([Ts|Tss], F, Cs), Cs = [c(_, _, R)|_], ccl_instance_name(variant, Ts, N),
    forall(member(c(G, _, R1), Cs), ( ccllib_variant_same_type(R, R1) -> true ; Cs = [c(G0, _, _)|_], atomic_list_concat(['visit<', F, '> gives one type, and ', G, '''s is not ', G0, '''s'], M), ccl_macro_error(M) )),
    ( catch(ccl_resolve_type(R, base(_, [void])), _, fail) -> Void = yes ; Void = no ),
    findall(S, ( member(c(G, Ps, _), Cs), ccllib_visit_line(Void, G, Ps, S) ), Ss), atomic_list_concat(Ss, Body),
    findall(P, ( nth1(I, Ns, W), atomic_list_concat([', ', W, ' *w', I], P) ), Pars), atomic_list_concat(Pars, ParT),
    atomic_list_concat(['@R @{N}_', Name, '(@N *w0', ParT, ') { ', Body, 'abort(); }'], Text), ccl_c_items(Text, ['N' = name(N), 'R' = type(R)], Items).
fn_variant(Name, Ts, Items) :- atom(Name), atom_concat(in_place_, W, Name), ccllib_variant_alt(W, Ts, I), !,   % `variant<int, int> v = in_place_index<1>(4)' (1.6.214)
    atomic_list_concat(['@N @{N}_', Name, '(@T', I, ' x) { @N v = {0}; v.u._', I, ' = x; v.index = ', I, '; return v; }'], Text), ccllib_variant_holes(Ts, _, Hs), ccl_c_items(Text, Hs, Items).
fn_variant(Name, Ts, Items) :- atom(Name), atom_concat(visit_, F, Name), F \== '', !,
    ccllib_variant_visit(F, Ts, Text, R), ccllib_variant_holes(Ts, _, Hs), ccl_c_items(Text, ['R' = type(R)|Hs], Items).
fn_variant(Name, Ts, Items) :-
    (   member(T, Ts), ccllib_owning(T, _), ccllib_variant_own_text(Name, Ts, Text) -> true
    ;   ccllib_variant_text(Name, Ts, Text) ),
    ccllib_variant_holes(Ts, _, Hs), ccl_c_items(Text, Hs, Items).
%% A VARIANT WHOSE ALTERNATIVE OWNS (1.6.142; CCLLIB.md's decision 2) has a drop, which drops the alternative that it
%% holds, and is the autodrop's: born holding its first alternative's empty value, moved whole. emplace drops the old
%% alternative first; clone copies the alternative that it holds
ccllib_variant_own_text(clone, Ts, Text) :-
    findall(C, ( nth0(I, Ts, T), atomic_list_concat(['v->u._', I], X), ccllib_part_clone(T, X, E),
                 atomic_list_concat(['case ', I, ': w.u._', I, ' = ', E, '; break; '], C) ), Cs), atomic_list_concat(Cs, CT),
    atomic_list_concat(['@N @{N}_clone(const @N *v) { @N w = {0}; w.index = v->index; switch (v->index) { ', CT, 'default: break; } return w; }'], Text).
ccllib_variant_own_text(Name, Ts, Text) :- atom(Name), atom_concat(emplace_, W, Name), ccllib_variant_alt(W, Ts, I), !,
    atomic_list_concat(['@T', I, ' *@{N}_', Name, '(@N *v, @T', I, ' x) tie v { @{N}_drop(v); v->u._', I, ' = x; v->index = ', I, '; return (@T', I, ' *)&v->u._', I, '; }'], Text).
%% the holes of a text: @N the instance's name, @T0, @T1 ... the alternatives' types
ccllib_variant_holes(Ts, N, ['N' = name(N)|Hs]) :- ccl_instance_name(variant, Ts, N), ccllib_variant_type_holes(Ts, 0, Hs).
ccllib_variant_type_holes([], _, []).
ccllib_variant_type_holes([T|Ts], I, [H = type(T)|Hs]) :- atomic_list_concat(['T', I], H), I1 is I + 1, ccllib_variant_type_holes(Ts, I1, Hs).
%% a function's C text by its name. `of_<word>' makes a variant of a value of the one alternative whose type has the
%% word; `get_I' and `get_<word>' give an alternative's place, and stop the program where the variant holds another;
%% `get_if_...' gives its address, or a null pointer; `emplace_...' stores a value of it and gives its place;
%% `holds_alternative_<word>' asks the index. THE RELATIONS ARE C++20'S ([variant.relops]): an index that differs
%% decides -- `==' false, `<' and `<=' by the indices --, else the alternative's own `==', `<' or `<='; `>=' is `<=' the
%% other way, and the reader asks `<' the other way for `>' and the negation of `==' for `!='. A name that fits no
%% alternative is no function -- an index past the end, a type that the variant holds twice or not at all --, and the
%% reader refuses its call by that name. No name of the table fails with an error, and visit's only where the program
%% declares a function of its family: a call by name asks `<name><count>' first (`index1' for `index(v)',
%% `visit_show1' for `visit_show(v)'), and only a number written as a number is an index
ccllib_variant_text(index, _, "size_t @{N}_index(const @N *v) { return v->index; }") :- !.
ccllib_variant_text(valueless_by_exception, _, "int @{N}_valueless_by_exception(const @N *v) { (void)v; return 0; }") :- !.
ccllib_variant_text(swap, _, "void @{N}_swap(@N *a, @N *b) { @N t = *a; *a = *b; *b = t; }") :- !.
ccllib_variant_text(eq, Ts, Text) :- !, ccllib_variant_cases(Ts, eq, Cs),
    atomic_list_concat(['int @{N}_eq(const @N *a, const @N *b) { if (a->index != b->index) return 0; switch (a->index) { ', Cs, '} return 1; }'], Text).
ccllib_variant_text(lt, Ts, Text) :- !, ccllib_variant_cases(Ts, lt, Cs),
    atomic_list_concat(['int @{N}_lt(const @N *a, const @N *b) { if (a->index != b->index) return a->index < b->index; switch (a->index) { ', Cs, '} return 0; }'], Text).
ccllib_variant_text(le, Ts, Text) :- !, ccllib_variant_cases(Ts, le, Cs),
    atomic_list_concat(['int @{N}_le(const @N *a, const @N *b) { if (a->index != b->index) return a->index < b->index; switch (a->index) { ', Cs, '} return 1; }'], Text).
ccllib_variant_text(ge, _, "int @{N}_ge(const @N *a, const @N *b) { return @{N}_le(b, a); }") :- !.
%% variant_size(v), the count of the alternatives, and the hash (1.6.130): the alternative's own
%% (ccllib_hash_text/3), mixed with the index, so that two alternatives of one value hash apart
ccllib_variant_text(variant_size, Ts, Text) :- !, length(Ts, K),
    atomic_list_concat(['size_t @{N}_variant_size(const @N *v) { (void)v; return ', K, '; }'], Text).
ccllib_variant_text(hash, Ts, Text) :- !,
    findall(C, ( nth0(I, Ts, T), ccllib_variant_hash_case(I, T, C) ), L), atomic_list_concat(L, Cs),
    atomic_list_concat(['unsigned long long @{N}_hash(const @N *v) { unsigned long long h = 0; switch (v->index) { ', Cs,
                        '} return (h ^ (v->index + 1ULL)) * 1099511628211ULL; }'], Text).
ccllib_variant_text(Name, Ts, Text) :- atom(Name), atom_concat(of_, W, Name), ccllib_variant_type_index(W, Ts, I), !,
    atomic_list_concat(['@N @{N}_', Name, '(@T', I, ' x) { @N v = {0}; v.u._', I, ' = x; v.index = ', I, '; return v; }'], Text).
ccllib_variant_text(Name, Ts, Text) :- atom(Name), atom_concat(holds_alternative_, W, Name), ccllib_variant_type_index(W, Ts, I), !,
    atomic_list_concat(['int @{N}_', Name, '(const @N *v) { return v->index == ', I, '; }'], Text).
ccllib_variant_text(Name, Ts, Text) :- atom(Name), atom_concat(get_if_, W, Name), ccllib_variant_alt(W, Ts, I), !,
    atomic_list_concat(['@T', I, ' *@{N}_', Name, '(const @N *v) tie v { return v && v->index == ', I, ' ? (@T', I, ' *)&v->u._', I, ' : 0; }'], Text).
ccllib_variant_text(Name, Ts, Text) :- atom(Name), atom_concat(get_, W, Name), ccllib_variant_alt(W, Ts, I), !,
    atomic_list_concat(['@T', I, ' *@{N}_', Name, '(const @N *v) tie v { if (v->index != ', I, ') abort(); return (@T', I, ' *)&v->u._', I, '; }'], Text).
ccllib_variant_text(Name, Ts, Text) :- atom(Name), atom_concat(emplace_, W, Name), ccllib_variant_alt(W, Ts, I), !,
    atomic_list_concat(['@T', I, ' *@{N}_', Name, '(@N *v, @T', I, ' x) tie v { v->u._', I, ' = x; v->index = ', I, '; return &v->u._', I, '; }'], Text).
%% the alternative that `get_W', `get_if_W' and `emplace_W' name: W a number written as one, within the count, or the
%% word of exactly one alternative's type
ccllib_variant_alt(W, Ts, I) :- ccllib_index_word(W, I0), !, length(Ts, K), I0 < K, I = I0.
ccllib_variant_alt(W, Ts, I) :- ccllib_variant_type_index(W, Ts, I).
ccllib_variant_type_index(W, Ts, I) :- findall(J, ( nth0(J, Ts, T), catch(ccl_type_word(T, W), _, fail) ), [I]).
ccllib_variant_indices(Ts, Is) :- length(Ts, K), K1 is K - 1, findall(I, between(0, K1, I), Is).
%% the cases of a relation, one an alternative: the alternative's own `==', `<' or `<=' -- two monostates are equal, and
%% neither is before the other
ccllib_variant_cases(Ts, Rel, Cs) :-
    findall(C, ( nth0(I, Ts, T), ccllib_variant_case(Rel, I, T, C) ), L), atomic_list_concat(L, Cs).
ccllib_variant_case(Rel, I, T, C) :- catch(ccl_type_word(T, monostate), _, fail), !,
    ( Rel == lt -> V = 0 ; V = 1 ), atomic_list_concat(['case ', I, ': return ', V, '; '], C).
ccllib_variant_case(Rel, I, _, C) :- ccllib_variant_op(Rel, Op),
    atomic_list_concat(['case ', I, ': return a->u._', I, ' ', Op, ' b->u._', I, '; '], C).
ccllib_variant_op(eq, '==').
ccllib_variant_op(lt, '<').
ccllib_variant_op(le, '<=').
%% the case of the hash for alternative I: a monostate's is the index alone; an alternative whose type has no hash is
%% refused by name
ccllib_variant_hash_case(I, T, C) :- catch(ccl_type_word(T, monostate), _, fail), !, atomic_list_concat(['case ', I, ': break; '], C).
ccllib_variant_hash_case(I, T, C) :- atomic_list_concat(['v->u._', I], X),
    (   ccllib_hash_text(T, X, H) -> true
    ;   ( catch(ccl_type_word(T, W), _, fail) -> true ; W = 'of that type' ),
        atomic_list_concat(['a variant''s hash is its alternative''s, and the alternative ', W,
                            ' has none: a hash takes an integer, an enum, a pointer or a floating number'], M),
        ccl_macro_error(M) ),
    atomic_list_concat(['case ', I, ': h = ', H, '; break; '], C).
%% VISIT<F>(V) (0.308; std::visit, which C's names cannot spell: a callable that takes each alternative): the typed call
%% by name with a function's name between its < and >, `visit<show>(v)', whose word is the name (ccl_typed_name_word/2),
%% is `variant_int_double_visit_show(&v)': it calls the function of the program that the alternative's type names,
%% show_<word> -- show_int, show_double --, each declared before the visit with one parameter, the alternative by value
%% or a pointer to it, and all of one result type, which the visit gives. The words are the refusals of a family that
%% does not fit; R is the visit's result, its text's @R
ccllib_variant_visit(F, Ts, Text, R0) :-
    ccllib_variant_family(F, Ts),
    findall(I-T, nth0(I, Ts, T), ITs),
    maplist(ccllib_variant_visitor(F), ITs, Vs),
    Vs = [v(_, _, R0, _)|_],
    forall(member(v(G, _, R, _), Vs), ( ccllib_variant_same_type(R, R0) -> true
        ; Vs = [v(G0, _, _, _)|_], atomic_list_concat(['visit<', F, '> gives one type, and ', G, '''s is not ', G0, '''s'], M), ccl_macro_error(M) )),
    ( catch(ccl_resolve_type(R0, base(_, [void])), _, fail) -> Void = yes ; Void = no ),
    findall(C, ( member(v(G, I, _, Arg), Vs), ccllib_variant_visit_case(Void, G, I, Arg, C) ), Cs), atomic_list_concat(Cs, Body),
    atomic_list_concat(['@R @{N}_visit_', F, '(@N *v) { switch (v->index) { ', Body, '} abort(); }'], Text).
%% the family's name and the variants' after it, their alternatives; none where no name of a variant ends the rest
ccllib_visit_split(R, F, Ns, Tss) :- nb_current('$ccl_instances', Is), findall(N-Ts, ( member(inst(variant, Ts, _, _), Is), ccl_instance_name(variant, Ts, N) ), Vs), ccllib_visit_split_(R, Vs, [], [], F, Ns, Tss).
ccllib_visit_split_(R, Vs, Ns0, Tss0, F, Ns, Tss) :- (   member(N-Ts, Vs), atom_concat('_', N, S), atom_concat(R1, S, R), R1 \== '' -> ccllib_visit_split_(R1, Vs, [N|Ns0], [Ts|Tss0], F, Ns, Tss) ; F = R, Ns = Ns0, Tss = Tss0 ).
%% each case, c(Function, Parts, Result), a part p(Variant, Alternative, How it goes)
ccllib_visit_cases(Tss, F, Cs) :- findall(IWs, ccllib_visit_tuple(Tss, 0, IWs), All), maplist(ccllib_visit_case(F), All, Cs).
ccllib_visit_tuple([], _, []).
ccllib_visit_tuple([Ts|Tss], V, [a(V, I, T)|As]) :- nth0(I, Ts, T), V1 is V + 1, ccllib_visit_tuple(Tss, V1, As).
ccllib_visit_case(F, As, c(G, Ps, R)) :- findall(W, ( member(a(_, _, T), As), ( catch(ccl_type_word(T, W0), _, fail) -> W = W0 ; W = '?' ) ), Ws), atomic_list_concat([F|Ws], '_', G), atomic_list_concat(Ws, ', ', WL),
    (   catch(ccl_declared(G, FT), _, fail), catch(ccl_resolve_type(FT, fn(R, Pars, _)), _, fail) -> true
    ;   atomic_list_concat(['visit<', F, '> calls ', G, ' for the alternatives ', WL, ', and no function ', G, ' is declared before it'], M), ccl_macro_error(M) ),
    (   ccllib_visit_parts(Pars, As, Ps) -> true
    ;   atomic_list_concat(['visit<', F, '>: ', G, ' takes a parameter an alternative, ', WL, ', or a pointer to it'], M2), ccl_macro_error(M2) ).
ccllib_visit_parts([], [], []).
ccllib_visit_parts([param(PT, _)|Pars], [a(V, I, T)|As], [p(V, I, How)|Ps]) :- ccllib_variant_takes(PT, T, How), \+ ( How == value, ccllib_owning(T, _) ), ccllib_visit_parts(Pars, As, Ps).
ccllib_visit_line(Void, G, Ps, S) :- findall(C, ( member(p(V, I, _), Ps), atomic_list_concat(['w', V, '->index == ', I], C) ), Cs), atomic_list_concat(Cs, ' && ', Cond),
    findall(A, ( member(p(V, I, How), Ps), ( How == pointer -> Amp = '&' ; Amp = '' ), atomic_list_concat([Amp, 'w', V, '->u._', I], A) ), As), atomic_list_concat(As, ', ', Args),
    ( Void == yes -> atomic_list_concat(['if (', Cond, ') { ', G, '(', Args, '); return; } '], S) ; atomic_list_concat(['if (', Cond, ') return ', G, '(', Args, '); '], S) ).
%% a family of which the program declares no function is no visit, and fails with no error: a call by name asks
%% `visit_show1' first for a plain `visit_show(v)', and an error there would refuse a call that has its
%% function
ccllib_variant_family(F, Ts) :- member(T, Ts), catch(ccl_type_word(T, W), _, fail), atomic_list_concat([F, '_', W], G),
    catch(ccl_declared(G, _), _, fail), !.
%% the visitor of alternative I: G, the family's name and the word of its type, declared a function of one parameter,
%% the alternative's type or a pointer to it; R its result, Arg how the alternative goes to it
ccllib_variant_visitor(F, I-T, v(G, I, R, Arg)) :-
    ( catch(ccl_type_word(T, W), _, fail) -> true ; W = '?' ),
    atomic_list_concat([F, '_', W], G),
    (   catch(ccl_declared(G, FT), _, fail), catch(ccl_resolve_type(FT, fn(R, Ps, _)), _, fail) -> true
    ;   atomic_list_concat(['visit<', F, '> calls ', G, ' for the alternative ', W, ', and no function ', G, ' is declared before it'], M), ccl_macro_error(M) ),
    (   Ps = [param(PT, _)], ccllib_variant_takes(PT, T, Arg) -> true
    ;   atomic_list_concat(['visit<', F, '>: ', G, ' takes one parameter, the alternative ', W, ' or a pointer to it'], M), ccl_macro_error(M) ),
    (   Arg == value, ccllib_owning(T, _)   % an alternative that owns, by value, would be a copy that the visitor drops (1.6.142)
    ->  atomic_list_concat(['visit<', F, '>: ', G, ' takes the alternative ', W, ' by value, and it owns what it points to: a visitor takes a pointer to it'], M2), ccl_macro_error(M2)
    ;   true ).
ccllib_variant_takes(PT, T, value) :- ccllib_variant_same_type(PT, T), !.
ccllib_variant_takes(PT, T, pointer) :- catch(ccl_resolve_type(PT, ptr(_, P)), _, fail), ccllib_variant_same_type(P, T).
%% two types are one where their words are, with no `const' or `volatile' of their own: a visitor takes `const point *'
ccllib_variant_same_type(A, B) :- ccllib_variant_unqual(A, A1), ccllib_variant_unqual(B, B1),
    catch(ccl_type_word(A1, W), _, fail), catch(ccl_type_word(B1, W), _, fail), !.
ccllib_variant_unqual(base(Q, S), base(Q1, S)) :- !, findall(X, ( member(X, Q), \+ memberchk(X, [const, volatile]) ), Q1).
%% and a pointer's own: a visitor of a `const char *' takes `const char *const *' (1.6.153)
ccllib_variant_unqual(ptr(Q, T), ptr(Q1, T)) :- !, findall(X, ( member(X, Q), \+ memberchk(X, [const, volatile]) ), Q1).
ccllib_variant_unqual(T, T).
ccllib_variant_visit_case(Void, G, I, Arg, C) :-
    ( Arg == pointer -> atomic_list_concat(['&v->u._', I], X) ; atomic_list_concat(['v->u._', I], X) ),
    (   Void == yes -> atomic_list_concat(['case ', I, ': ', G, '(', X, '); return; '], C)
    ;   atomic_list_concat(['case ', I, ': return ', G, '(', X, '); '], C) ).
%% `get<I>(v)', `get<T>(v)' and `emplace<I>(v, x)' are the alternative's place: the reader dereferences the call
%% (ccl_typed_place/2)
%% variant_alternative<I, V> (1.6.214; [variant.helper]): the type of the alternative, no instance of its own
type_variant_alternative([int(I), V], T, []) :- ( ccl_inst_args(V, variant, Ts), nth0(I, Ts, T0) -> T = T0 ; ccl_macro_error('variant_alternative<I, V> takes an index within the alternatives of a variant') ).
alias_variant_alternative.
place_variant_get.
place_variant_emplace.
%% a braced list over an instance makes the object of its values (1.6.214; library(ccl_syntax)'s ccl_braced/3): the fields are
%% the macro's own
made_variant.
