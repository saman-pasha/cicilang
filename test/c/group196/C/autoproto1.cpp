// 1.6.214: functions declared with a deduced result and defined later, in a namespace and out of their class
auto fact(int n) { if (n < 2) return 1L; return n * fact(n - 1); } auto even(int); auto even(int n) { return n % 2 == 0; } struct R { auto f(int n) { if (n == 0) return 0; return f(n - 1) + 2; } auto g() { return f(2); } static auto s(); }; auto R::s() { return 3u; }
namespace n { auto a(int); auto a(int x) { return x + 1.5; } auto a(char) { return 'c'; } } namespace { auto ec(int); auto ec(int x) { return x; } }
int main() { return fact(5) - 120 + even(4) - 1 + R().f(3) - 6 + R().g() - 4 + R::s() - 3 + (int)n::a(1) - 2 + (n::a('x') != 'c') + ec(2) - 2; }
