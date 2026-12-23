// a class's value cast to its own class and thrown away (1.6.196)
struct E { int a; E(int); E(const E &); ~E(); }; struct P { int a; }; struct F { int a; F(int); };
E e1(); P p1(); F f1();
void h(E g, P p, F f) {
  (E)g;
  ;
  E{g};
  (E)e1();
  E(e1());
  (P)p;
  ;
  (P)p1();
  P(p1());
  (F)f;
  ;
  F(f1());
  (F)3;
  P{p};
  static_cast<E>(e1());
  static_cast<P>(p);
}
