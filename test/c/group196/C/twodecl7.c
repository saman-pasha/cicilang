int f(int);
int f(int) __attribute__((internal_linkage));
int k(int a) { return a; }
int k(int) __attribute__((visibility("hidden")));
int s(int a) { return a; }
int s(int) __attribute__((section("abc")));
int v = 1;
extern int v __attribute__((aligned(16)));
extern int w __attribute__((aligned(16)));
extern int w __attribute__((aligned(32)));
