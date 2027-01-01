template <class T> int p(T) { return 1; }
template <> int p<int>(int) = delete;
template <class T> int q(T, T) = delete;
template <> int q<int>(int, int) { return 1; }
struct A { int v; };
template <class T> T r(const T &) { return T(); }
template <> A r<A>(const A &) = delete;
int main() { q(1L, 2L); A a; r(a); return p(1); }
int w(char *);
template <class T> int w(T) { return 1; }
template <> int w<int>(int) = delete;
template <class T, int N> int z(T) { return N; }
template <> int z<int, 3>(int) = delete;
template <class T> int zz(T t) { return w(t); }
struct M { template <class T> int m(T) { return 1; } template <class T> static int s(T) { return 1; } };
template <> int M::m<int>(int) = delete;
template <> int M::s<int>(int) = delete;
int k() { M m; m.m('a'); m.m(1); M::s(2); return w(1) + z<int, 3>(1) + zz(2) + p<int>(3); }
