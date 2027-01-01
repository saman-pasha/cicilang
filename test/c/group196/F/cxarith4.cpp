extern "C" int printf(const char *, ...);
struct B { unsigned a : 3; int b : 4; }; constexpr int f() { B v{}; v.a = 9; v.b = 9; return v.a * 100 + v.b; } constexpr int x = f(); constexpr int g() { B v{1, 2}; v.a += 7; v.b--; v.b -= 10; return v.a * 100 + v.b; } constexpr int y = g();
int main() { printf("%d %d %d %d\n", x, y, f(), g()); return 0; }
