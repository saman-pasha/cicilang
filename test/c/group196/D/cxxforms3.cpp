// two arguments that deduce one parameter differently, and a scalar that only an explicit constructor takes, with no word of the candidates (1.6.196)
template <class T> void f(T, T); template <class T> T p(T *, T);
template <class T> int k(const T &, const T &) { return 1; } template <class T, class U> int k(const T &, U) { return 2; }
void g(int *q) { f(1, 2); p(q, 1); k(1, 2.0); k(1, 2); }
void g1() { f(1, 2.0); } void g2(int *q) { p(q, 'a'); }
