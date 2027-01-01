struct A { int a; }; A mk(int); A &mk(long); struct G { A &r; };
int f1() { G *p = new G{mk(1)}; delete p; return 1; }
int f2() { G a[1] = {{mk(1)}}; return a[0].r.a; }
int f3() { auto l = [&r = mk(1)] {}; return 1; }
int f4() { A &c = true ? mk(1) : mk(1); return c.a; }
int f5() { A &c = (f1(), mk(1)); return c.a; }
int f6() { A &c = (mk(1)); return c.a; }
int f7() { static A &c = mk(1); return c.a; }
A &g = mk(1);
int g1(int); int &g1(long); int &&h1 = g1(1L); int &h2 = g1(1); const int &h3 = g1(1); int &&h4 = g1(1); int &h5 = g1(1L);
long &&h6 = g1(1L); const A &h7 = mk(1); A &&h8 = mk(1);
struct B : A {}; B mb(int); B &mb(long); A &i1 = mb(1); A &&i2 = mb(1L); A &i3 = mb(1L); A &&i4 = mb(1);
A &r1() { return mk(1); } A &&r2() { return mk(1L); } A &&r3(A &&a) { return static_cast<A &&>(a); }
void d1(A &); void d1(int); void d2(A &&);
void t() { d1(mk(1)); d2(mk(1L)); d2(mk(1)); d1(mk(1L)); }
