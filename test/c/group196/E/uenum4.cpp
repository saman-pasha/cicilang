// a class's names
// FLAGS: -std=c++20
extern "C" int printf(const char *, ...);
enum class E { t = 5, u }; namespace n { enum class F { p = 8 }; }
struct S { using enum E; int f() { return (int) t; } };
using enum n::F;
int t = 2;
int main() { printf("%d %d %d %d\n", S().f(), (int) S::u, (int) p, t); }
