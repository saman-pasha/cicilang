extern "C" int printf(const char *, ...);
int d; struct T { int v; T(int x) : v(x) { if (x == 99) throw 1; } T(const T &o) : v(o.v) {} ~T() { d++; } }; struct Ag { T t; int k; }; struct Ag2 { T a, b; };
struct C1 { T arr[3]; C1() : arr{T(1), T(2), T(99)} {} }; struct C2 { Ag arr[3]; C2() : arr{{1, 1}, {2, 2}, {99, 3}} {} }; struct C3 { Ag2 g; C3() : g{1, 99} {} }; struct C4 { T a; T arr[2]; C4() : a(1), arr{2, 99} {} }; struct C5 { Ag g[2] = {{1, 1}, {99, 2}}; };
struct C6 { Ag arr[3]; C6() : arr{{T(1), 1}, {T(2), 2}, {T(99), 3}} {} }; struct C7 { Ag2 g[2]; C7() : g{{T(1), T(2)}, {T(3), T(99)}} {} };
template <class X> void tr(const char *w) { d = 0; try { X x; } catch (int) { printf("%s d%d\n", w, d); } }
void loc(int k) { d = 0; try { if (k == 0) { Ag a[2] = {{T(1), 1}, {T(99), 2}}; } if (k == 1) { Ag2 a{T(1), T(99)}; } if (k == 2) { T a[3] = {1, 2, 99}; } if (k == 3) { Ag2 *p = new Ag2{T(1), T(99)}; delete p; } if (k == 4) { Ag *p = new Ag[2]{{T(1), 1}, {T(99), 2}}; delete[] p; } } catch (int) { printf("loc%d d%d\n", k, d); } }
int main() { tr<C1>("C1"); tr<C2>("C2"); tr<C3>("C3"); tr<C4>("C4"); tr<C5>("C5"); tr<C6>("C6"); tr<C7>("C7"); for (int i = 0; i < 5; i++) loc(i); return 0; }
