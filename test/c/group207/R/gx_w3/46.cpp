struct M { int k; M(int) {} }; constexpr M w("a"); static_assert(w.k == 3); int f(int x) { return x; } int main() { return f(1) + f(1) + f(1) + f(1) + f(1) + f(1) + f(1) + f(1); }
