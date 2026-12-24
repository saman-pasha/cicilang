# ccllib -- a standard library for cicilang's C, made by cocolog macros

ccllib gives a C developer what libc++ gives a C++ developer: containers, strings, views, algorithms, iostreams, the
vocabulary types, and the additions of C++23 and C++26. It is written as cocolog macro files (`#include <vector.pl>`)
that cicilang's C reader runs while it reads a program. A type such as `vector<int>` becomes one plain C struct and
its functions, made only for the types that the program uses. C++ keeps libc++, and cicilang++ takes ccllib too: one
ccllib program is built by cicilang as C and by cicilang++ as C++, and both are measured against its twin over libc++
22, built by clang++ (the owner's decision of 2026-11-08; Tests and measures, below).

This file is the plan. `RULES.md` gets each rule when its step makes it, and `HISTORY.md` each step's record.

## Why: the cost of libc++

The major point of ccllib is to remove the weakness of C++'s library: thousands of defined types and the template
handling that they need (traits, SFINAE, overload resolution, instantiation in depth). Measured on 2026-11-07, a
13-line C++23 program over libc++ 22 -- `vector<int>`, `push_back`, `sort`, `map<int, string>`, `cout`:

| | |
|---|---|
| lines after the preprocessor | 79,322 |
| class and struct names in that text | 1,050, of which 858 start with `_` |
| clang++ 22 -O0: the IR | 76 types, 292 functions, 7,305 lines; 1.3 s, a 168 KB object |
| cicilang++, warm summaries: the IR | 361 types, 919 functions, 19,537 lines; 36 s, peak 615 MB |

ccllib makes the same program from a few structs and the functions it calls. There is no internal type hierarchy and
no `__` name zoo: cocolog decides at read time what the C++ library decides by template machinery, and the C reader
reads only plain C. "Cheaper" is measured, never claimed: each phase 1 program is built in three runs (Tests, below).

## The owner's decisions (2026-11-07 and 2026-11-08)

- The library covers what C++ has, iostreams included: first the library before C++23, then C++23 and C++26.
- Types are spelled as in C++: `vector<int> v;`, `map<int, string> m;`.
- A literal gives its types before a `;`: `[int; 5, 3, 9]` is a sequence, `[int:string; 5: "me", 3: "you"]` a map; a
  map's two types are written with a colon (2026-11-08: "Use : in map literal type section").
- Instances are implicit: each unit that uses `vector<int>` makes it once, as `linkonce_odr`, and the linker keeps one.
- C-text comes first: a macro author writes C text with holes, and the reader reads it.
- cocolog is pulled and built again on the owner's word: 3.78.21, `3c30c7e`, since 1.6.22 ("After the chain pull cocolog,
  pin"); 3.78.18, `86ad08c`, from 1.6.21 ("Update pins to latest versions"); 3.62.3, `bf956d1`, from 0.293 ("Pull
  latest cocolog").
- ccllib objects have AUTODROP (2026-11-08): the compiler drops each object of an instance type at the end of its scope,
  on every way out of it, as C++ runs a destructor; a moved object is not dropped (phase 0.5). This was open decision 3.
- Every comparison has THREE RUNS (2026-11-08): the ccllib program built by cicilang as C and by cicilang++ as C++, and
  its twin over libc++ 22 built by clang++ (Tests and measures; ccllib in cicilang++ is phase 0.10).

The owner's decisions of 2026-12-14 (1.6.136; `RULES.md`'s Not done, its head, holds each as a step to come):

