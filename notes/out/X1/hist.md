THE DRIVER GATE'S THIRTEEN CHECKS OF GROUP X1 (C++). Twelve were faults of the trunk and one, a check of 1.6.211, held two refusals that the compiler makes right now.
- `Plain g = Both{8};` at file scope and `struct M { Plain p = Both{4}; };`, over `Plain(int)` and a class of `operator int()` and `operator Plain()`, were `Plain(int)`'s 8 and 4,
  wrong values with no word: the stages gave a direct initialization, `Plain g(Both{8});`, its constructors first (`cpp_new_at/5`), and the placement of a global and of a member
  told no copy apart. `'$copied'(T)` says it now.
- A FAULT THAT THE CHECKS' WORDS LED TO: `V v{"hello" + 1};` at file scope over a constexpr constructor that counts the characters had the count 0. The evaluator's value was
  `{&"hello"[1], 4}`; an element of a literal was no constant place, so that the run time made the object, of the raw braces. In a block the static one was refused, `no owner behind`.
- A block's or a class's `enum { t = four(), u = t + g(1) };` was built with u 5: the read leaves a value over a constexpr call's to the desugaring, which asked a file's enumeration alone.
- `const_cast<const int (&)[3]>(b)` of an array member was refused, and `sizeof w` of C++'s parameter `int w[]`: two valid programs, each refused by a rule for an invalid one.
- `union U { int a; I i; } u;` over a class declared alone was built, since the reader gives the definition an item of its own now, whose members a union's were asked by none; and the record
  of a refused member was none to the lines after it, `variable has incomplete type 'struct M'` beside the member's error.
- Words: a subscript over a plain struct, a wide string of a verbose trap, clang's word of a string plus an integer where the evaluator had replaced the initializer, a switch's case
  whose name two scopes hold, a static member's bound said twice, a refused default argument said again at its call.
- `Plain p = Tag{};` at file scope that nothing converts said `no conversion from 'Tag' to 'int *'`, a word that the stages had changed: a local's words now (`cpp_global_class_none/4`).
- After the merges two valid programs were refused and one error's words lost by area B's rule of a default member initializer that its member does not take: `Q r{8};` over an aggregate was `no viable conversion from
  'int' to 'Q'`, and a static member's `static const int c = "a";` lost its class (`cpp_dflt_fault/3`).
- Left as they were, seen on the way: `struct A { Plain p = Tag{}; };` over a Tag that converts to nothing of Plain's builds while no A is made (base 1.6.212 too);
  several refused default arguments of one class say the first alone; the notes `declared here` of a member function's and a
  closure's array parameter under sizeof are not said; two words of one switch line, an enumeration's of another type and a value's of none, stand in the other order.
