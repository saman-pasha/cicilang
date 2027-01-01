#include <cstdio>
#include <type_traits>
#include <concepts>
namespace n1 {
int go(){ auto zip=[](auto...a){ return [=](auto...b){ return ((a*b)+...); }; }; return zip(1,2,3)(4,5,6); }
}
namespace n2 {
int f(int a, int b) { return a * 10 + b; }
int go(){ auto bind=[](auto...a){ return [=](auto...b){ return f(a..., b...); }; }; auto r = [](auto ...a) { return [=](auto ...b) { return (0 + ... + a) * 2 + (0 + ... + b); }; }; return bind(4)(5) + bind()(1, 2) + bind(1, 1)() + r(1, 2)(3, 4); }
}
namespace n3 {
template <class ...A> auto g(A ...a) { return [=](auto ...b) { return ((a + b) * ... * 1) + sizeof...(a) + sizeof...(b); }; }
int go(){ return g(1, 2)(1, 1) + g(3)(4) + g()(); }
}
namespace n4 {
int go(){ int x=1; auto can=[&](auto v){ return requires { x+v; }; }; struct Q { int m; }; auto c2 = [&](auto v) { if constexpr (requires { v.m + x; }) return v.m + x; else return 7; }; printf("%d %d %d %d ", can(1), can(Q{ 1 }), c2(Q{ 5 }), c2(3)); return 0; }
}
namespace n5 {
struct S { int d = 3; template <class T> bool can(T t) { return requires { d + t; }; } template <class T> int k(T t) { if constexpr (requires { t.f(d); }) return t.f(d); else return d; } }; struct F { int f(int a) { return a * 9; } };
int go(){ S s; printf("%d %d %d %d ", s.can(1), s.can(s), s.k(F()), s.k(1)); return 0; }
}
namespace n6 {
int go(){ int c=0; auto l=[&c]{ c++; }; auto m = [] { }; auto n = [c] { return c; }; auto o = [c]() mutable { c++; };
  printf("%d %d %d %d ", std::is_copy_assignable_v<decltype(l)>, std::is_default_constructible_v<decltype(l)>, std::is_copy_constructible_v<decltype(l)>, std::is_move_assignable_v<decltype(l)>);
  printf("%d %d %d %d ", std::is_copy_assignable_v<decltype(m)>, std::is_default_constructible_v<decltype(m)>, std::is_copy_constructible_v<decltype(m)>, std::is_trivially_copyable_v<decltype(n)>);
  printf("%d %d %d %d ", std::is_copy_assignable_v<decltype(n)>, std::is_default_constructible_v<decltype(n)>, std::is_copy_constructible_v<decltype(o)>, std::is_empty_v<decltype(m)>); return 0; }
}
namespace n7 {
struct NA { const int k = 1; }; struct H { int &r; }; struct ND { ND(int); };
template <class T> void p(T) { printf("%d%d%d%d%d%d%d%d%d ", std::is_default_constructible_v<T>, std::is_copy_constructible_v<T>, std::is_move_constructible_v<T>, std::is_copy_assignable_v<T>, std::is_move_assignable_v<T>, std::is_trivially_copyable_v<T>, std::is_trivially_default_constructible_v<T>, std::is_trivially_copy_assignable_v<T>, std::is_nothrow_default_constructible_v<T>); }
struct NC { NC() { } NC(const NC &) = delete; NC(NC &&) { } }; struct CC { CC(const CC &) { } CC() { } CC &operator=(const CC &) { return *this; } };
int go() { int c = 0; NA a; NC n; CC k; p([] { }); p([&c] { c++; }); p([c] { return c; }); p([&] { return c; }); p([=] { return c; }); p([=] { }); p([&] { }); p([c]() mutable { return c++; }); p([a] { return a.k; }); p([k] { }); p([x = 1] { return x; }); p([](auto x) { return x; }); p([&c](auto x) { return x + c; });
  auto l = [] { return 1; }; using L = decltype(l); L l2; l2 = l; printf("%d ", l2()); return 0; }
}
namespace n8 {
int go() { int c = 0; auto a = [] { return 2; }; auto b = [&c] { return c; }; printf("%d%d%d%d%d%d ", std::semiregular<decltype(a)>, std::copyable<decltype(b)>, std::movable<decltype(b)>, std::default_initializable<decltype(a)>, std::copy_constructible<decltype(b)>, std::swappable<decltype(b)>); return 0; }
}
int main() {
  printf(" = %d\n", n1::go());
  printf(" = %d\n", n2::go());
  printf(" = %d\n", n3::go());
  printf(" = %d\n", n4::go());
  printf(" = %d\n", n5::go());
  printf(" = %d\n", n6::go());
  printf(" = %d\n", n7::go());
  printf(" = %d\n", n8::go());
}
