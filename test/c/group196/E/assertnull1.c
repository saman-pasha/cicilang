// C23's constexpr pointers are null in a constant, and the values of a failed assertion by their types (1.6.219)
constexpr char c = 'q'; constexpr _Bool b = true; constexpr double d = 2.5; constexpr float f = 0.1f; constexpr unsigned char u = 3; constexpr int *p = nullptr; constexpr void *v = 0; int g; constexpr struct S { int *q; int k; } s = {nullptr, 3};
static_assert(c == 'b');
static_assert(b == false);
static_assert(b == 0);
static_assert(d == 1.5);
static_assert(f == 0.2f);
static_assert(u == 'b');
static_assert(p != nullptr);
static_assert(!b);
static_assert((c) != (char)'q');
static_assert(p);
static_assert(nullptr != nullptr);
static_assert(p == nullptr && !p && p == 0 && v == nullptr);
static_assert(p ? 0 : 1);
static_assert(nullptr == nullptr);
static_assert(s.q == nullptr && s.k == 3);
static_assert(&g != p);
enum { K = !p, J = p ? 4 : 5 };
static_assert(K == 1 && J == 5);
int main(void) { static_assert(p == nullptr); constexpr char *q = nullptr; static_assert(q == nullptr && !q); int *p = &g; static_assert(p == nullptr); return p == q; }
