extern "C" int printf(const char *, ...);
#define A 6
enum { Z0 = A };
#undef A
enum E : char { A = 1, B = 2 }; struct S { int A; E e; enum F { B = 20 }; int g() { return A + B; } };
int par(int A) { { enum { B = 9 }; A += B; } return A + B; }
int lam() { enum E : long { A = 100 }; auto f = [](int B) { E x = A; return (int)(x + B + sizeof(E)); }; auto g = [=](long A) { return (int)A + (int)sizeof(E); }; return f(1) + g(2); }
int sw(int k) { enum E { A = 5, B = 6 }; switch (k) { case A: return 50; case B: { enum E { A = 60 }; return A; } default: return E::B; } }
int lp() { int t = 0; for (int A = 0; A < 3; A++) t += A; enum { A = 40 }; for (int i = A; i < A + 2; i++) { int A = i; t += A; } while (int A = t > 100 ? 1 : 0) { t -= A * 60; } if (int B = A) t += B; return t + A; }
int arr() { enum { N = 3, M = N * 2 }; int a[N] = {1, 2, 3}, b[M]; { enum { N = 5 }; int c[N]; return sizeof(a) / 4 * 100 + sizeof(b) / 4 * 10 + sizeof(c) / 4; } }
int loc() { enum E { A = 11 }; struct L { E e; int m() { return e + A; } int A2(E x = A) { return x; } } l = {A}; S s = {7, ::B}; int r = s.A + s.e; typedef E T; T q = A; return l.m() + l.A2() + r + q; }
template <class T> T tp(T x) { enum E : T { A = 3 }; E e = A; return x * e + sizeof(E); }
int self() { enum { B = B + 5, C2 = B }; int A = B; { int B = A + 1; return A * 100 + B + C2; } }
enum class C : short { P = 1 }; int cl() { enum class C : long { P = 9, R }; C c = C::R; auto f = [&c] { return c == C::R ? (int)C::P : 0; }; return f() + sizeof(C) + (int)::C::P; }
int go() { int n = 0; enum { A = 8 }; again: n += A; if (n < 20) goto again; do { enum { A = 1 }; n += A; } while (n < 26); return n + A; }
int main() { S s = {3, B}; printf("%d %d %d %d %d %d %d %d\n", Z0, s.g(), par(1), lam(), sw(5), sw(6), sw(0), lp()); printf("%d %d %d %ld %d %d %d %d %d\n", arr(), loc(), tp<char>(2), tp<long>(2), self(), cl(), go(), A, B); }
