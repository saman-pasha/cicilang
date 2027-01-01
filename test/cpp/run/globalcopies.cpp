// globals of a class with no constructor given a value that the run time makes, copied before main (1.6.72)
#include <cstdio>
struct P { int a; int b; };
P p1{1, 2};
P mk() { return P{5, 6}; }
P p2 = p1;                                  // a copy of another global
P p3 = mk();                                // a call's result
P p4(p1);                                   // by parentheses
static P p5 = p2;                           // a static one, in declaration order
struct Q { P p; int c; P get() const { return p; } };
Q q1{{7, 8}, 9};
Q q2 = q1;                                  // a class with a member function
P p6 = q1.get();
struct E {};
E e1;
E e2 = e1;                                  // an empty one
struct H { E e; int b; };
H h{e1, 3};                                 // a braced list with a global in it
int g = 4;
struct R { int x; int y; };
R r1{g, g + 1};                             // a braced list of values
R r2 = {g * 2, 1};
union U { int i; float f; };
U u1{g};                                    // a union
U u2 = u1;
namespace n { R r3 = r1; }                  // a namespace's
struct K { static R sr; };
R K::sr = r2;                               // a static member's
auto lam = [](int x) { return x + 1; };
decltype(lam) l2 = lam;                     // a closure's copy
int main() {
  std::printf("%d %d %d %d %d %d %d %d %d\n", p2.a, p2.b, p3.a, p4.b, p5.a, q2.p.b, q2.c, p6.a, p6.b);
  std::printf("%d %d %d %d %d %d %d %d %d %d\n", h.b, r1.x, r1.y, r2.x, u1.i, u2.i, n::r3.y, K::sr.x, (int)sizeof(e2), l2(1));
  return 0;
}
