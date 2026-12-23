struct CE { int v; consteval CE(int x) : v(x) {} consteval int get() const { return v; } constexpr int g2() const { return v; } };
extern "C" int printf(const char *, ...);
int main() { constexpr CE k(3); static_assert(k.g2() == 3); printf("%d\n", k.get()); }
