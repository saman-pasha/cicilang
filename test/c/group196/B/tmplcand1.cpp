// a function template's candidates: another shape, two types for one parameter, none (1.6.196)
template <class T> void t(T *p) {}
template <class T> void t2(T a, T b) {}
template <class T> void t2r(const T &a, const T &b) {}
template <class T, class U> void t3(T *a, U b) {}
template <class T> T t4(int) { return T(); }
template <class T> void t5(T) {}
void t5(int, int);
template <class T> void t6(T *, int);
template <class T> void t6(T **);
template <class T> void t7(T &);
struct V { template <class T> void m(T *p) {} template <class T> void m2(T a, T b) {} void f() { m(3); } };
template <class T> void t8(T a, T *b);
template <class T>
void t9(
  T *p);
namespace n { template <class T> void q(T *); }
int main() { return 0; }
void w1() { t(3); }
void w2() { t2(1, 2.5); }
void w2r() { int i = 1; long l = 2; t2r(i, l); }
void w3() { t3(3, 4); }
void w4() { V v; v.m(3); }
void w5() { V v; v.m2(1, 2.5); }
void w6() { t4(3); }
void w7() { t5(1, 2, 3); }
void w8() { t(1, 2); }
void w9() { t6(3); }
void w10() { double d = 1; t(d); t("a"); }
void w11() { float f = 1; t8(1, &f); t9(f); n::q(2); }
void w12() { t2(1, 2); t2(1.5f, 2.5f); char c = 'a'; t2(c, 'b'); const int k = 1; t2(k, 3); unsigned u = 1; t2(u, 3u); t2r("ab", "cd"); }
