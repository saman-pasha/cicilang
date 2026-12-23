extern "C" int printf(const char *, ...);
auto f(int t) { enum E { A, B = 5 }; return t + B; } auto g(int t) { enum E { A, B = 6 } e = B; return e; } auto h(int t) { enum class E { A, B = 6 } e = E::B; return e == E::B; } int gen() { return f(1) + (int)g(2) * 10 + h(3) * 100 + [](int t) { enum { Z = 9 }; return t * Z; }(3) * 1000; }
int main() { printf("%d\n", gen()); }
