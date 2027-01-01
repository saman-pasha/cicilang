struct S { const int *p; unsigned long n; constexpr S(const int *q, unsigned long k) : p(q), n(k) { } };
static int x = 3;
constexpr S s(&x, 3);
static_assert(s.n == 3);
static_assert(s.p == &x);
static int a[3];
constexpr S t(&a[1], 2);
static_assert(t.n == 2);
constexpr S u(a + 1, 2);
static_assert(u.n == 2);
static_assert(u.p == t.p);
int main() { static int y; constexpr S v(&y, 4); static_assert(v.n == 4); return s.p == &x && v.p == &y && u.p == a + 1 ? 0 : 1; }
