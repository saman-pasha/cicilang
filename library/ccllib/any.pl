%% ccllib's <any.pl> (1.1.5; CCLLIB.md's phase 1b): std::any for cicilang's C, and for cicilang++ beside libc++'s.
%%
%%   #include <any.pl>
%%   any<> a;                          born empty; `any' is a type of no arguments, and ccllib spells it `any<>'
%%   any<> n = 5;                      a copy of the value, with its type; the birth is `any_of_int(5)'
%%   any<> d = 2.5;  any<> p = pt;     a double's and a struct's
%%   if (has_value(n)) printf("%d", any_cast<int>(n));
%%   printf("%d", has_value(n));     a's value is there
%%   any<> c = clone(n);  swap(n, d);  reset(n);  if (!has_value(n)) ...
%%
%% The type is a struct of one own pointer to a copy of the value, its size, and the word of its type; the compiler
%% drops it at its scope's end (autodrop). `any<>' IS THE TYPE'S SPELLING: ccllib's type macros are written with their
%% `<...>', and std::any takes none, so the empty list is its. The birth from a value is `any_of_<type>', made at its
%% first use; `any_cast<T>(a)' is the instance's `any_any_cast_<type>', by the reader's typed call by name; the two are
%% made for the type that the call names, and no table of types is the module's. What differs from C++:
%%   the object is a value, a pointer or a struct with one among them, whose sources the any borrows (1.6.214), or an instance's object that owns
%%     (CCLLIB.md's decision 2, 1.6.143): an array is refused where the value is made, `a type 'arr_2_int': an any holds a value, and that type is an array', and so is a
%%     struct of the program that holds instances, which has no clone;
%%   an any is moved by an assignment and by a call, as every object of an instance's type is moved; clone(a) copies it;
%%   `make_any<T>(x)' is not there: `any<> a = x;' is its birth, since the maker's list names the any and not the value's
%%     type; `any_cast<T>(&a)' the pointer form waits, since a function has one result type;
%%   any_cast of a type that a does not hold, and of an empty a, stop the program (abort), where C++ throws;
%%   `type(a)' waits: the any keeps a number for its type, not its name, so a value's type is not printed;
%%   `operator=' from another type (`a = 5') waits: `any<> b = 5;  a = b;' is the move, and clone(a) the copy.
:- ensure_loaded(library(ccllib/ccllib)).

type_any([], base([], [typedef(any)]), Items) :- !,
    ccl_c_items("typedef struct any { own void *p; size_t size; size_t tag; void (*drop)(void *); void (*copy)(void *, const void *); } any;
void any_drop(any *a) { if (a->p) { if (a->drop) a->drop(a->p); free(a->p); a->p = 0; } a->size = 0; a->tag = 0; a->drop = 0; a->copy = 0; }", [], Items).
type_any(_, _, _) :- ccl_macro_error('an any takes no type arguments: write any<>').
fn_any(Name, [], Items) :-
    ccl_instance_name(any, [], N), atomic_list_concat([N, '_', Name], F),
    ccllib_any_text(Name, F, Text), ccllib_any_holes(Name, F, Holes), ccl_c_items(Text, Holes, Items).
ccllib_any_holes(Name, F, ['F' = name(F), 'T' = type(T)]) :- ccllib_any_word(Name, _, T), !.
ccllib_any_holes(_, F, ['F' = name(F)]).
%% a function's C text by its name. `of_<word>' and `any_cast_<word>' are the two whose type is the call's: the word is
%% resolved to the type here, and the C text names it
ccllib_any_text(Name, _F, Text) :- ccllib_any_word(Name, W, T), W \== none, ccllib_any_owning(T, W, EN), !, ccllib_any_type_tag(T, W, K),
    (   atom_concat(of_, _, Name)
    ->  atomic_list_concat(['static void any__drop_', W, '(void *p) { ', EN, '_drop((@T *)p); }
static void any__copy_', W, '(void *d, const void *s) { *(@T *)d = ', EN, '_clone((const @T *)s); }
any @F(@T x) { any a = {0}; a.p = malloc(sizeof x); if (!a.p) abort(); *(@T *)a.p = x; a.size = sizeof x; a.tag = ', K,
                            '; a.drop = any__drop_', W, '; a.copy = any__copy_', W, '; return a; }'], Text)
    ;   atom_concat(any_cast_, _, Name)
    ->  atomic_list_concat(['@T @F(const any *a) { if (!a->p || a->tag != ', K, ') abort(); return ', EN, '_clone((const @T *)a->p); }'], Text)
    ;   fail ).
%% A VALUE THAT HOLDS A POINTER IT DOES NOT OWN (1.6.214; the owner's decision of 1.6.153 for the other modules): the any is a borrow of each
%% source that it is given, refused where a source ends, is freed or is moved before the any's next use
ccllib_any_text(Name, _F, Text) :- ccllib_any_word(Name, W, T), W \== none, !, ccllib_any_type_tag(T, W, K), ( ccl_holds_pointer(T) -> ccllib_trust(any), ccllib_borrows(any), Tie = 'tie x ' ; Tie = '' ),
    (   atom_concat(of_, _, Name)
    ->  atomic_list_concat(['any @F(@T x) ', Tie, '{ any a = {0}; a.p = malloc(sizeof x); if (!a.p) abort(); *(@T *)a.p = x; a.size = sizeof x; a.tag = ', K, '; return a; }'], Text)
    ;   atom_concat(any_cast_, _, Name)
    ->  atomic_list_concat(['@T @F(const any *a) { if (!a->p || a->tag != ', K, ') abort(); return *(@T *)a->p; }'], Text)
    ;   fail ).
ccllib_any_text(has_value, _, "int any_has_value(const any *a) { return a->p != 0; }") :- !.
ccllib_any_text(reset, _, "void any_reset(any *a) { if (a->p) { if (a->drop) a->drop(a->p); free(a->p); a->p = 0; } a->size = 0; a->tag = 0; a->drop = 0; a->copy = 0; }") :- !.
ccllib_any_text(swap, _, "void any_swap(any *a, any *b) { own void *p = a->p; a->p = b->p; b->p = p; size_t s = a->size; a->size = b->size; b->size = s; size_t t = a->tag; a->tag = b->tag; b->tag = t; void (*d)(void *) = a->drop; a->drop = b->drop; b->drop = d; void (*c)(void *, const void *) = a->copy; a->copy = b->copy; b->copy = c; }") :- !.
ccllib_any_text(clone, _, "any any_clone(const any *a) { any b = {0}; if (!a->p) return b; b.p = malloc(a->size); if (!b.p) abort(); if (a->copy) a->copy(b.p, a->p); else memcpy(b.p, a->p, a->size); b.size = a->size; b.tag = a->tag; b.drop = a->drop; b.copy = a->copy; return b; }") :- !.
%% AN ANY'S VALUE THAT OWNS (1.6.143; CCLLIB.md's decision 2): an instance's object, whose drop and clone the any calls
%% through two pointers that the value's birth sets -- the any's drop, reset and clone reach the value's own --, and
%% any_cast gives a copy, as C++'s any_cast of an any does; the instance `any' is trusted. clone holds its new block in
%% the copy that it gives, whose autodrop frees it where the value's copy, a call through a pointer, throws in C++. A struct of the program that
%% holds instances has no clone, and is refused
ccllib_any_owning(T, W, EN) :- ccllib_owning(T, drop(_)), !,
    (   catch(ccl_iop_inst_type(T, EN), _, fail) -> ccllib_trust(any)
    ;   ccl_macro_error_words(W, 'an any''s value that owns is an instance''s object, whose clone the any calls, and a struct that holds instances has none') ).
%% the type a word names: the words of ccl_type_word/2 for the C types, and a name the program declares for the rest;
%% an array is refused
ccllib_any_word(Name, W, T) :-
    ( atom_concat(of_, W, Name) ; atom_concat(any_cast_, W, Name) ), !, ccllib_any_word_type(W, T).
ccllib_any_word_type(W, T) :- ccllib_any_builtin(W, T), !.
ccllib_any_word_type(W, ptr([], T)) :- atom_concat(ptr_, W1, W), !, ccllib_any_pointee(W1, T).
ccllib_any_word_type(W, _) :- atom_concat(arr_, _, W), !, ccl_macro_error_words(W, 'an any holds a value, and that type is an array').
ccllib_any_word_type(W, base([], [typedef(W)])) :- atom(W).
ccllib_any_pointee(W, base([const|Q], S)) :- atom_concat(const_, W1, W), ccllib_any_pointee(W1, base(Q, S)), !.
ccllib_any_pointee(void, base([], [void])) :- !.
ccllib_any_pointee(W, base([], [struct(W, none)])) :- \+ ccllib_any_builtin(W, _), \+ catch(ccl_typedef_of(W, _), _, fail), catch(ccl_tag(W, _), _, fail), !.
ccllib_any_pointee(W, T) :- ccllib_any_word_type(W, T).
%% THE TAG IS THE RESOLVED TYPE'S (1.6.143): `any<> a = s;' over a string names the value's type `basic_string_char', and
%% `any_cast<string>(a)' names it `string', its typedef; both are tagged by the word of the type that they resolve to
ccllib_any_type_tag(T, W, K) :- ( catch(ccl_resolve_type(T, R), _, fail), catch(ccl_type_word(R, CW), _, fail) -> true ; CW = W ), ccllib_any_tag(CW, K).
ccllib_any_tag(W, K) :- atom_codes(W, Cs), ccllib_any_tag(Cs, 0, K).
ccllib_any_tag([], K, K).
ccllib_any_tag([C|Cs], K0, K) :- K1 is (K0 * 131 + C) mod 1000000007, ccllib_any_tag(Cs, K1, K).
ccllib_any_builtin(char, base([], [char])).
ccllib_any_builtin(schar, base([signed], [char])).
ccllib_any_builtin(uchar, base([unsigned], [char])).
ccllib_any_builtin(short, base([], [short])).
ccllib_any_builtin(ushort, base([unsigned], [short])).
ccllib_any_builtin(int, base([], [int])).
ccllib_any_builtin(uint, base([unsigned], [int])).
ccllib_any_builtin(long, base([], [long])).
ccllib_any_builtin(ulong, base([unsigned], [long])).
ccllib_any_builtin(llong, base([], [long, long])).
ccllib_any_builtin(ullong, base([unsigned], [long, long])).
ccllib_any_builtin(float, base([], [float])).
ccllib_any_builtin(double, base([], [double])).
ccllib_any_builtin(bool, base([], [bool])).
ccllib_any_builtin('_Bool', base([], ['_Bool'])).
ccllib_any_builtin(size_t, base([], [typedef(size_t)])).
ccl_macro_error_words(W, M) :- atomic_list_concat(['a type ''', W, ''': ', M], Text), ccl_macro_error(Text).
%% a braced list over an instance makes the object of its values (1.6.214; library(ccl_syntax)'s ccl_braced/3): the fields are
%% the macro's own
made_any.
