// A TEMPLATE'S NEW OF AN ARRAY TYPE (1.6.219)
extern "C" int printf(const char *, ...);
static int live = 0;
struct S { int v; S() : v(3) { live++; } ~S() { live--; } };
typedef S A2[2];
typedef int I3[3];
template <class U> int one() { auto *p = new U; int r = live; delete[] p; return r; }
template <class U> int two() { auto *p = new U{4, 5}; int r = p[1] + p[2]; delete[] p; return r; }
int main() { int a = one<A2>(); printf("%d %d %d\n", a, live, two<I3>()); return 0; }
