// a const aggregate whose member is of a class with a destructor: its constructor runs, and where it is constexpr the object is a constant
extern "C" int printf(const char *, ...);
struct K { int v; K(int x) : v(x) { printf("k%d ", x); } ~K() { printf("~k%d ", v); } };
struct B { K k; };
struct BB { B b; char c; };
const B g0{{3}}; const B g1 = {{4}}; const BB g2{{{5}}, 1}; const B g3{K(6)};
struct D { int v; constexpr D(int x) : v(x * 2) {} constexpr ~D() {} };
struct D0 { int v; constexpr D0(int x) : v(x * 3) {} };
struct H { D d; int k; };
struct H0 { D0 d; int k; };
struct M { D d; constexpr M() : d(3) {} };
struct Q { int z; constexpr ~Q() {} };
constexpr D cd{4}; static_assert(cd.v == 8);
constexpr H ch{{5}, 6}; static_assert(ch.d.v == 10 && ch.k == 6);
constexpr H ca[2] = {{{1}, 2}, {{3}, 4}}; static_assert(ca[1].d.v == 6);
constexpr M gm; static_assert(gm.d.v == 6);
constexpr Q gq[] = {{1}, {2}}; static_assert(gq[1].z == 2);
const H cc{D{2}, 1};
int main() {
  constexpr H l{{7}, 8}; static_assert(l.d.v == 14);
  constexpr H0 l0{{7}, 8}; static_assert(l0.d.v == 21 && l0.k == 8);
  static constexpr H ls{{7}, 8}; static_assert(ls.d.v == 14);
  constexpr H l2[2] = {{{7}, 8}, {D(1), 2}}; static_assert(l2[1].d.v == 2);
  constexpr H l3{D{7}, 8}; static_assert(l3.d.v == 14);
  constexpr Q lq{5}; static_assert(lq.z == 5);
  printf("%d %d %d %d | %d %d %d %d %d\n", g0.k.v, g1.k.v, g2.b.k.v, g3.k.v, ch.d.v, ca[0].d.v, cc.d.v, l.d.v, l2[0].d.v);
  return 0;
}
