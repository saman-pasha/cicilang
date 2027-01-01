template <class T> struct A { static_assert(sizeof(T) == 4, "four"); T t; };
template <class T> struct P { virtual int f(); };
template <class T> struct Q : P<T> { int f() override; int g() override; };
template <class T> int h(T *k) { A<T> x; return 0; }
template <class T> struct V { T *a; int sz() { return sizeof(A<T>); } int m() { Q<T> q; return 0; } };
template <class T> int h2(T *k) { return h(k + 1); }
int u1(V<short> *k, char *c) { return k->sz() + ::h(c); }
int u2(V<short> *k, bool *c) { return ::h2(c); }
int u3(V<short> *k, bool *c) { return k->m(); }
int main() { return 0; }
