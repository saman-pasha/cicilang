// each declarator of a namespace's declaration is a name of the namespace, and a named struct, union or enumeration defined in its
// objects' declaration is its type by its name (1.6.172): the file's own objects of the names beside them, an enumeration's fixed
// type at file scope, in a namespace and in a block
#include <cstdio>
int f() { return 6; }
namespace n {
struct S { int v; } s1 = {1}, s2 = {2}, *sp = &s2, sa[2] = {{3}, {4}};
enum E { A, B } e1 = A, e2 = B;
enum class F : char { X, Y } f1 = F::X, f2 = F::Y;
union U { int i; char c; } u1 = {65}, u2 = {66};
decltype(s1) d1 = {7}, d2 = {8};
__typeof__(s1) y1 = {9}, y2 = {10};
const int *p1 = 0, *const p2 = 0, arr[2] = {1, 2};
int g1 = 1, fn(int), g2 = 2;
int fn(int x) { return x + g2; }
extern const int k = 3, three = f() / 2;
int a = 1, b = 2;
enum { P0, Q0 } b1 = P0, b2 = Q0;
struct { int v; } an1 = {21}, an2 = {22};
}
namespace m { extern const int k = 30; int a = 10, b = 20; }
enum class F : char { X, Y } f1 = F::Y;
enum G : short { P = 3 } g = P;
static const struct K { int a, b; } ks[2] = {{1, 2}, {3, 4}}, k1 = {5, 6};
struct S { int v; } s2 = {70};
struct hide { int h; } hide = {13}, other = {14};
int s1 = 71, b = 72, g2 = 73, e2 = 74, u2 = 75, d2 = 76, y2 = 77, three = 78;
int main() {
  enum class L : char { M, N } l1 = L::N, l2 = L::M;
  enum U8 : unsigned char { U1 = 200 } u = U1;
  struct Loc { int q; } lo = {11}, lo2 = {12};
  for (int i = 0; i < 2; i++) { enum W : char { W1 = 7 } w = W1; printf("%d %d\n", w + i, (int)sizeof(w)); }
  printf("%d %d %d %d %d\n", n::s1.v, n::s2.v, n::sp->v, n::sa[1].v, n::e2);
  printf("%d %d %d %d %d %d %d\n", (int)n::f2, (int)sizeof(n::f1), n::u2.c, n::d2.v, n::y2.v, n::arr[1], n::fn(3));
  printf("%d %d %d %d %d %d %d\n", (int)f1, (int)sizeof(f1), g, (int)sizeof(g), ks[1].b + k1.a, s2.v, s1);
  printf("%d %d %d %d %d %d %d %d\n", (int)l1, (int)l2, (int)sizeof(l1), u, (int)sizeof(u), lo.q, lo2.q, n::p2 == 0);
  printf("%d %d %d %d %d %d %d\n", n::k, n::three, n::a, n::b, m::k, m::a, m::b);
  printf("%d %d %d %d %d %d %d\n", b, g2, e2, u2, d2, y2, three);
  printf("%d %d %d %d %d %d\n", n::b1, n::b2, n::an1.v, n::an2.v, hide.h, other.h);
}