- Containers of owners (open decision 2): a type macro's C text is trusted for its elements -- a store of an element
  into the instance's own buffer is a move, a read of one by value a move out, and the type's drop drops each element;
  the program's own code is checked as before. Done in 1.6.141 for vector, deque, stack, queue, priority_queue and the
  values of map, multimap, unordered_map and unordered_multimap (`RULES.md`, the ccllib topic's container of owners),
  and in 1.6.142 for list, forward_list, array, optional, pair, tuple and variant, a literal's elements moved in, and in
  1.6.143 for unique_ptr, shared_ptr, weak_ptr, any and span, and in 1.6.144 for the keys of the ordered and unordered
  containers, and in 1.6.145 for a struct of the program that holds instances, which has no copy, and for the
  algorithms, which read such elements in place; the decision is done.
- Containers of borrows (open decision 2, its last part; the owner's decision of 2026-12-15): a container of borrowed
  pointers -- `vector<const char *> v; push(v, name);` -- is a borrow of each source that it is given, as a local record
  has been since 1.6.127, and is refused where a source ends, is freed or is moved before the container's last use; a
  string literal and a global always fit. Done in 1.6.153 for every module that takes an element that owns
  (`RULES.md`, the ccllib topic's container of borrows); an unordered set or map of pointers hashes them
  by their address, and one of `const char *` names its hash and its equality; an `any` holds a pointer as a borrow (1.6.214).
- Member calls (open decision 3): none in C; the generic call, `push(v, 3)`, alone.
- A literal at file scope and a global of an instance type (open decision 4): made before `main` and dropped after it,
  in the reverse order, as C++'s globals are. Done in 1.6.137.
- The short names (open decision 5): `push`, `pop` and `len` stay; `push_back`, `pop_back` and `size` go from ccllib's
  C. Done in 1.6.138: no module defines the long names, and the programs and fixtures call the short ones.
- A struct of the program's own that holds instances (open decision 6): it drops each member that has a drop, as a C++
  destructor does -- at its scope's end, a member of a member and an array's elements too, and at an assignment over the
  struct. Done in 1.6.137, with the drop of the old value at the program's assignment through a pointer, a member or an
  element, a block's array of such objects, and a C++ class's member, which its destructor destroys.
- An element's release: `own(fn)` at an owner's declaration names it, `static own(fclose) FILE *files[2];`, and a
  unique_ptr's deleter waits for it.

Open decisions:

1. The place. ccllib in cicilang as `library/ccllib/` needs an exception to the owner's rule "Nothing of the standard
   library is the compiler's own", as `library/include/` has. This plan assumes it.
7. The name `any` (0.309): C++'s `std::any` is a type of no arguments, and a typedef named `any` makes bitset's call by
   name `any(b);` a declaration of b, by C's grammar, in a unit that includes both modules. The type by another name, or
   bitset's `any` by another name: the owner's word.

## What a C developer writes

```c
#include <vector.pl>
#include <map.pl>
#include <string.pl>
#include <iostream.pl>
#include <algorithm.pl>
int main(void) {
    v := [int; 5, 3, 9];                       // vector<int>, inferred
    vector<double> w = [1, 2.5];               // the declared type gives the element type
    m := [int:string; 5: "me", 3: "you"];      // map<int, string>
    push(v, 1);
    sort(v);                                   // the instance for vector<int>, found by v's type
    sort_by(w, a, b, a > b);                   // an expression, put into the loop: no function pointer
    cout << at(v, 0) << " " << get(m, 5) << endl;
    println("{} {}", len(v), len(m));          // the global macro that exists
    return 0;                                  // m, w and v dropped at the scope's end: autodrop
}
```

## How ccllib works

- One macro file per C++ header, in `library/ccllib/`, found on `COCOLOG_LIBRARY`: `<vector.pl>`, `<map.pl>`,
  `<string.pl>`, `<algorithm.pl>`, `<iostream.pl>` ... A header that includes one gives its macros to its includer.
- A TYPE MACRO takes types and gives the instance's type and the items that define it: `vector<int>` is the struct
  `vector_int` and its functions. The table of a unit's instances makes each one once.
- A GENERIC CALL finds its instance by the types of its arguments, at read time: `push(v, 1)` is
  `vector_int_push(&v, 1)`. A new element type needs no edit, where `_Generic` needs one per type. Since 0.274 it is
  the reader's rule over the first argument's type, and no macro per name.
- EACH FUNCTION OF AN INSTANCE IS MADE AT ITS FIRST CALL (0.274): a unit holds what it calls.
- Each instance is C-TEXT with holes, read by the reader's own grammar: a macro file decides and fills holes; it
  writes no AST by hand.
- Instance names are readable and stable: `vector_int`, `vector_ptr_point`, `map_int_string`. A public name is the
  C++ one; a name with `_` or `__` is made only where the C standard keeps it for the implementation.
- An error is the macro's own message at the user's line, in clang's words, with the note `expanded from macro`.
- AUTODROP: an object of an instance type is dropped at the end of its scope by the drop that its type macro gives
  (`vector_int_drop`); a moved object is not, and a container's drop drops its elements.
- The safe part holds: a container owns its buffer, an element's address is a borrow of it, and a call that can
  replace the buffer ends those borrows (iterator invalidation found at compile time).
- No back pointers, since the safe part refuses a stored borrow: `map` and `set` are B-trees (`test/c/run/btree.c`
  and `btree_del.c` pass the safe part), `unordered_*` open addressing, `list` an index arena. Where pointer
  stability differs from C++, the rule says so.

## Phase 0: what cicilang needs

Each item is a step or two of cicilang, each with its fixtures, its rules in `RULES.md`, the flow gate after each
edit, and the chain. A grammar change raises the reader's version, a change to what is emitted the lowering's.

### 0.1 C-text (first)

A macro author writes C text; the reader lexes it (`ccl_tokens/3`) and reads it with its own grammar
(`ccl_externals//2`, the statement and expression grammars) in the read that runs: its typedef names, tags, scope and
macros. Probed on 2026-11-07: a `typedef struct` with an own member and a static function read so give the AST that
the file reader gives, and the typedef name joins the environment.

- The doors, for `.pl` macro files and `#cocolog` blocks: `ccl_c_items(Text, Holes, Items)` (file-scope items),
  `ccl_c_stmts(Text, Holes, Stmts)` (block items), `ccl_c_expr(Text, Holes, Expr)`, `ccl_c_type(Text, Holes, Type)`.
- The holes: `@Name` in the text, bound in `Holes` as `Name = type(T)`, `expr(E)`, `stmt(S)` or `name(Atom)`; a
  type's qualifiers join it as a typedef's do (`const @T` over `int *` is `int *const`); `@{Name}` pastes a name
  into an identifier (`@{N}_push`).
- Lines: every item takes the line of the macro's call; an error inside the text names that line, the macro file
  and the text's own line.
- Hygiene: the text is lexed, not preprocessed, so the user's `#define`s never reach it.
- Done when: reader checks of each door and each hole, an error inside a text, a text that uses a macro; a run fixture
  `test/c/run/ctext.c` over `ctext.pl` that makes a struct and its functions and runs them.
- DONE AT 0.260 (`RULES.md`, the topic of the macro files): the four doors over `ccl_ctext/4`; a type hole is a typedef
  name of its own while the text is read; the expansions that a text makes keep the program's arguments; an error is
  the macro's, at its call, with the text's own line. Reader `k96` to `k104`, the driver gate, `test/c/run/ctext.c`.
  The run fixture met the drop, which the owner then decided (autodrop, 0.5): a `drop` that frees the buffer through
  `&v` is refused in the callee (`a borrowed struct's own field not whole at the return`), and with the field set to
  `NULL` after the free, `main` is refused (`owner leaked: 'v.data'`): the check does not see that a callee freed its
  caller's owner. The fixture frees `v.data` in `main`.

### 0.2 Type macros in C++'s form: `vector<int> v;`

- A macro file names a type macro (`type_vector/3`: the types in, the instance's type and its items out).
- The reader: a name that the macro registry holds as a type macro, then `<`, opens a list of types and constant
  values, closed by `>`; `>>` is split as the C++ reader splits it (`ccl_tclose`). C reads no `name < type` as an
  expression, so the form is never ambiguous.
- Where a type stands: declarations, members, parameters, results, casts, `sizeof`, `_Alignof`, `typeof`, compound
  literals, and inside another list (`map<string, vector<int>>`). In an expression, explicit types for a function
  macro: `max<double>(a, b)`.
- A value parameter as C++26's `inplace_vector<int, 8>`: the first `>` that is not nested closes the list.

- DONE AT 0.261 with 0.3 and 0.4 (`RULES.md`, the topic of the macro files): `type_N/3` read where a type stands
  (`ccl_tmacro_spec//2`), its arguments by C++'s template grammar, `max<double>(a, b)` a typed call
  (`ccl_typed_call/5`), the instance's name from its arguments' words (`ccl_instance_name/3`, `ccl_type_word/2`). Reader
  `k105` to `k111`, `test/c/run/tvector.c` over `tvector.pl`, `tvhdr.h` and `tvhdr2.h`. `vector<vector<int>>` reads, and
  the safe part refuses its push: an element with an own field stored into the buffer is no move of the field (open
  decision 2; autodrop, 0.5, drops the elements).
- A HEADER OF THE PROGRAM'S OWN OVER AN INSTANCE NEEDS NO MACRO FILE OF ITS OWN (0.298): a header whose struct has a
  `vector<int>` member, under a file that includes `<vector.pl>` before it, is read in its includer's scope, where
  the type macro stands; it had to include `<vector.pl>` itself (the Ambitious session's findings 23 and 22).
  `test/c/run/hdrinst.c`, as C and as C++.

### 0.3 Items at file scope from a macro

A macro used in a function or in a type puts its items at file scope, before the item that the reader reads now, in
order. Today a macro's list result is spliced where the macro stands.

- DONE AT 0.261: `ccl_hoist/1`, and each item of each item loop takes its own (`ccl_externals/4`).

### 0.4 Implicit instances, `linkonce_odr`

- One instance per type macro and argument list in a unit: a table that each unit starts empty.
- Its functions and objects have the `linkonce` storage that the lowering has (`define linkonce_odr`), as C++
  templates have.
- Done when: two units that both use `vector<int>` link and run (as `test/cpp/link/units_*.cpp` for C++).
- DONE AT 0.261: the unit's table (`ccl_tmacro_instance/5`), emptied at a top file's read and after the
  preprocessor's run; the instance's functions `linkonce` (`ccl_inst_linkonce/2`); a read that made or met an instance
  kept in no cache, since what it holds is its unit's; a header's raw attempt that does not read whole gives its
  instances back. The driver gate links `test/c/link/inst_a.c` and `inst_b.c`.

### 0.5 Autodrop (the owner's decision of 2026-11-08)

- A type macro gives its instance's drop: the function `<name>_drop(<name> *)` that its items define. A container's
  drop drops its elements, by their own drops (`vector<vector<int>>`, open decision 2).
- Each object of an instance type that a block declares is dropped at the block's end and on every way out of it --
  `return`, `break`, `continue`, `goto` -- in the reverse order of the declarations, as an implicit `defer` that the
  language has (no runtime); a C++ destructor runs at the same places. A moved object (`move(v)`) is not dropped, a
  returned one is the caller's, and a parameter by value is the callee's.
- The safe part: a drop releases the object's owners, so the check takes the object as consumed at the drop, and a
  drop's body may free the owners of the struct that its parameter points to -- the rule that 0.260's run fixture met
  (`a borrowed struct's own field not whole at the return`). A use after a move is refused, as it is now.
- A global of an instance type: open decision 4.
- Done when: `test/c/run/tvector.c` frees nothing by hand and the check passes; refused in `test/c/safe/`: a use after a
  move, a second drop by hand; run fixtures: a `return`, a `break` and a `goto` out of a block drop what it declared.
- DONE AT 0.262 (`RULES.md`, the topic of the macro files and the safe part's topic of autodrop): the drop
  `<name>_drop(<name> *)` found among the instance's items and its parameter marked `dying` (`ccl_inst_drop/4`); a defer
  of the drop after each automatic object's declaration, marked `'$autodrop'(V)`, which the lowering runs at every exit
  and the check takes as the end of V's owners; zero for an object declared with no initializer, so `vector<int> v;` is
  an empty vector; a parameter by value the callee's; a `for`'s object dropped where the loop ends; an object named
  whole by value moved, `move(v)`, which leaves it zero, so its drop frees nothing. `test/c/run/autodrop.c` prints what
  clang's build of its hand expansion prints (a return, a break, a continue, a goto and a block's end, the last declared
  first, a moved object's drop printing nothing), and `tvector.c` frees nothing. Refused in `test/c/safe/`: a use after
  a move (`drop_moved.c`), a drop by hand (`drop_by_hand.c`), an owner taken out (`drop_field.c`), a copy that the
  reader does not move (`drop_copied.c`), a temporary thrown away (`drop_temporary.c`, dropped since 1.6.214), a new value over a full object
  (`drop_overwritten.c`, taken since 1.6.137), a case label past a declaration (`drop_switch.c`), a member of a plain
  struct not dropped (`drop_member.c`, dropped by its struct's drop since 1.6.137) and a drop that frees nothing
  (`drop_leaks.c`).
- WHAT 0.262 LEFT (Not done): a temporary is not dropped (refused). A member of such a type in a plain struct, a
  block's array of such objects, the old value at an assignment through a pointer, a member or an element, and a global
  are dropped since 1.6.137 (`RULES.md`'s autodrop topic); a static array of such objects is refused. A parameter by
  value is dropped by the callee, where C++ destroys it in the caller at the end of the full expression -- a difference
  of the order of the output that phase 0.10 meets.
- AT 0.287, before the string: AN ASSIGNMENT OVER AN OBJECT THAT ITS SCOPE DROPS, NAMED BY ITS NAME, DROPS THE OLD VALUE
  FIRST -- the right side's value, the drop, the store --, so `s = t`, `s = "abc"` and `s = s + t` free what s held, as
  C++'s assignment does. Through a pointer, to a member and to an element an assignment stays C's store, which a type's
  own functions need; the value of such an assignment is not taken again (`b = a = make()` freed one buffer twice, with
  no refusal, until then). `test/c/run/dropassign.c`.

### 0.6 List and map literals

```
literal  : '[' types ';' elements? ']'  |  '[' elements ']'
types    : type-name  |  type-name ':' type-name
elements : element (',' element)* ','?
element  : expression  |  key ':' expression        a key is a conditional expression
```

- `:=` infers the container: one type `vector<T>`, two types `map<K, V>`. A declared type picks it:
  `set<int> s = [3, 1, 2];`, `unordered_map<int, string> u = [5: "me"];`.
- With no types the elements give them by C's usual conversions: `[1, 2.5]` is `vector<double>`; `[5: "me"]` holds
  static strings, `char *`. An empty literal names its types: `[int;]`, `[int:string;]`.
- Each element converts to the element type; a narrowing conversion is refused (`[int; 1.5]`), as C++'s braced
  lists refuse it. Two equal constant keys are refused; at run time the first stays, as `std::map` keeps it.
- The type macro's literal hook makes the value: one call over a compound literal.
- `FOO([int; 1, 2])` of a `#define` macro is two arguments, as a compound literal is: written `FOO(([int; 1, 2]))`.
- DONE AT 0.263 (`RULES.md`, the topic of the macro files): the grammar above in C, `[` a primary
  (`ccl_list_literal//1`); the type from the place -- a declaration's declared type, the left side of `=`, a call's
  parameter, a return's function's result -- and at `:=` `vector<T>` or `map<K, V>`, the types the literal's or its
  elements' by the usual conversions; the value a call of the instance's `<name>_from` over compound literals
  (`vector_int_from((int[3]){5, 3, 9}, 3)`, a map's over its keys and its values), an empty one the empty object;
  narrowing refused as C++'s braced lists refuse it, two equal constant keys refused, a key given twice at run time
  keeping its first value. `test/c/run/literal.c` over `tvector.pl` and `literal.pl` prints what clang's build of its
  hand expansion prints; reader `k118` to `k124` hold the forms and eleven refusals. The "literal hook" is the
  instance's function `<name>_from(const T *, size_t)`, a map's `<name>_from(const K *, const V *, size_t)`.
- WHAT 0.263 LEAVES (Not done): a literal where no place gives its type (a conditional's branch, a macro's argument) is
  refused by name, and one at file scope is no constant; a container of plain pointers (`map<int, char *>`, `[5: "me"]`)
  is refused by the borrow rules, and ccllib's `string`, which came at 0.291, waits for decision 2 in a map; `set<int>`
  has its type macro since 0.281 and `unordered_map` since 0.283.

### 0.7 Arguments read after the outer macro

A macro can take an argument unread and read it after it declares its names. Today the inner macro runs first:
`loop(m, println("{}", m))` stops with `cannot_format(m)`, where a plain expression in the same place works.

- DONE AT 0.264 (`RULES.md`, the topic of the macro files): `unread(B)` at a place of a macro's clause head takes that
  argument unread, its tokens; a C text's hole bound to `unread(B)` reads them where the text puts them, after the text
  declares its names. `test/c/run/unread.c` over `unread.pl`: `loop(m, 3, println("m = {}", m))`, a loop in a loop's
  body, `each(v, x, ...)` over a `vector<int>`, `sum_by(v, x, x * x)` as a value, and this plan's
  `sort_by(v, a, b, a > b)`, the comparison put into the loop; it prints what clang's build of its hand expansion prints.
  Refused at the call: a macro that gives the argument back unread, and an argument that does not read where the text
  puts it. Two defects that the fixture met are fixed with it: the reader's scope kept a `for`'s init names after the
  loop (`println` of the outer `double m` printed it by `%d`), and a type that the reader's tables held through a C
  text's type hole reached the AST as the hole's stand-in (`x := at(v, 1);` was `not lowered yet:
  typedef(ccl_hole_1_T)` since 0.261).
- WHAT 0.264 LEAVES (Not done): cicilang++ refuses such a call by name until phase 0.10; a DCG macro takes no argument
  unread; a text that puts an unread argument twice reads it twice.

### 0.8 Two safety rules

Found by three probes on 2026-11-07:

- `int *p = &v.data[0];` over an own field is refused ("plain pointer not consumed"): an element's address must be a
  borrow of the field.
- `int *p = v.data; grow(&v); printf("%d", *p);` is accepted and runs, a use after `realloc`: a call that takes a
  plain pointer to a struct with own fields may replace them (`ck_complete_owners/2`), so it must end the caller's
  borrows of them.
- Done when: both programs refused in `test/c/safe/`, and the right forms accepted in `test/c/run/`.
- DONE AT 0.265 (`RULES.md`, the safe part's topic of borrows): `&a[i]` over a pointer is `a + i`, so `&v.data[0]` is a
  borrow of the buffer; a call that takes the struct by a plain pointer whose pointee is not const ends the caller's
  borrows of its own fields, `borrow_after_call` ("use of a borrow after a call that may replace its owner"):
  `test/c/safe/borrow_after_grow.c`, `borrow_after_push.c`, `elem_after_push.c`, `grow_through_ptr.c` refused, and
  `test/c/run/elemborrow.c` builds the right forms, `at` and `len` (const) keeping a borrow, `push` ending it. A const
  pointee keeps the borrows because an own field of a const object is no modifiable lvalue now, refused in clang's words
  (`const_replace.c`, `const_local.c`). The probes found a third defect, fixed with it: `int *f(int *p) { return &p[1];
  }` was `a borrow leaves the function` since 0.219.
- WHAT 0.265 LEAVES (Not done): both rules are C's until phase 0.10; C's const constraint is held for own fields alone.
- A BORROW HANDED TO THE CALL ITSELF, beside its struct, is refused since 0.293 (`borrow_into_call`, "a borrow handed
  to a call that may replace its owner"): `grow(&v, &v.data[0])`. The Ambitious session's finding 16, `grow(&v,
  &v[0].b)` over a `vector<item> *` whose `grow` pushes a thousand elements and then writes through its second
  parameter, is refused so, in C and as C++ (0.294).

### 0.9 Operators on instances

A type macro gives its instances operators that the reader writes as calls: `v[i]`, `m[k]`, `a == b`, `a < b`,
`s + t`, `out << x`, `in >> x`. iostreams needs `<<` and `>>`.

- DONE AT 0.266 (`RULES.md`, the topic of the macro files): where the left operand, or the object of `[]`, is an object
  of an instance's type, the reader writes the operator as the call of the function that the instance's items define
  for it, named as its drop is: `v[i]` is `*<name>_index(&v, i)`, an lvalue; `==` and `!=` are `<name>_eq` and its
  `!`; `< > <= >=` are `<name>_lt`, its operands swapped or its value negated; `+ - * /` are `_add`, `_sub`, `_mul`,
  `_div`; `out << x` is `<name>_shl_<word>(out, x)` (or, for an iostream, `<name>_write_<word>`, 1.3.1), `in >> x`
  `<name>_shr_<word>(in, &x)` (or, for an iostream, `<name>_read_<word>`), the word of x's type, and
  `out << a << b` chains on the pointer that `<<` answers. An operand goes by its address where the function's
  parameter is a pointer, by value where it is not. `test/c/run/operators.c` over `topers.pl` -- a point with
  arithmetic and comparisons, a ring and a dictionary with `[]`, a text with `<<`, `>>` and `+` -- prints what clang's
  build of its hand expansion prints. Refused at the operator: one that the macro does not define, an rvalue or an
  operand of another type where the address goes, an instance on the right only, `>>` into no lvalue. The fixture found
  a hole, closed with it: a result tied to a struct with own fields was a borrow of the struct, so `int *p = &m[3];
  m[9] = 1; *p` read the buffer that the insertion freed; it is a borrow of the struct's own fields now, which a call
  that may replace them ends (`test/c/safe/index_after_insert.c`, `tied_after_call.c`).
- PART 2, DONE AT 0.284 (what `bitset` and `string` need): `% & | ^` are `_mod`, `_and`, `_or` and `_xor`; `-a` and `~a`
  are `_neg` and `_compl`; a compound assignment is the call of its own function, `a += b` `<name>_add_assign(&a, b)`,
  which changes the object in its place; A FUNCTION NAMED WITH THE WORD OF THE RIGHT OPERAND'S TYPE GOES BEFORE THE
  PLAIN ONE (`x + 3` `<name>_add_int`, `x += 10` `<name>_add_assign_int`), so an operator has several forms by its right
  operand, as C++'s overloads give it; a shift by a number is the plain `_shl` and `_shr`; `v[i]` is a value where the
  macro defines `_item`, and `v[i] = x` its `_set_item`. `test/c/run/operators2.c` over `topers2.pl`. At C++23 an
  instance's `v[i]` was C++'s own, and every ccllib program with an index was refused there: the step found it, and the
  ccllib gate builds each program at the twin's level too.
- AT 0.286, with the bitset: THE ADDRESS OF AN ELEMENT THAT `[]` GIVES AS A VALUE IS REFUSED BY NAME (`&b[i]`); it was
  the address of a temporary that held the value, and no message said so.
- AT 0.288, before the string: A TYPED NAME ASKS EACH WORD THAT ITS TYPE ASKS -- the instance's name through a typedef,
  the type's own word, and the pointer to const's after a pointer to an object that is not const --, so one function
  named `_ptr_const_char` serves C's string literal, a `char *`, and C++'s.
- WHAT IS LEFT (Not done): `!a`, `*it`, `++it` and `it++` are no calls; `>` and `<=` take no typed name; the left
  operand decides, so `2 * a` is refused; the word of an operand is its type's own, so an `int` asks `_add_int` and a
  `long` `_add_long`; a tied result's borrow is of one own field, so a hand free of another does not end it, as before.

### 0.10 ccllib in cicilang++ (the owner's decision of 2026-11-08)

- cicilang++ reads the same macro files: a type macro where no template of its name is visible (`vector<int>` over
  `<vector.pl>`, with no `<vector>`), each instance's C text read by the C++ reader. The text is written in the part
  that C and C++ share: a cast where C converts `void *` and C++ does not (`(int *)realloc(...)`), no name that C++
  keeps.
- The instances are `linkonce_odr` there too; autodrop runs where a destructor would.
- Done when: each ccllib run fixture, built by cicilang++, prints what its cicilang build prints.
- DONE AT 0.267, PARTS 1 AND 2 (`RULES.md`, the topic of the macro files and the safe part's of autodrop): a type
  macro's unqualified name in C++, outside a library header's read (a C++ read starts from template names that hold
  `vector` and `map`, so "no template is visible" was no test); a typed function macro in C++; a C text's functions
  noexcept in C++, linkonce under the mark; the empty object of `= {0}` in C++'s check; the macro files' `realloc`
  cast; autodrop in C++, its moves and the check's rules of 0.262 -- the drop runs where an exception unwinds past the
  scope too, as a C++ landing pad runs the defers of the scopes that it leaves. The C++ gate builds
  `test/c/run/ctext.c` and `autodrop.c` with cicilang++ and compares each with its `.expect`; two C++ units that make
  one instance link. Found and fixed with it: a terminate handler did not end its path in the check; and a hole of
  C's, a null own field that a call may fill was null after the call, so `buf v = {0, NULL}; grow(&v);` leaked with
  no refusal (`test/c/safe/null_filled.c`).
- DONE AT 0.268 (`RULES.md`, the topic of includes): in C++ the program's own header is read as the program's file is
  -- its directives run, its macros expanded, its includes passed on to the reader -- so a header that reads only
  through the preprocessor is the program's, its functions defined once, and a header's function that uses the
  header's own macro holds the expansion. Both faults were older than ccllib. The C++ gate builds `tvector.c` with
  cicilang++ too, its type macros in the program's own headers `tvhdr.h` and `tvhdr2.h`.
- DONE AT 0.269 (`RULES.md`, the topic of the language's own forms): list and map literals in C++, beside a lambda's
  introducer: a `[` begins a literal where the `]` that closes it is followed by none of what follows an introducer, so
  `v := [int; 5, 3, 9];`, `vector<int> e = [];` and `count([4, 5])` read as in C and the lambdas beside them as lambdas.
  The C++ gate builds `literal.c` with cicilang++ too. `[[` begins an attribute in C++, so a literal's first element is
  no literal there.
- DONE AT 0.270 (`RULES.md`, the topic of the language's own forms): the operators on instances and an argument taken
  unread in C++. An instance's operator is its type macro's where the macro defines the function, and C++'s own where
  it does not -- the program's `operator*` over an instance, an instance on the right alone (`2.0 * b`) -- an operand of
  a reference type the object it refers to. A C++ string literal is `const char[N]`, so `topers.pl` gives `<<` a
  `const char *` too. The C++ gate builds `operators.c` and `unread.c` with cicilang++, and runs
  `test/cpp/run/opcpp.cpp`, the macro's operators beside the program's.
- DONE AT 0.272 (`RULES.md`, the safe part's topic of borrows): the safety rules of 0.265 to 0.267 in C++. An
  element's address over a pointer is a borrow of what the pointer borrows; a call that may replace an object's own
  fields ends the caller's borrows of them -- a member function that is not const, a reference parameter that is not
  const, a call through a local reference --, and a const member function and a reference to const keep them; a result
  tied to a struct with own fields is a borrow of them; a null own field that such a call may fill is live after it; an
  own field of a const object is not assigned, in clang++'s words. `test/cpp/run/elemborrowpp.cpp` is `elemborrow.c`
  the C++ way and prints what it prints; `test/cpp/run/borrowkeep.cpp` prints what clang++'s build prints; seven
  refusals in `test/cpp/`, and five C fixtures of `test/c/safe/` refused as C++ with the same words.
- PHASE 0.10 IS DONE WITH IT: each ccllib run fixture built by cicilang++ prints what its cicilang build prints --
  `ctext.c`, `autodrop.c`, `tvector.c`, `literal.c`, `operators.c` and `unread.c` as they stand, `elemborrow.c` as
  `elemborrowpp.cpp`, its plain functions noexcept, since C++'s defer rule refuses a plain struct's live owner across a
  call that may throw.
- WHAT PHASE 0.10 LEAVES (`RULES.md`, Not done): a `mutable` own member in a const member function; a member function's
  result tied to its object; a list literal's first element that is a list literal.

### 0.11 An instance's birth (0.285)

- AN OBJECT IS BORN ZERO: a block's automatic object of any instance's type declared with no initializer is given zero,
  one of a type with no drop too. C++'s `bitset`, `pair`, `optional` and `complex` are born empty, and a C struct with
  what its storage held; the difference had no message.
- AN OBJECT IS MADE OF A VALUE OF ANOTHER TYPE BY `_of`: `T a = x;` and `a = x` are `<name>_of(x)`, the name with the
  word of x's type first (`<name>_of_ptr_char` for a text), where C++ has constructors: `bitset<8> b = 0x0f;`, `string s
  = "abc";`. C reads no such initializer, so nothing that C reads changes.
- WHAT HOLDS AN OBJECT IS BORN ZERO TOO (0.297): a struct, an array and a class of C++ that hold an instance's object,
  declared with no initializer, and a class's member that no initializer of its constructor names -- `holder h;
  push_back(h.items, k);` over `struct holder { vector<int> items; int n; }` wrote through the garbage of `h.items`
  (the Ambitious session's finding 20), where C++'s `std::vector` member is born empty.
- WHAT IT LEAVES (Not done): an array of objects that have a drop is refused by name, and an object that `malloc`
  gave is not given zero; an argument of a call and a `return` are not converted; an assignment over an object that
  has a drop dropped nothing first until 0.287 (phase 0.5); a call by name in a member function over a data member,
  `len(items)`, is read as written (0.297).

### Order

0.1, then 0.2 to 0.4 together (`vector<int>` needs all three), then 0.5 (autodrop), 0.6, 0.7, 0.8, 0.9 and 0.10. The
first proof after phase 0: `vector<int>` with `push`, `at`, `len` and `sort`, dropped at its scope's end, in the three
runs.

### The first proof (0.273)

`test/ccllib/first.c` over its macro file `first.pl`, and its twin `first.cpp` over `std::vector` and `std::sort`: the
three runs print the same lines, with a count of 10,000,000 too, and under valgrind each frees every block (`sh
test/ccllib.sh`, the ccllib gate, GREEN over libc++ 22, 21 and 18). The costs over libc++ 22 on the gates' box (4 CPUs),
the twin by clang++ 22.1.8 at `-std=c++23`, the builds at `-O0` and the best of seven (in this table and in each one
after it the C row's build and peak are 0.289's, the build after a change of the file: Tests and measures):

| | build | peak | IR types | IR functions | IR lines | object | `first 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.31 s | 143 MB | 2 | 21 | 1,818 | 11,512 B | 0.28 to 0.34 s | 40 MB |
| cicilang++, C++ | 0.46 s | 135 MB | 2 | 21 | 2,089 | 13,152 B | 0.28 to 0.34 s | 40 MB |
| clang++ 22, `std::` | 0.67 s | 140 MB | 35 | 229 | 5,573 | 126,040 B | 0.38 s | 67 MB |
| cicilang++, `std::` | 9.2 s | 309 MB | 224 | 681 | 14,397 | 92,008 B | 0.43 s | 67 MB |

The last line is no run of the three: cicilang++ building the twin itself, over warm summaries, which is what a
cicilang++ user pays for libc++ and what ccllib takes away. The nearest cost of the three is the peak of cicilang++'s
build, which the twin's over libc++ 21 is under (129 to 133 MB). Over libc++ 18 the twin costs more: by clang++
18.1.3, 0.94 s, 149 MB, 34 types, 268 functions, 6,181 lines, 142,296 B, and 0.76 s for the run.

What the proof found for phase 1:

- `sort`'s partition has no branch on a comparison, as libc++ 22's has none for arithmetic types: with a plain
  quicksort the run took twice the twin's time (0.16 s against 0.08 s for 2,000,000), with this one 0.06 s.
- `at` checks its index and stops the program, where C++ throws; `push` stops it where no memory is left.
- A vector that grows by `realloc` holds one buffer where `std::vector` holds two: 40 MB against 67 MB.
- A macro named as a predicate of cocolog's is written `ccl_macro_NAME`: `sort(V, R)` gave the call to cocolog's
  `sort/2`, and `append(V, W, R)` joins cocolog's own `append/3` (`RULES.md`, the topic of the macro files and Not
  done). ccllib's generic calls are written so.
- A C text is not preprocessed, so `NULL` is no name in it, and `stdout`, `EOF` and `errno` are none either: phase 1d
  needs a road for them (`RULES.md`, Not done).

## Phase 1: the library before C++23, the most used part first

### What phase 1 stands on (0.274)

- AN INSTANCE'S FUNCTIONS ARE MADE AT THEIR FIRST CALL: `fn_vector(Name, Args, Items)` gives one function's items when
  the unit first calls it, so a unit holds the functions that it calls and no other, as C++ instantiates the members
  that a program uses. A module is a table of C texts by name.
- A CALL FINDS ITS FUNCTION BY THE TYPE OF ITS FIRST ARGUMENT, with no macro per name: `push(v, 1)` is
  `vector_int_push(&v, 1)`; `v` may be a pointer to the vector; the count of the arguments tells two forms of a
  name apart (`resize(v, n, x)` is `_resize3`). SINCE 0.288 THE TYPE OF AN ARGUMENT TELLS THEM TOO, the name with the
  word of an argument's type asked first: `append(s, t)`, `append(s, "lit")` and `append(s, 2, '-')` are `_append`,
  `_append_ptr_const_char` and `_append3`, as `std::string`'s three are. AND A CALL THAT FITS NO FORM IS REFUSED BY
  NAME: another count of arguments than its function takes, and a number, a C text or an object of another type where
  the function takes its object -- each was built with no message until 0.288.
- A TYPED CALL FINDS ITS FUNCTION SO TOO (0.305): `get<0>(t)` is `*tuple_int_double_get_0(&t)`, the function named with
  the words of the call's `<...>` -- a constant's value, a type's word, a function's name (0.308) -- of the instance
  whose object is the first argument, dereferenced where the module names it a place (the fact `place_tuple_get`). C
  reads no other form of `name<...>(...)`, and a declared name keeps C's relations; `get<I>`, `holds_alternative<T>`,
  `visit<f>` and `any_cast<T>` are the forms that phase 1b's vocabulary writes: `visit<show>(v)` calls the program's
  `show_int` or `show_double` by the alternative that v holds (0.308).
- `#include <vector.pl>` ALONE: the path holds `library/ccllib/`, and `vector.pl.h` beside the macro file brings the C
  declarations that its text calls.
- THE NAMES ARE C++'S BUT THREE: `push`, `pop` and `len`, the short names of this plan's examples, where C++ writes
  `push_back`, `pop_back` and `size`, which ccllib's C does not have since 1.6.138 (decision 5). A place is an index
  where C++ takes an iterator.
- WHAT TWO MODULES NEED IS WRITTEN ONCE (0.275): `library/ccllib/ccllib.pl`, which a module loads by a directive. No
  program includes it, and the flow gate refuses a predicate that two modules define.
- A COMPARISON IS A FUNCTION'S NAME, AN ARGUMENT OF THE TYPE (0.280): `priority_queue<int, later>`, where C++ writes the
  comparison's type. The instance's text calls the function by its name -- a direct call, which the optimizer puts in
  line -- and no pointer to a function is kept. `set<int, later>` and `map<int, double, later>` take the form too
  (0.281), and an unordered container's key names its hash and its equality so (0.283); the algorithms wait for it.
- A PLACE IS A NUMBER, AND ITS END IS CHECKED WHERE IT IS NOT C++'S (0.277, 0.281, 0.283): a list's place is a node's
  number and stays, as C++'s iterator of a list does. A tree's place holds the tree's count of changes and ENDS where
  the tree takes a new entry or loses one, where C++'s iterator of a map stays: an arena's B-tree moves its entries. A
  hash table's place is the tree's kind (0.283), and it ends at `rehash` and `reserve` too. A place that is used after
  its end stops the program, so the difference is never silent. AND A PLACE'S END DOES NOT DEPEND ON THE CONTAINER'S
  SIZE: one that stays at the sizes of a program's tests and ends at another would stop the program late.

### 1a, `vector.pl` (0.274)

The whole surface of `std::vector`, 38 functions and the drop, for an element that is a value with no pointer in it
(`RULES.md`, the topic of ccllib, says what differs from C++). `test/ccllib/vector.c` calls each function over `int`,
`double`, a plain struct and `bool`; its twin over `std::vector` prints the same lines; seven programs of
`test/ccllib/safe/` are refused, as C and as C++. The costs over libc++ 22 on the gates' box, the twin by clang++
22.1.8 at `-std=c++23`, the builds at `-O0` and the best of three:

| | build | peak | IR types | IR functions | IR lines | object | `vector 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.61 s | 173 MB | 5 | 67 | 2,597 | 23,760 B | 0.07 s | 78 MB |
| cicilang++, C++ | 0.77 s | 162 MB | 5 | 67 | 3,529 | 28,240 B | 0.07 s | 78 MB |
| clang++ 22, `std::` | 0.80 s | 141 MB | 73 | 519 | 14,649 | 300,216 B | 0.14 s | 79 MB |

The unit holds 67 functions for its four instances where the twin's holds 519, and an object of 24 KB where the twin's
is 300 KB. cicilang's C build takes three quarters of clang++'s time, 0.61 s against 0.80 s, in more memory (173 MB
against 141 MB); cicilang++'s build of this program, which calls every function of the vector, takes as long as
clang++'s build of the twin and more memory (162 MB against 141 MB): the nearest costs, and phase 1's first target.

DECISION 2 STANDS BEFORE THE CONTAINERS OF OWNERS: `vector<string>`, `vector<vector<int>>`, `map<int, string>` and
every container of pointers need the owner's rule on containers of owners. `vector.pl` refused such an element by name
until 1.6.141, which took the owner's rule of 2026-12-14 (the C text trusted for its elements); a container of borrowed
pointers is refused still. The other modules of 1a go on over
elements with no pointer in them, each one a step.

### 1a, `array.pl` (0.275)

`array<T, N>` is a struct of one C array: a value with no heap and no drop, which `b := a` and `f(a)` copy as
`std::array`'s do. 16 functions. `test/ccllib/array.c` over `int`, `double` and a plain struct, its twin over
`std::array`, and three programs of `test/ccllib/safe/`. The costs over libc++ 22, as above, the run `array 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `array 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.39 s | 137 MB | 5 | 35 | 1,044 | 11,160 B | 0.17 s | 2 MB |
| cicilang++, C++ | 0.37 s | 129 MB | 5 | 35 | 1,147 | 11,160 B | 0.17 s | 2 MB |
| clang++ 22, `std::` | 0.21 s | 106 MB | 12 | 68 | 1,664 | 36,072 B | 0.54 s | 3 MB |

`<array>` is a light header: clang++ builds the twin for less than cicilang builds the ccllib program, 0.21 s against
0.39 s, the first such program. What a cicilang build costs here is near its floor, the first proof's 0.31 s and 143 MB.
The unit is a third of the twin's, and the count run takes a third of its time.

### 1a, `deque.pl` (0.276)

`deque<T>` is a ring: a buffer whose capacity is a power of two, with a head, so each end takes and gives an element in
constant time and `d[i]` is one mask away; `insert` and `erase` move the elements of the nearer end. 36 functions and
the drop. There is no `begin`, `end` or `data`, and a push at an end ends the borrows of the buffer, where C++ keeps a
reference over it. `test/ccllib/deque.c`, its twin over `std::deque`, three programs of `test/ccllib/safe/`; its count
run ends with a walk of chance over the operations at a place. The costs over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `deque 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.60 s | 167 MB | 4 | 61 | 3,723 | 27,568 B | 0.09 s | 65 MB |
| cicilang++, C++ | 1.08 s | 166 MB | 4 | 61 | 4,649 | 31,944 B | 0.09 s | 65 MB |
| clang++ 22, `std::` | 0.60 s | 127 MB | 83 | 715 | 26,588 | 450,752 B | 0.09 s | 66 MB |

The unit holds 61 functions where the twin's holds 715, and the three runs take the same time and memory. cicilang++'s
build is the dearest again, 1.08 s and 166 MB against clang++'s 0.60 s and 127 MB for the twin; the C build takes the
twin's time, 0.60 s, in more memory (167 MB): phase 1's first target, as the vector's program showed.

### 1a, `list.pl` (0.277)

`list<T>` is an arena: its nodes stand in one own buffer and name one another by their numbers, as this plan had it. A
place -- C++'s iterator -- is a node's number, and it stays its element's over every insert, every erase of another
element, a `sort` and a `reverse`. 51 functions and the drop, `sort`, `unique`, `merge`, `splice`, `remove` and
`reverse` among them; `splice` and `merge` take the other list's elements one by one, where C++ moves the nodes.
`test/ccllib/list.c`, its twin over `std::list`, three programs of `test/ccllib/safe/`. The costs over libc++ 22, as
above:

| | build | peak | IR types | IR functions | IR lines | object | `list 1000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.78 s | 164 MB | 7 | 89 | 4,914 | 40,816 B | 0.53 s | 25 MB |
| cicilang++, C++ | 1.15 s | 168 MB | 7 | 89 | 6,455 | 50,280 B | 0.62 s | 25 MB |
| clang++ 22, `std::` | 0.41 s | 119 MB | 49 | 327 | 11,675 | 202,312 B | 0.69 s | 34 MB |

The unit holds 89 functions where the twin's holds 327, and the count run is faster and smaller than the twin's: a node
is the element and two numbers in one buffer, with no block of the allocator's for each. The builds are the other way:
clang++ builds the twin in half the time that cicilang takes for the program (0.41 s against 0.78 s) and with less
memory, and cicilang++'s build is the dearest again, 1.15 s and 168 MB. The run as C++ is slower than the run as C, 0.62
s against 0.53 s, from one text: a second thing for phase 1 to find out.

### 1a, `forward_list.pl` (0.278)

`forward_list<T>` is the list's arena with one link a node: `before_begin`, `insert_after`, `erase_after`,
`splice_after`, `push_front`, and the list's own operations, 44 functions and the drop. Its sort is the list's, one text
for both. `size` and `len` are there, which C++'s has not. `test/ccllib/forward_list.c`, its twin over
`std::forward_list`, three programs of `test/ccllib/safe/`. The costs over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `forward_list 1000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.68 s | 182 MB | 7 | 79 | 4,505 | 38,064 B | 0.35 s | 17 MB |
| cicilang++, C++ | 1.12 s | 163 MB | 7 | 79 | 5,951 | 47,656 B | 0.34 s | 18 MB |
| clang++ 22, `std::` | 0.41 s | 119 MB | 54 | 313 | 11,133 | 201,736 B | 0.72 s | 34 MB |

The unit holds 79 functions where the twin's holds 313, and the count run takes half the twin's time and half its
memory: a node is the element and one number in one buffer. The builds are as the list's: clang++ builds the twin in
0.41 s where the C build takes 0.68 s, and cicilang++'s build is the dearest, 1.12 s and 163 MB.

### 1a, `stack.pl` and `queue.pl` (0.280)

The adaptors are their own buffers: `stack<T>` a buffer with its top at the end, `queue<T>` a ring, `priority_queue<T>`
a binary heap, 13, 14 and 11 functions. `pop` gives the element that it takes away. `test/ccllib/stack.c` and `queue.c`,
their twins over `std::stack`, `std::queue` and `std::priority_queue`, four programs of `test/ccllib/safe/`. The costs
over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `stack 30000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.40 s | 150 MB | 4 | 31 | 1,398 | 13,112 B | 0.11 s | 78 MB |
| cicilang++, C++ | 0.54 s | 136 MB | 4 | 31 | 1,867 | 16,192 B | 0.11 s | 78 MB |
| clang++ 22, `std::` | 0.51 s | 125 MB | 65 | 527 | 14,716 | 297,608 B | 0.19 s | 79 MB |

| | build | peak | IR types | IR functions | IR lines | object | `queue 3000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.56 s | 166 MB | 6 | 62 | 3,294 | 24,544 B | 0.93 s | 21 MB |
| cicilang++, C++ | 0.86 s | 164 MB | 6 | 62 | 4,194 | 30,760 B | 0.97 s | 21 MB |
| clang++ 22, `std::` | 1.04 s | 148 MB | 86 | 631 | 17,715 | 357,480 B | 1.39 s | 21 MB |

The units hold 31 and 62 functions where the twins' hold 527 and 631, and the runs take 0.11 s and 0.93 s against 0.19 s
and 1.39 s. The C builds take less than the twins', 0.40 s and 0.56 s against 0.51 s and 1.04 s, in more memory (150 MB
and 166 MB against 125 MB and 148 MB). cicilang++'s build of the stack's program takes the twin's time, and its build of
the queue's program is under the twin's for the first time, 0.86 s against 1.04 s; both take more memory than the
twins'.

THE TARGET, LOOKED AT (0.280): for the deque's program `-fsyntax-only` takes 0.33 s as C++ and 0.38 s as C, and to the
IR the C build takes no more where the C++ build takes 0.93 s. The time is the desugaring's, and a profile shows no one
place: each operator of an expression types its operands again, and a shortcut of that road, tried in the scratch, took
0.11 s of 0.91 s off. The target is not one predicate's.

### 1a, `set.pl` and `map.pl` (0.281)

`set`, `multiset`, `map` and `multimap` are one text, `library/ccllib/tree.pl`: a B-tree whose nodes stand in one own
buffer, 7 to 15 entries a node, the children named by their numbers. 26, 26, 33 and 27 functions. An insert that finds
its key and an erase that finds none change nothing; a place ends where the tree takes a new entry or loses one, and a
place used after that stops the program. `test/ccllib/set.c` and `map.c`, their twins over `std::set`, `std::multiset`,
`std::map` and `std::multimap`, six programs of `test/ccllib/safe/`, and the two programs of `test/ccllib/alone/`. The
costs over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `set 300000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.61 s | 209 MB | 13 | 191 | 16,687 | 87,024 B | 0.14 s | 5 MB |
| cicilang++, C++ | 2.84 s | 174 MB | 13 | 191 | 18,907 | 95,240 B | 0.14 s | 5 MB |
| clang++ 22, `std::` | 0.75 s | 131 MB | 102 | 464 | 15,920 | 283,648 B | 0.53 s | 17 MB |

| | build | peak | IR types | IR functions | IR lines | object | `map 300000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.69 s | 226 MB | 13 | 197 | 18,822 | 97,288 B | 0.16 s | 5 MB |
| cicilang++, C++ | 3.11 s | 196 MB | 13 | 197 | 21,117 | 104,048 B | 0.17 s | 5 MB |
| clang++ 22, `std::` | 0.93 s | 140 MB | 150 | 683 | 21,578 | 436,528 B | 0.41 s | 12 MB |

The units hold 191 and 197 functions, each for six instances, where the twins' hold 464 and 683, and the runs take 0.14
s and 0.16 s against 0.53 s and 0.41 s, in less than half the twins' memory: 15 keys stand side by side in a node, where
the twin's tree has a block for each key. The builds are the dearest of phase 1a so far, since the tree's text is the
longest: the C builds take twice the twins' time, 1.61 s and 1.69 s against 0.75 s and 0.93 s, and more memory, and
cicilang++'s take 2.84 s and 3.11 s, more than three times the twins'. The target of phase 1 stays, and these two
programs are its largest cases.

### 1a, `unordered_set.pl` and `unordered_map.pl` (0.283)

`unordered_set`, `unordered_multiset`, `unordered_map` and `unordered_multimap` are one text, `library/ccllib/table.pl`:
a hash table whose slots stand in one own buffer, with no node and no link (open addressing, as this plan said). 27, 28,
34 and 29 functions. An integer and a floating key have a hash of their own; another key names the function that hashes
it and the one that tells whether two keys are equal, the type's last arguments. A multi container's entries of one key
have a hash each, so equal keys make no long row, and `find(m, k, i)` gives the key's entry i. A place ends as a tree's
does, and at `rehash` and `reserve` always; a walk has the slots' order. `test/ccllib/unordered_set.c` and
`unordered_map.c`, their twins over the four of `std::`, eight programs of `test/ccllib/safe/`,
`test/ccllib/alone/table_rules.c`, and 12 cases more of `stops.c`. The costs over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `unordered_set 3000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.11 s | 198 MB | 13 | 141 | 8,510 | 60,568 B | 0.50 s | 50 MB |
| cicilang++, C++ | 1.76 s | 160 MB | 13 | 141 | 10,305 | 70,352 B | 0.55 s | 50 MB |
| clang++ 22, `std::` | 0.61 s | 125 MB | 102 | 549 | 20,325 | 359,208 B | 1.98 s | 100 MB |

| | build | peak | IR types | IR functions | IR lines | object | `unordered_map 3000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.15 s | 202 MB | 13 | 148 | 9,026 | 66,136 B | 0.49 s | 74 MB |
| cicilang++, C++ | 1.78 s | 168 MB | 13 | 148 | 10,916 | 75,672 B | 0.51 s | 74 MB |
| clang++ 22, `std::` | 1.25 s | 163 MB | 189 | 936 | 30,855 | 635,008 B | 1.53 s | 86 MB |

The units hold 141 and 148 functions, each for six instances, where the twins' hold 549 and 936, and the runs of
3,000,000 take 0.50 s and 0.49 s against 1.98 s and 1.53 s -- a quarter and a third of the twins' time -- in half and in
six sevenths of the twins' memory: an entry stands in a slot of the one buffer, where the twin has a node for each, and
a table's peak is its last growth, the old buffer beside the new one. The C build of the set's program takes nearly
twice its twin's time, 1.11 s against 0.61 s, and the map's a little less than its twin's, 1.15 s against 1.25 s;
cicilang++'s take 1.76 s and 1.78 s, nearly three times the set's twin. The target of phase 1 stays.

### 1a, `bitset.pl` (0.286)

`bitset<N>` is a struct of `(N + 63) / 64` words of 64 bits: a value with no heap and no drop, born with no bit set
(0.11), made of a number or of a text of 0 and 1. 32 functions that a program calls, the surface of `std::bitset` but
`to_string`, the hash and the stream operators, which came at 1.6.130: `count`, `any`, `none`, `all`, `test`, `b[i]` and
`b[i] = x`, `set`, `reset`, `flip`, `to_ulong`, `to_ullong`, `& | ^ ~ << >>`, `==`, `&= |= ^= <<= >>=`. The bits of the
last word past the count are zero after every function. `b[i]` is the bit's value, the int 0 or 1, and no reference: a
bit has no address. A place past the last bit stops the program. `test/ccllib/bitset.c` and its twin over `std::bitset`,
nine programs of `test/ccllib/safe/`, `test/ccllib/alone/bitset_rules.c`, and 12 cases more of `stops.c`; nineteen
copies of the module broken on purpose are each reported. The costs over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `bitset 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.68 s | 157 MB | 5 | 106 | 5,146 | 73,752 B | 0.35 s | 2 MB |
| cicilang++, C++ | 1.04 s | 149 MB | 5 | 106 | 5,900 | 73,952 B | 0.32 s | 2 MB |
| clang++ 22, `std::` | 0.53 s | 126 MB | 52 | 488 | 22,569 | 326,128 B | 0.59 s | 3 MB |

The unit holds 106 functions for five instances where the twin's holds 488, in 74 KB against 326 KB, and the run of ten
million steps takes 0.35 s and 0.32 s against 0.59 s. The C build takes more than the twin's, 0.68 s against 0.53 s;
cicilang++'s takes 1.04 s, twice the twin's. The target of phase 1 stays.

### 1a, `string.pl` (0.291)

`string` is `basic_string<char>`: an own pointer, a count, and sixteen bytes that hold the capacity or -- while the
string has fifteen characters or fewer -- the characters themselves, so a short string has no block of the heap. 182
functions, which a call, an operator or `to_string` asks: the surface of `std::string` but the stream operators,
`getline`, the hash (each at 1.6.130) and `<=>`. Every change of the characters is one of two inner functions, and a
source in the string itself is copied first (a pointer into the string handed beside it, `append(s, c_str(s) + 2)`, was
refused from 0.293 to 1.6.137, a borrow handed to a call that may replace its owner; since 1.6.138 the C text marks
each source that is a text of C or a view `read_first`, and the safe part takes the call, `test/ccllib/readfirst.c`); a
NUL stands after the last character, and a growth is to twice the capacity at least. `==`, `<` and
the other relations, and `+`, take a text on either side: the reader's mirrored operators, a part of phase 0.9 that the
string needed. `c_str(s)` and `&s[i]` are borrows, which a change of the string ends. A place past the last character, a
change past `max_size`, and a number of a text where there is none, stop the program. `a + b + c` is refused, since the
string that `a + b` makes has no name. `test/ccllib/string.c` and its twin over `std::string`, thirteen programs of
`test/ccllib/safe/`, `test/ccllib/alone/string_rules.c`, and 22 cases more of `stops.c`; fifty-seven copies of the tree
broken on purpose are each reported. The costs over libc++ 22, as above:

| | build | peak | IR types | IR functions | IR lines | object | `string 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.35 s | 393 MB | 1 | 150 | 5,456 | 62,552 B | 0.06 s | 22 MB |
| cicilang++, C++ | 1.74 s | 184 MB | 1 | 148 | 8,433 | 98,064 B | 0.06 s | 22 MB |
| clang++ 22, `std::` | 0.42 s | 123 MB | 23 | 210 | 7,639 | 146,336 B | 0.08 s | 31 MB |

The unit holds 150 functions for its one instance, in 63 KB, where the twin's holds 210 in 146 KB: libc++ keeps most
members of `std::string` in its own library (`extern template`), so the twin's unit makes few of them. The run of ten
million characters takes 0.055 s as C and 0.058 s as C++ against 0.084 s, in 22 MB against 31 MB. The C build takes
three times the twin's time, 1.35 s against 0.42 s, and cicilang++'s four times, 1.74 s: the twin reads the declarations
and makes few members, where a ccllib build reads, checks and lowers each function that the program calls. The target of
phase 1 stays.

### 1a, `string_view.pl` (0.295)

`string_view` is `basic_string_view<char>` of `<basic_string_view.pl>`, which `<string_view.pl>` includes and names: the
first character and the count, A BORROW OF WHAT IT SEES -- a text of C, a char array, a string's characters, a text and
its count by braces, `string_view b = {buf, n};` --, which the safe part follows as it follows a pointer: a view used
after its source ends or after a change of a string that may replace its characters, a view of a local that leaves its
function, a view of another source put in the caller's view, and a view of a string handed beside it to a change of it,
are each refused. 118 functions and 5 inner ones: the size, the characters, `remove_prefix` and `remove_suffix`,
`substr`, `copy`, the six searches of a view, a string, a text, a text and its count or a character, the three tests,
`compare` and the relations, the text on either side. A place past the end stops the program; `v[i]` is a value; there
is no `swap`. A string meets a view: `string s = v;`, `append(s, v)`, `s += v`, `find(s, v)`, `s == v`.
`test/ccllib/string_view.c` and its twin over `std::string_view`, twenty-one programs of `test/ccllib/safe/` between the
view and the span, `test/ccllib/alone/view_rules.c`, and ten cases more of `stops.c`. The costs over libc++ 22, as
above:

| | build | peak | IR types | IR functions | IR lines | object | `string_view 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.14 s | 374 MB | 2 | 128 | 5,303 | 49,760 B | 0.04 s | 11 MB |
| cicilang++, C++ | 1.55 s | 173 MB | 2 | 138 | 7,714 | 56,312 B | 0.04 s | 11 MB |
| clang++ 22, `std::` | 0.39 s | 119 MB | 15 | 142 | 5,857 | 101,152 B | 0.06 s | 15 MB |

The unit holds 128 functions for its instances in 50 KB, where the twin's holds 142 in 101 KB. The run of ten million
characters takes 0.040 s as C and 0.040 s as C++ against 0.060 s, in 11 MB against 15 MB. The C build takes 1.14 s
against the twin's 0.39 s, and cicilang++'s 1.55 s. The target of phase 1 stays.

### 1a, `span.pl` (0.295)

`span<T>` of `<span.pl>`: the first element and the count, a borrow of what it sees, as a view: made of a C array by its
type's count (`int a[6]; span<int> s = a;` -- the reader asks the function named with the array's own word first), of a
vector, of an array of `<array.pl>`, of a pointer and a count by braces, and a span of const elements of each and of a
span. `size`, `size_bytes`, `empty`, `data`, `begin`, `end`, `s[i]` (a place: a write is the source's), `at`, `front`,
`back`, `first`, `last`, `subspan`. A place or a count past the end stops the program; there is no fixed extent.
`test/ccllib/span.c` and its twin over `std::span`, and nine cases more of `stops.c`. The costs over libc++ 22, as
above:

| | build | peak | IR types | IR functions | IR lines | object | `span 10000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.79 s | 363 MB | 4 | 41 | 1,710 | 16,544 B | 0.05 s | 40 MB |
| cicilang++, C++ | 0.64 s | 152 MB | 4 | 41 | 2,298 | 19,696 B | 0.05 s | 40 MB |
| clang++ 22, `std::` | 0.76 s | 141 MB | 24 | 153 | 4,161 | 88,192 B | 0.11 s | 67 MB |

The unit holds 41 functions for its instances in 17 KB, where the twin's holds 153 in 88 KB. The run of ten million
numbers takes 0.051 s as C and 0.049 s as C++ against 0.112 s, in 40 MB against 67 MB. The C build takes 0.79 s against
the twin's 0.76 s, and cicilang++'s 0.64 s. PHASE 1A IS DONE with this module: every container and string of the list
below has its module.

### 1b, `optional.pl` (0.300)

`optional<T>` is a struct of the value and a byte that says that it is there: a value with no heap and no drop, which `q
:= o` and `f(o)` copy, as `std::optional`'s do. It is born with no value -- an instance's object is born zero (0.285) --
and made of a value and of `nullopt` by its `_of`: `optional<int> p = 5;`, `o = 7;`, `o = nullopt;`. 8 functions, and 14
more for the relations of C++ with another optional, with a value of its own type and with `nullopt`, each on either
side, by the operators' typed names (0.284, 0.291): the module needed no new form of the reader. Its `<=` and `>=` are
the values' own since 0.304 (below). `test/ccllib/optional.c` over `int`, `double`, `char` and a plain struct, its twin
over `std::optional`, six programs of `test/ccllib/safe/`, and `test/ccllib/alone/optional_rules.c`, which holds every
relation to the standard's own tables at 5,077,288 checks, over a NaN too since 0.304, and reports each of sixteen
copies of the module broken on purpose. The costs over libc++ 22, as above, the run `optional 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `optional 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.60 s | 173 MB | 7 | 50 | 1,704 | 26,800 B | 1.24 s | 2 MB |
| cicilang++, C++ | 0.52 s | 140 MB | 7 | 50 | 1,778 | 26,752 B | 1.26 s | 2 MB |
| clang++ 22, `std::` | 0.26 s | 108 MB | 49 | 177 | 3,916 | 93,472 B | 1.20 s | 3 MB |

The unit holds 50 functions for its five instances in 26,800 bytes, where the twin's holds 177 in 93,472; the count run
takes 1.24 s as C and 1.26 s as C++ against the twin's 1.20 s, in 1.7 MB against 3.2 MB. `<optional>` is a light header,
as `<array>` is: the C build after a change of the file takes 0.60 s and 173 MB, cicilang++'s 0.52 s and 140 MB, against
clang++'s 0.26 s and 108 MB.

### 1b, `pair.pl` (0.301)

`pair<A, B>` is a struct of `first` and `second`, named as C++'s members are, so `p.first` is C's own member: a value
with no heap and no drop, made by braces, `pair<int, double> p = {1, 2.5};`, and born zero, as C++'s pair is made.
`swap`, and the relations of C++20 -- `==` of each member, `<`, and `<=` and `>=` since 0.304, by the synthesized
three-way order, where an unordered first member, a NaN, ends the comparison. A member that is an instance compares by
its own functions, since the instance's operators are written in a module's C text too: a pair of pairs, and an optional
of a pair. It came before `variant` and `tuple`: `get<0>(t)` and `holds_alternative<int>(v)` are the reader's typed call
by name since 0.305, `get<0>(p)` the pair's own, and `visit<f>(v)`, with a function's name, is so since 0.308.
`test/ccllib/pair.c`, its twin over `std::pair`, five programs of `test/ccllib/safe/`, and
`test/ccllib/alone/pair_rules.c`, which holds every case to C++20's words at 3,110 checks and reports each of seven
copies of the module broken on purpose. Its relations join their comparisons by `&` and `|`: with `&&` and `||`, which
the lowering writes as branches, the count run took twice the twin's time. The step found that `<=` and `>=`, the
negations of `>` and `<` since 0.266, were true over a NaN where C++'s are false, for every module; 0.304 gave each
module its own (below). The costs over libc++ 22, as above, the run `pair 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `pair 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.36 s | 150 MB | 9 | 18 | 860 | 10,648 B | 0.21 s | 2 MB |
| cicilang++, C++ | 0.42 s | 129 MB | 10 | 18 | 947 | 10,632 B | 0.22 s | 2 MB |
| clang++ 22, `std::` | 0.25 s | 108 MB | 22 | 63 | 1,804 | 36,112 B | 0.28 s | 3 MB |

The unit holds 18 functions for its eight instances in 10,648 bytes, where the twin's holds 63 in 36,112; the count run
takes 0.21 s as C and 0.22 s as C++ against the twin's 0.28 s, in 1.7 MB against 3.1 MB. The C build after a change of
the file takes 0.36 s and 150 MB, cicilang++'s 0.42 s and 129 MB, against clang++'s 0.25 s and 108 MB.

### 1b, the relations of C++20 (0.304)

Every module that has `<` -- the vector, the array, the deque, the two lists, the stack, the queue, the four ordered
containers, the pair and the optional -- compares by C++20's words: the synthesized three-way order of the elements, in
which the first pair that is not equal decides, and a pair that is `<` neither way and not `==`, a NaN, is unordered and
ends the comparison, so that `<`, `>`, `<=` and `>=` are all false. Each defines `_le` and `_ge` beside `_eq` and `_lt`,
and the reader asks them first for `<=` and `>=`, the negations of `>` and `<` after them. Over 0.303 `_lt` went on past
an unordered pair, as C++17's `lexicographical_compare` does, and `<=` and `>=` were true over a NaN: 23 of the 50 lines
of `test/ccllib/relations.c` differed from its twin's -- the sequences' and the map's were C++17's, and the pair's and
the optional's no standard's. The string and the view define no `_le`: their characters are a total order. Nineteen
copies of the modules and of the reader broken on purpose are each caught by `relations.c`.

### 1b, `tuple.pl` (0.305)

`tuple<A, B, ...>` is a struct of its elements, `_0`, `_1` ...: a value with no heap and no drop, made by braces,
`tuple<int, double, char> t = {1, 2.5, 'c'};`, and born zero. Its elements are C++'s `get<0>(t)` and `get<double>(t)`,
as values and as places: THE TYPED CALL BY NAME, a new form of the reader, is the instance's function
`tuple_int_double_char_get_0`, found by the first argument as a call by name finds its function, and dereferenced where
the module names it a place. The pair's `get<0>(p)` and the array's `get<1>(a)` came with it. `swap` and the relations
of C++20, by the elements' order. An index past the end and a type that the tuple holds twice or not at all make no
function, and the reader refuses the call by the function's name. `test/ccllib/tuple.c`, its twin over `std::tuple`,
thirteen programs of `test/ccllib/safe/`, and `test/ccllib/alone/tuple_rules.c`, which holds every case to C++20's words
at 12,024 checks and reports each of eleven copies of the module broken on purpose. The costs over libc++ 22, as above,
the run `tuple 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `tuple 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.63 s | 385 MB | 14 | 58 | 1,724 | 23,032 B | 0.24 s | 2 MB |
| cicilang++, C++ | 0.63 s | 152 MB | 15 | 58 | 1,885 | 23,016 B | 0.31 s | 2 MB |
| clang++ 22, `std::` | 0.41 s | 121 MB | 53 | 211 | 4,587 | 117,120 B | 0.32 s | 3 MB |

The unit holds 58 functions for its instances in 23,032 bytes, where the twin's holds 211 in 117,120; the count run
takes 0.24 s as C and 0.31 s as C++ against the twin's 0.32 s, in 1.7 MB against 3.2 MB. The C build after a change of
the file takes 0.63 s and 385 MB, cicilang++'s 0.63 s and 152 MB, against clang++'s 0.41 s and 121 MB.

### 1b, `variant.pl` (0.308)

`variant<A, B, ...>` is a struct of a union of its alternatives and the index of the one that it holds, a byte: a value
with no heap and no drop, made of a value whose type is exactly one alternative's, `variant<int, double, char> v =
2.5;`, and born holding its first alternative's zero. `index`, `holds_alternative<T>`, `get<I>` and `get<T>`, `get_if`,
`emplace` and `swap`, by the reader's typed call by name; `get` of an alternative that the variant does not hold stops
the program, where C++ throws. The relations of C++20: the index where two variants hold different alternatives, else
the alternative's own relation, so that a NaN makes all but `!=` false. `visit<show>(v)` is `std::visit`: the typed call
takes a function's name now, and calls the program's `show_int`, `show_double` or `show_monostate` by the alternative
that v holds, with its value or its place, and gives its result -- C has no overloaded function, and a family named by
the alternatives' words is its overload set. The step's review found that a call by name asked a count after a name that
ends in a digit: a tuple's plain `get_1(t)` met `_get_11`, element 11's where the tuple has twelve; such a name takes no
count now. `test/ccllib/variant.c`, its twin over `std::variant`, twenty programs of `test/ccllib/safe/`,
`test/ccllib/alone/variant_rules.c`, which holds every case to C++20's words at 3,500 checks, and `digitnames.c`;
nineteen copies broken on purpose are each caught. The costs over libc++ 22, as above, the run `variant 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `variant 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.69 s | 401 MB | 11 | 70 | 2,241 | 34,728 B | 1.29 s | 2 MB |
| cicilang++, C++ | 0.66 s | 160 MB | 12 | 70 | 2,614 | 36,704 B | 1.28 s | 2 MB |
| clang++ 22, `std::` | 0.47 s | 120 MB | 143 | 698 | 12,482 | 358,288 B | 1.84 s | 3 MB |

The unit holds 70 functions for its instances in 34,728 bytes, where the twin's holds 698 in 358,288; the count run
takes 1.29 s as C and 1.28 s as C++ against the twin's 1.84 s, in 1.7 MB against 3.1 MB. The C build after a change of
the file takes 0.69 s and 401 MB, cicilang++'s 0.66 s and 160 MB, against clang++'s 0.47 s and 120 MB.

### 1b, `memory.pl`'s `unique_ptr` (0.309)

`unique_ptr<T>` is a struct of one own pointer and a drop, which frees the object: the compiler drops it at its scope's
end, and an assignment or a call moves it, as every object of an instance's type. Born null, made of an own pointer, or
by `make_unique<T>(x)` and `make_unique<T>()` -- a new form of the reader, A MAKER BY NAME: a typed call whose instance
is its list's, by the fact `maker_unique_ptr_make_unique`. `*p` and `p->m` are the object's place by A POINTER'S TYPE
MACRO, the fact `pointer_unique_ptr`, and they stop the program where p is empty; `get`, `release`, `reset`, `swap` and
the relations of the pointers. The module's text is held to the safe part's rules as a program's is: six of its copies
broken on purpose are refused in it before any program runs. The step's probes found that the safe part refused no new
memory thrown away -- `release(p);`, `malloc(10);`, the program's own `mk();` built and leaked --, and it is refused now
in each place where a value is thrown away. `test/ccllib/unique_ptr.c`, its twin over `std::unique_ptr`, seventeen
programs of `test/ccllib/safe/`, and `test/ccllib/alone/unique_ptr_rules.c`, which holds each call to a model of the
blocks at 268,078 checks; twenty-five copies broken on purpose are each caught. The costs over libc++ 22, as above, the
run `unique_ptr 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `unique_ptr 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 0.57 s | 387 MB | 7 | 34 | 1,065 | 12,744 B | 0.93 s | 2 MB |
| cicilang++, C++ | 0.48 s | 149 MB | 8 | 34 | 1,661 | 17,688 B | 0.87 s | 2 MB |
| clang++ 22, `std::` | 0.30 s | 114 MB | 24 | 67 | 1,818 | 37,032 B | 1.23 s | 3 MB |

The unit holds 34 functions for its instances in 12,744 bytes, where the twin's holds 67 in 37,032; the count run takes
0.93 s as C and 0.87 s as C++ against the twin's 1.23 s, in 1.7 MB against 3.1 MB. The C build after a change of the
file takes 0.57 s and 387 MB, cicilang++'s 0.48 s and 149 MB, against clang++'s 0.30 s and 114 MB.

### 1b, `memory.pl`'s `shared_ptr` (1.1.3)

`shared_ptr<T>` is `std::shared_ptr`: `shared_ptr<point> p = make_shared<point>(pt);`, `shared_ptr<point> q = clone(p);`
is a second owner, `use_count(p)` says how many, `unique(p)` says it is one, `get(p)`, `*p`, `p->m`, `reset(p)`,
`reset(p, x)`, `swap(p, q)` and the relations of the objects' addresses, as C++'s compare them. The object is a value
with no pointer in it, as a `unique_ptr`'s (decision 2; an object that owns since 1.6.143, and a borrow since 1.6.153,
as each container's element); `make_shared<T>(x)` takes a value of T, `make_shared<T>()`
gives T's zero, and `make_shared_for_overwrite<T>()` a block whose bytes are not set. A `shared_ptr` is not an owner in
the safe part's sense -- its block is shared -- so the module gives it a fixed pool of 4096 blocks to each element type
(an own array of the instance), and a handle owns only the number of its slot: a move empties the handle as every own
field of a moved object is emptied, a clone gives a second number and increments the count, and the last drop frees the
slot for the next block. A block is a pool slot, so a program has at most 4096 live blocks of one element type at once,
and `*p`, `p->m`, `get` and the relations see the object as long as any handle holds it. THE POOL IS THE PROGRAM'S
(1.6.5): the pool and its lock have no storage word, so the compiler makes them linkonce, one in the program, and a
handle made in one unit is used in another; each count and each slot changes under the pool's spin lock, so threads
share the blocks, as C++'s control block is shared (through 1.6.4 the pool was the unit's own, a `static` array, and a
handle handed to another unit's function stopped the program). What differs from C++: `clone(p)` is the copy, where `q =
p` moves p (as every object of an instance's type is moved); `if (p)`, `p == nullptr` and `p == 0` had no form until
1.6.130, which gives the first two, and 1.6.132, which gives the third and the order beside a null pointer; `*p` of an
empty one stops the program (abort), where C++ is undefined; there is no deleter, no aliasing constructor, no array and
no void; and `weak_ptr<T>` and `enable_shared_from_this` wait -- a weak pointer shares the block's counts, and its own
step gives it the pool and a `shared_ptr<T>` of the unit. `test/ccllib/shared_ptr.c`, its twin over `std::shared_ptr`,
twelve programs of `test/ccllib/safe/`, `test/ccllib/alone/shared_ptr_rules.c` -- a model of three handles over a walk
of chance of 4000 steps, 295,091 checks -- and `stops.c`'s cases of an empty one; twelve copies of the module broken on
purpose are each caught, one of them by the safe part in the module's own text. The pool of 4096 is the step's decision,
for the owner to see: it bounds a program's live blocks, never the blocks that a run makes in all, and a creation past
it stops the program.

The costs over libc++ 23, as above, the run `shared_ptr 100000000`:

| | build | peak | IR types | IR functions | IR lines | object | `shared_ptr 100000000` at `-O2` | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.743 s | 199.4 MB | 11 | 39 | 2,922 | 19,448 B | 8.637 s | 1.2 MB |
| cicilang++, C++ | 1.794 s | 127.3 MB | 12 | 39 | 4,375 | 28,880 B | 9.426 s | 1.2 MB |
| clang++ 23, `std::` | 1.464 s | 68.7 MB | 47 | 294 | 5,376 | 90,136 B | 5.603 s | 1.2 MB |

The unit holds 39 functions for its instances in 19,448 bytes, where the twin's holds 294 in 90,136; the count run takes
8.637 s as C and 9.426 s as C++ against the twin's 5.603 s, in 1.2 MB each. The handle's ticket and the pool scan cost
the count run, and the C build after a change of the file takes 1.743 s and 199.4 MB, cicilang++'s 1.794 s and 127.3 MB,
against clang++'s 1.464 s and 68.7 MB. A later step can keep the ticket in the block and a free list of slots.

### 1b, `functional.pl` (1.1.4)

`<functional>` gives C++'s function objects as the expressions a C program has. C++'s `std::less` is a type whose call
is an operator; C has no such type, so `less(a, b)`, `greater`, `less_equal`, `greater_equal`, `equal_to`,
`not_equal_to`, `plus`, `minus`, `multiplies`, `divides`, `modulus`, `negate`, `logical_and`, `logical_or`,
`logical_not`, `bit_and`, `bit_or`, `bit_xor`, `bit_not` and `identity` are macros that expand to the operator's
expression. They are ordinary expressions, so a name works where C++ passes a type: `set<int, less>` orders a set by
`<`, `set<int, greater>` by `>`, and `sort_by(v, a, b, greater(a, b))` hands its comparison the expression. A bare
`less` stays a name for C, so a program may declare one; only a call with two arguments is the macro. `hash(x)` is one
FNV-1a step of x's bits as an `unsigned long long`, over FNV-1a's 32-bit basis and prime (`hash(0)` is `(basis ^ 0) *
prime`); it takes an integer, an enum or a pointer and refuses another type by its name -- a struct's and a text's are a
function of the program's; a floating number's bits and an instance's own hash came at 1.6.130. What differs from C++:
the names are macros, not types, so `auto f = less` and a function that takes a `std::less` are not there, and `hash` is
a value's hash, not a type. `test/ccllib/functional.c`, its twin over `<functional>` and `std::set<int,
std::less<int>>`, a program of `test/ccllib/safe/` -- `hash_struct.c`, and `hash_float.c` beside it until 1.6.130 -- and
`test/ccllib/alone/functional_rules.c`, which holds every name to its operator over a walk of chance of 4000 steps,
every hash to a model of FNV-1a for int, char, short, long, unsigned, an enum and a pointer, and two sets of 200 keys to
their names' order, at 84,391 checks. Twelve copies of the module broken on purpose are each caught: eleven by
`functional.c`'s three runs and by the rules program, and the hash's prime by the rules program alone.

Since 1.6.145 an operand that is an instance's object takes its type macro's function, as the operator written in the
program does: `less(p, q)` over two strings is their `<`, `plus` over two complex numbers their `+`, `bit_and` over two
bitsets their `&`; until then each was C's own operator, which C refuses over a struct. `test/ccllib/funcobjects.c` and
its twin over `std::less<std::string>` and the rest.

The costs over libc++ 23, as above, the run the program itself:

| | build | peak | IR types | IR functions | IR lines | object | run | its peak |
|---|---|---|---|---|---|---|---|---|
| cicilang, C | 1.732 s | 172.7 MB | 4 | 39 | 3,038 | 15,344 B | 0.110 s | 1.2 MB |
| cicilang++, C++ | 1.581 s | 121.5 MB | 4 | 39 | 3,550 | 17,120 B | 0.101 s | 1.2 MB |
| clang++ 23, `std::` | 1.596 s | 72.9 MB | 58 | 179 | 4,260 | 53,968 B | 0.104 s | 1.2 MB |

The unit holds 39 functions for its instances in 15,344 bytes, where the twin's holds 179 in 53,968; the run takes
0.110 s as C and 0.101 s as C++ against the twin's 0.104 s, in 1.2 MB each. The C build after a change of the file
takes 1.732 s and 172.7 MB, cicilang++'s 1.581 s and 121.5 MB, against clang++'s 1.596 s and 72.9 MB. The macro-only
module's object is a third of the twin's, and its build is the twin's within this box's drift.

### 1b, `any.pl` (1.1.5)

`<any>` gives `std::any`: `any<> a = 5;`, `any<> b = 2.5;`, `any<> c = pt;`, `any_cast<int>(a)`,
`any_cast<double>(b)`, `any_cast<point>(c)`, `has_value(a)`, `reset(a)`, `swap(a, b)`, `clone(a)`. The type is a struct
of one own pointer to a copy of the value, its size and a number for its type; the compiler drops it at its scope's end.
`any<>` IS THE SPELLING: ccllib's type macros are written with their `<...>` and `std::any` takes none, so its empty
list is the type's. The birth is `any_of_<word>` and the cast is `any_any_cast_<word>`, each made at its first use --
no table of the types is the module's. The owner's answer to decision 7 -- the compiler infers the type to choose the
true name -- is what the reader already does: a block's declaration of a lone name in parentheses is the expression
(the rule of 0.114), so `any(b)` over a bitset is the call by name, not a declaration of b, and `<any.pl>` and
`<bitset.pl>` stand in one unit. `any_cast` of an empty any or of a type it does not hold stops the program (abort),
where C++ throws. `make_any<T>` is not there -- `any<> a = x;` is its birth -- and `any_cast<T>(&a)`, `type(a)` and an
assignment from another type wait; the object is a value with no pointer in it (decision 2), so a pointer or an array is
refused where the value is made. `test/ccllib/any.c` and its twin over `std::any`; `alone/any_rules.c` at 20,011 checks;
two programs of `safe/`; `stops.c`'s cases.

### 1b, `memory.pl`'s `weak_ptr` (1.1.5)

`weak_ptr<T>` observes a `shared_ptr<T>`'s block without keeping the object alive: `weak_ptr<int> w = p;` is the birth
from a shared handle (the reader's `_of` form, which takes the shared handle's address, so p is not moved), `clone(w)` a
second weak handle, `lock(w)` a shared owner (empty where the block is gone), `expired(w)`, `use_count(w)`, `reset(w)`
and `swap(w, q)`. The weak handle has the shared handle's own slot number and pool; its drop takes the weak count, and
the block is freed when the strong and the weak counts are both zero. A weak_ptr of a type whose shared_ptr is not in
the unit makes that instance in the unit with it (type_weak_ptr calls the shared type macro), so a program that names
`weak_ptr<T>` has the block's layout and pool. What differs from C++: an assignment or a call moves a weak handle and
`clone` copies it; there is no `weak_ptr<T[]>`, no `owner_before`; a handle is used in any unit and in any thread, as a
shared_ptr's is (1.6.5). `test/ccllib/weak_ptr.c` and its twin over `std::weak_ptr`; `alone/weak_ptr_rules.c` at 16,902
checks; two programs of `safe/`; no stop of its own.

### 1c, algorithms and numbers (1.2.0)

`<algorithm.pl>` gives the algorithms over the random-access ranges of ccllib -- `vector<T>`, `array<T, N>`, `deque<T>`,
`span<T>`, `basic_string<char>`, and read-only `basic_string_view<char>`: `sort`, `stable_sort`, `partial_sort`,
`sort_by`, `reverse`, `fill`, `replace`, `replace_if`, `count`, `count_if`, `all_of`, `any_of`, `none_of`, `find`,
`find_if`, `min_element`, `max_element`, `lower_bound`, `upper_bound`, `binary_search`, `equal`,
`lexicographical_compare`, `for_each`, `each`, `transform`, `copy`, `filter`, `take`, `drop`, `min`, `max`, `clamp`
and `swap_values`. A range is an object, not a pair of iterators; a place is an index and the end is `len(v)`. A
comparison is an expression after the two element names, `sort_by(v, a, b, a < b)`, put into the loop with no function
pointer. A view is read-only, so a mutating algorithm over one is refused by name. The sorts are insertion sorts
here, O(n^2), and wait for a measured rewrite. `test/ccllib/phase1c.c`, its twin over `std::`, and
`test/ccllib/safe/algorithm_view_sort.c` hold it. Each operand of `min`, `max`, `clamp` and the searches is read once,
as C++ reads an argument, and the formulas are C++'s (1.6.2): `min(a, b)` is `b < a ? b : a`; a constant operand
stays where the text names it, so `max(3, 4)` is a constant expression; `test/ccllib/readonce.c`.

Over elements that own -- strings, vectors, own pointers -- the algorithms that compare elements read them in place,
and `sort`, `stable_sort`, `partial_sort` and `reverse` trade them; an algorithm that reads each element by value or
stores one value in many places is refused by its name, as a read by value moves such an element out of its range;
`swap_values` over two strings or two vectors is the instance's own `swap` (1.6.145): `test/ccllib/algowners.c` and its
twin, and `test/ccllib/safe/alg_NAME_owner.c`.

`<numeric.pl>` gives `accumulate`, `accumulate_by`, `reduce`, `inner_product`, `iota`, `partial_sum`,
`adjacent_difference`, `gcd`, `lcm` and `midpoint` over the same ranges; `accumulate` sums in its first value's type,
and `gcd`, `lcm` and `midpoint` are C++'s, each operand read once (1.6.2). `<limits.pl>` gives `numeric_limits<T>` as
a type macro: `numeric_limits<int> n; max(n)`, `min`, `lowest`, `epsilon`, `infinity`, `quiet_NaN`, `digits`,
`digits10`, `is_signed`, `is_integer` and `is_iec559`; the C limits are carried by small functions in `limits.pl.h`
because C text is lexed and not preprocessed; a bool's limits are C++'s, `max` 1, `min` 0 and `digits` 1 (1.6.4).
`<complex.pl>` gives `complex<T>` as a value struct of a real and an imaginary part of a float, a double or a long
double, with `real`, `imag`, `abs`, `arg`, `norm`, `conj`, `exp`, `log`, `sqrt`, `pow`, `sin`, `cos`, `tan`, the
operators `+ - * / -` and `==`, and no drop; a product and a quotient are C's own over `T _Complex`, Annex G's, as
libc++'s are the compiler's, and each other function is libc++'s formula in the part type's own functions (1.6.4).
`<random.pl>` gives `mt19937<>` -- the standard Mersenne Twister, whose values are `std::mt19937`'s own, the seed 5489
where the program gives none -- with `seed`, `next`, `discard`, `min` and `max`, and `uniform_int`, `uniform_real`,
`bernoulli` and `shuffle`, each libc++'s algorithm, so that a program and its twin over libc++ draw the same values
(1.6.4). `<ratio.pl>` gives `ratio<N, D>` and `ratio_add`, `ratio_subtract`, `ratio_multiply` and `ratio_divide` as type
macros, reduced as `std::ratio` reduces them, with `num` and `den`, each a `long long`; each operation is an instance of
its own name, a negative number among its numbers, and its result is libc++'s formula's, refused by name where C++
refuses it -- a zero denominator, a product or a sum past `intmax_t`, a division by a numerator 0 (1.6.4).
`test/ccllib/numbers.c` and its twin hold the rules of 1.6.4.
`<chrono.pl>` gives nanosecond durations as `long long`: `nanos_of`, `millis_of`, `seconds_of`, `count_of`,
`duration_cast_millis`, `duration_cast_seconds`, `now_nanos`, `now_millis` and `sleep_for_millis`.

### 1d, iostreams (1.3.0)

`<iostream.pl>` gives the three streams over C's stdio: `cout` to stdout, `cin` from stdin, and `cerr` to stderr, an
instance of `cerrstream<>`; `<ostream.pl>`, `<istream.pl>`, `<fstream.pl>` and `<stringstream.pl>` give the types.
`cout << 42`, `cout << 3.5`, `cout << "text"`, `cout << true` and `cout << endl` go through the reader's operator over
an instance, which names the function with the right operand's word: `_write_int`, `_write_double`, `_write_ptr_char`,
`_write_ptr_const_char`, `_write_bool`, `_write_size_t`; `cin >> x` and `f >> x` take the right operand by its
address and name `_read_int`, `_read_double`, `_read_char`, and the rest. Each gives the stream, so `cout << "a" << 1
<< endl` and `cin >> a >> b` chain, and a read that finds no value gives a null pointer and fails the stream, as C++'s:
`while (cin >> x)` ends where the input does (1.6.3). `endl` and `ends` are values of types of their own, whose writes
end the line and flush, and write a null character; a value's width and fill, an integer's base, a floating number's
format and precision, and boolalpha are the stream's state. `<iomanip.pl>`'s
manipulators are functions of the stream -- `setw(cout, 6)`, `setfill`, `setprecision`, `fixed`, `scientific`, `hex`,
`dec`, `oct`, `boolalpha`, `noboolalpha` -- because C has no `<<` that takes one. `<fstream.pl>`'s `fstream<T>` opens
and closes a file with `open(f, path, "w")`, `close`, `is_open`, and both writes and reads; `ofstream` and `ifstream`
are names of it by the header's macros. `<stringstream.pl>`'s `stringstream<>` writes and reads a buffer of its own:
`str(s)` gives its text as a `char *` tied to the stream, a borrow that a write may end, `clear` empties it, `rewind`
puts the read place back, and a local is dropped where its scope ends. What differs from C++:

  in C a character literal is an int, so `cout << 'x'` writes its number; `put(cout, 'x')` writes the character;

  `str(ss)` gives a `char *` where C++ gives a string, and a `stringstream` is written `stringstream<>`;

  `clear(ss)` empties a stringstream and puts its state back, where C++'s puts the state back alone;

  a manipulator is a function of the stream, `setw(cout, 6)`, since C has one entity a name;

  a `fstream` has one mode of reading and writing, and `open` takes C's `fopen` modes.

The reader asks the shift words `_shl_`/`_shr_` first, so a bitset's shifts are unchanged; 1.3.1 renamed the stream
forms from `_shl_*`/`_shr_*` to `_write_*`/`_read_*`.

`test/ccllib/iostreams.c` and its twin over `std::` print the same sixteen lines; `test/ccllib/safe/iostream_no_word.c`
holds the refusal of a value whose type has no `<<`. `test/ccllib/streamchain.c` and its twin hold the rules of 1.6.3:
the chains, `endl`, the bases, the precision, the reads that fail, a character read after the white space, a
stringstream's room and its empty reads, and the lines longer than `getline`'s buffer; `safe/sstream_str_write.c` and
`safe/sstream_str_free.c` hold `str` as a borrow.

### 1, what the modules' sections said would come (1.6.130)

The sections above name what each module left for a later phase: the hash of a string, a view, a bitset, an optional, a
variant and the pointers; the stream operators of a string, a view, a bitset and the pointers, and `getline`; `if (p)`
and `p == nullptr`; a bitset's `to_string`; `variant_size`; `equal_range`. 1.6.130 gives them. `hash(x)` over an
instance's object calls its `<name>_hash`, and a floating number hashes by its double's bits; a view hashes as the
string of its characters, a pointer's handle as its pointer, an optional as its value, a variant as its alternative
mixed with the index. A stream's function for an instance is made by the instance's kind (`ccllib_stream_inst_fn/3`):
`<stream>_write_<instance>`, `_read_<instance>` and `_getline_<instance>`, for each kind of stream. The string after a
read is as C++'s sentry leaves it. THE TRUTH VALUE is a reader rule (phase 0.9's part 3): where a condition stands, an
object of an instance is the call of its `_bool`, `!a` its `_not` or the negation, and the steps `++a`, `a++`, `--a`,
`a--` its `_inc`, `_post_inc`, `_dec` and `_post_dec`; a unique_ptr, a shared_ptr, an optional and each stream define
`_bool`, and the two pointers `_eq_ptr_void` and `_eq_nullptr_t`. In a C++ class's member function a data member that is
an instance's object is typed, so the calls by name and the operators reach it there. `variant_size(v)` is a function of
the object, `variant_npos` a constant of the header; `equal_range(m, k)` over a tree gives a struct of two places,
`first` and `second`; a hash table has none, since the entries of one key are not next to one another in its walk.
`test/ccllib/textstreams.c` and `values.c` with their twins, eight more programs of `test/ccllib/safe/`,
`test/c/run/operators3.c` and `test/cpp/run/ccllibmembers.cpp` hold them; 64 copies of the reader and of the modules
broken on purpose are each caught. What is left: a string made of a text at a call, `a + b + c`, `<=>`, the hash of a
struct -- a function of the program's --, and the member of ANOTHER object of the class in the class's own body.

AT 1.6.132: `in >> b` reads a bitset -- after the white space, the characters 0 and 1, as many as the set has bits at
most, the last one the bit 0; with no character read the stream fails --; a number is the right operand of a bitset's
`==`, `!=`, `&=`, `|=` and `^=`, the bitset made of the number as C++'s constructor makes it (a binary operator's
number, `b & 5`, is refused still); a literal zero beside an instance asks the function of a pointer to void after its
own type's, so `p == 0` over a unique_ptr and a shared_ptr is the null pointer's form; the two pointers order beside a
null pointer, `p < NULL`, `p >= nullptr`, the null pointer on either side; and where a type macro's `[]` gives a value
and the macro defines `_set_item`, a compound assignment of an element, `v[i] |= x`, is that call over the element's old
value, an index with an effect read once -- a form of the language's own, which C++'s bitset has not.
`test/ccllib/textstreams.c`, `bitset.c` and `values.c` with their twins, `test/c/run/elemassign.c` and
`test/cpp/run/ccllibnullptr.cpp` hold them; 19 copies of the reader and of the modules broken on purpose are each
caught.

### 1, what 1.6.214 took away of the limits

- THE LIMITS THAT THE MODULES' SECTIONS ABOVE NAME ARE THOSE OF THEIR STEPS; 1.6.214 took these away, and `RULES.md`'s
  ccllib section says what holds now. A value that has no name -- `a + b + c`, `stoi(to_string(42))`, `contains(s,
  word())`, `mk(2);` -- is a temporary of its full expression. A value of another type is made an instance at an
  argument, a return, a member and a literal's element, as at a declaration: `push(v, "abc")` over a `vector<string>`.
  A braced list over an instance makes the object of its values, `vector<int> v = {1, 2, 3}`, and in cicilang++
  `string t("abc", 2)` and `vector<int>{1, 2}` too. An instance stands at file scope and in a static local with a
  value.
- THE NUMBERS: an operand's own word first, the promoted type's next, then the one function that a conversion finds:
  `b - 1L`, `o == 5` over an `optional<double>`.
- THE MODULES: `*o` and `o->m` of an optional; `set`, `reset` and `flip` of a bitset give the set, `~b[i]` the other
  bit, and `set_text` a set of a part of a text; a span of a fixed extent, `as_bytes`; `visit` of several variants,
  `in_place_index`, `variant_alternative` and `tuple_element`; `unique_ptr<int[]>`, `unique_ptr<FILE, fclose>` and
  `get_deleter`; `extract` and an insert with a hint of the trees and the tables; strings and views of the five
  character types; `rbegin` and `rend` of every container that has an order (`reverse_iterator.pl`).
- IN CICILANG++: `auto v = mk();`, a class's members and their initializers, a range-based `for`, `<=>`, `new` and
  `delete` of an instance, a lambda for `visit`, the program's own `operator==` before the macro's, and a function
  template, a class template and an alias template over an instance's type; a class that derives from one that holds an
  instance's object.
- THE FACTS THAT A MODULE MAY PUT BESIDE ITS TYPE MACRO, with `view_`, `pointer_`, `place_`, `maker_` and `item_bit_`:
  `made_<macro>`, the fields are the macro's own, so that a braced list makes the object; `alias_<macro>`, the macro
  names a type that is there and makes no instance.

### The parts of phase 1

- 1a. Containers and strings: `vector`, `array`, `deque`, `list`, `forward_list`, `map`, `set`, `multimap`,
  `multiset`, `unordered_map`, `unordered_set` and their multi forms, `stack`, `queue`, `priority_queue`, `bitset`,
  `string`, `string_view`, `span` -- done at 0.295.
- 1b. The vocabulary: `optional` (0.300), `pair` (0.301), `tuple` (0.305), `variant` and `visit` (0.308), `any`
  (1.1.5), `unique_ptr` (the own pointer, 0.309), `shared_ptr` (1.1.3), `hash`, `less` and the other function objects
  (`<functional>`, 1.1.4), and `weak_ptr` (1.1.5) -- done at 1.1.5, with the owner's answer to decision 7: the compiler
  infers the type to choose the true name, so `any` and a bitset's `any(b)` stand together.
- 1c. Algorithms and numbers: `<algorithm>`, `<numeric>`, the C++20 ranges views as loops, `<limits>`, `<complex>`,
  `<random>`, `<ratio>`, `<chrono>` -- done at 1.2.0.
- 1d. iostreams: `ostream`, `istream`, `fstream`, `stringstream`, `<iomanip>`, `cout`, `cin`, `cerr`, over C's stdio
  -- done at 1.3.0.

## Phase 2: the rest before C++23

`<regex>`, `<filesystem>`, `<thread>`, `<mutex>`, `<condition_variable>`, `<atomic>` (over C11's, done at 1.5.0),
`<charconv>` (done at 1.4.0), `<format>` (std::format's specifications, beside the global macro that exists), a part of
`<locale>`, `source_location`.

### 2a, charconv (1.4.0)

`<charconv.pl>` gives `to_chars(first, last, value)`, `to_chars(first, last, value, base)` for an integer and
`to_chars(first, last, value, chars_format)` for a floating number, and `from_chars(first, last, value)` and
`from_chars(first, last, value, base or format)`. The integer forms write and read bases 2 to 36; a floating number's
formats are `chars_general`, `chars_fixed`, `chars_scientific` and `chars_hex`. The result structs `to_chars_result`
and `from_chars_result`, the format names and `ccllib_errc_value_too_large`, `ccllib_errc_invalid_argument` and
`ccllib_errc_result_out_of_range` stand in `charconv.pl.h`. What differs from C++:

  a result holds `pos`, the offset of the first character not written or read, where C++ holds a pointer (`ptr`); the
  safe part will not return a stored borrow, and the offset carries the same number;

  from_chars takes its value by name and refuses an expression with no place to write;

  a value out of range leaves the object as it was, as C++17's words say, where libc++ 22 writes an infinity or a
  zero.

The texts are C++'s (1.6.4): to_chars of a floating number with no precision writes the shortest text that reads back as
the value -- the plain form the shorter of fixed and scientific, `chars_general` fixed where the exponent is in [-4, 6),
a float by its own digits, a long double as a double, as libc++ writes it --, `to_chars(first, last, value, format,
precision)` printf's text at the precision, and a NaN and an infinity libc++'s words; from_chars reads its format's
pattern, no exponent in fixed, one needed in scientific, hex digits and no `0x` in hex, a float by `strtof`. A bool is
refused, as C++ deletes `to_chars` of one.

`test/ccllib/charconv.c` and its twin over `std::charconv` print the same sixteen lines;
`test/ccllib/safe/charconv_rvalue.c` holds the refusal.

### 2c, mutex (1.6.0)

`<mutex.pl>` gives `std::mutex`, `std::lock_guard`, `std::unique_lock`, `std::barrier` and `std::latch` over POSIX's
pthreads. A no-argument type macro is written with its empty list, `mutex<> m;`, `latch<> l = 2;` -- the reader makes an
instance only at the `name<...>` form -- and a guard's birth takes the mutex's address: `lock_guard<mutex<> > g = &m;`,
`unique_lock<mutex<> > u = &m;`. `mutex<>` is a struct of the pthread mutex and its state, born zero; its first `lock`,
`try_lock` or `unlock` initializes the pthread mutex (Darwin's `PTHREAD_MUTEX_INITIALIZER` is no zero) -- one thread of
the ones that meet it first, by an atomic compare-exchange of the state, the others waiting (1.6.5) -- and the scope's
drop destroys it. A latch and a barrier are born with their counts alone and initialize their mutex and condition at
their first use the same way, and their pthread objects stand in words of their size, so the safe part sees no pointer
of glibc's mutex in them (1.6.5: `latch<> l = 2L;` was refused on Linux). A guard keeps the mutex's address as a
`uintptr_t` and casts it back, because the safe part follows no borrow kept in a struct's field; `lock_guard` locks at
its birth and unlocks where its scope ends, `unique_lock` has `lock`, `try_lock`, `unlock`, `owns_lock` and `release`. A
latch's functions take its address: `count_down(&l, 1)`, `wait(&l)`, `try_wait(&l)`, `latch_value(&l)`; `barrier<T>`
takes its completion object's type and `arrive`, `arrive_and_wait`. The timeouts (`try_lock_for`), `arrive_and_drop` and
a barrier's completion function are not written. `test/ccllib/mutex.c` and its twin over `std::` print the same lines as
C, as C++ and at C++23, threads among them, and its C IR runs under ThreadSanitizer with no race (1.6.5);
`test/ccllib/alone/mutex_rules.c` reads the state of a first use from the instances' own fields;
`test/ccllib/safe/mutex_of_int.c` holds the refusal.

### 2b, atomic (1.5.0)

`<atomic.pl>` gives `std::atomic<T>` and `std::atomic_flag` over clang's atomic builtins. The type is a struct of one
`T` member, so `atomic<int> a;` is born zero and `atomic<int> a = {5};` makes one with a value, and every operation is
clang's `__atomic_*` over that member (an `_Atomic` object is what `<stdatomic.h>` names it, and libc++'s C++23 one is
no `<stdatomic.h>`, its `_Atomic(T)` a class of the library's). The functions are C++'s names: `load`, `store`,
`exchange`, `is_lock_free`, `compare_exchange_strong`, `compare_exchange_weak`, and for an integer object `fetch_add`,
`fetch_sub`, `fetch_and`, `fetch_or`, `fetch_xor`. `atomic_flag<> f;` gives `test_and_set(f)` and `clear(f)`. Every
operation is sequentially consistent. What differs from C++:

  `atomic<T> a = 0;` is not read, since the type is a struct of one member: write `atomic<T> a = {0};` or leave it
  born zero;

  `compare_exchange_strong(a, &e, d)` takes the address of the expected value, since C has no reference parameter;

  every operation is seq_cst, and there is no explicit-order form;

  the fetch forms are for an integer object; a floating object has `load`, `store` and `exchange` only;

  an object that holds a pointer, or a struct, is refused: an atomic's object is an integer, a floating number or an
  enum.

`test/ccllib/atomic.c` and its twin over `std::atomic` print the same nineteen lines;
`test/ccllib/safe/atomic_of_struct.c` holds the refusal.

## Phase 3: C++23

`expected`, `flat_map`, `flat_set` and their multi forms, `mdspan`, `print` and `println` (the global macros, with
std::format's specifications), the ranges added in C++23 (`zip`, `enumerate`, `chunk`, `slide`, `join_with`,
`cartesian_product`, `to`), `spanstream`, `stacktrace`, `byteswap`.

## Phase 4: C++26

`inplace_vector`, `linalg` (over `mdspan`), `simd` (over the vector types that cicilang has), `text_encoding`,
`<debugging>`, saturation arithmetic (C23's `ckd_*` exist), contracts (`pre`, `post`, `contract_assert`), a
reflection interface (the macros see the types and the members at read time), `hive`, hazard pointers and RCU (each
against the borrow rules first).

## Not in C, and what takes its place

- Coroutines and `generator`: C has no coroutines.
- Exceptions: C has none; a call that can fail returns `expected` or a code.
- `std::execution`: too large for a first library; after phase 4.
- Concepts and template metaprogramming: the macro's own checks at read time, with clang's words.

## Tests and measures

- THREE RUNS (the owner's decision of 2026-11-08): every comparison builds one ccllib program by cicilang as C and by
  cicilang++ as C++ (phase 0.10), and its twin that uses `std::` by clang++ over libc++ 22. The three print the same
  lines; the twin makes the `.expect`. THE CCLLIB GATE runs them (0.273, `sh test/ccllib.sh`, the chain's last gate):
  `test/ccllib/NAME.c`, its twin `NAME.cpp`, `NAME.expect`, and `NAME.count` for a longer run; where valgrind is, each
  run frees every block.
- SAFETY: what the safe part must refuse of a ccllib program goes into `test/ccllib/safe/` (0.274), refused as C and
  as C++; what it must refuse of the reader's forms goes into `test/c/safe/`.
- ALONE (0.281): a program that asks what C++ does not say has no twin. `test/ccllib/alone/NAME.c` prints `NAME.expect`
  as C and as C++: `stops.c`, what stops a ccllib program -- a case for each stop of each module, in a child of its own,
  and a module's step adds its cases --, `tree_rules.c`, the rules of the tree of a set and a map, and `table_rules.c`,
  the rules of the hash table of the unordered containers (0.283).
- COST, for each program, of each of the three runs: the build time, the IR's types and functions and lines, the
  object's size, the peak memory, and the run's own time. Phase 1 sets its targets from the first programs. The gate
  prints them, a line a run, measured by `test/cost.c`; they are a record and no check. A BUILD IS THE BUILD AFTER A
  CHANGE OF THE FILE (0.289): the gate gives its copy of the program a new time before each timed build, so that the
  store serves the headers and the program is read, checked and lowered again -- what a programmer meets at each edit,
  and what clang++ does at each build of the twin. UNTIL 0.289 THE C LINE WAS A REBUILD OF THE FILE UNCHANGED, which the
  store serves from the IR that it kept: 0.23 s to 0.81 s for the thirteen programs, where the build after a change
  takes 0.31 s to 1.69 s. The sentences under the tables of phase 1a compared that rebuild with clang++'s build of the
  twin. Five of the nine were wrong in their direction -- the builds of the list's, the forward list's, the set's, the
  map's, the unordered set's and the bitset's programs cost more than their twins', not the same or less -- and three in
  their degree (the vector's, the deque's, the stack's and the queue's). THE C ROWS OF THE TABLES ARE 0.289's, one run
  of the gate over libc++ 22 and a HOME of its own, whose store holds the thirteen programs' units; the other rows are
  their steps'. The gate's fourth line, `cicilang, C, unchanged`, keeps the rebuild's cost.
- The flow gate charts `library/ccllib/*.pl` with the library.
