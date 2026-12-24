struct Fo { int a; } fo;
struct C { typedef int D; typedef int *P; struct K { int k; }; };
struct R { int q; };
int i;
auto lam = [] { };
struct Fo fp;
struct S {
  decltype(lam) f;
  decltype(i) g;
  typeof(i) h;
  struct Fo m;
};
union Un { int a; } un;
class Cl { public: int a; } cl;
void par(struct Fo f, const struct Fo *g) {
  int *p = f;
  int *q = g;
}
int main() {
  S s{lam};
  int *p = fo;
  p = un;
  p = cl;
  int *q = &fp;
  int x = s.f;
  int *y = s.g;
  int *z = s.h;
  int *w = s.m;
  R r;
  typename C::P a = r;
  C::P b = 1;
  C::K k;
  int *c = k;
  b = 2;
  decltype(lam) l2 = lam;
  int d = l2;
  struct Fo loc, *lp, la[2];
  int *e = loc;
  int *f = lp;
  int *g = la[1];
  typeof(s.m.a + 1) t = 1;
  int *h = t;
  decltype(sizeof(int)) u = 1;
  int *j = u;
  return fo;
}
struct Q { enum Dir { Up }; void go(); };
void Q::go() {
  Q::Dir x = Up;
  x = 1;
  Dir y = Up;
  y = 2;
}
namespace n { enum Dir { Up }; struct In { int v; };
void g() {
  Dir x = Up;
  x = 1;
  In v;
  int *p = v;
}
}
void h() {
  n::Dir x = n::Up;
  x = 1;
  n::In v;
  int *p = v;
}
