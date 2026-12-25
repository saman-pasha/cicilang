int f1() { int s = 0; for (int x : { 1, 2, 3 }) s += x; return s; }
int f2() { for (auto x : { 1, 2 }) if (x) return 1; return 0; }
template <class T> int f3(T t) { int s = 0; for (T x : { t, t }) s += x; return s; }
int f4() { for (auto x : { 1, 2.5 }) return 1; for (auto &x : { }) return 2; return f3(1); }
struct P { int a, b; }; int f5(P p) { for (P x : { p, p }) return x.a; for (P x : { { 1, 2 } }) return x.a; for (auto x : { P{ 1, 2 } }) return x.a; return 0; }
