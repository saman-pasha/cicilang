struct O { signed char v; };
struct V { int a = 0, b = 0; constexpr O cmp(const V &o) const { return O{(signed char)(a - o.a)}; } };
constexpr V x{1}, y{2};
static_assert(V{1}.cmp(y).v == -1);
static_assert(x.cmp(V{2}).v == -1);
int main() {}
