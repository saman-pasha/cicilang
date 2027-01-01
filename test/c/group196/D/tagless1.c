struct item { int id; }; enum en { A }; union un { int u; };
void f1(item *p) { p->id = 1; }
item g;
item *f2(void) { return 0; }
struct x { item i; en e; };
int f3(int n) {
  item v;
  v.id = 1;
  item *p = &v;
  un u; en e = A;
  n = sizeof(item);
  p = (item *) p;
  item w[2] = { { 1 }, { 2 } };
  return w[0].id + g.id + zz;
}
