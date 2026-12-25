#include <cstdio>
#include <string>
#include <vector>
typedef int T; namespace n { struct s { int k; s(int a) : k(a) { printf("s%d ", a); } ~s() { printf("~%d ", k); } }; typedef long L; template <class X> struct b { X x; ~b() { printf("b "); } }; }
using namespace n; struct P { int a, b; };
int g(int T) { int a = 2, b = 3; if (a) T * b; if (b) a * T; return T * a; }
int main() {
  int m = 2;
  if (m) T x = 3; else T y = 4;
  if (m) n::s a(1); else n::s c(2);
  while (m--) n::s q(5);
  for (int i = 0; i < 2; i++) b<int> z = { i };
  do P p = { 1, 2 }; while (0);
  if (!m) std::string str = "a"; else std::vector<int> v(3);
  if (1) P *pp = nullptr; else T &rr = m;
  switch (m) case 1: T k;
  printf("%d\n", g(4));
}
