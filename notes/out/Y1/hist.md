**Group Y1: the language's own forms that the merged areas refused, or answered with another output.** Ten programs of `test/cpp/run` were right at 1.6.213 and
not in the trunk of 04:20 UTC; two of them (arrayrefmethods, bindpack) were right again in the trunk of 07:15.

- *An enumerator by its enumeration's path* (nsenum.cpp, whose OUTPUT was wrong): `(int)n2::Mode::Fast` beside `namespace n1 { enum Mode { Fast = 1 }; }` was 1,
  n1's, with no word. The names' resolution writes the path by the tag's key since 1.6.214, `['n2.Mode']`, and `cpp_enum_key_name/3` took the enumerator's key from the
  path's namespaces, of which that path has none; the table of all enumerators answered. The key's own segments give it now, and `ccl_const_eval/2` asks the same.
- *A member of a call's result* (dautoinst, decltypemember, forwardmembers; refforward_lvalue.cpp, a wrong program that was taken): `cpp_plain_prvalue/1` read the
  type of the written call, which shows no reference, so `std::forward<alt &>(a).val` was an xvalue. The desugared call is asked, by the function that it chooses. Beside
  it, each wrong before too: a member of an overload's result by the first function of the name (`ov(p, 1.0).v`; a class's `od(1).v`), and of a
  `static_cast<T &&>(t)` of a T that is an lvalue reference.
- *A template's own text and the access* (accessctl2.cpp): the text that is walked at the template's definition is a function `tdef.K`, which no class names its
  friend and which stands in no class: `template <class T> friend int peekg(T &, const G &);`, `template <class T> friend class W;` and a class template inside the
  class that has the private member were refused. `cpp_tdef_may_access/1` asks by the text's function and classes. Found beside it, older: of two namespaces that both have
  the names, the second one's friends -- a function, a function template, a class, a class template -- were no friends, and the notes named an instance `p2::p2.mk<int>`.
- *`explicit(E)` of a constructor template* (explicitbool.cpp): a clause of `cpp_ctor_holding/4` that a merge kept beside its successor asked the condition over the
  unbound parameters.
- *A lambda's names with no capture* (lambdaunevallocals.cpp): the refusal of 1.6.214 judged a constant's name by its parent term alone and refused each place that it
  did not know. `noexcept(s.f())`, `alignof(decltype(d))`, `kc + sizeof(kc)`, and, in no fixture, `K<kc> k;`, `case kc:`, `static_assert(kb)`, `if constexpr (kb)`,
  `int x{kc};`, `int{kc}`, `o.val(kc)`: valid programs, all refused. Each part of a term has a kind now (`cpp_read_place/4`), which the capture's own question
  (`cpp_reads_value/3`) reads too. Beside it, wrong with no word in 1.6.212 too: `decltype(kc)` in a body that also reads kc was `int`; and in the trunk a name that the body
  declares again had the outer constant's type.
- *A using's object named as an auto's value* (usingnamed.cpp): `auto b = begin;` under `using namespace std::ranges;` was refused as an overload set, std::begin's.

- *A using-directive and the namespaces in its namespace*, older than this work (1.6.212 answers the same): `using namespace n2; in::f()` over an `n1::in` and an `n2::in`
  called n1's, with no word. The path that begins with such a name is written whole (`cpp_dir_spaces/3`), at file scope and in a block.
- *A class that a lambda's body defines, its member's initializer a constant of the function*: `struct M { int q = kc; };` was `use of undeclared identifier 'kc'` by the rule of
  1.6.214 that reads each initializer (`cpp_rc_known/1`).

