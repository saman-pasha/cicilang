// what a named cast does not convert, in clang++'s words
struct S { int a; S *n; }; struct D : S { int z; }; struct K { K(int a); int v; }; struct I; enum E0 { A0 }; enum class EC { A, B }; typedef int T1; typedef int *IP; void fn(int); typedef void (*FP)(int);
void f1(int p, int *q, S *s, const int *cq, double d, float g, const S *cs, char *c, void *v, I *i, EC e, E0 e0, bool b, FP fp, S r, long l) {
  (void)static_cast<int *>(p);
  (void)static_cast<char *>(q);
  (void)static_cast<int *>(v);
  (void)static_cast<int *>(cq);
  (void)static_cast<S *>(q);
  (void)static_cast<D *>(s);
  (void)static_cast<EC>(p);
  (void)static_cast<EC>(d);
  (void)static_cast<int>(e);
  (void)static_cast<int *>(e);
  (void)static_cast<int *>(0);
  (void)static_cast<int *>(nullptr);
  (void)static_cast<int *>(1);
  (void)static_cast<FP>(v);
  (void)static_cast<void *>(fp);
  (void)static_cast<int *>(e0);
  (void)static_cast<int *>(b);
  (void)static_cast<int *>(c);
}
void f2(int p, int *q, S *s, const int *cq, double d, float g, const S *cs, char *c, void *v, I *i, EC e, E0 e0, bool b, FP fp, S r, long l) {
  (void)reinterpret_cast<int>(1.5);
  (void)reinterpret_cast<int>(p);
  (void)reinterpret_cast<long>(p);
  (void)reinterpret_cast<int>(q);
  (void)reinterpret_cast<long>(q);
  (void)reinterpret_cast<double>(p);
  (void)reinterpret_cast<double *>(d);
  (void)reinterpret_cast<int *>(p);
  (void)reinterpret_cast<int *>(l);
  (void)reinterpret_cast<int *>(cq);
  (void)reinterpret_cast<EC>(p);
  (void)reinterpret_cast<int>(e);
  (void)reinterpret_cast<EC>(e);
  (void)reinterpret_cast<bool>(q);
  (void)reinterpret_cast<int *>(nullptr);
  (void)reinterpret_cast<S>(p);
  (void)reinterpret_cast<int>(r);
  (void)reinterpret_cast<long>(nullptr);
  (void)reinterpret_cast<S &>(p);
  (void)reinterpret_cast<int &>(1);
  (void)reinterpret_cast<FP>(q);
}
void f3(int p, int *q, S *s, const int *cq, double d, float g, const S *cs, char *c, void *v, I *i, EC e, E0 e0, bool b, FP fp, S r, long l) {
  (void)const_cast<int>(p);
  (void)const_cast<int *>(cq);
  (void)const_cast<int *>(p);
  (void)const_cast<char *>(cq);
  (void)const_cast<S *>(cs);
  (void)const_cast<int &>(p);
  (void)const_cast<int &>(1);
  (void)const_cast<const int>(p);
  (void)const_cast<double &>(p);
  (void)const_cast<S>(r);
  (void)const_cast<FP>(fp);
  (void)const_cast<EC>(e);
  (void)const_cast<int *>(q);
  (void)const_cast<long>(q);
  (void)const_cast<const int *>(q);
  (void)const_cast<IP>(cq);
}
