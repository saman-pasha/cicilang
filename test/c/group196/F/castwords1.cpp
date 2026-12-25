struct S { int a; }; struct B { int b; }; struct D : B { int d; }; enum E { e0 }; enum class F { f0 };
typedef int I; typedef void (*Fn)(int);
void g(int);
void t(int i, long l, double d, float fl, int *pi, const int *pci, char *pc, void *pv, const void *pcv, S s, S *ps, D *pd, B *pb, E e, F f, int S::*pm, bool bo) {
  (void) reinterpret_cast<double>(i);
  (void) reinterpret_cast<int>(l);
  (void) reinterpret_cast<long>(i);
  (void) reinterpret_cast<int>(i);
  (void) reinterpret_cast<int>(e);
  (void) reinterpret_cast<E>(i);
  (void) reinterpret_cast<double>(d);
  (void) reinterpret_cast<float>(d);
  (void) reinterpret_cast<int>(d);
  (void) reinterpret_cast<int *>(d);
  (void) reinterpret_cast<int>(pi);
  (void) reinterpret_cast<char>(pi);
  (void) reinterpret_cast<bool>(pi);
  (void) reinterpret_cast<double>(pi);
  (void) reinterpret_cast<char *>(pci);
  (void) reinterpret_cast<long *>(pi);
  (void) reinterpret_cast<int *>(pcv);
  (void) reinterpret_cast<Fn>(pv);
  (void) reinterpret_cast<int *>(nullptr);
  (void) reinterpret_cast<long>(nullptr);
  (void) reinterpret_cast<double S::*>(pm);
  (void) reinterpret_cast<long>(pm);
  (void) reinterpret_cast<I>(l);
  (void) reinterpret_cast<int &>(5);
}
