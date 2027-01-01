// an auto of a namespace's function beside a local of its name
extern "C" int printf(const char *, ...);
namespace n { int f(int x) { return x + 1; } }
int main() { int f = 3; auto p = n::f; auto *q = n::f; printf("%d %d %d\n", p(1), q(2), f); }
