// references to pointers of static storage bound to pointer values, arrays and functions ([dcl.init.ref]/5.4) (1.6.214)
extern "C" int printf(const char *, ...);
int g = 4, ar[2] = {5, 6}; int f(int k) { return k + 1; } int *const &p = &g; int *const &q = ar; const char *const &s = "abc"; int (*const &h)(int) = f; int (*const &h2)(int) = &f; int *&&r = &g; const int *const &cp = &ar[1]; void *const &v = &g; int *const &np = nullptr;
namespace n { int *const &z = ar + 1; }
int main() { static int *const &sp = &g; static int *const &sa = ar; r++; printf("%d %d %s %d %d %d %d\n", *p, q[1], s, h(1), h2(2), *cp, v == &g); printf("%d %d %d %d\n", np == nullptr, *n::z, *sp, sa[0]); }
