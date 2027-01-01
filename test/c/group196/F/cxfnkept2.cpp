constexpr int one(int k) { return 1 / k; }
constexpr int nz() { return one(0); }
constexpr int two(int k) { int r = 4; r /= k; return r; }
constexpr int nz2() { return two(0) + 1; }
struct K { int v; constexpr K(int a) : v(8 / a) {} constexpr int g() const { return v; } };
constexpr int nz3() { K k(0); return k.g(); }
constexpr int nz4() { int a[2] = {1, 2}; int i = 0; for (; i < 2; i++) { } return a[i - 1]; }
struct S { int v; S(int k) : v(k) {} };
int ov(int k) { S s(k); static int z = 1; goto l; l: return s.v + z; }
constexpr int ov(long k) { return k ? 2 : 1; }
int main() { if (ov(3) + ov(4L) != 6) return 9; return one(1) + two(4) + K(8).g() + nz4() - 5; }
