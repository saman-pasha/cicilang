#include <cstdio>
#include <pthread.h>
struct S { int a; S(int x) : a(x) { printf("m%d ", x); } ~S() { printf("d%d ", a); } }; int h() { static int k = 100; return ++k; }
thread_local S s(4); thread_local int t = h(); namespace n { thread_local int u = h() * 2; thread_local S v = S(5); } struct M { static thread_local int m; int f() { return ++m; } }; thread_local int M::m = h(); static thread_local S arr[2] = {S(8), 9}; thread_local int plain = 7; thread_local int dep = t + 1;
int use(int t) { return t + ::t; } int sh() { int s = 3; return s + ::s.a; }
void *th(void *) { printf("[ "); s.a++; t += 10; printf("%d %d %d %d %d %d %d ", s.a, t, n::u, n::v.a, M().f(), arr[1].a, dep); int *p = &t; auto &r = s; r.a = 50; printf("%d %d ", *p, s.a); plain++; return nullptr; }
int main() { printf("start "); th(nullptr); printf("]\n"); for (int i = 0; i < 2; i++) { pthread_t x; pthread_create(&x, nullptr, th, nullptr); pthread_join(x, nullptr); printf("]\n"); } printf("%d %d %d %d\n", use(1), sh(), plain, M::m); }
