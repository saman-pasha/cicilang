struct C1 { int v; C1(int x) : v(x) {} }; template <class T> struct Vt { T t; Vt(T x) : t(x) {} };
template <class T> int f(T &, C1) { return 1; } template <class T> int f(T &&, Vt<int>) { return 2; }
int g(int i) { return f(i, i); }
int h(C1, Vt<int>); int h(Vt<int>, int); int k(int i) { return h(i, i); }
