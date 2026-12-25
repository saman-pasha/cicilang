// 1.6.214: an outer object keeps its type where a block of C++ has a typedef of the name
#include <cstdio>
#include <vector>
#include <string>
typedef std::vector<int> V; typedef int T; typedef struct { int a; } U; int f(U u) { return u.a; }
int main() {
  V v{ 1, 2, 3 }; T t = 5; U u = { 4 };
  { typedef std::string V; V s = "in"; v.push_back((int)s.size()); printf("%zu %d\n", v.size(), v.back()); }
  { typedef long long T; T k = 1; t += k; k = t; printf("%d %zu %zu\n", t, sizeof t, sizeof k); { using T = char; T c = (T)300; t += c; } }
  { typedef U *U; U q = &u; q->a++; } { typedef struct { int b, c; } U; U w = { 1, 2 }; u.a += w.c; printf("%zu %zu\n", sizeof u, sizeof(U)); }
  { U *p = &u; typedef char U; U q = 'a'; printf("%d\n", q + p->a); } printf("%d %d\n", f(u), t); return 0; }
