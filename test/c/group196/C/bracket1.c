// FLAGS: -std=c23
[[gnu::cold]] int a;
int b [[gnu::noinline]];
[[gnu::packed]] int f(int);
int g [[gnu::packed]] (int);
struct [[gnu::cold]] S { int m [[gnu::noinline]]; [[gnu::cold]] int k; };
typedef int T [[gnu::cold]];
[[clang::noinline]] int c;
[[noreturn]] int d;
[[nodiscard]] int e;
[[deprecated]] int h;
int p([[gnu::cold]] int x);
int main(void) { [[gnu::cold]] int l; int l2 [[gnu::noinline]] = 0; return l2; }
