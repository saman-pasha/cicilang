# Area I, the history's paragraphs

**An instance's value that has no name (I44, I45, I104, I110, I113, I115, I25).** `a + b + c` over strings was `the operator + of
basic_string_char takes the address of its operand, which is no lvalue: name it first`, `stoi(to_string(42))` the same of its argument,
`len(c ? x : y)` the same in C, and `mk(2);` alone `a value that has a drop, given no name (nothing drops it)`. The reader puts such a
value in a temporary of its full expression, `'$itmp'(T, E)`, which the walk at the function's end makes a block's object and drops at the
statement's end, C++'s rule; a value that borrows one is refused at a declaration and a return. A member read off a call's value,
`mb().n` and `vector<int> v = mb().v;`, was refused by the same words; the first mend of it built the copy with no word and freed the
buffer twice, and a member that has a drop is moved out now. test/c/safe/drop_temporary.c and seven of test/ccllib/safe held what is taken now: each has a form that is refused still.

**Literals where no place gave a type (I5, I6, I7, I21, I105, I106).** `argc > 1 ? [1] : [2]` was `not lowered yet:
list_literal_with_no_type_given`, `[1, 2] == v` and `len([1, 2])` the same, `[[1], [2, 3]]` in C++ an attribute. TWO WERE BUILT WRONG WITH
NO WORD: `vector<string> v = ["a", "b"]` put a text's pointer into a string's fields and stopped at the drop, and `map<int, optional<int> >
m = [1: 5, 2: 6]` gave has_value 6 and 0.

**A value of another type at an argument, a return and a member (I33, I34, I46, I57, I61, I78, I122, I123).** `f("abc")` over a string
parameter was `passing 'char *' to parameter of incompatible type`, `return x;` in an optional<int> function the same of the result,
`push(v, "abc")` over a vector of strings refused by the typed name that it asked. A record's member given a text was built, and `free():
invalid pointer` at its drop.

**Braced lists, parentheses and file scope (I36, I35, I103, I31, I32).** `vector<int> v = {1, 2, 3}` filled the pointer and the counts of the
instance with 1, 2 and 3, with no word; `optional<int> s{5}` in C++ held no value. The fact made_<macro> says that a macro's fields are its
own, and a list makes the object of its values. `string name = "abc";` at file scope was LLVM's `integer constant must have integer
type`; a static local's value was `owner leaked` at the return; malloc's memory for a vector held what the heap held, 23041562771 for
len.

**The program's own words (I17, I28, I29, I75, I77, I79, I83).** `tie this->v` did not read; a result tied to a struct of two own fields was
a borrow of the first of them, so a use after free of the second was built and a right free of the first refused; C++'s `operator==` of
the program over a vector was not called, the macro's was, with no word; the program's `insert(vector<int> *, point)` took every insert.

**Numbers (I27, I81, I109, I41, I38, I40).** `b - 1L` found no `_sub_int`; `o == 5` over an optional<double> was refused; `~b[0]` of a bitset
was -2. An operand's own word goes first, the promoted type's next, and then the one function that a conversion finds.

**C++ over ccllib (I37, I107, I112, I114, I59, I60, I121, I49, I53, I63, I50).** `auto v = mk();` was `owner leaked`, `items == o.items` in a
class's body refused, `for (int x : v)` `not_checked(range_for)`, a default member initializer of an optional C++'s own conversion that
is not there. `const vector<int> &r = v; len(v)` was `use after move` in every version since 0.267: the walk of the moves wrapped a
reference's initializer. `string s = "a", t = "<" + s;` was refused in both languages: the names of one declaration were noted at its end.

**What the modules had not (I23, I54, I55, I56, I58, I62, I65, I66, I68, I71, I72, I127, I128, I10, I43, I52).** `*o` over an optional, a span of a
fixed extent and its bytes, reverse iterators of the containers with an order, visit of several variants, tuple_element and
variant_alternative, unique_ptr<T[]> and a deleter's name, extract, an insert with a hint, a comparison that takes pointers, strings and
views of wchar_t, char8_t, char16_t and char32_t. std::'s twin prints the lines of test/c/group196/I/wide.c but the capacity.

**The macro files (I18, I19, I85).** A DCG macro takes an argument unread; a `>` in parentheses closed the list; a C text's NULL was
`undeclared('NULL')`.

**The store and its lock (I4, I111).** A build with any -D read its headers at each build. The key of a kept read has the command line's
macros since 1.6.161, so the C store serves such a build now; over seven headers the first build of a set took 10 s on the loaded
box and the next ones 2.1 to 3.5 s. A file keeps eight sets of macros, 3.5 MB a set over the seven headers, and 22 sets built one after another left the store
at 36 MB. A build that waits for the lock has a word after ten seconds and goes on with no store after 120; it is seen to do both over a
lock that a live process held.

**Found stale (I8, I9, I39, I47, I48, I51, I67, I86, I87, I129)**: each reduction builds and prints std::'s twin's lines at 1.6.213, or is
refused as clang refuses it. A struct's compound literal that holds a string, beside I47, was refused as an argument and as a return's
value and is taken now.

**Function templates over an instance (I108).** `template <class T> int first(const vector<T> &v)` was `the type of its value is not
known here` at `v[0]`: the reader makes an instance's calls and operators, and a template's body has no type yet. The reader keeps such a template's
tokens and reads them once a set of types, deduced from the call's arguments or written; an explicit specialization leaves the name to
the desugaring where the template is not the reader's. A CLASS TEMPLATE AND AN ALIAS TEMPLATE were found beside
them and are done too: `template <class T> struct stack2 { vector<T> v; };` is the class `stack2__int` where `stack2<int>` is named, its
members defined out of it, its default arguments, its explicit specializations and instantiations, a class that derives from it at a
function template, two units over one header. A partial specialization and one in a namespace are refused by name.

**A class whose base holds an instance's object (found beside the class templates).** BUILT WRONG WITH NO WORD: `struct derived : base { };
derived d;` over `vector<int> v;` in the base had the stack's bytes for its vector, and the first push wrote through them, a segmentation
fault here; valgrind's three uninitialised reads in `new derived` too. The tag that the reader keeps of a class had no base's member. A
constructor of the derived class left the base's vector, `a borrowed struct's own field not whole`; an array of such classes was `no
viable conversion from 'int'`; a copy constructor's `items(clone(o.items))` was `cannot_clone`; and `bag r; r.add(x); return r;` was
`owner live where a call may throw`, though the unwinding road's destructor ran.

**Value-initialization of a class whose default constructor is defaulted beside others (found beside it).** `struct S { int k; S() = default; S(int
q) : k(q) {} }; S s{};` LEFT WHAT THE STACK HELD, with no word, in 1.6.212 -- clang++ prints 0 --, and on the trunk was `no matching
constructor for initialization of 'S'`: 1.6.196's candidates count no defaulted one. `new S{}`, `new S()` and `new (p) S{}` were refused in
1.6.212 too. And `operator new(64)` by its bare name was `type_error(atomic, operator(new))`.

**The words of a typedef's type at an instance's call (beside I34).** `typedef const char *text; text t = "ab"; s == t` found no `_eq_ptr_char`, nor did a
variant take a `(ul)3` of a typedef of unsigned long: an operand's words are the typedef's name's first and then those of the type
that it names.

**A header that ends inside a struct's or a function's braces (I22).** Area A's A22 did it: the six files of the reduction print clang++'s lines.

**Found on the trunk, by the merge.** From area F's 333ff7bc on, a function's candidates are held to their arguments' value categories, and
`static int ins(vector<int> &v)` called `ins(v)` was `no matching function for call to 'ins'`, `expects an lvalue for 1st argument`: the read
writes the moves of an object that its scope drops before the desugaring chooses the function, `ins(move(v))`. No fixture of the areas had
a ccllib object handed to a reference. cpp_read_move/2 judges the object; test/c/group196/I/refargs.cpp has a free function's, a member
function's, a static's, an overload's, a constructor's, a function object's, a closure's and an operator's such parameter.

**An aggregate's items and an exception (found beside it).** `struct H { A a; B b; }; H h{A(2), B(3)};` where B's constructor throws DESTROYED NO `a`,
with no word, in 1.6.212 too: clang++ prints `~A2` before the handler's line, and so for `= {A(4), 5}`, `new H{6, 7}` and an array's second
element. The members built are destroyed by a cleanup of the unwinding road now, and the safe part follows it, which refused `struct hq {
q1 a; q2 b; }; hq m;` over two classes that hold a vector.

**Found and left to area F.** `typedef A TA; template <> int r<TA>(const TA &)` beside the primary `template <class T> int r(const T &)`: `r(a)` calls the
primary where clang++ calls the specialization, with no word, in 1.6.212 too.

**The residues that the round's own rules had left in Not done, done after its list (1.6.214).** Every item of the list was done or judged when these were begun; each
reduction's twin over std:: by clang++ 23 was built and its output compared (the C++ fixtures by a header of a dozen shims, the C and the drops' order by hand).

*Threads.* `_Thread_local vector<int> v;` at file scope in C WAS BUILT WITH NO WORD, dropped after main for the main thread alone: every other thread leaked its buffer, and
`= [int; 7, 8]` made the main thread's alone, the others found it empty. A block's was refused by name. Each use goes through the object's own function now, which at a
thread's first one registers the drop and makes the value. The use of an array of them, `u[0]`, goes by another road of the lowering (the value of a name) and leaked until
valgrind showed it; a tentative `static _Thread_local` lost its definition, since the note of its linkage stood in the table of the symbols defined.

*Static locals in C++.* `static bag b;` over a class that holds a vector, or an own pointer that its destructor frees, was `owner live where a call may throw, and no
defer frees it: 'b.v.data' in call('__cxa_atexit')`, in 1.6.212 too. One of an inline function was refused by name: a byte of the object's linkage says that a unit dropped it.

*Arrays in a new-expression.* `new vector<int>[3]` was refused by name. Beside it, BUILT WRONG WITH NO WORD: `new (b) vector<int>[2]` held what the storage held, and the first push
reallocated it (valgrind: `Invalid free() / delete / delete[] / realloc()`, then an abort), and `new vector<int>[2][3]`, whose rows were garbage and which no delete[] dropped. `delete[] p` of an own
parameter over a class with a destructor was `owner leaked: 'p->p''`.

