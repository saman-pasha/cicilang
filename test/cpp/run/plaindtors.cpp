// objects of static storage whose class has a destructor and that no constructor makes are destroyed after main, in the reverse of
// their order (1.6.172): a global's braces, one with no initializer, a const one, a member of such a class, an array and an array
// of arrays, a namespace's, a static and an inline one, a static data member defined in its class and out of it, a defaulted
// constructor's, and the static locals when control passed them
#include <cstdio>
int f() { return 6; }
struct Dt { int v; ~Dt() { std::printf("~Dt %d\n", v); } };
struct Hd { Dt d; int w; };
struct W { static Dt sm; static inline Dt si = {21}; };
struct A { A() = default; int v = 3; ~A() { std::printf("~A %d\n", v); } };
struct K { int v; K(int a) : v(a) {} ~K() { std::printf("~K %d\n", v); } };
Dt g0 = {3};
const Dt g1 = {4};
Hd h0 = {{5}, 1};
Dt gz;
Dt W::sm = {20};
A ga;
Dt arr[2] = {{8}, {9}};
Dt arr2[2][2] = {{{11}, {12}}, {{13}, {14}}};
static const Dt cd = {30};
inline Dt gi = {31};
namespace n { Dt g2 = {32}; }
Dt dyn = {f()};
static int pass(int k) { static Dt once = {40}; static Dt zero; static K sk(41); return once.v + zero.v + sk.v + k; }
int main() {
  static Dt loc = {50};
  std::printf("%d %d %d %d %d %d %d %d\n", g0.v, g1.v, h0.d.v, gz.v, W::sm.v, W::si.v, ga.v, arr[1].v);
  std::printf("%d %d %d %d %d %d %d\n", arr2[1][1].v, cd.v, gi.v, n::g2.v, dyn.v, loc.v, pass(1) + pass(2));
  return 0;
}
