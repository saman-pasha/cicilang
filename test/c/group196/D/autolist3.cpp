// an `auto' of a braced list with no `=' has one item, which is no list
#include <initializer_list>
int f1() { auto y{ 1, 2 }; return 0; }
auto g{ 1, 2, 3 };
int f2() { auto y2{ }; const auto z{ 1, 2.5 }; auto w = { 1, 2 }; auto v{ 4 }; return v; }
int f3() { auto &r{ 1, 2 };
  auto *p{ nullptr, nullptr }; return 0; }
int f4() { auto a = { };
  auto b = { 1, 2.5 };
  decltype(auto) c{ 1, 2 };
  if (auto q{ 1, 2 }) return 1; return 0; }
template <class T> int f5(T t) { auto y3{ t, 1 }; return 0; }
struct S { static constexpr auto k{ 1, 2 };
  static constexpr auto k2{ 1 }, k3{ { 1 } }; };
int f6() { for (auto y4{ 1, 2 }; ;) return 1; }
int f7() { auto x5{ { 1, 2 } }; auto y5{ { 1 } }; auto z5{ {} };
  auto w5 = { { 1, 2 } };
  auto u5 = { {}, 1 }; auto *l5 = { 1, 2 };
  decltype(auto) d5 = { 1, 2 }; return 0; }
