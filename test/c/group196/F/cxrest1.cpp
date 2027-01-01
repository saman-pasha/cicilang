struct S { int v; constexpr S(int x) : v(1 / x) {} };
constexpr S s1(0);
struct D { int v; D(int x) : v(x) {} };
D d1(3);
int main() { return d1.v; }
