// AN UNKNOWN NAME BEFORE A STORAGE WORD, A STRUCT, A PARAMETER (1.6.219)
nosuch static int x = 1;
nosuch inline int f() { return 1; }
nosuch extern int y;
nosuch typedef int T;
nosuch constexpr int z = 2;
nosuch thread_local int w;
static inline nosuch int g() { return 2; }
int k(nosuch int a, const nosuch int b) { return a + b; }
namespace n { nosuch int q = 4; }
extern "C" { nosuch int c1(void); }
nosuch struct S9 { int a; } s9;
nosuch enum E9 { A9 } e9;
unsinged int u = 3;
int main() { nosuch int b = 3; for (nosuch int i = 0; i < 2; i++) b += i; return b + x + f() + z + g() + k(1, 2) + n::q + s9.a; }
