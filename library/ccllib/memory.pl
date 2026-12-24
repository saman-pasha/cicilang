%% ccllib's <memory.pl> (0.309; CCLLIB.md's phase 1b): std::unique_ptr, std::shared_ptr and std::weak_ptr for
%% cicilang's C, and for cicilang++ beside libc++'s.
%%
%%   #include <memory.pl>
%%   unique_ptr<point> p;                           born null
%%   unique_ptr<point> q = make_unique<point>(pt);  a copy of pt on the heap; make_unique<point>() is zero
%%   q->x = 3;  (*q).y = 4;  point *b = get(q);     the object's place, a borrow tied to q
%%   own point *r = release(q);  reset(p, r);  reset(p);  swap(p, q);  if (p == q || p < q) ...
%%
%%   shared_ptr<point> s;                           born empty
%%   shared_ptr<point> t = make_shared<point>(pt);  a copy of pt on the heap; make_shared<point>() is zero
%%   shared_ptr<point> u = clone(t);                a second owner: use_count(t) is 2
%%   t->x = 3;  (*t).y = 4;  point *b = get(t);     the object's place, a borrow tied to t
%%   reset(t);  reset(t, pt);  swap(t, u);  if (t == u || t < u) ...
%%
%% type_unique_ptr/3 gives the instance's type, `unique_ptr_point', a struct of one own pointer, and its drop, which
%% frees the object: the compiler drops the object of the instance at its scope's end, as C++ runs the destructor, and
%% `w = p' and `f(p)' move it, as every object of an instance's type is moved, where C++ writes std::move. fn_unique_ptr/3
%% gives ONE function of the instance at its first use. The fact pointer_unique_ptr makes `*p' and `p->m' the
%% instance's deref and arrow (the reader's pointer's type macro, 0.309), and the fact maker_unique_ptr_make_unique
%% makes `make_unique<point>(x)' the instance's make_unique (the reader's maker by name). What differs from C++:
%%   the object holds no pointer, or is an instance's object that owns (CCLLIB.md's decision 2, 1.6.143; an own pointer
%%     is no such object), no array of a count and no void;
%%   unique_ptr<int[]> p = make_unique<int[]>(n) owns an array and holds its count: p[i] is a place, held to the count, len(p) the count,
%%     and there is no *p, as C++'s has none (1.6.214);
%%   unique_ptr<FILE, fclose> names the function that releases the object, where C++ names a type: a function of one parameter that owns,
%%     and get_deleter(p) gives it (1.6.214);
%%   make_unique<T>(x) takes a value of T and make_unique<T>() makes T's zero, where C++ passes its arguments to a
%%     constructor; a unique_ptr is made of an own pointer, `unique_ptr<point> p = r;', which moves r into it;
%%   *p and p->m over an empty unique_ptr stop the program (abort), where C++ is undefined; get(p) gives the null
%%     pointer;
%%   `if (p)', `!p', `p == NULL' and `p == nullptr' are its truth value and its relations with a null pointer (1.6.130);
%%     `p == 0' too since 1.6.132;
%%   a unique_ptr is not copied: clone(p) is refused by name, as C++ deletes the copy;
%%   the relations compare the pointers, as C++'s do; hash(p) is its pointer's hash, and `out << p' writes its pointer
%%     (1.6.130).
%%
%% type_shared_ptr/3 gives `shared_ptr_point', a struct of ONE OWN POINTER that names a block's slot, and its drop: the
%% block is one of a pool of 4096 that the instance keeps (an own array), and a block holds the object's value and the
%% two counts, strong and weak. THE POOL IS THE PROGRAM'S (1.6.5): the pool and its lock are objects of the instance
%% with no storage word, which the compiler makes linkonce, so each unit that makes the instance names the one pool, and
%% a handle made in one unit is cloned, read and dropped in another. A LOCK OVER THE POOL lets threads share it: each
%% function that changes a count or a slot takes it, and so does each query of a count, as std::shared_ptr's control
%% block is shared. The last drop of a strong count frees the block's slot (sets it null), and the pool reuses it: a
%% program's blocks are bounded at once by the pool's size, never in all, and a creation past 4096 live blocks of one
%% instance stops the program (abort). fn_shared_ptr/3 gives ONE function at its first use, as fn_unique_ptr/3 does. The
%% fact pointer_shared_ptr makes `*p' and `p->m' its deref and arrow; maker_shared_ptr_make_shared and
%% maker_shared_ptr_make_shared_for_overwrite make `make_shared<point>(x)' and `make_shared<point>()' its makers. What
%% differs from C++:
%%   clone(t) is the copy, `shared_ptr<point> u = clone(t);' -- a second owner, which use_count(t) shows; `w = t' and
%%     `f(t)' MOVE t, as every object of an instance's type is moved, where C++ copies unless std::move says otherwise;
%%   make_shared<T>(x) takes a value of T and make_shared<T>() makes T's zero, where C++ passes its arguments to a
%%     constructor; make_shared_for_overwrite<T>() is a block whose bytes are not set, as C++20's;
%%   the object holds no pointer, or is an instance's object that owns (CCLLIB.md's decision 2, 1.6.143), no array and
%%     no void, and there is no deleter and no aliasing constructor;
%%   *p and p->m over an empty shared_ptr stop the program (abort), where C++ is undefined; get(p) gives the null
%%     pointer; `if (p)', `!p', `p == NULL' and `p == nullptr' as a unique_ptr's (1.6.130);
%%   weak_ptr<T> is there (1.1.5): `weak_ptr<int> w = p;', lock, expired, use_count, reset, swap and clone, below;
%%   the relations compare the objects' addresses, as C++'s do; use_count(p) and unique(p) read the strong count, and
%%     a block whose last strong owner is gone but whose weak count is not stays until the weak count ends;
%%   the lock is a spin lock of one int; `*p', `p->m' and get(p) take none, since a strong handle keeps its block, and
%%     the object is the program's to guard, as C++'s is.
:- ensure_loaded(library(ccllib/ccllib)).
%% AN ARRAY'S (1.6.214; [unique.ptr.runtime]): `unique_ptr<int[]> p = make_unique<int[]>(4);', whose object keeps the count that
%% its drop and `p[i]' ask -- C++'s keeps none, and an index past the end is undefined there --; it has no `*p' and no `p->m',
%% and is made by make_unique alone, since a bare pointer says no count
type_unique_ptr([arr(none, T)], base([], [typedef(N)]), Items) :- !,
    ccllib_unique_arr_name(T, N), ccllib_object_element('a unique_ptr''s element', T, N),
    ccllib_edrop_stmt(T, 'u->p[i]', D),
    (   D == '' -> Text = 'typedef struct @N { own @T *p; size_t n; } @N; void @{N}_drop(@N *u) { free(u->p); }'
    ;   atomic_list_concat(['typedef struct @N { own @T *p; size_t n; } @N; void @{N}_drop(@N *u) { for (size_t i = u->n; i-- > 0; ) ', D, ' free(u->p); }'], Text) ),
    ccl_c_items(Text, ['N' = name(N), 'T' = type(T)], Items).
