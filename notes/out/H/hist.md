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

**Round 1 after the pause: the merge of 1.6.213 and 1.6.214, and what the area's earlier rules had broken.** The merge kept main's mends of
1.6.207 to 1.6.212. Holding the verdict of every C program of the repository (2,422) to 1.6.212's found two of `test/ccllib` that the earlier
stages of this area refused, `borrows.c` and `borrows3.c`: a push of a local's text after one of static storage, `push(v, greek[1]); push(v,
local);`, was `a borrow stored where it cannot be followed`, since the flow of `v->data[v->len++] = x` took the static text for a place that the
next push stores in; and `push(v, s); push(v, "lit"); free(s);` over new memory s lost s's own state. A pointer to data that holds no pointer is
no such place now (`ck_fs_read/3`), nor is a block of such data (`ck_fl2_deep_obj/3`). `flows6.c`; no fixture of the area had held a container of
both.

**The own fields of a local array's elements (H69) and of static storage in a function (H77, H78).** `struct V t[2]; t[0].data = strdup("ab"); ...
free(t[0].data);` was `a borrow consumed: 't'`. The fields are own slots, as a global array's are since 1.6.128 (`ck_local_slots/4`), and the
lowering frees what they hold where the scope ends (`ir_slot_drains/3`). The first form gave slots to every array of records, and valgrind then
found a double free after `memmove(v, v + 1, ...)` and after an element's address handed to another unit: a walk of the function's body gives them
only to an array whose every use it reads (`ck_local_arrays/1`, `ck_al/2`). A static local's record, array of records and object with a drop were
`owner used before it was given anything`, `owner leaked` or `not lowered yet`; each is dropped after `main`, before the globals (`ir_sdrops_note/3`).
Beside them a silent fault, old: `char *p = g.tag; g = tracked<int>("b", 1); puts(p);` over a global object read the dropped tag.

**A union's own member (H80, H98).** `v.o = strdup("ab"); return 0;` was built, a leak, and `free(v.o); v.p[0]` a read of freed memory. The union has
one state, the member that is live or freed, in a function whose every use of it is plain to see (`ck_un_objects/4`, `ck_un_form/5`); a join of
two roads that differ knows nothing, since the program's tag tells (`union3.c`).

**Pointers that name a place, and borrows through pointers to pointers (H66, H67, H68).** `struct buf *pv = &h.v; int *q = &pv->data[0]; growb(pv, 1);
*q` read freed memory with no word, and so did the same through `(*pp)->data`, `(*c->pp)->data` and `c->b->data`. The first is the place itself,
written out before the check's passes (`ck_const_places/2`); the others are told by their text where the function writes no part of it
(`ck_far_note/4`, `ck_far_replaced/5`).

**Elements and members that hold a borrow each (H36, H37, H38, H47), and a constant loop (H111's `free(v[i])`).** A container, an array and a
copied record had one key each for what they hold, so `v[1] = 0`, `v.pop_back()`, `m.erase(2)` let go of nothing. An element under a constant index,
the last one pushed and a map's under a constant key have keys of their own (`ck_elem_key/2`, `ck_cont_op/4`), a copied record its members'
(`ck_record_copied/5`), and a loop of eight passes at most over an array of pointers is walked pass by pass (`ck_unrolled/5`). H74, the push in
a loop's next pass over the last pass's local, was taken by the first form of the rule for ccllib's containers too, and `borrows_len.c` and `borrows_loop.c`
of 1.6.153 say that each use of such a container is a use of what it holds, the owner's decision: the push is taken for the library's containers in C++ alone
(`ck_cont_use/2`), and H74 stays as the owner decided it.

**The library's stores and its pointers (H39, H40, H41, H55, H56, H65, H101, H104).** `std::transform`, `std::for_each`, `std::iter_swap`,
`std::swap_ranges` and `std::ranges::copy` and `fill` put a local's address into a returned vector with no word; `r = b;` through a `char *&r` did so to
the caller's pointer. `&m.find(1)->second`, `e.what()`, `v.front().data()` and `std::pmr::new_delete_resource()` were `plain pointer not consumed`, and so were 22
of 79 functions of glibc that answer a pointer; `getpwnam_r`'s record and `scandir`'s list were followed by nobody. The guard of a block that the
function stores into (`ck_block_stored/2`) was caught by no broken copy and refused `p->next = NULL; free(p);`: it is gone.

**Temporaries, lists and chains of a type that has a drop (H75, H76, H79, H81).** `make(4);`, `make(4).val`, `len(make(3))`, `a + b + c`, `a = b = c` and `pair2
a[2] = { { make(6), 7 }, ... };` were each refused. The reader gives such a value a name in a block around its full expression, with its drop
(area I's rule of a temporary's drop since the merge), a chain the clone of the inner object (`ccl_chain_value/2`), and a braced list its items' memory (`ck_owned_slots/4`). Five fixtures that
held the refusals are gone: `test/c/safe/drop_temporary.c`, and `find_rvalue_key.c`, `holder_dropped_value.c`, `string_add_three.c` and `view_stored.c` of
`test/ccllib/safe`.

**A class template that its header only declares (H114).** `std::ctype<char>::classic_table()` was a syntax error in any program: `template <class T> class
ctype;` alone, whose every use is a specialization, was no template's name in the header's summary (`ccl_template_name/2`), so `ctype <` was a comparison. `std::numpunct`
and `std::codecvt` too. `fwdtmpl1.cpp`.

**The elements of a library's container (H90).** `int *p = &v[0]; v.push_back(i); *p`, an iterator after its `erase`, a string's `c_str()` after an append, a unique_ptr's
`get()` after its `reset()` or after its move into an object whose scope ended, a `string_view` over a string that was assigned: each was built and read freed memory, as a
library class has no own field to the check. A pointer, a reference, an iterator and a view that the library's members gave is told by its texts now, and a table of members ends them
(`ck_el_note/5`, `ck_el_does/3`). The rule that a push may move a vector's block is held to a local vector that its function gives no room, so a program that reserves is not
refused (`ck_el_tight/1`); an object moved hands its elements on (`ck_el_hand/4`), which takes `s = q.get(); vs.push_back(std::move(q)); *s` past q's scope, refused before. The
members that libc++'s binary defines, `_ZNSt3__112basic_string...6appendEmc`, are no function of the read headers to the check, and the first form saw none of them.

**Memory resources (H48, H49).** A `polymorphic_allocator`'s block was a borrow of the allocator: handed out over the caller's resource it was refused, and one of
`new_delete_resource()` never given back was built. The resource is told by what the allocator was made of (`ck_pool_of/3`).

**A plain pointer with no value (H89) and a list's push (H111).** `char *p; if (c) p = malloc(4); free(p);` was built and stopped in free (`ck_junk_note/5`). A function that links its
parameter into new memory that it returns, `n->next = h; return n;`, is a flow now (`ck_fx_fresh/2`); the caller's `h = push(h, i);` over a plain h is refused still, `plain pointer
not consumed`, as the block that h names has no owner after it: the last form of H111 is the language's own rule, whose list has `own struct N *next`. A first form of the rule gave the
argument's block to the result, and `free(h)` over a list of two then leaked one of them with no word: it is not in.

**Pointers in ccllib's hash tables and in an any (H72, H73).** An `unordered_set<int *>` hashes the address (`ccllib_table_address/1`), one of `const char *` names its functions still; `any<> a
= p;` is a borrow of p's source (`ck_ccl_made/4`). `test/ccllib/safe/any_of_pointer.c` is valid now and gone. H105, clang's `null passed to a callee that requires a non-null
argument`, was done by another area's stage in 1.6.203.

**The second merge of the trunk (areas C, F and K).** The reader marks a braced mem-initializer in one way now, the trunk's `'$braced'(X)` at the list's first item; the desugaring's walk over an initializer-list
constructor reads that mark. `ccl_infer.pl` had two calls of `cpp_conv_op/5` that this area's change to six arguments had left behind, inside a catch, silent: mended. Two faults were met:
`__builtin_elementwise_clzg` over a vector was `not lowered yet` (`test/c/run/builtinfloats.c`), an unbound variable that area K's change of the elementwise builtins left in `ccl_ir.pl`: mended here.

**A temporary that nothing made was destroyed (found, not in the list).** `int n = (int)std::strlen((s + "x").c_str());` over a std::string built with no word and ended by `free(): invalid pointer`, in main 1.6.212
too: the walks that ask an argument's type or its constant registered eight temporaries of the statement beside the one that its code makes, and the statement's end destroyed the nine. `cpp_temps_named/3` keeps those that
the walked code names.

**A copy of a class of C++ that holds an instance's object (H82).** `struct Bag { vector<int> v; Bag(); }; Bag b = a;` was refused, `copy_of_a_class_with_destructor`. The implicit copy constructor and assignment
clone the member by its type macro's `clone` (`cpp_cloned_class/1`, `cpp_instance_src/4`), made where the read meets the member (`ccl_member_clones/1`); the implicit move takes the bytes and leaves the empty object, so a
`std::vector<Bag>` grows. A class with an own pointer, or whose instance has no clone, has no copy still. The roads were probed one by one -- a local in four forms, an argument, a result, a member, a base, an item, a capture, a
closure copied, a new object, a temporary, a conditional, an array of instances -- and two of them were found built as copies of the bytes in main 1.6.212, each a double free with no word: `take(S(a))` over a struct with an own
pointer and a destructor, and a copy of `struct P { vector<int> vs[2]; };`. `classcopy2.cpp` prints each clone and each drop; its twin over a class of C++ prints the same under clang++.

**What a class that owns met beside its copy (found, not in the list).** Each of these valid programs was refused in main 1.6.212, and is taken: a function that makes such an object and returns it by its name, `make(4).sum()` over
its value (`owner live where a call may throw, and no defer frees it`: the check did not know that the unwinding destroys the named result and the temporary); `Bag a(f(3));`, whose argument's call was asked with the object made
already; a static local of such a class; `Bag &get() { return in; }`; `Q b = a;` where Q's one constructor takes a class with none (`no matching constructor`); a class with a destructor and no copy constructor returned where two
names are (`return_of_a_class_with_destructor`).

**A condition's temporaries and an exception (found, not in the list).** The temporaries of an `if`'s, a loop's and a `switch`'s condition were not destroyed where a call beside them threw, with no word: `condtemp1.cpp` differs from
clang++ in seven lines in main 1.6.212. They have the flags and the cleanups that a statement's temporaries have had since 0.207.

**A pointer into a temporary (found, not in the list).** `const char *s = std::string(t).c_str(); std::puts(s);` was built and read freed memory; it is `use of a borrow after its owner was consumed: 's' in borrowed_from('a temporary')`.
The library's members that give a place in the object itself are asked, and no class of the program: its `get` may give a pointer that it does not own.

**A field that a constructor leaves null, and `delete[]` over a class that owns (found, not in the list).** `Node(int x) : v(x), next(nullptr) {}` and `k = new Node(1); k->next = move(head);` was `owner overwritten while live:
'k->next'`: each own field was live after any constructor. A field whose every store in the constructor is a null, where `this` stands before members alone, is null after it (`ck_note_ctor_nulls/1`); a constructor that may fill it, or hands
the object to another member function, is refused as before. `~Rows() { delete[] d; }` over a class whose destructor frees its own field was `owner leaked: '$del->v'`.

**Two slips of this area's earlier stages, mended.** `cpp_ref_related/2` stood in two files, this area's of a braced list beside the older one of `ccl_cpp_traits.pl`, each answering the other's calls: one of them is gone, the trunk's name `cpp_ref_class_value/2` in its place;
and `ck_fl2_objs/5`'s first clause stood apart from its others.

**The own fields of a struct through each pointer that names it (found by a net of random programs, not in the list).** The items of the list being done, the check was held to 1,900 random C programs of owners, structs that hold them, a
heap struct, pointers to them, borrows, branches and loops (`fuzz_own.py`, each program run by clang under AddressSanitizer with every road taken), and to the forms beside what it found. Each of these was built by main 1.6.212 with NO WORD:
`char *b = h->a; repl(h); *b` over an owner h, handed by its own name (a freed block read); `repl(h); free(h);` over a null field that repl fills (a leak); `struct S *q = h; q->a = strdup("x"); free(h);` (a leak) and `b = q->a; free(h->a);
*b`; `struct S *q = c ? &s : &t; q->a = strdup("x");` with neither freed; a C++ reference bound so; `free(h->a); show(h);` and `free(s->a); show(s);`; `struct S s; clear(&s);`, a free of no value; `*s = (struct S){0}` and a memset over a
parameter whose struct holds memory; `*d = *s`, `return *s`, `eat(*h)`, `struct S t = *h` and a memcpy of a struct that owns, each a double free; `struct S *h = calloc(1, sizeof *h); h->a = strdup("x"); free(h);`. Beside them these valid
programs were refused: `void clear(struct S *s) { free(s->a); s->a = NULL; }` and a scope's end after `clear(&s)`; a borrow kept across `show(&s)`; `static void init(struct S *s) { s->a = NULL; }`; `free(s->a); *s = make();`; `struct S t = *h;
free(h);`; `own S *h = new S{}; h->a = ...`. What was done: an owner's name hands what it points to (`ck_replaced_base/3`); a pointer whose one value is another's is read by the other's name (`ck_cp_as/5`); what a local pointer may name
stands in the state, joined at a join (`ck_tg_note/4`), and a store or a call through it reaches each struct; a function's body says which fields it leaves alone, which it leaves null, and which it reads before it gives them a value
(`ck_leaves/1`), by its own quiet walks, callees first; a function that gives the fields their first values is an initializer, its calls held to structs that hold nothing (`ck_lv_tries/6`); a struct is stored and read whole through a pointer
as a named one is (`ck_whole_ptr/4`, `ck_struct_path/3`); a plain local pointer that holds a new struct to its free is its owner (`ck_cp_fresh/3`). An own field further than one pointer away, `p.in->a`, and one of an element of a heap
array, `v[1].a`, are not followed still. The random programs after it: none taken that ASan refuses but by a null pointer read, some nine of ten of the clean ones taken.

**A walk that an error ended left its names behind (found, not in the list).** The quiet walks of a releaser, of a function that jumps and of the facts above end by an exception where the function is refused, and the symbol table's frames stayed
pushed: a later function's name had the type of a local of the walked one, and `test/ccllib/holders.c` was `indirection requires pointer operand`. `ck_scope_back/1` closes them.

**`test/c/group196/H/aslot5.c` counted glibc's own lists of freed blocks** (`mallinfo2().uordblks`), and failed with an unchanged IR on this box: its first round is run before the count.

**An array for a reference to a pointer (found, not in the list).** `test/c/group196/H/contkey2.cpp` stopped with a segmentation fault: `v.push_back(b)` over `char b[4]` and a `std::vector<const char *>` bound the reference to the array's own
bytes, and the vector stored `ab` as the pointer. It is so in main 1.6.212 too: `const char *const &r = b; printf("%s", r);`. The array converts first and the reference binds a temporary pointer (`ir_ref_to/3`, `ir_array_operand/1`), a
conditional of two arrays of different lengths too. Beside it, `(int &)f` and `reinterpret_cast<int &>(f)` over a float, read as values, were the float's value converted, `(int &)a` over an array was refused, and `reinterpret_cast<int &>(d)`
over an object with an `operator int()` called it: the value is read from the operand's bytes (`ir_reint_value/3`).

**The own fields of the elements that a pointer reaches (found, not in the list; the Not done text of the paragraph above asked for it).** Beside `v[1].a`, which was not followed, stood four faults of main 1.6.212: `char *b = v[1].a; rel(&v[1]); puts(b);`
over an owner v read a freed block with no word, and so did `struct S *p = &g[1]; char *b = p->a; free(g[1].a); puts(b)` over a static array; over a plain `struct S *v` a field freed twice and read after its free was built; and `free(v[i].a)` over
an owner, C's own way to free a table of records, was `a borrow consumed: 'v'`, as was `t->v[i].a`. Each such field is a slot now, as an own array's element is: a free, a move, `realloc` and an own parameter take it and leave it null, a local
that holds its value ends with it, and what a freed array's elements were given is `owner leaked: 'v[1].a'`. `struct S t = move(v[i]);` takes an element whole. The rule was held to 960 random programs of arrays, holders, pointers to elements,
borrows, functions, whole moves and swaps (`fuzz_heap.py`, each run by clang under AddressSanitizer): of 400 with no fault in them 393 are taken; of 560 with faults none is taken that frees twice or reads a freed block, and 70 are that lose memory by an index
that is no number, which the check does not follow (Not done).

**`own int *w = realloc(b->d, n); if (!w) return; b->d = w;` (found beside it)** was refused, `b->d` taken for lost where realloc failed; the null test of the result finds the old block its owner's still.

**Ten programs as C is written (found beside it).** An open-addressing table, a growing vector sorted and cut, a tree with its children in a heap array, a ring of jobs, a parser of pairs, an object of several allocations, a list, a string
builder, a search tree and a lexer, each with `own` before what it owns: main 1.6.212 took two of them, and the check takes the ten now, each built and run under valgrind with no fault. The last form that stood in the way was `if
(!init(&t)) return 1;`, `owner leaked: 't.v'`: a function's own ends say with which results a field is null (`ck_lv_roads/4`).

**The program's own allocator class (found beside the memory resources).** `template <class T> struct Plain { T *allocate(std::size_t n) { return static_cast<T *>(::operator new(n * sizeof(T))); } void deallocate(T *p, std::size_t) { ::operator
delete(p); } };` under a `std::vector` was `a borrow consumed: 'p'`, and so was `std::free(p)` in a `do_deallocate` over `std::pmr::memory_resource`: the two are a pair now, and the block that the second is given is the first's
(`ck_own_deallocs/1`). Beside it stood a double free with no word: `static void give(std::pmr::memory_resource *r, int *p) { r->deallocate(p, 16); }` took a plain parameter for the resource's block, and two calls freed one block twice.

**Three reads of freed memory with no word, in main 1.6.212 too (found beside it).** `static char *at(struct arena *a, int n) { return a->buf + n; }` was read as a slot's value, so `char *q = at(a, 3); free(a); q[0]` was built (`ck_param_places/1`); a
borrow of a field that a file's object owns outlived `add(&g, 2)` (`ck_handed_static/5`); and a swap of two structs through references left each holding the other's address and not what it held (`ck_own_record/1`), which refused the
next copy as well. `return *this;` of a class that owns was refused since the merge of the round's afternoon.

**`auto n = std::make_unique<Lit>(a); return n;` for a `unique_ptr<Node>` (found by a program as C++ is written)** was `no viable conversion from returned value`, in main 1.6.217 too: the name was asked as an lvalue before it was moved.

**Classes as C++ is written, with `own` before what they own (found by programs).** A list of the program's over `std::string` was `owner live where a call may throw` at `out = std::move(t->v);`, since a library function's `noexcept(E)` was asked nowhere:
the check asks it now where an owner is live at the call (`cpp_nx_lazy_holds/1`). A growing array's `e[i] = std::move(d[i]);` over `own T *d` was `move of a non-owner` for an int (`cpp_pointee_unowned/2`). And beside the first stood a leak with no word: an implicit
copy of a struct that holds a string, an owner live, which leaks it where the copy throws (`ck_copy_quiet/1`).

**`L g = {5};` at file scope over `L(int)` and `L(std::initializer_list<int>)` (found by a fixture after a merge)** was made by the first, with no word, in main too, as was an element of a file's array; it is the second's now, as a local's was.

**`mk(8)->v()` over a `std::unique_ptr<Node>` that `mk` gives (found by the same program after a merge)** was `not lowered yet`: the object of a virtual call stands twice, and its cleanup flag in one of the two (`ir_same_object/4`).

**What a member of new memory holds (found by a program as C is written, a bus of callbacks).** `s->f = f; s->ud = ud; s->next = move(b->subs); b->subs = move(s);` over a parameter `struct bus *b` was `a borrow stored where it cannot be followed`, and
the probes beside it met reads of ended storage with NO WORD, in main 1.6.212 too: `own struct sub *s = ...; { char w[4]; s->ud = w; } puts(s->ud);`, the simplest of them, was built, as an array of characters was no address in the scan
of the stores; and each road of the memory lost what it held -- `t = move(s)`, `t->next = move(s)`, `a[0] = move(s)`, `b->subs = move(s)` over the caller's object and static storage, a record that holds it copied and returned, `s = mk(w)`, `link(&b, move(s))`,
`t = pass(move(s))`, `set(s, w)`, a node taken out of a list, a block copied whole -- as did `show(s)` over a dead member. The key under the memory goes with it now (`ck_mh_carry/7`), and a call is refused where the function that it calls reads the dead member
(`ck_rd_of/2`), so `sfree(move(s))` after the block stays taken. Beside it `s->ud = p` over an own p, and a borrow of it, was refused. A net of random programs of such lists (`fuzz_mem.py`, each run by clang under AddressSanitizer) found one more, a node taken out
of a list that holds a freed name; after it no program that is taken reads what has ended (1,778 programs by chance that are taken). A first form of the rule refused `test/c/run/btree.c`: an own child given to another node was a borrow of
the array that it left; memory given away is a kind of its own in the scan (`mv(X)`, m(J)).

**The own fields that a call's result holds null (found by the same programs).** `own struct ent *e = ent_new(k, v); e->next = move(l->head);` was `owner overwritten while live: 'e->next'`; the function's own walk tells the fields that are null at each of its
returns (`ck_ret_nulls/4`).

**`'$ck_arrays'` had no value in the first unit that a process checks** where the facts of the functions are made, before any function's walk: the catch around `ck_pointee_fields/3` hid it, and a struct with an own array had no facts there. It is set at the start.

**The elements of heap memory and the values read out of it (found beside it).** `v[0] = w; ... puts(v[0]);` over `const char **v = calloc(...)`, `s[1].ud`, `s->v[2]` and `*v` had no key, so a read after w's block was built with no word, and `v[0] = "a";`
after it left the element dead to a read of the whole. A constant index has a key of its own, `v->[0]`, a computed one is held by the block. `t = s->ud;` and `struct sub t = s[1];` give t what the place holds, so t ends with it; a swap of two elements and a record copied
over another carry what they held.

**A name that two blocks declare with two types (found by these fixtures).** The scan of the functions' stores declares a name once, so `char w[8]` and `char w[4]` in two blocks were no array and w's address no local's. A name one of whose types is an array's is its address or its
value now; a first form gave each such name both, and `{ const char *t = s->ud; } own struct vec *t = ...; t->v = w;` made t a borrow of w.

**The value of a stepped pointer (found by a lexer).** `const char *s = ++l->p;` was `plain pointer not consumed: 's'`, where `++l->p; s = l->p;` was taken (`ck_stepped/2`).

**A record that owns, moved whole (found by a binary heap and a merge sort as C is written).** `struct job t = move(a[i]); a[i] = move(a[j]); a[j] = move(t);` was refused in each of nine places, by five kinds of words, in main 1.6.212 too: the last store took `move(t)`
for a second move of t's fields, a parameter's element was held to be the local t itself, `*a` and `s->a` were copies, a local array lost its slots with the first such use, and an array in an object that a pointer reaches had none. Beside it stood a leak and a double free with no
word, of this area's own slots of 1.6.214: over `struct st s1 = {0}, *s = &s1;` a store of `s->v[1].name` lost the old value and a free of it was run again at the scope's end, since the lowering took the pointer for an array's (`ck_slot_at/3`); programs by chance found it
(`fuzz_rec.py`, each that is taken built by cicilang and run under valgrind: of 680, 217 are taken, and since the last fault none was wrong but by a store over an element behind a parameter, which is not followed).

**The pointer that a given field is reached through (found by the merge sort).** `own struct item *r = move(slow->next); slow->next = NULL;` was `use of a borrow after its owner was consumed: 'slow'` (`ck_hs_base_kept/4`), and `move(q->next)` over a q that is a copy of the walk's
pointer was `move of a non-owner` (`ck_tg_owner/3`).

**A node that a function links (found by an insertion sort).** `static void push(struct list *l, own struct node *n) { n->next = move(l->head); l->head = move(n); }` was `owner overwritten while live: 'n->next'`: the function's walk is asked again with the field empty, and
each call answers for it (`ck_own_init/5`).

**An owner that holds a null, tested (found by a parser of sections).** The first pass of a loop over an empty list walked `if (l) l->kv ...` with l null, `owner used before it was given anything` (`ck_refine_live/3`).

**A literal that leaves a field out (found beside an initializer): a leak with no word in every version.** `struct mat m = {0}; m.name = strdup("b"); m = (struct mat){0};` was built and lost the name, in C and in C++ (`m = mat{};`), and over fields that were freed the same line, C's own way
to reset an object, left them `use after move`. What the literal leaves out is a null stored: `owner overwritten while live` over a live field, null after it (`ck_unlisted_over/7`).

**An initializer that may fail before it gives the fields (found by a matrix as C is written).** `static int mk(struct mat *m, int n) { own double *a = calloc(n, 8); if (!a) return 0; m->a = move(a); return 1; }` was `owner overwritten while live: 'm->a'`: its walk is asked with null fields
where the one with fields of no value does not pass, and each call answers for them (`'$ck_null_inits'`).

**A class that a call returns, used where it stands (found by a JSON parser as C++ is written, which stopped with a segmentation fault and no word, in main 1.6.212 too).** `Parser(t).value().str()` walked a std::map whose last node pointed into another temporary: the call's result was loaded and stored into a second object, a
copy by its bytes. `const J &r = f();`, `see(f())`, a virtual function's result, one through a pointer, and a temporary with a destructor in an expression did the same, and `(c ? f() : g()).h()` was `not lowered yet` (`ir_call_object/4`, `ir_cond_object/4`).

**An address in the object that a function is handed (found by the probes of a call's object).** `for (const S &x : one(3))` over `const S *end() const { return this + 1; }`, `S *me() { return this; }` and `const int *val() const { return &v; }` gave new memory to their callers, `plain pointer not consumed`,
in main 1.6.212 too: the result borrows the object (`ck_param_addr_of/4`). Beside it stood a read of ended storage WITH NO WORD, in every version: `const S *e; { const S &r = one(3); e = &r; } e->v`, the temporary that a reference keeps, and `return &r;` of one (`ck_ref_temporary/1`).

**A block that realloc grows out of a row's own field (found by a text table as C is written).** `own struct cell *c = realloc(r->c, n); r->c = move(c);` with `r = &t->r[i]` was `owner used before it was given anything: 'c->t'`, since the new block of a place with no key was held
to be malloc's garbage; `free(c);` there lost the texts with no word. It holds what the old block's records did (`ck_alloc_mode_at/3`).

**Five faults of programs with C++ references and of small functions over an array of records (found by programs as C and C++ are written).** (1) `l->v[l->n++] = move(*r); *r = (struct S){0};` was `owner copied` (`ck_hs_fill/8`). (2) Behind a C++ reference an array of records had
no slots, `void set(vec &l, int i) { free(l.v[i].a); ... }` was `a borrow consumed` in every version, a function that says `s = S{};` over its `S &s` left the caller's record live, and `clear(c.v)` too. (3) A DOUBLE FREE WITH NO WORD, of this version's own slots of the elements, whose every free 1.6.212 refused: `struct S t = l->v[1];
free(t.a);`, by value to a function, by an assignment, by a return, and out of a global's array; one that is only read was refused as a leak. A first form of the rule refused `int x = v->data[i];`, since the element of an `own int *` has the pointer's own word in its type; the
net of 1,229 C files showed it in 18, and the pop, `t = v[n - 1]; n--; return t;`, in one. (4) A READ OF FREED MEMORY WITH NO WORD, of the same slots: a function of a `const struct vec *l` freed `l->v[1].a`, and its caller kept what it had read (`ck_hs_frozen/2`). (5) A buffer that
grows from null in a loop, `own struct str *v = NULL; ... t = realloc(v, n); if (!t) return v; v = move(t);`, was refused twice (`ck_ra_note/5`, `ck_unset_carried/6`).

**A fault of this round's own, which ccllib's gate would have shown.** `test/ccllib/owners.c` and `owners4.c` were `borrow after call: 'vv.data'` since the flows of 06:05: `push(vv[0], 9)` gave the block of vv a borrow of itself, which ended at `at(vv, 1)` (`ck_mh_hold/4`). The nets of
the round read the C fixtures and not ccllib's programs; they read all 315 now.

**A member tied to a field of its struct (found by a queue with a tail pointer): A READ OF FREED MEMORY WITH NO WORD, in main 1.6.212 and in every version since M3.** `struct buf { own char *d; char *e tie d; };` over a function that replaces d and leaves e: the next function that is handed the struct read
e in the freed block (valgrind: 1 error in each of three programs). The member is whole at the function's end now, as an own field is, and a struct whose member dangles is not handed on; so the caller keeps the member over a call, where it dangled after each, and a buffer with an end pointer
is written with a tie (`ck_complete_ties/2`, `ck_ties_kept/3`, `ck_ra_ties/4`).

**A new record that owns (found by the same queue in C++).** `new msg{strdup(s), 1, nullptr}` was `no owner behind: '*$new'` in every version (`cpp_new_block/6`), and `delete m;` of a member after `free(m->body)` was `owner leaked` (`cpp_own_member_place/1`).

**A swap through two local pointers to elements (found by twelve small functions over references).** `struct S t = move(*x); *x = move(*y); *y = move(t);` with `x = &l->v[1]` was `owner copied`, and in C++ `S &x = l.v[1];` a move of a non-owner (`ck_elem_ptr/2`, `ck_place_type/2`); `wrap w = {move(l), 1};` over a reference was `a borrow stored`, the check's
own reading of the elided braces (`ck_ref_items/3`).

**Two more of ordinary programs (found by a bus of subscribers and by a C++ container written by hand).** `for (rec &x : a)` over a class with `begin()` and `end()` whose records own a name was `use of a borrow after a call that may replace its owner`, since `end()` reads the array's pointer (`ck_lv_through/2`). A first form of the rule took a
double use with no word, `struct rec *r = at(a, 0); free(r->name);` in a function that is handed a, whose caller had read the name; the programs written beside it showed it (`ck_lv_hands_out/1`). And `*s = (struct sub){ 1, ctx, move(b->subs) };` was `a borrow stored` where `s->ctx = ctx;` was taken (`ck_ml_stored/2`).

**A tie on a C++ reference (found by a scene graph as C++ is written): A READ OF FREED MEMORY WITH NO WORD, in every version.** `node &at(scene &s, int i) tie s` dropped its tie in the reader's type, so `node &r = at(s, 0); free(s.v); r.k` was built (`ccl_add_tie/3`, `ck_ref_lent/3`, `ck_tie_source/3`). Beside it: `T *p` of a template
took the word `own` of its argument into T, so `pick(v, 1)` consumed v (`cpp_ptr_decay/3`).

**A miscompile of this round's own, which the fixture of the ties showed.** `node &(*pf)(scene &, int) = at; pf(s, 0).y = 4;` wrote into a temporary that nothing filled, since the rule of a call's object (above) asked the call's type, which is the referenced class: the type is the callee's function's (`ir_call_object/4`, `fnptrret1.cpp`).

**Walking pointers (found by the functions over an array of records of the same scene).** `for (rec *q = p; q != p + n; q++) c += q->k;` was another holder of the caller's records, so a calloc'ed table was `owner leaked` after a call that counts, and every borrow of it ended. A local that walks is asked as the parameter's own
name (`ck_lv_uses/4`, `ck_lv_by/4`). Two programs written beside it were built WITH NO WORD and were wrong: `rec *q = r + 1; q->name = strdup("x"); free(r);` leaked (`ck_gv_plain/1`), and `char *b = q[0].name; free(r[1].name); puts(b);` read freed memory, q[0] taken for r[0] (`ck_hs_offset/3`).

**A function that calls itself, and what its caller holds over it (found by a spreadsheet and a tree as C is written).** `const cell *x = at(s, r, c); t += value(s, i, j, depth + 1); x->k` was `use of a borrow after a call that may replace its owner`, and `size(t)` ended every borrow of the tree, since a recursion had no facts
(`ck_lv_again/4`, `ck_lv_kids/2`). The fixtures beside it showed a LEAK WITH NO WORD of every version since 1.6.17: over `static void stop(void) { exit(3); }` a call of `void go(void (*stop)(void)) { stop(); }` ended the caller's path (`ck_hidden_callees/4`).

**160 programs by chance over functions that walk (fuzz_walk).** 9 of the 125 taken ones leaked with no word, 8 of them by this step's own rule: a walker that only reads leaves a null field null, and `r[1].b = strdup("v"); f(r, 2); free(r);`, which had been refused by the field's state, was followed by nothing. What the elements hold is kept over a call now
(`ck_gv_called/5`). The ninth hands the array to a function that frees on one road only, which is not followed.

**What a function gives an element (found by 550 more programs by chance).** `set(&r[1], "x"); free(r);` lost the text with no word, in every version (`ck_lv_fills/2`, `ck_gv_changed/7`), and so did `if (!r[1].name) r[1].name = strdup("x"); free(r);` after a call that empties (`ck_gv_live/3`), while the right program
beside them, `for (...) clear(&r[i]); free(r);`, was refused (`'$ck_arr_frees'`). What is left of the 24 wrong ones frees by an index of no known number, which stands for every element.

**asprintf into a member (found by a fixture of the same step).** `if (asprintf(&r.name, "%d", k) < 0) r.name = NULL;` was `owner overwritten while live` in every version (`ck_out_handed/4`).

**The non-throwing new (found by an expression tree in C++).** Two `new (std::nothrow)` in a row were `owner live where a call may throw`, and so was any call in a `noexcept` function; a record whose members have initializers of their own, `new expr{k}`, was whole at its birth (`ck_new_nulls/3`). A fault of this round's own, which its C net did not show: the
rule of a literal's plain pointers took a new-expression's list apart, and `newown1.cpp` was refused. H's C++ fixtures are in the net now.

**A temporary string's characters, taken again.** The rule of a temporary's cleanup flag, moved before the rule of a class's temporary by another area's step, ended no borrow of a class with no own field: `const char *s = std::string(t).c_str(); std::puts(s);` was built (`templib_bad1.cpp`, which the lists on a helper showed). The flag's rule leaves such a class to the other.

