extern "C" int printf(const char *, ...); extern "C" int puts(const char *);
struct C { int v; C(int x) : v(x) { printf("make %d\n", x); } ~C() { printf("end %d\n", v); } };
inline C &one() { static C c(1); return c; }
int two(int x) { static C c(x); static int n = x * 2; return c.v + n++; }
template <class T> T three(T x) { static C c(3); return x + c.v; }
#ifndef __cpp_threadsafe_static_init
#define HOW "plain"
#else
#define HOW "safe"
#endif
int main() { puts(HOW); one().v = 7; printf("%d %d %d %d\n", one().v, two(4), two(5), three(2)); return 0; }
