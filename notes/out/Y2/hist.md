**Y2, programs over libc++ that the merged stages refused.** The causes, each with its reduction. (1) `[](int x) { return x > 2 ? std::optional<int>(x) : std::nullopt; }`:
the check of a closure's returns asked each arm of the returned conditional, which the desugaring returns on its own; the conditional is asked whole
(`cpp_with_ret_arms/2`; stdoptional4.cpp). (2) An array's std::move was the array as an lvalue, and to_array of a braced list, whose second overload is chosen
now, was `argument_mismatch` in <array> (`cpp_scalar_xvalue/2`; ftm20.cpp, refarrcls.cpp); beside it a non-const `T (&)[N]` took such an xvalue, a subscript of
it was refused, and so was a range-for over it. (3) `go(T &&, tag<1>)` given a `tag<2>()` that derives from tag<1>: the argument's own instance was asked and
none of its bases (`cpp_deeper_base/4`), so each customization point of <compare> ended with its first tag; and a parameter after a pack was held to an explicit
argument, which refused `__get_comp_type<strong_ordering, partial_ordering>()` (area D's mend of the same day stands) (cmpcpo.cpp, cmpadl.cpp,
cmpfallback.cpp). (4) `explicit(!is_convertible_v<U, T>)` of a constructor template was asked with U free, a trait over no type, false, and the constructor was
explicit (`cpp_explicit_open/2`; stdexpected.cpp, stdoptionalref.cpp). (5) `int **p = &a;` of a parameter `int a[8]`, C++'s rule of a declaration's type over a type
that showed an array's pointer (`ccl_type_of/2`, `ccl_note_arr_param/2`; fnparams.c as C++). (6) `va_end` was a call that may throw (`ck_may_throw/1`; handout.c as
C++). (7) A process that read no function had no table of plain functions, so <cstring> read by a process of its own wrote no summary: the cold headers' check
(`ccl_plain_item/4`). (8) `double &&r = std::forward<alt &>(a).val;` built, the call read as a struct's prvalue (`cpp_plain_prvalue/1`). (9) `::tm(f())` had an
overload set's words (`cpp_call_one/4`). Found on the way: a returned `std::is_same_v<T, U>` in main had `bool literal returned from 'main'`. The C++ gate's texts of
lambda_const, fmtindex, fmttype, dpcnortti, vectorcopy and vectorcopy2 are clang++ 23's now, and cxx20.cpp is read at C++20. Left, old: `int h(A3 &)` beside
`int h(const A3 &)` of `typedef int A3[3];` is `redefinition of 'h'` (main's 1.6.212 too).
(10) An alias of its own parameter in a specialization's pattern matched nothing (`cpp_alias_to_param/3`): `tuple_size_v<const std::tuple<int, int>>`, which std::apply over a const tuple and
views::zip ask, since the specialization `tuple<_Tp...>` takes no const tuple (viewsmore.cpp).
(11) A class by its path given a void value, `O::N(f())`, had the words of a constructor of no argument: the recovery asks a qualified callee with no arguments, and took any refusal with notes for a
name that its scope has not (`cpp_rc_parts_of/5`); the C++ gate's void values hold it.
(12) `decltype(i++)` of an iterator whose operator is always_inline was another type than the iterator's (`cpp_decltype_off/2`), and a program over such a class was built wrong with no word:
`adv(i) requires inc<I>` called the other overload. libc++'s <chrono> under -fexperimental-library reads a file with target attributes, beside which the read keeps always_inline, and
ranges::lower_bound over the time zones found no forward_range (tzone.cpp). Left, old (main's 1.6.212 too): `using V = const std::vector<int> &; std::ranges::iterator_t<V>` is
`phase(desugaring)`, and `using ty = decltype(dv<C &>().begin()); ty v; auto m() { return v; }` of a class template is `auto_result(...)`.
