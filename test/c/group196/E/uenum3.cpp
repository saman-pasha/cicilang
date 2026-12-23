// the reduction
// FLAGS: -std=c++20
extern "C" int printf(const char *, ...);
enum class E { t = 5, u = 6 };
int t = 9;
int f() { using E::t; return (int) t; }
int g(E e) { switch (e) { using enum E; case t: return 1; case u: return 2; } return 0; }
int main() { int u = 3; { using enum E; printf("%d %d\n", (int)t, (int)u); } printf("%d %d %d %d\n", t, u, f(), g(E::u)); }
