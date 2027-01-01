struct S { int v; }; struct U { operator int() const { return 1; } }; struct C { C(int &); void m(int &); void n(int &, int); void n(char *); }; enum E { A };
void g(int &); void h(int &, int); void h(char *); void (*fp)(int &);
struct V { operator int &() const; }; struct W : V {}; struct Sm { void m(int &); };
void f(S s, U u, C c, V v, W w, Sm sm, E e) {
  g(s);
  g(u);
  h(s, 1);
  c.m(s);
  c.m(u);
  c.n(s, 1);
  sm.m(s);
  fp(s);
  fp(u);
  fp(S{1});
  C c1(s);
  int &r = s;
  int &r2 = u;
  g(v); g(w); c.m(v); fp(w); C c2(w); int &r3 = w;
  g(e);
  fp(e);
}
