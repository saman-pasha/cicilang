#include <cstdio>
#include <stdexcept>
#include <string>
#include "gs_tarm.h"
constexpr int chk(int i) { return i < 3 ? i : throw "big"; } static_assert(chk(2) == 2); template <int N> constexpr int at = N > 0 ? N : throw 1; static_assert(at<4> == 4);
consteval int ce(int i) { return i ? i * 2 : throw 1; } constexpr int q = ce(4); enum E { e1 = (true ? 5 : throw 1) }; template <class T> auto pick(T a, bool b) { return b ? a : throw 3; }
template <class T> const T &nn(const T *p) { return p ? *p : throw std::runtime_error("null"); } struct A { int v; constexpr A(int i) : v(i > 0 ? i : throw 2) {} int m = v ? v + 1 : throw 9; };
static_assert(noexcept(1 ? 2 : 3)); static_assert(!noexcept(q ? 2 : throw 3)); bool f = false; int g = 7; int &rg = f ? throw 1 : g; const std::string &sr = f ? throw 1 : std::string("abc");
static_assert(__is_same(decltype(f ? throw 1 : g), int &)); static_assert(__is_same(decltype(f ? 1.5 : throw 1), double)); auto lam = [](int i) { return i ? throw i : 2.5; }; static_assert(__is_same(decltype(lam(1)), double));
int dflt(int a, int b = f ? throw 1 : 9) { return a + b; }
int main() {
  A a(3); printf("%d %d %d %d %d %g\n", a.v, a.m, pick(4, true), q, at<7>, lam(0)); try { A b(0); } catch (int i) { printf("int %d\n", i); } try { nn<int>(nullptr); } catch (std::exception &e) { printf("%s\n", e.what()); }
  rg = 8; printf("%d %s %d\n", g, sr.c_str(), dflt(1)); int x = 3; const int &cx = nn(&x); printf("%d\n", &cx == &x);
  std::string s = f ? throw 1 : std::string("moved away from here, quite long"); try { std::string t = f ? "x" : throw std::string("thrown"); printf("%s\n", t.c_str()); } catch (const std::string &e) { printf("caught %s\n", e.c_str()); } return 0; }
