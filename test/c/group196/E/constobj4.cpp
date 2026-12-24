// what is no constant, and a false assertion's requirement over an element, a pointer and a reference
struct S { int a; constexpr S(int x) : a(x) {} };
constexpr S kc[2] = {1, 2};
static_assert(kc[1].a == 3, "");
constexpr int z[2][2] = {{1, 2}, {3, 4}};
static_assert(z[1][1] == 5, "seen");
constexpr const int *p = &z[1][0];
static_assert(*p == 4);
constexpr const S *ps = &kc[1];
static_assert(ps->a + 1 == 4, "");
constexpr const int *q = nullptr;
static_assert(q, "");
constexpr const int &r = z[0][1]; static_assert(r == 3, "");
static_assert(0, "");
