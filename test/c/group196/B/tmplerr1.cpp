// an error of a template's text that no parameter touches, with no instance (1.6.214; [temp.res.general]/6.1)
struct S { int v; void m(); void cm() const; int k(int, int = 2); private: int pv; }; struct Q { Q(int); }; struct NC { NC(const NC &) = delete; NC(); };
int g(int); void h(S &); enum class E { a }; enum F { fa }; extern const S cs;
template <class T> void f1(T t) { S s; s.m(1); }
template <class T> void f2(T t) { S s; s.k(); }
template <class T> void f3(T t) { S s; s.pv = 1; }
template <class T> void f4(T t) { cs.m(); }
template <class T> void f5(T t) { Q q; }
template <class T> void f6(T t) { NC a; NC b = a; }
template <class T> void f7(T t) { int i = 0; i = "abc"; }
template <class T> void f8(T t) { S s = 3; }
template <class T> void f9(T t) { E e = 1; }
template <class T> void f12(T t) { S s; if (s) return; }
template <class T> void f13(T t) { S s, s2; s + s2; }
template <class T> void f14(T t) { h(S()); }
template <class T> void f15(T t) { int &r = 3; }
template <class T> void f17(T t) { int a[2] = {1, 2, 3}; }
template <class T> void f19(T t) { g(); }
