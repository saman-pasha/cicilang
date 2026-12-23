// what C++ takes (1.6.203)
#include <cstdio>
struct K { enum { A = 1 } m, n; struct s { int a; } p, *q; int g(); int g(int); typedef int t; static int st; void A2() { enum { A = 9 }; typedef long t; r = A + (int) sizeof(t); } int r; };
struct s { int v; }; int s2; typedef struct s s; int stat; struct stat { int k; };
namespace n { enum { X = 2 }; namespace k { enum { X = 3 }; } } namespace n { enum class c { X }; }
enum { X = 1 }; enum class c1 { X }; enum class c2 { X };
template <class T> int f(T t) { enum { V = sizeof(T) }; { enum { V = 40 }; t += V; } return t + V; }
int g(int); int g(long); int h(int a) { struct h { int a; } x = { a }; for (int i = 0; i < 2; i++) { int j = i; x.a += j; } return x.a; }
int main() {
  K k{}; k.A2(); struct stat z = { 4 }; stat = z.k; extern int s2; using u = int; using u = int; u w = 3;
  auto l = [](int q) { enum { e = 3 }; return [](int q) { enum { e = 4 }; return q + e; }(q) + e; };
  printf("%d %d %d %d %d %d %d %d\n", k.r, stat, n::X, n::k::X, X, f(2), h(5), l(w));
  return 0;
}
