struct S { int a; }; struct B { int b; }; struct D : B { int d; }; enum E { e0 }; enum class F { f0 };
void u(int i, long l, double d, int *pi, const int *pci, char *pc, void *pv, B *pb, D *pd, S *ps, const S *pcs, E e, F f, int S::*pm) {
  (void) static_cast<const int &>(l);
  (void) static_cast<int &>(5);
  (void) static_cast<int &&>(i);
  (void) dynamic_cast<D *>(pb);
  (void) dynamic_cast<int *>(pb);
  (void) dynamic_cast<D *>(i);
  (void) (int *) d;
  (void) (double) pi;
  (void) (F) pi;
  (void) (int S::*) i;
  (void) int(pi);
}
