struct P { int x, y; };
struct D1 { int x, y; int s() const; };
void f(double d, P &p, const P &c, D1 u) {
  p = {d, 2};
  p = {1, 2, 3};
  p = {d};
  c = {1, 2};
  P q = P{d, 2};
  P r = P{1, 2, 3};
  D1 v = D1{d, 2};
  D1 w = D1{1, 2, 3};
  u = {d, 2};
  u = {1, 2, 3};
}
P g(double d) { return {d, 1}; }
