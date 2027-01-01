// `T({...})' of an aggregate and of a class, the list's temporaries walked once; a conditional of `A{}' and `A{'a'}'
extern "C" int printf(const char *, ...);
struct N { int v; N(int x) : v(x + 1) {} };
struct Z { int v = 9; Z() = default; Z(int a, int b) : v(a * b) {} };
struct U { char c; Z z; N n; };
struct Y { Z z; };
struct A0 { char m = 66; };
struct A5 { int a, b; };
struct C { int v = 3; C() {} };
struct B { char m0 = 66; int m1[2]; };
struct A3 { B m0; };
struct UU { U u; int k; };
int one = 1;
int main() {
  U a = U({{}, Z{}, {3}}); UU b{U({0, Z(4, 5), 2}), 5}; U c = U({1, Z(), 3}); Y d = Y({Z{2, 3}}); Y e = Y({Z()});
  printf("%d%d%d %d%d %d %d %d\n", a.c, a.z.v, a.n.v, b.u.z.v, b.u.n.v, c.n.v, d.z.v, e.z.v);
  A0 x = A0({}); A5 y = A5({}); C z = C({}); auto w = A0(A0({}));
  printf("%d %d %d %d\n", x.m, y.b, z.v, w.m);
  printf("%d %d %d %d\n", A3{{1, {2, 3}}}.m0.m1[0], A3{1, 2, 3}.m0.m1[1], A3{{{}, {5}}}.m0.m1[0], A3({{1, {2, 4}}}).m0.m1[1]);
  A0 g = one ? A0{'a'} : A0{}; A0 h = one ? A0{} : A0{'b'}; A5 i = one ? A5{} : A5{1, 2}; auto j = !one ? C{} : C(); A0 k = one ? A0{'c'} : A0();
  printf("%d %d %d %d %d\n", g.m, h.m, i.b, j.v, k.m);
  return 0;
}