- *A copy of an object of a class whose constructors are private* (C's tortcpp16.cpp, wrong in the trunk): beside `operator double() const` the private `explicit M(long)` was the
  constructor chosen for `M b = a * 3;`'s argument, `calling a private constructor`; the implicit copy constructor is asked first.

- *Lines of E's list that the trunk had lost, of the same causes*: leaves11 (an enumerator that a lambda's body declares beside an outer local of the name, and a structured binding's
  names: `cpp_fv_names/2`), gref5 (`int &M::g = f();` judged by the file's f: `cpp_ref_init_form/2` in the class's scope), nsenum1 (`int a[n::t]` beside `enum class n`: `ccl_bound_cpp/2`)
  nsownname1 (`n::g(2)` of a namespace n that holds a `struct n`: `cpp_inc_scope/1`);
  staticarr1, staticarr2, arrbound2 and deparr1 (a class template's static data members: `cpp_static_given/1`, `cpp_tmpl_class_own/2`), memarg2 (`cf<&S::v>` of a virtual v was a cast
  of an integer: `cpp_named_cast_word/4`) and access2 (a private copy of an argument has no note of the parameter: `cpp_ambig_param/5`). Left to E, words alone: staticlocal1, instsize1, ctadone1. A's ft5
  (`show(n::s{3, {4}})`, a nested list in a temporary named by its namespace: `cpp_expr/3`'s braced_temp) and C's tortcpp14 (an instance's array of a class that the template defines,
  its bound a parameter, and `[[no_unique_address]] H h;`, said to be a bit-field: `cpp_inst_no_field/5`, `cpp_inst_own_nested/2`).

LEFT, met on the way. A class that a lambda's body defines whose member's initializer names a static local of the function or, in `sizeof`, a local: `use of undeclared
identifier`, as in 1.6.212. A program whose template's text has an error said at its definition, and an instance of it, has the instance's note under some kinds of error (an
access, an initialization) where clang++ says none. Where the first of two namespaces has a template of a call's name that takes the arguments, and the template of the namespace
that the call names stops at an error of its own body, the words are of the first namespace's.

THE OLD C++ FIXTURES WHOSE WORDS THE MERGED TRUNK MADE WRONG (area Y1's second job). Files of `test/cpp` that had clang 23's words at 1.6.195 and had them no more; each was mended at
its rule and the forms beside it were probed. Fixtures: `test/c/group207/R`, topic `y1`, 69 lines; broken copies Y1-60 to Y1-129.

- *Three regressions of the merge*: `autoinit_sizeof` (an auto named in its own initializer took an outer object's type), `callobj_classenum` and `callobj_macroenum` (an enumerator's
  enumeration lost its class in the words: a rule that writes each declared name as the source writes it took the enumerator's). The auto's rule moved into the read, for C23's `auto` and
  `__auto_type` too, which were built.
- *The captures of a block's anonymous union* (six files) lost their words with the member's mark; the read says them now, with clang's notes and in its count.
- *Found beside them, valid programs that were refused in every version*: a protected static function or an enumerator through a base's object; C23's `const auto a = v, b = a + 1;`;
  `static constexpr S s;` of a class with a default constructor; `auto s = ({ int s = 1; s; });`; `new A2` and `new A2{1, 2}` of an array type by its name, a template's among them; and
  `new (int[2])`.
- *Found beside them, wrong programs that were built with no word*: `new S[3][2]`, which ran no constructor, and its `delete[]` no destructor; a constructor template's `T &` and a pack's
  `Ts &...` over an rvalue; a plain struct with a member `T &&` returned or thrown; a copy or a destructor over an indirect virtual base that has none; C++'s compound literals that
  narrow; a lambda called where it stands that names a member with no `this` captured, made while an outer lambda's result was deduced, which read the member through a null object; and
  C23's `auto s = sizeof(s);`.
- *The cause of the last*: `cpp_unevaluated/1` marks the walk of an operand, and a closure made under the mark had its body walked unevaluated and kept. 1.6.71 had met the same of a
  generic lambda's instance. A body is evaluated wherever its function is asked, so the closure's class is made under `cpp_evaluated/1`.
- *A mend that broke a valid program for an hour*: the read's walk of a lambda's captures asked a predicate of the desugaring whose mark `'$cpp_in_lib'` is not there at the read, and
  `lambdaunevallocals.cpp` ended with `existence_error`. The probes of the six capture files had passed; the run fixtures of the topic found it. A rule of the captures is probed over
  `test/cpp/run/lambda*.cpp` too.
- *A second one*: the object of a refused declaration stands for a plain struct since this job, and an unknown type's name was taken for one, `unknown type name 'U'` twice.
- *A third one, the worst*: the rule of an unknown name before a type's word (`API int f();`) took the owner's word, `own char *s;`, for such a name, and refused every C++ program with an
  owner. No fixture of area R has the word; a sample of 60 lines of the other areas' lists found it. The words that the reader takes itself (`ccl_spec_word/1`) are none of the rule's, and a
  broken copy holds it (Y1-122, the fixture area H's `memhold_bad20.cpp`).
- *Two tables of one class*: a class's data and defaults stand in `'$cpp_cls'` and `'$cpp_clsl'`. The rule of 1.6.214 that mends a class after a fault of a default member initializer
  put the mended one after the old one in the second, so `S s{};` read the initializer that had been said to be an error. Both are put now.
- *Not mended*: `cxx20.cpp` without `-std=c++20` still differs at its three lines of concepts and requires-clauses, where clang++'s words are its parser's over tokens that mean nothing;
  `delmember.cpp` lacks the error of the deleted call's result, which 1.6.195 had not either.
