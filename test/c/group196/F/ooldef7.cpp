// unions whose assignment copies their bytes, defaulted in and out of the class (1.6.214)
extern "C" int printf(const char *, ...);
union U { int i; float f; U &operator=(const U &) = default; ~U() {} U() : i(0) {} };
union V { int i; float f; V &operator=(const V &); constexpr V(const V &) = default; constexpr V(int n) : i(n) {} };
V &V::operator=(const V &) = default;
constexpr int cf() { V a(3), b(a); return b.i; }
union Y { int i; long l; constexpr Y(int n) : i(n) {} constexpr Y &operator=(const Y &) = default; }; constexpr int cy() { Y a(3), b(5); a = b; return a.i; }
int main() { U a, b; a.i = 4; b = a; V v(1), w(2); v = w; constexpr int k = cf(), m = cy(); printf("%d %d %d %d\n", b.i, v.i, k, m); }
