#include <cstdio>
extern "C" int f(int x) { return x; }
inline __attribute__((enable_if(true, ""))) int f(int x) { return x + 100; }
int g(int x) __attribute__((enable_if(x > 5, "big")));
int g(int x) { return 1; }
int g(int x) __attribute__((enable_if(x > 5, "big"))) { return 2; }
int sz(void *const p __attribute__((pass_object_size(0)))) { return (int)__builtin_object_size(p, 0); }
int main() { char b[7]; printf("%d %d %d %d\n", f(1), g(3), g(9), sz(b)); }
