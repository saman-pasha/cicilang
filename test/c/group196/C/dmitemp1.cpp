struct V { int a = 0, b = 0; constexpr V plus(V o) const { return V{a + o.a, b + o.b}; } };
static_assert(V{1}.plus(V{.b = 4}).b == 4);
static_assert(V{1}.plus(V{}).a == 1);
static_assert(V{1}.plus(V{2}).plus(V{3}).a == 6);
static_assert(V{1}.plus({}).a == 1);
int main() {}