*Namespaces.* Found by probing the last item, the class templates in a namespace: ccllib in C++ had been probed at file scope alone. `for (int x : v)` over a parameter `const vector<int>
&` was `cannot initialize a variable of type 'vector_int *'`, a fault of the round's own range-for, which no fixture had over a const range; `n::H h; push(h.v, 3)` was `owner used
before it was given anything`; `n::C c, d(4);` over constructors `C()` and `C(int)` WAS BUILT WITH NO WORD AS `C(0)`, since the object that holds an instance was born `{0}`;
`push(n::v, 4)` pushed into a copy; `n::ints a` of a namespace's typedef was no instance; a nested class's were the same. `vector<int> &get() { return v; }` was
refused, and `push(d.get(), 10)` over one defined otherwise WAS BUILT OVER A COPY OF THE VECTOR'S BYTES, a double free at the end of main. `bag g; add(g, 1)` over a `bag &` was `a struct
with an own array held by value`. All in 1.6.212 too, but the range-for, which it refused as not_checked.

*Templates.* Function, class and alias templates over an instance in namespaces, partial specializations, and a member function that nothing uses, which refused the
program where its body did not compile over the arguments.

*Types by their paths.* `vector<n::P>` from outside n was `in the expansion of macro 'vector': expected a text, got scoped([n],'P')`, and `vector<P>` in n would have been
another instance than `vector<n::P>`: the argument is written with its whole path first, and the instance is `vector_n__P`. `a::mk(7)` beside b's `mk`, and
`nr::w` beside nq's `w`, had the last declared one's type in the reader's table of names. Two class templates of one name in two namespaces were refused by name
in this round's first form; the first two fixtures put into one file met it at once, so that each has a key of its own now.

*A fault of plain C++ behind it.* `typedef struct nd { int k; n::P val; } nd;` and any use of `val`: `no member named 'val' in 'nd'`, in 1.6.212 too, with no ccllib in the
file. The typedef's struct kept the member's type as it was written.

*A copy that no rule saw.* `vector<int> c = *&a;`, `= (&a)[0]` and `= ({ vector<int> *q = &a; *q; })` WERE BUILT IN EVERY VERSION and stopped in free, `double free detected`: found when the net
showed that test/c/safe/drop_copied.c, `vector<int> c = ({ a; });`, builds now (the walk of the moves reaches a statement expression's value since this round, and the program
is right, valgrind says). The fixture asks `*&a` now, refused as owner_copied.

*A braced list whose later item throws.* `struct row r = { mk(1), mk(2) };` in C++, where the second call throws with the first one's vector in hand, leaked the first; and once the safe part
followed the calls of a list, test/ccllib/owners2.c as C++ was refused, `owner live where a call may throw` over its rows: the round's own earlier rule, met by the last run over
test/ccllib. The items that are made by calls are objects of their own now, in their order, each with its drop, and the list moves them in (`ccl_held_items/5`, braceitems.cpp, its two halves held to
the twin and to valgrind). `t[1] = {mk(1), 2};` and `r = {...};` over a record that holds instances were refused; they are assignments of a compound literal. The list of an assignment, of a
return, of an argument and of a constructor's initializer, and a declaration's several declarators, leaked alike, and are made the same way by the desugaring (throwlists.cpp).

*What the lists' probe found beside them: temporaries.* The probe of `ref({word("a"), row(9, 5)});` under valgrind leaked in the pass that throws nothing. `rt(mk(7));` over `int rt(const two &)`,
WHERE two HOLDS A VECTOR, LEAKED THE OBJECT IN EVERY CASE, with no word: ccllib's own type at such a parameter was right since this round, a struct of the program was not, nor was a template's `const
T &` over either. So were `const two &r = mk(2);` and `vector<int> &&q = row(1, 5);`. `const auto &r = v; r[1]` was refused, though it is what a C++ programmer writes first. The desugaring's own
register of temporaries takes them now, with its cleanup flags, which the safe part reads as drops.

*Plain C++ behind it.* The temporaries of a condition, `if (f(T(1)))` and `while (g(T(i)) < k)`, were not destroyed where f throws: no ccllib in the file, and no word (condtemps.cpp, held
to clang++).

*Two double frees.* `same(u).v[1]` over `const cnt &same(const cnt &)` copied u's bytes into a temporary and dropped it, and `push(pick(u, w).v, 11)` pushed into such a copy. And a struct with
both a vector<int> and a member of a class of C++, `struct pm { P p; vector<int> v; };`, or one that a class derives from, was dropped by the read's drop and by the desugaring's implicit destructor:
every object of it was freed twice. Both came from a probe of a guard's broken copy, which needed a struct with a class's member, not from a list.

*The last run over test/ccllib* (70 programs as C++, over the merged tree) found one more fault of the round: `any(bits)` over a bitset beside an `any<>` had become a value of the type any, since
C++'s functional cast over an instance's type is read since this round, and `printf("%d")` printed its address's bits. The call by name of the operand's own function goes first (anycall.cpp).

*A last probe, three programs as a C++ programmer writes them* (a shop of items by name, polygons in a namespace, a holder template): two passed with the twin's lines, and one line of the third did not,
`for (auto &[k, v] : m)` over a map<string, int>, which was `a borrow handed to a call that may replace its owner`: the range-for read the value by the map's own `[]`. And `for (const auto &x : v)
x = 5;` was taken with no word. rangemap.cpp, rangeconst.cpp. `for (const auto &kv : m) kv.second`, refused by name until then, and `const string &s = "abc";` are read too (pairfor.cpp).

*Area E's fixture vecglobal1.c* expected the refusal of `const vector<int> gv = {1, 2, 3};` in C; the list makes the object at file scope since this round, and the store of its own initialization was then refused as a
write of a const variable. An initialization is no assignment, and the fixture runs now, `3 2` (constglobal.c).

*A rule of area E met.* c53a96e7's walk of a class's value that is thrown away (`$tmpv`) left the temporary's own fields with no value, and `mk(1);` over a class that holds a vector was `owner used before it was
given anything` on the trunk; such a class is given its value (promoted.cpp).

*What the merged lists caught.* The first form of the namespace rule took an instance that is first named in a class's body, `struct keep { optional<string> o; ... };`, for a class
nested in it, and `*o` was `indirection requires pointer operand`: ctmpl2.cpp. The rule reads the program's own text alone now.

*A program's own tool.* scratch/I/z/tw.sh rewrites a ccllib program to its twin over std:: by a header of shims and four sed rules and compares the two outputs; thirty-odd
programs went through it. It is what found the faults with no word above; a fixture's .expect was written from cicilang's output only where the twin's was the same.

**Found and left to their areas.** Area F: a nested class's bare name as a data member's type in a class derived from its owner, `class T { public: struct H { int v; }; }; struct U : T { H k; };`, is
`field has incomplete type 'H'` in 1.6.212 and on the trunk, where clang++ builds it. On the trunk, not area I's: test/c/group207/R/hdrbody.c under -Wall says `unused variable` twice where
clang says none after a body's error (from area K's 83c94b10); test/c/run/libredefok.c says `function '__bswap_16' has internal linkage but is not defined`, test/c/folds.c lost the
word of its line 42.
