// friend functions of a deduced result and friend templates, over private members (1.6.214)
extern "C" int printf(const char *, ...);
class Q { int v_{}; public: Q() = default; explicit Q(int v) : v_(v) {} friend auto operator-(Q a, Q b) { return a.v_ - b.v_; } friend auto twice(const Q &q) { return q.v_ * 2.5; } template <class T> friend T tf(T, Q); };
template <class T> T tf(T t, Q q) { Q c; return t + q.v_ + c.v_; }
template <class R> class U { R v_{}; public: U() = default; explicit U(R v) : v_(v) {} friend auto operator+(U a, U b) { return a.v_ + b.v_; } friend auto operator<(U a, U b) { return a.v_ < b.v_; } };
class C { C() : a(1) {} int a; public: C(int x) : a(x) {} template <class T> friend int mk(T); }; template <class T> int mk(T t) { C c; return t + c.a; }
int main() { Q i(1); printf("%d %.1f %d %.1f\n", i - Q(3), twice(Q(3)), tf(4, Q(5)), tf(0.5, Q(2))); U<int> a(4); U<double> b(1.5); printf("%d %.1f %d\n", a + U<int>(5), b + b, a < U<int>(5)); printf("%d\n", mk(6)); }
