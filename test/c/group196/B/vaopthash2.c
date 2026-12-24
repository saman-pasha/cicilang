// a chained comparison that __VA_OPT__ writes still is one, and a format through it (1.6.205)
int printf(const char *, ...);
#define CH(a, ...) (a __VA_OPT__(< __VA_ARGS__))
#define NS(a, ...) (#__VA_OPT__(a < __VA_ARGS__ < 3)[0] < a < 3)
#define NV(a, ...) (a __VA_OPT__(< 3) < 5)
#define LOG(f, ...) printf(f __VA_OPT__(,) __VA_ARGS__)
int f(int a, int b) { return CH(a, b < 3); }
int g(int a, int b) { return NS(a, b); }
int h(int a) { LOG("%s\n", a); LOG("%d\n"); return a; }
int k(int a) { return NV(a); }
int m(int a) { return NV(a, 1); }
