struct A { struct B { int k; constexpr B(int j) : k(j) {} }; static constexpr B b{3}; static constexpr B c = 4; };
struct A2 { struct B { int k; }; static constexpr B b{3}; static constexpr B c = B{4}; static constexpr B d = b; static constexpr int z = b.k; };
struct A4 { struct B { static constexpr int g() { return 1; } }; static constexpr int z = B::g(); };
struct A5 { static constexpr int f() { return 1; } static constexpr int (*p)() = f; static constexpr int t = true ? 3 : f(); static constexpr int r[2] = { 1, f() }; };
struct A6 { static constexpr int f() { return 1; } static constexpr int f(int a) { return a; } static constexpr int z = f(3); };
struct A7 { static int f(); static constexpr int z = f(); };
struct A9 { static constexpr int f(); static constexpr int z = f(); }; constexpr int A9::f() { return 1; }
struct B2 { static constexpr int f() { return 1; } int g() { static_assert(f() == 1); constexpr int k = f(); int a[f()]; switch (k) { case f(): ; } return k + sizeof a; } };
struct B3 { static constexpr int f() { return 1; } inline static const int z = f(); inline static int y = f(); };
int main() { return 0; }
