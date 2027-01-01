#include <stddef.h>
#ifndef _CICILANG_STDDEF_H
#define own
#endif
extern "C" int printf(const char *, ...);
// an array's element of a class that owns, given what a function returns: a parameter, a local, a chosen one, an operator's
class S { own int *p; public: S(int v) : p(new int(v)) {} S(const S &o) : p(new int(*o.p)) {} S(S &&o) noexcept : p(o.p) { o.p = nullptr; } S &operator=(const S &o) { if (this != &o) { delete p; p = new int(*o.p); } return *this; } ~S() { delete p; } int get() const { return *p; } };
class U { own int *p; public: static int live; U(int v) : p(new int(v)) { ++live; } U(const U &o) : p(new int(*o.p)) { ++live; } U &operator=(const U &) = delete; ~U() { delete p; --live; } int get() const { return *p; } }; int U::live;
S add(S a, const S &b) { return a; } S loc(int v) { S t(v); if (v > 3) t = S(v * 2); return t; } S operator+(S a, const S &b) { a = S(a.get() + b.get()); return a; } S pick(bool c, S a, S b) { if (c) return a; return b; } U keep(U u) { return u; } S fwd(S a) { return add(a, a); }
struct H { S a; int k; };
int main() { { S arr[2] = { 1, add(S(2), 3) }; const S b[] = { loc(3), loc(4), S(5) + 6, pick(true, 7, 8) }; H h[2] = { { S(1) + 1, 2 }, { fwd(3), 4 } }; U u[] = { keep(U(1)), 2, keep(3) }; S m[2][2] = { { add(1, 2), 2 }, { 3, S(4) + 5 } };
  printf("%d %d | %d %d %d %d | %d %d | %d %d %d %d | %d %d\n", arr[0].get(), arr[1].get(), b[0].get(), b[1].get(), b[2].get(), b[3].get(), h[0].a.get(), h[1].a.get(), u[0].get(), u[1].get(), u[2].get(), U::live, m[0][0].get(), m[1][1].get());
  arr[0] = arr[1] + 10; arr[1] = add(arr[0], 1); S *q = new S[2]{ add(1, 1), S(2) + 2 }; printf("%d %d %d %d\n", arr[0].get(), arr[1].get(), q[0].get(), q[1].get()); delete[] q; } printf("%d\n", U::live); return 0; }