%% A DELETER (1.6.214; [unique.ptr.single.general]): the name of a function after the object's type, `unique_ptr<FILE, fclose>',
%% as a set's comparison is named: the drop and reset call it over a pointer that is not null, the pointer an owner whose
%% release it is (the `own(fn)' of 1.6.138), so an own pointer declared with it moves in. The object is what the deleter
%% takes, a FILE as well, and get_deleter gives the function
type_unique_ptr([T, id(F)], base([], [typedef(N)]), Items) :- atom(F), !,
    ccllib_unique_del_name(T, F, N), ( catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> ccl_macro_error('a unique_ptr''s object is no array where it has a deleter') ; true ),
    ( catch(ccl_declared(F, _), _, fail) -> true ; atomic_list_concat(['a unique_ptr''s deleter is a function declared before it, and none is named ', F], M), ccl_macro_error(M) ),
    ccl_c_items("typedef struct @N { own(@F) @T *p; } @N; void @{N}_drop(@N *u) { if (u->p) @F(u->p); }", ['N' = name(N), 'T' = type(T), 'F' = name(F)], Items).
type_unique_ptr([T], base([], [typedef(N)]), Items) :- !,
    ccl_instance_name(unique_ptr, [T], N), ccllib_object_element('a unique_ptr''s object', T, N),
    ( catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> ccl_macro_error('a unique_ptr''s object is no array of a count: unique_ptr<T[]> is an array''s') ; true ),
    ( catch(ccl_resolve_type(T, base(_, [void])), _, fail) -> ccl_macro_error('a unique_ptr''s object is no void') ; true ),
    ccllib_edrop_stmt(T, '*u->p', D),
    (   D == '' -> Text = 'typedef struct @N { own @T *p; } @N; void @{N}_drop(@N *u) { free(u->p); }'
    ;   atomic_list_concat(['typedef struct @N { own @T *p; } @N; void @{N}_drop(@N *u) { if (u->p) ', D, ' free(u->p); }'], Text) ),
    ccl_c_items(Text, ['N' = name(N), 'T' = type(T)], Items).
type_unique_ptr(_, _, _) :- ccl_macro_error('a unique_ptr takes its object''s type, and after it maybe the name of the function that releases it').
ccllib_unique_arr_name(T, N) :- ccl_instance_name(unique_ptr, [T], N0), atom_concat(N0, '_arr', N).
ccllib_unique_del_name(T, F, N) :- ccl_instance_name(unique_ptr, [T], N0), atomic_list_concat([N0, '_', F], N).
fn_unique_ptr(Name, [arr(none, T)], Items) :- !, ccllib_unique_arr_text(Name, T, Text), ccllib_unique_arr_name(T, N), ccl_c_items(Text, ['N' = name(N), 'T' = type(T)], Items).
fn_unique_ptr(Name, [T, id(F)], Items) :- !, ccllib_unique_del_text(Name, T, Text), ccllib_unique_del_name(T, F, N), ccl_c_items(Text, ['N' = name(N), 'T' = type(T), 'F' = name(F)], Items).
fn_unique_ptr(Name, [T], Items) :-
    (   ccllib_owning(T, _), ccllib_unique_ptr_own_text(Name, T, Text) -> true
    ;   ccllib_unique_ptr_text(Name, T, Text) ),
    ccl_instance_name(unique_ptr, [T], N),
    ccl_c_items(Text, ['N' = name(N), 'T' = type(T)], Items).
%% an array's texts, and a deleter's: the others' but for what each has of its own
ccllib_unique_arr_text(index, _, "@T *@{N}_index(const @N *u, size_t i) tie u { if (i >= u->n) abort(); return &u->p[i]; }") :- !.
ccllib_unique_arr_text(len, _, "size_t @{N}_len(const @N *u) { return u->n; }") :- !.
ccllib_unique_arr_text(make_unique, _, "@N @{N}_make_unique(size_t n) { @N u; u.p = calloc(n ? n : 1, sizeof *u.p); if (!u.p) abort(); u.n = n; return u; }") :- !.
ccllib_unique_arr_text(make_unique_for_overwrite, T, Text) :- !, ( ccllib_owning(T, _) -> A = 'calloc(n ? n : 1, sizeof *u.p)' ; A = 'malloc((n ? n : 1) * sizeof *u.p)' ),
    atomic_list_concat(['@N @{N}_make_unique_for_overwrite(size_t n) { @N u; u.p = ', A, '; if (!u.p) abort(); u.n = n; return u; }'], Text).
ccllib_unique_arr_text(reset, _, "void @{N}_reset(@N *u) { @{N}_drop(u); u->p = 0; u->n = 0; }") :- !.
ccllib_unique_arr_text(swap, _, "void @{N}_swap(@N *a, @N *b) { own @T *t = a->p; size_t n = a->n; a->p = b->p; a->n = b->n; b->p = t; b->n = n; }") :- !.
ccllib_unique_arr_text(release, T, _) :- ccllib_owning(T, _), !, ccl_macro_error('a unique_ptr whose object owns gives no release: a free of its pointer would drop nothing that the object owns').
ccllib_unique_arr_text(release, _, "own @T *@{N}_release(@N *u) { own @T *p = u->p; u->p = 0; u->n = 0; return p; }") :- !.
ccllib_unique_arr_text(Name, T, Text) :- memberchk(Name, [get, eq, lt, le, ge, bool, eq_ptr_void, eq_nullptr_t, lt_nullptr_t, gt_nullptr_t, lt_ptr_void, gt_ptr_void, hash, get_deleter]), ccllib_unique_ptr_text(Name, T, Text).
ccllib_unique_del_text(get_deleter, _, "__typeof__(&@F) @{N}_get_deleter(const @N *u) { (void)u; return @F; }") :- !.
ccllib_unique_del_text(Name, T, _) :- memberchk(Name, [make_unique, make_unique0, make_unique_for_overwrite]), !, ( T = _ -> true ; true ), ccl_macro_error('make_unique makes a unique_ptr with no deleter: one with a deleter takes an own pointer').
ccllib_unique_del_text(reset, _, "void @{N}_reset(@N *u) { if (u->p) @F(u->p); u->p = 0; }") :- !.
ccllib_unique_del_text(reset2, _, "void @{N}_reset2(@N *u, own(@F) @T *x) { if (u->p) @F(u->p); u->p = x; }") :- !.
ccllib_unique_del_text(Name, T, Text) :- ccllib_unique_ptr_text(Name, T, Text0), ccllib_text_put(Text0, 'own @T *', 'own(@F) @T *', Text).
%% the text T0 with each A in it B
ccllib_text_put(T0, A, B, T) :- ( atom(T0) -> T0A = T0 ; atom_codes(T0A, T0) ), atomic_list_concat(Ps, A, T0A), atomic_list_concat(Ps, B, T).
%% a function's C text by its name. A name that the table has not is no function and fails with no error: a call by
%% name asks `<name><count>' first (`get1' for `get(p)'), and the reader refuses a name that no form fits by that name
ccllib_unique_ptr_text(get, _, "@T *@{N}_get(const @N *u) tie u { return u->p; }") :- !.
ccllib_unique_ptr_text(deref, _, "@T *@{N}_deref(const @N *u) tie u { if (!u->p) abort(); return u->p; }") :- !.
ccllib_unique_ptr_text(arrow, _, "@T *@{N}_arrow(const @N *u) tie u { if (!u->p) abort(); return u->p; }") :- !.
ccllib_unique_ptr_text(release, _, "own @T *@{N}_release(@N *u) { own @T *p = u->p; u->p = 0; return p; }") :- !.
ccllib_unique_ptr_text(reset, _, "void @{N}_reset(@N *u) { free(u->p); u->p = 0; }") :- !.
ccllib_unique_ptr_text(reset2, _, "void @{N}_reset2(@N *u, own @T *x) { free(u->p); u->p = x; }") :- !.
ccllib_unique_ptr_text(swap, _, "void @{N}_swap(@N *a, @N *b) { own @T *t = a->p; a->p = b->p; b->p = t; }") :- !.
ccllib_unique_ptr_text(make_unique, _,
    "@N @{N}_make_unique(@T x) { @N u; u.p = malloc(sizeof *u.p); if (!u.p) abort(); *u.p = x; return u; }") :- !.
ccllib_unique_ptr_text(make_unique0, _,
    "@N @{N}_make_unique0(void) { @N u; u.p = calloc(1, sizeof *u.p); if (!u.p) abort(); return u; }") :- !.
ccllib_unique_ptr_text(make_unique_for_overwrite, _,
    "@N @{N}_make_unique_for_overwrite(void) { @N u; u.p = malloc(sizeof *u.p); if (!u.p) abort(); return u; }") :- !.
ccllib_unique_ptr_text(get_deleter, _, "__typeof__(&free) @{N}_get_deleter(const @N *u) { (void)u; return free; }") :- !.   % (1.6.214)
%% the relations compare the pointers; the reader writes `!=' and `>' of `==' and `<'
ccllib_unique_ptr_text(eq, _, "int @{N}_eq(const @N *a, const @N *b) { return a->p == b->p; }") :- !.
ccllib_unique_ptr_text(lt, _, "int @{N}_lt(const @N *a, const @N *b) { return a->p < b->p; }") :- !.
ccllib_unique_ptr_text(le, _, "int @{N}_le(const @N *a, const @N *b) { return a->p <= b->p; }") :- !.
ccllib_unique_ptr_text(ge, _, "int @{N}_ge(const @N *a, const @N *b) { return a->p >= b->p; }") :- !.
%% the truth value, `if (p)' and `!p' (1.6.130; the reader's `_bool'); the relations with a null pointer, `p == NULL'
%% by the word of C's `(void *)0' and `p == nullptr' by the word of C23's and C++'s null pointer; and the hash, the
%% pointer's own, so that hash(p) == hash(get(p)), as C++'s is
ccllib_unique_ptr_text(bool, _, "int @{N}_bool(const @N *u) { return u->p != 0; }") :- !.
ccllib_unique_ptr_text(eq_ptr_void, _, "int @{N}_eq_ptr_void(const @N *a, const void *z) { return (const void *)a->p == z; }") :- !.
ccllib_unique_ptr_text(eq_nullptr_t, _, "int @{N}_eq_nullptr_t(const @N *a, __typeof__(nullptr) z) { (void)z; return !a->p; }") :- !.
%% ... and its order beside a null pointer (1.6.132; [unique.ptr.special]/11 to /14): nothing is less than the null pointer,
%% and what holds an object is greater; `<=' and `>=' are their negations (the reader's rule of 0.266)
ccllib_unique_ptr_text(lt_nullptr_t, _, "int @{N}_lt_nullptr_t(const @N *a, __typeof__(nullptr) z) { (void)a; (void)z; return 0; }") :- !.
ccllib_unique_ptr_text(gt_nullptr_t, _, "int @{N}_gt_nullptr_t(const @N *a, __typeof__(nullptr) z) { (void)z; return a->p != 0; }") :- !.
ccllib_unique_ptr_text(lt_ptr_void, _, "int @{N}_lt_ptr_void(const @N *a, const void *z) { return (unsigned long)a->p < (unsigned long)z; }") :- !.
ccllib_unique_ptr_text(gt_ptr_void, _, "int @{N}_gt_ptr_void(const @N *a, const void *z) { return (unsigned long)a->p > (unsigned long)z; }") :- !.
ccllib_unique_ptr_text(hash, _, "unsigned long long @{N}_hash(const @N *u) { return ((unsigned long long)u->p ^ 2166136261ULL) * 16777619ULL; }") :- !.
%% `unique_ptr<point> p = r;' over an own pointer r: the birth by the word of r's type, ptr_own_point, moves r in
ccllib_unique_ptr_text(Name, T, Text) :- atom(Name), atom_concat(of_ptr_own_, W, Name), catch(ccl_type_word(T, W), _, fail), !,
    atomic_list_concat(['@N @{N}_', Name, '(own @T *x) { @N u; u.p = x; return u; }'], Text).
%% the instance's `*p' and `p->m' are its deref and arrow, and make_unique and make_unique_for_overwrite its makers
%% A UNIQUE_PTR WHOSE OBJECT OWNS (1.6.143; CCLLIB.md's decision 2): an instance's object is taken, an own pointer and a
%% struct of the program that holds instances refused (ccllib_object_element/3), and the instance is trusted; its drop
%% and reset drop the object before the free, `for_overwrite' gives a zero object, which a drop takes, and release is no
%% function of it -- the program's free of the pointer would drop nothing of what the object owns
ccllib_unique_ptr_own_text(release, _, _) :- !,
    ccl_macro_error('a unique_ptr whose object owns gives no release: a free of its pointer would drop nothing that the object owns').
ccllib_unique_ptr_own_text(reset, T, Text) :- !, ccllib_edrop_stmt(T, '*u->p', D),
    atomic_list_concat(['void @{N}_reset(@N *u) { if (u->p) ', D, ' free(u->p); u->p = 0; }'], Text).
ccllib_unique_ptr_own_text(reset2, T, Text) :- !, ccllib_edrop_stmt(T, '*u->p', D),
    atomic_list_concat(['void @{N}_reset2(@N *u, own @T *x) { if (u->p) ', D, ' free(u->p); u->p = x; }'], Text).
ccllib_unique_ptr_own_text(make_unique_for_overwrite, _,
    "@N @{N}_make_unique_for_overwrite(void) { @N u; u.p = calloc(1, sizeof *u.p); if (!u.p) abort(); return u; }") :- !.
pointer_unique_ptr.
maker_unique_ptr_make_unique.
maker_unique_ptr_make_unique_for_overwrite.
%% ---- shared_ptr (1.1.3; one pool a program and a lock, 1.6.5) ----------------------------------------------------
%% the instance's names: the type, its block and its pool
ccllib_shared_ptr_names(T, N, B, P) :-
    ccl_instance_name(shared_ptr, [T], N), atomic_list_concat([N, '_block'], B), atomic_list_concat([N, '_pool'], P).
%% THE POOL AND ITS LOCK ARE THE PROGRAM'S (1.6.5): `own @B *@P[4096];' and `int @{P}_lock;' have no storage word, so
%% the compiler makes them linkonce_odr, one in the program, as it makes the instance's functions (ccl_inst_linkonce/2);
%% through 1.6.4 the pool was `static', each unit's own, and the link kept one unit's copy of a function that the other
%% unit called over its own pool (the review's r15: abort). The lock is a spin lock of one int. The pool's own functions
%% stand in the type's text, each taking the lock: put a new block into a free slot, count a block's strong owners, and
%% bring the count down -- its last strong owner ends the object, and the last owner of either kind frees the slot. A
%% handle's functions call them; *p, p->m and get(p) take no lock, since a strong handle keeps its block live.
type_shared_ptr([T], base([], [typedef(N)]), Items) :- !,
    ccllib_shared_ptr_names(T, N, B, P), ccllib_object_element('a shared_ptr''s object', T, N),
    ( catch(ccl_resolve_type(T, arr(_, _)), _, fail) -> ccl_macro_error('a shared_ptr''s object is no array: shared_ptr<T[]> waits') ; true ),
    ( catch(ccl_resolve_type(T, base(_, [void])), _, fail) -> ccl_macro_error('a shared_ptr''s object is no void') ; true ),
    ccllib_shared_ptr_release(drop, '@N', '@{N}', '@{P}_down', Drop), ccllib_shared_ptr_down(T, Down),
    atomic_list_concat(['typedef struct @B { size_t strong, weak; int live; @T v; } @B;
typedef struct @N { own size_t *slot; } @N;
own @B *@P[4096];
int @{P}_lock;
void @{P}_enter(void) { while (__atomic_exchange_n(&@{P}_lock, 1, 2)) { } }
void @{P}_leave(void) { __atomic_store_n(&@{P}_lock, 0, 3); }
size_t @{P}_put(own @B *b) {
    size_t i;
    b->strong = 1; b->weak = 0; b->live = 1;
    @{P}_enter();
    for (i = 0; i < 4096; i++) if (!@P[i]) break;
    if (i == 4096) abort();
    @P[i] = b;
    @{P}_leave();
    return i + 1;
}
size_t @{P}_count(size_t i) { @{P}_enter(); @B *b = @P[i - 1]; size_t n = b ? b->strong : 0; @{P}_leave(); return n; }
', Down, '
@N @{P}_hold(own @B *b) { @N u; own size_t *s = malloc(sizeof *s); if (!s) abort(); *s = @{P}_put(b); u.slot = s; return u; }
', Drop], Text),
    ccl_c_items(Text, ['N' = name(N), 'T' = type(T), 'B' = name(B), 'P' = name(P)], Items).
type_shared_ptr(_, _, _) :- ccl_macro_error('a shared_ptr takes one type, its object''s: a deleter waits').
%% THE LAST STRONG HANDLE ENDS THE OBJECT (1.6.143): a plain object is left in its block; an object that owns is taken out
%% of the block under the lock, into a local that the autodrop drops after the lock is left -- a drop that reaches the
%% same pool, `shared_ptr<node>' in a node, takes the lock again. The block's bytes of the object are read no more: a
%% dead block is freed alone, and a lock of it fails
ccllib_shared_ptr_down(T, 'void @{P}_down(size_t i) { @{P}_enter(); @B *b = @P[i - 1]; if (b && b->strong && --b->strong == 0) { b->live = 0; if (!b->weak) @P[i - 1] = 0; } @{P}_leave(); }') :-
    \+ ccllib_owning(T, _), !.
ccllib_shared_ptr_down(_, 'void @{P}_down(size_t i) { @T v; @{P}_enter(); @B *b = @P[i - 1]; if (b && b->strong && --b->strong == 0) { b->live = 0; v = b->v; if (!b->weak) @P[i - 1] = 0; } @{P}_leave(); }').
fn_shared_ptr(Name, [T], Items) :-
    (   Name == make_shared_for_overwrite, ccllib_owning(T, _)   % a zero object, which a drop takes (1.6.143)
    ->  Text = "@N @{N}_make_shared_for_overwrite(void) { own @B *b = calloc(1, sizeof *b); if (!b) abort(); return @{P}_hold(b); }"
    ;   ccllib_shared_ptr_text(Name, Text) ),
    ccllib_shared_ptr_names(T, N, B, P),
    ccl_c_items(Text, ['N' = name(N), 'T' = type(T), 'B' = name(B), 'P' = name(P)], Items).
%% a handle's drop and its reset, of either kind, one text by two names: the handle's own slot number is freed and
%% nulled, and the pool's function brings its count down. reset is no call of the drop, since the safe part follows no
%% field that a call nulls (`a borrowed struct's own field not whole at the return')
ccllib_shared_ptr_release(Fn, Ty, Nm, Down, Text) :-
    atomic_list_concat(['void ', Nm, '_', Fn, '(', Ty, ' *u) { if (!u->slot) return; size_t i = *u->slot; free(u->slot); u->slot = 0; ', Down, '(i); }'], Text).
%% a function's C text by its name. A block is a slot of the pool, born with the object's value; a handle owns the
%% number of its slot (one own size_t), so a move leaves the handle empty, as every own field of a moved object is null
ccllib_shared_ptr_text(make_shared, "@N @{N}_make_shared(@T x) { own @B *b = calloc(1, sizeof *b); if (!b) abort(); b->v = x; return @{P}_hold(b); }") :- !.
ccllib_shared_ptr_text(make_shared0, "@N @{N}_make_shared0(void) { own @B *b = calloc(1, sizeof *b); if (!b) abort(); return @{P}_hold(b); }") :- !.
ccllib_shared_ptr_text(make_shared_for_overwrite, "@N @{N}_make_shared_for_overwrite(void) { own @B *b = malloc(sizeof *b); if (!b) abort(); return @{P}_hold(b); }") :- !.
ccllib_shared_ptr_text(clone, "@N @{N}_clone(const @N *u) { @N v; v.slot = 0; if (!u->slot) return v; own size_t *s = malloc(sizeof *s); if (!s) abort(); *s = *u->slot; @{P}_enter(); ++@P[*s - 1]->strong; @{P}_leave(); v.slot = s; return v; }") :- !.
ccllib_shared_ptr_text(get, "@T *@{N}_get(const @N *u) tie @P { if (!u->slot) return 0; @B *b = @P[*u->slot - 1]; if (!b || !b->live) return 0; return &b->v; }") :- !.
ccllib_shared_ptr_text(deref, "@T *@{N}_deref(const @N *u) tie @P { @T *p = @{N}_get(u); if (!p) abort(); return p; }") :- !.
ccllib_shared_ptr_text(arrow, "@T *@{N}_arrow(const @N *u) tie @P { @T *p = @{N}_get(u); if (!p) abort(); return p; }") :- !.
ccllib_shared_ptr_text(use_count, "size_t @{N}_use_count(const @N *u) { if (!u->slot) return 0; return @{P}_count(*u->slot); }") :- !.
ccllib_shared_ptr_text(unique, "int @{N}_unique(const @N *u) { return @{N}_use_count(u) == 1; }") :- !.
ccllib_shared_ptr_text(reset, Text) :- !, ccllib_shared_ptr_release(reset, '@N', '@{N}', '@{P}_down', Text).
ccllib_shared_ptr_text(reset2, "void @{N}_reset2(@N *u, @T x) { @{N}_drop(u); own @B *b = calloc(1, sizeof *b); if (!b) abort(); b->v = x; own size_t *s = malloc(sizeof *s); if (!s) abort(); *s = @{P}_put(b); u->slot = s; }") :- !.
ccllib_shared_ptr_text(swap, "void @{N}_swap(@N *a, @N *b) { own size_t *t = a->slot; a->slot = b->slot; b->slot = t; }") :- !.
ccllib_shared_ptr_text(eq, "int @{N}_eq(const @N *a, const @N *b) { return @{N}_get(a) == @{N}_get(b); }") :- !.
ccllib_shared_ptr_text(lt, "int @{N}_lt(const @N *a, const @N *b) { return @{N}_get(a) < @{N}_get(b); }") :- !.
ccllib_shared_ptr_text(le, "int @{N}_le(const @N *a, const @N *b) { return @{N}_get(a) <= @{N}_get(b); }") :- !.
ccllib_shared_ptr_text(ge, "int @{N}_ge(const @N *a, const @N *b) { return @{N}_get(a) >= @{N}_get(b); }") :- !.
%% the truth value, the relations with a null pointer and the hash, as a unique_ptr's (1.6.130)
ccllib_shared_ptr_text(bool, "int @{N}_bool(const @N *u) { return @{N}_get(u) != 0; }") :- !.
ccllib_shared_ptr_text(eq_ptr_void, "int @{N}_eq_ptr_void(const @N *a, const void *z) { return (const void *)@{N}_get(a) == z; }") :- !.
ccllib_shared_ptr_text(eq_nullptr_t, "int @{N}_eq_nullptr_t(const @N *a, __typeof__(nullptr) z) { (void)z; return !@{N}_get(a); }") :- !.
ccllib_shared_ptr_text(lt_nullptr_t, "int @{N}_lt_nullptr_t(const @N *a, __typeof__(nullptr) z) { (void)a; (void)z; return 0; }") :- !.   % its order beside a null pointer (1.6.132), as a unique_ptr's
ccllib_shared_ptr_text(gt_nullptr_t, "int @{N}_gt_nullptr_t(const @N *a, __typeof__(nullptr) z) { (void)z; return @{N}_get(a) != 0; }") :- !.
ccllib_shared_ptr_text(lt_ptr_void, "int @{N}_lt_ptr_void(const @N *a, const void *z) { return (unsigned long)@{N}_get(a) < (unsigned long)z; }") :- !.
ccllib_shared_ptr_text(gt_ptr_void, "int @{N}_gt_ptr_void(const @N *a, const void *z) { return (unsigned long)@{N}_get(a) > (unsigned long)z; }") :- !.
ccllib_shared_ptr_text(hash, "unsigned long long @{N}_hash(const @N *u) { return ((unsigned long long)@{N}_get(u) ^ 2166136261ULL) * 16777619ULL; }") :- !.
%% the instance's `*p' and `p->m' are its deref and arrow, and make_shared and make_shared_for_overwrite its makers
pointer_shared_ptr.
maker_shared_ptr_make_shared.
maker_shared_ptr_make_shared_for_overwrite.
%% ---- weak_ptr (1.1.5; the pool's lock, 1.6.5) -------------------------------------------------------------------
%% the instance's names: the weak type, the shared type it observes, its block and its pool. The shared instance is
%% made with the weak one, so that both name the same block's layout and the same pool. The weak count's own functions,
%% each under the pool's lock, stand in the type's text: bring it up where the block is there, and down, the last owner
%% of either kind freeing the slot
ccllib_weak_ptr_names(T, W, S, B, P) :-
    ccl_instance_name(weak_ptr, [T], W), ccl_instance_name(shared_ptr, [T], S),
    atomic_list_concat([S, '_block'], B), atomic_list_concat([S, '_pool'], P).
type_weak_ptr([T], base([], [typedef(W)]), Items) :- !,
    ccllib_weak_ptr_names(T, W, S, B, P), ccl_instance_name(shared_ptr, [T], SN), ccllib_object_element('a weak_ptr''s object', T, SN),
    ccl_tmacro_instance(shared_ptr, type_shared_ptr, [T], 0, _),
    ccllib_shared_ptr_release(drop, '@W', '@{W}', '@{P}_weak_down', Drop),
    atomic_list_concat(['typedef struct @W { own size_t *slot; } @W;
int @{P}_weak_up(size_t i) { @{P}_enter(); @B *b = @P[i - 1]; int ok = b != 0; if (ok) b->weak++; @{P}_leave(); return ok; }
void @{P}_weak_down(size_t i) { @{P}_enter(); @B *b = @P[i - 1]; if (b) { if (b->weak) b->weak--; if (!b->strong && !b->weak) @P[i - 1] = 0; } @{P}_leave(); }
', Drop], Text),
    ccl_c_items(Text, ['W' = name(W), 'S' = name(S), 'B' = name(B), 'P' = name(P)], Items).
type_weak_ptr(_, _, _) :- ccl_macro_error('a weak_ptr takes one type, its object''s').
fn_weak_ptr(Name, [T], Items) :-
    ccllib_weak_ptr_names(T, W, S, B, P), ccllib_weak_ptr_text(Name, W, S, Text),
    ccl_c_items(Text, ['W' = name(W), 'S' = name(S), 'B' = name(B), 'P' = name(P)], Items).
%% a function's C text by its name. A weak handle is taken from a handle of either kind by one text: `of_shared_ptr_T',
%% the birth from a shared handle, which takes it by its address through the reader's `_of' form, so the caller's handle
%% is not moved, and clone, the copy of a weak one
ccllib_weak_ptr_text(Name, _, S, Text) :- atomic_list_concat([of_, S], Name), !, ccllib_weak_ptr_take(Name, '@S', Text).
ccllib_weak_ptr_text(clone, _, _, Text) :- !, ccllib_weak_ptr_take(clone, '@W', Text).
ccllib_weak_ptr_text(lock, _, _, "@S @{W}_lock(const @W *u) { @S s; s.slot = 0; if (!u->slot) return s; own size_t *t = malloc(sizeof *t); if (!t) abort(); *t = *u->slot; @{P}_enter(); @B *b = @P[*t - 1]; int ok = b && b->live && b->strong; if (ok) b->strong++; @{P}_leave(); if (!ok) { free(t); return s; } s.slot = t; return s; }") :- !.
ccllib_weak_ptr_text(expired, _, _, "int @{W}_expired(const @W *u) { return !u->slot || @{P}_count(*u->slot) == 0; }") :- !.
ccllib_weak_ptr_text(use_count, _, _, "size_t @{W}_use_count(const @W *u) { if (!u->slot) return 0; return @{P}_count(*u->slot); }") :- !.
ccllib_weak_ptr_text(reset, _, _, Text) :- !, ccllib_shared_ptr_release(reset, '@W', '@{W}', '@{P}_weak_down', Text).
ccllib_weak_ptr_text(swap, _, _, "void @{W}_swap(@W *a, @W *b) { own size_t *t = a->slot; a->slot = b->slot; b->slot = t; }") :- !.
ccllib_weak_ptr_take(Fn, Of, Text) :-
    atomic_list_concat(['@W @{W}_', Fn, '(const ', Of, ' *s) { @W v; v.slot = 0; if (!s->slot) return v; own size_t *t = malloc(sizeof *t); if (!t) abort(); *t = *s->slot; if (!@{P}_weak_up(*t)) { free(t); return v; } v.slot = t; return v; }'], Text).
%% a braced list over an instance makes the object of its values (1.6.214; library(ccl_syntax)'s ccl_braced/3): the fields are
%% the macro's own
made_unique_ptr.
made_shared_ptr.
made_weak_ptr.
