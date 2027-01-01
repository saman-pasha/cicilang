#include <array>
#include <optional>
#include <string>
#include <tuple>
#include <utility>
#include <variant>
#include <vector>
extern "C" int printf(const char *, ...);
struct C1 { int k1 = 0; C1(int x1) : k1(x1) {} C1(const C1 &o1) : k1(o1.k1) { printf("copy "); } C1(C1 &&o1) : k1(o1.k1) { o1.k1 = -1; printf("move "); } C1 &operator=(const C1 &o1) { k1 = o1.k1; printf("copy= "); return *this; } C1 &operator=(C1 &&o1) { k1 = o1.k1; o1.k1 = -2; printf("move= "); return *this; } };
int go1() { using V1 = std::variant<int, C1>; V1 a1 = C1(1), b1 = C1(2); printf("| "); a1 = std::move(b1); printf("| "); V1 c1 = 3; c1 = std::move(a1); printf("| "); V1 d1 = std::move(c1); printf("| "); d1 = C1(7); printf("| "); V1 e1 = d1; printf("| "); e1 = d1; printf("| %d %d\n", std::get<C1>(e1).k1, std::get<C1>(a1).k1);
  std::variant<int, std::vector<int>> p1 = std::vector<int>{1, 2}, q1 = 4; q1 = std::move(p1); printf("%zu %zu\n", std::get<1>(q1).size(), std::get<1>(p1).size()); return 0; }
struct C2 { int k2 = 0; C2(int x2) : k2(x2) {} C2(const C2 &o2) : k2(o2.k2) {} }; using A2 = std::array<C2, 2>; int f2(A2 a2) { return a2[0].k2 + a2[1].k2; }
int go2() { A2 a2{1, 2}; return f2(a2) - 3; }
struct C3 { int k3 = 0; C3(int x3) : k3(x3) {} C3(const C3 &o3) : k3(o3.k3) {} }; using A3 = std::array<C3, 2>; int f3(A3 a3) { return a3[0].k3 + a3[1].k3; }
int go3() { return f3(A3{1, 2}) - 3; }
struct C4 { int k4 = 0; C4(int x4) : k4(x4) {} C4(const C4 &o4) : k4(o4.k4) {} }; using A4 = std::array<C4, 2>; int f4(A4 a4) { return a4[0].k4 + a4[1].k4; }
int go4() { return f4(A4{{1, 2}}) - 3 + f4({1, 2}) - 3 + f4(A4{C4(1), C4(2)}) - 3; }
struct C5 { int k5 = 0; C5(int x5) : k5(x5) {} C5(const C5 &o5) : k5(o5.k5) {} }; struct A5 { C5 e5[2]; }; int f5(A5 a5) { return a5.e5[0].k5 + a5.e5[1].k5; }
int go5() { return f5(A5{1, 2}) - 3 + f5(A5{{1, 2}}) - 3 + f5({1, 2}) - 3; }
struct C6 { int k6 = 0; C6(int x6) : k6(x6) {} }; using A6 = std::array<C6, 2>; int f6(A6 a6) { return a6[0].k6 + a6[1].k6; }
int go6() { return f6(A6{1, 2}) - 3; }
struct C7 { int k7 = 0; C7(int x7) : k7(x7) {} C7(const C7 &o7) : k7(o7.k7) { printf("cc "); } C7(C7 &&o7) : k7(o7.k7) { o7.k7 = -1; printf("mc "); } C7 &operator=(const C7 &o7) { k7 = o7.k7; printf("ca "); return *this; } C7 &operator=(C7 &&o7) { k7 = o7.k7; o7.k7 = -2; printf("ma "); return *this; } };
template <class T7> void t7(const char *n7, T7 x7, T7 y7) { printf("%s: ", n7); x7 = y7; printf("| "); x7 = std::move(y7); printf("| "); T7 z7 = x7; printf("| "); T7 w7 = std::move(x7); printf("| "); z7 = w7; printf("\n"); }
int go7() { using O7 = std::optional<C7>; t7<O7>("opt", O7(C7(1)), O7(C7(2))); t7<O7>("opt0", O7(), O7(C7(2))); using A7 = std::array<C7, 2>; t7<A7>("arr", A7{1, 2}, A7{3, 4}); using P7 = std::pair<C7, int>; t7<P7>("pair", P7(1, 2), P7(3, 4)); using U7 = std::tuple<C7, int>; t7<U7>("tup", U7(1, 2), U7(3, 4)); return 0; }
int main() {
  printf(" = %d\n", go1());
  printf(" = %d\n", go2());
  printf(" = %d\n", go3());
  printf(" = %d\n", go4());
  printf(" = %d\n", go5());
  printf(" = %d\n", go6());
  printf(" = %d\n", go7());
}
