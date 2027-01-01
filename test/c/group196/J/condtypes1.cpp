// a conditional's arms that no type joins, in clang++'s words
struct S { int a; S *n; }; struct D : S { int b; }; struct K { K(int a); int v; private: int pv; }; enum class EC { A }; enum E { E0 }; struct Cv { operator int(); }; struct I;
int f1(int p, S *s, int *q, D *d, void *v, const int *cq, char *c, I *i, S so, K k, EC ec, E e, Cv cv, double dd, D dob) {
  (void)(p ? s : q);
  (void)(p ? s : d);
  (void)(p ? v : q);
  (void)(p ? q : cq);
  (void)(p ? q : c);
  (void)(p ? q : nullptr);
  (void)(p ? q : 0);
  (void)(p ? q : 1);
  (void)(p ? p : q);
  (void)(p ? so : p);
  (void)(p ? k : p);
  (void)(p ? so : k);
  (void)(p ? ec : p);
  (void)(p ? e : p);
  (void)(p ? cv : p);
  (void)(p ? dd : p);
  (void)(p ? dob : so);
  (void)(p ? i : s);
  (void)(p ? "a" : "bc");
  (void)(p ? "a" : 1);
  (void)(p ? "a" : c);
  (void)(p ? so : q);
  return (p ? s : q)->a;
}
