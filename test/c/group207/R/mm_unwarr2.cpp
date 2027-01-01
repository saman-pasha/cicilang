extern "C" int printf(const char *, ...);
int d, n, at; struct T { int v; T() : v(++n) { if (n == at) throw 1; } T(int x) : v(x) { if (x == 99) throw 1; } T(const T &o) : v(o.v) { if (++n == at) throw 2; } ~T() { printf("~%d ", v); d++; } }; struct Ag { T t; int k; };
struct C1 { T arr[4]; C1() {} }; struct C2 { T arr[2][2]; C2() : arr{{T(1), T(2)}, {T(3), T(99)}} {} }; struct C3 { T a; T arr[3]; T b; C3() : a(7), arr{T(8), 9}, b(99) {} }; struct C4 { T arr[3] = {T(1), T(2)}; C4() { throw 3; } }; struct C5 { T arr[3]; C5() : arr() {} }; struct C6 { T a[2]; C6() : a{1, 2} {} C6(const C6 &) = default; };
template <class X> void tr(const char *w, int k) { d = n = 0; at = k; try { X x; printf("made "); } catch (int) { printf("caught "); } printf("%s d%d\n", w, d); }
int main() { tr<C1>("C1", 3); tr<C1>("C1", 0); tr<C2>("C2", 0); tr<C3>("C3", 0); tr<C4>("C4", 0); tr<C5>("C5", 2); d = n = 0; at = 2; C6 q; try { C6 z(q); } catch (int) { printf("copy d%d\n", d); } return 0; }
