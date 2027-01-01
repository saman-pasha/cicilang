struct S { int v; S(int k) : v(k) {} };
struct A { virtual ~A() = default; };
struct D : A { int g() const { return 20; } };
struct T { S s; };
constexpr int f1() { S s(3); return s.v; }
constexpr int f2(int k) { if (k) { S s(3); return s.v; } return 0; }
constexpr int f3() { D d; return d.g(); }
constexpr int f4(S s) { return s.v; }
constexpr S f5() { return S(1); }
constexpr int f6(int a, const S &s, S t) { return s.v; }
struct K { constexpr int m(S s) { S t(1); return 1; } constexpr K(S s) {} constexpr K() {} };
constexpr int f7() { static int k = 1; return k; }
constexpr int f8() { int x; x = 2; return x; }
constexpr int f9(int k) { goto l; l: return k; }
constexpr int f10() { S a[2] = {1, 2}; return 1; }
constexpr int f11() { T t{S(1)}; return 1; }
constexpr int f12(int k) { asm(""); return k; }
constexpr int f13(int k) { thread_local int z = 1; return k; }
constexpr int f14(int k) { try { return k; } catch (...) { return 0; } }
int main() { return 0; }
