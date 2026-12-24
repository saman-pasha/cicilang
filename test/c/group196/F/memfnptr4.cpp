int f(int x) { return x + 1; } int fd(int x, int y = 3) { return x + y; }
struct A { int (&rf)(int); int (*pf)(int); int h() { return rf(3) + pf(4) + (&rf)[0](5) + (*rf)(1); } int l() { auto q = [this] { return rf(3) + pf(3); }; return q(); } }; struct B : A { B() : A{f, f} {} int hb() { return rf(1) + pf(1); } };
template <class T> struct C { T (*pf)(T); static T (*sf)(T); T go(T t) { return pf(t) + sf(t); } }; template <class T> T (*C<T>::sf)(T) = f;
int main() { A a{f, f}; B b; C<int> c{f}; return a.h() - 17 + a.l() - 8 + b.hb() - 4 + c.go(2) - 6; }
