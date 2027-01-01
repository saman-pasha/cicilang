extern "C" int printf(const char *, ...);
namespace n { enum n { t = 11 }; }
int ov(n::n) { return 1; }
int ov(int) { return 2; }
int main() { enum class E { t = 5 }; printf("%d %d\n", ov(n::t), n::t + 1); n::n k = n::t; printf("%d\n", k); }
