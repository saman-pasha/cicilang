int f(int);
int f(int) __attribute__((cold));
int g(int);
int g(int) __attribute__((noreturn));
int h(int);
int h(int) __attribute__((overloadable));
int k(int);
int k(int a) { return a; }
int k(int) __attribute__((visibility("hidden")));
int v; 
extern int v __attribute__((visibility("hidden")));
int s(int a) { return a; }
int s(int) __attribute__((section("abc")));
int t(int);
int t(int) __attribute__((noinline)) __attribute__((aligned(32)));
