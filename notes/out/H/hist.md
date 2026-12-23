**The safe part: what does not return (H1 to H7, H19, H25, H85, H93, H106).** `free(p); die(3); } free(p);` over `static void (*const die)(int) =
exit;` was `use after free`: a call through a pointer that holds one function for good is a call of that function (`ck_const_callees/2`), a
constant pointer to `free` or to a closer among them. A function whose body returns never is found through its `if`s, `switch`es, loops,
`goto`s, a `try` and its handlers and a recursion (`ck_reach/6`, `ck_noreturn_rounds/2`); a library header's inline function in C++ is asked
too, and a weak one is not.

**Longjmps (H8 to H18, H20, H21, H23, H94, H110).** A setjmp's value in a local, compared with a number and in a `switch` tells the two returns
apart (`ck_setjmp_value/2`, `ck_setjmp_test/4`); a buffer is the place that its argument names, by its members and constant indexes
(`ck_env_key/3`); what the path wrote since a setjmp is kept a buffer (the key `$sj`); a jump to a setjmp of a function that has returned is
`longjmp_into_returned`; a callback of `qsort`, `bsearch`, `lfind`, `twalk` and of the program's own function jumps out of that call
(`ck_cb_points/3`), a signal's handler from any statement (`ck_async_points/1`), and TRY and CATCH macros that link their frames in a global
are followed (`ck_frame_slots/1`).

**The const of a typedef (H116, a user's report; H57, H107).** `typedef const struct wfa *W; ... walk(w, w->next)` was refused as a call that may
replace an owner: the pointee's const stood in the typedef (`ck_param_const_pointee/2`). In C++ `h.f()` over a const object, an element, a
member and a lambda's capture called the first `operator()` with no word (`cpp_op_call/6`), and so did the library's bodies over the program's
`typedef const F CF;`: `std::invoke(cf)`, `std::ref(cf)()`, a pair's member (`cpp_const_td/1`). The last wrong number of that reduction,
`std::bind(cf)()`, was another fault, old and without a word: the candidates of a call of a function template are remembered by its arguments'
words and types, and a member's type is its own in a const member function and out of one, so `int a() const { return ap(f); } int b() {
return ap(f); }` made one instance, `2 2` where clang++ answers `2 1` (`cpp_shape_const/2`).

**Braces in C++ (H112, H113, H115).** `A() : w{3}` over a vector made three zeros, clang++ one 3: the reader marks the braces of a
mem-initializer, and the initializer-list constructor takes them. A conversion function's const twin had its brother's symbol. `const L &r =
{5};` called the constructor over an int, and `const K &k = {1, 2};` was refused. The reader's reads change by the first; the symbols that a
class with two conversion functions of one type emits, by the second.

**What a function stores of what its parameters' objects hold (H26 to H35, H46, H64, H103).** The flows of 0.217 and 1.6.127 were a parameter's own
value alone, so `d->p = s->p`, `*d = *s`, a swap, a cursor, a list's links and a copy constructor were refused in the function or carried
nothing, and a local's address stored through a pointer read out of an object was built, its frame dead in the caller's hands. A second scan has
the sources and the targets of every store to a fixpoint (`ck_fl2/1`). The first form of it asked each type in each round and took 112 s for 600
functions; the terms compiled once take none that a clock shows. Three fixtures of `test/c/safe` that held a valid program refused are gone:
`flow_literal_store.c`, `flow_two_params.c`, `flow_param_reassigned.c`. 355 programs by chance, each run under the address sanitizer: no
dangling pointer taken.

**Allocators through an out-parameter (H58 to H63, H102) and the roads of a condition (H87).** `int rc = -1; ... goto done; ... done: return rc;`
said nothing of the pointer: each road of the body goes to its own return in the summary now (`ck_split_body/3`). `q = realloc(*buf, n); if (!q)
return -1; *buf = q;`, a road that frees what it stored, and a function that hands its parameter on are allocators. `while (n < 3 && (l =
strdup("a")) != NULL) { free(l); }` was `use after free`: the two roads of an `&&` were joined before the test. 600 programs by chance: none
that is taken leaks or frees twice; one of them reads through a null pointer, which the check has never asked.

