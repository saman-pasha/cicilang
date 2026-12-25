#include <tuple>
#include <utility>
struct B { int a; }; struct D : B { int b; }; struct D2 : B { }; struct Pr { int a; private: int b; }; struct Pt { protected: int c; };
struct An { int a; struct { int x; }; }; struct Au { union { int x; float y; }; }; union Un { int a; int b; }; struct Em { };
struct B2 { int z; }; struct D3 : B, B2 { }; struct D4 : private B { };
void f(D d, D2 d2, Pr p, Pt t, An an, Au au, Un u, Em e, D3 d3, D4 d4, int *q, const D2 &r, std::tuple<int, char> tp, std::pair<int, int> pr) {
  auto [a, b] = d;
  auto [a1] = d2;
  auto [a2, a3] = d2;
  auto [b1, b2] = p;
  auto [c1] = t;
  auto [u1] = u;
  auto [m1] = e;
  auto [n1, n2] = d3;
  auto [p1] = q;
  const auto &[r1, r2] = r;
  auto [t1] = tp;
  auto [t2, t3, t4] = pr;
  auto [i1, i2] = 1.5;
  auto [g1] = nosuch;
}

int fb(int p, D2 a) {
  auto [m, o] = a;
  return p + m;
}
int gb(D2 t) { auto [x] = t; auto &[y, z, w] = t; int q[2]; auto [q1] = q; auto [r1, r2] = 5; return x; }
int hb(int p, D2 *t) { auto &[a, b] = t; for (auto [c, d] : "ab") { } return a; }
