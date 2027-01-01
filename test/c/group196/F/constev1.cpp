struct CE { int v; consteval CE(int x) : v(x) {} static consteval int twice(int x) { return 2 * x; } consteval int get(int k) const { return v + k; } };
consteval int sq(int x) { return x * x; }
template <class T> consteval T id(T x) { return x; }
namespace n { consteval int half(int x) { return x / 2; } consteval int bad(int x) { if (x > 3) throw 1; return x; } }
int f1(int a) { return CE::twice(a); }
int f2(int a) { return sq(a); }
int f3(int a) { return id(a); }
int f4(int a) { return n::half(a); }
int f5(int a) { constexpr CE c(3); return c.get(a); }
int f6() { return n::bad(5); }
int g; int f7() { return sq(g); }
int f8() { int k = 3; return sq(k); }
CE f9(int a) { return CE(a); }
int f10(int a) { CE c(a); return c.v; }
int f11() { return sq(3) + CE(4).v + CE::twice(6) + n::half(8) + id(5); }
