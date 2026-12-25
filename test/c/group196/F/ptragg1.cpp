// an aggregate with a pointer made of a braced temporary of its class: the object itself, no owner asked
extern "C" int printf(const char *, ...);
struct K { int v; K(int x) : v(x) {} ~K() {} };
struct N { int v; N(int x) : v(x + 1) {} };
struct Z { int v = 9; Z() = default; Z(int a, int b) : v(a * b) {} };
struct A0 { int *m0 = 0; Z m1; N m2 = N(4); };
struct A1 { int m0[2]; A0 m1 = {0, {}, N(1)}; };
struct A2 { A0 m0; char m1; };
struct B0 { char m0 = 'b'; K m1[2]; int &m2; int m3; };
struct B1 { int *m0; K m1 = K{5}; B0 m2; char m3; };
int g1 = 4;
int main() {
  A1 x{A1{{3}}}; A2 y{A2{A0{&g1, Z(), N(4)}, 'a'}}; A0 z{A0{&g1}}; A0 &&w = A0{&g1, {2, 3}};
  B1 &&r = B1{nullptr, 6, {66, {1, 2}, g1, (6)}, 66}; const B1 &c = B1{&g1, K{7}, {66, {K(8), 2}, g1, 9}};
  printf("%d %d %d %d %d\n", x.m0[0], x.m1.m2.v, *y.m0.m0, z.m2.v, w.m1.v);
  printf("%d %d %d %d %d\n", r.m0 == nullptr, r.m1.v, r.m2.m1[1].v, c.m2.m1[0].v, c.m2.m2);
  return 0;
}
