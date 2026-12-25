struct S { int a; }; struct B { int b; }; struct D : B { int d; }; enum E { e0 }; enum class F { f0 };
void u(int i, long l, double d, int *pi, const int *pci, char *pc, void *pv, B *pb, D *pd, S *ps, const S *pcs, E e, F f, int S::*pm) {
  (void) static_cast<int *>(l);
  (void) static_cast<int *>(pc);
  (void) static_cast<int *>(pci);
  (void) static_cast<int *>(pv);
  (void) static_cast<D *>(pb);
  (void) static_cast<S *>(pb);
  (void) static_cast<long>(pi);
  (void) static_cast<bool>(pi);
  (void) static_cast<int>(f);
  (void) static_cast<F>(i);
  (void) static_cast<F>(e);
  (void) static_cast<F>(d);
  (void) static_cast<F>(pi);
  (void) static_cast<E>(pi);
  (void) static_cast<double>(pi);
  (void) static_cast<int *>(d);
  (void) static_cast<S *>(pcs);
  (void) static_cast<int>(nullptr);
  (void) static_cast<int &>(l);
}
