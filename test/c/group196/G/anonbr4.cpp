// ... and where the desugaring alone knows the list's type: an assignment, an overloaded function's, a constructor's and a method's argument (1.6.196)
#include <cstdio>
struct S { int a; struct { int b, c; }; int d; };
void p(const S &s) { std::printf("%d %d %d %d\n", s.a, s.b, s.c, s.d); }
void o(S s, int) { p(s); }
void o(S s) { p(s); }
struct C { S m; C(S s) : m(s) {} void f(S s) { p(s); } };
int main() { S s; s = { 1, { 2 }, 4 }; p(s); s = { 1, { 2, 3 }, 4 }; p(s); o({ 1, { 2 }, 4 }); o({ 1, { 2 }, 4 }, 1); C c({ 1, { 2 }, 4 }); p(c.m); c.f({ 1, { 2 }, 4 }); C e{ { 1, { 2 }, 4 } }; p(e.m); }
