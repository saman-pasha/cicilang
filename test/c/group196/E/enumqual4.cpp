extern "C" int printf(const char *, ...);
namespace n { enum n { t = 11 }; } int E(n::n) { return 1; }
int main() { enum class E { t = 5 }; printf("%d %d\n", (int) E(n::t), n::t + 1); }
