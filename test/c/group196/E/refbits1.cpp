// references to const over bit-fields
#include <cstdio>
struct S { unsigned a : 3; int b : 5; }; S g{3, -2}; union U { unsigned f : 4; unsigned w; } u{7}; static union { unsigned bf : 3; unsigned w; }; struct T { union { unsigned k : 5; int z; }; int f() { const unsigned &r = k; k = 1; return r * 10 + k; } };
const unsigned &gr = g.a; const unsigned &gu = bf;
int main() { S s{5, -3}; const unsigned &q = s.a; const int &r = s.b; s.a = 1; s.b = 2; printf("%u %d\n", q, r); bf = 6; const unsigned &x = bf; const long &y = bf; bf = 1; printf("%u %ld %u %u\n", x, y, gr, gu);
  { union { unsigned lf : 3; int lw; }; lf = 5; const unsigned &z = lf; lf = 2; const auto &v = lf; printf("%u %u\n", z, v); auto l = [&z] { return z; }; printf("%u\n", l()); } T t; t.k = 9; printf("%d %u\n", t.f(), u.f); const unsigned &uf = u.f; u.f = 1; printf("%u\n", uf); }
