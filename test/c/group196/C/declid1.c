// FLAGS: -r -std=c23
#include <stdio.h>
int g [[gnu::noinline]] (int x) { return x; }
int f(int x) [[gnu::const]];
int f(int x) { return x; }
int a [[maybe_unused]] [3] = {1, 2, 3};
int * [[gnu::unused]] p = a;
int h [[noreturn]] (void); int h2 [[gnu::weak]] (void);
struct S { int m [[maybe_unused]] : 3; int n [[maybe_unused]] [2]; };
int main(void) { int l [[maybe_unused]] [2] = {4, 5}; for (int i [[maybe_unused]] = 0; i < 1; i++) ; printf("%d %d %d %d %d\n", h2 == 0, g(1), f(2), a[1], *p + l[0]); return 0; }
