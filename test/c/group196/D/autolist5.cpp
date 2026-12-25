#include <initializer_list>
auto g(int) { return { 1, 2 }; }
auto g2(int a) { if (a) return { 1, 2 };
  return { 3 }; }
int f1() { auto l = [](int) { return { 1 }; }; return 0; }
int f2() { auto n = new auto{ 1, 2 }; return 0; }
int f3() { auto m = new auto{ 1 }; auto m2 = new auto(1); auto m3 = new auto(1, 2); return 0; }
int f4() { auto o = auto{ 1 }; auto p = auto(1); return 0; }
struct S { static constexpr auto k{ 1, 2 }; static constexpr auto k2{ 1 }; static constexpr auto k3 = { 1, 2 }; };
template <class T> auto h(T t) { return { t }; }
int f5() { auto &q = { 1, 2 }; auto &&r = { 1, 2 }; const auto &c = { 1, 2 }; decltype(auto) e{ 1 }; auto n = { nullptr, 1 }; return r.size(); }
void nf() { auto a = { }; }
void ng() { auto w = { { 1, 2 } }; }
void nh() { decltype(auto) d = { 1, 2 }; }
auto nk = { };
void nm() { for (int x : { }) return; }
int r5() { auto &q = { 1, 2 }; return 0; }
auto &q2 = { 1, 2 };
decltype(auto) f7(int a) { return { 1 }; }
const auto f8(int a) { return { 1 }; }
auto *f9(int a) { return { 1 }; }
