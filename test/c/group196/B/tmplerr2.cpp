// ... its statements, names, jumps and labels (1.6.214)
struct S { int v; void m(); void cm() const; int k(int, int = 2); private: int pv; }; struct Q { Q(int); }; struct NC { NC(const NC &) = delete; NC(); };
int g(int); void h(S &); enum class E { a }; enum F { fa }; extern const S cs;
template <class T> void f10(T t) { int i = 3; *i = 4; }
template <class T> void f18(T t) { int a = {t}; }
template <class T> void f20(T t) { S s; s(); }
template <class T> void f21(T t) { int i; i(); }
template <class T> void f22(T t) { S *p; p.v = 1; }
template <class T> void f23(T t) { switch (1) { case 1: case 1: ; } }
template <class T> void f24(T t) { delete 3; }
template <class T> void f26(T t) { F f = 3; }
template <class T> int f27(T t) { return "a"; }
template <class T> int h1(T t) { int x = "a"; return x; }
template <class T> int h2(T t) { S s; s.nope = 1; return 0; }
template <class T> int h6(T t) { const int k = 1; k = 2; return k; }
template <class T> int h7(T t) { break; }
template <class T> int h8(T t) { int a; int a; return a; }
template <class T> int h9(T t) { int *p = 3.5; return *p; }
template <class T> int h11(T t) { goto L; return 0; }
