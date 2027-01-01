struct S { int x, y; };
constexpr S e = { 1 / 0, 1 << 40 };
struct Q { const char *p; int n; double d; S s; };
constexpr Q q1 = { "a", 3, 2.0, { 1, 2 } };
constexpr int k = 4;
constexpr Q q2 = { nullptr, k * 2, k, { k, k + 1 } };
constexpr S t[2] = { { k, 1 }, { 2, k << 2 } };
constexpr const char *names[] = { "a", "b" };
extern int ext;
constexpr int *pp[1] = { &ext };
struct P { int *p; int n; };
constexpr P r1 = { &ext, 1 };
constexpr P r2 = { pp[0], 1 };
int f() { constexpr S z = { 1, 2 }; constexpr P y = { &ext, z.x }; return z.x + y.n; }
int main() { return 0; }
