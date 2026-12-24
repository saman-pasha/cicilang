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
