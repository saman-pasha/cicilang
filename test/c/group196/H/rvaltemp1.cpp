// a temporary that a conversion makes of an argument goes to the rvalue reference ([over.ics.rank]/3.2.3; 1.6.214)
extern "C" int printf(const char *, ...);
static void f(const long &) { printf("c "); } static void f(long &&) { printf("r "); }
static void g(const char *const &) { printf("c "); } static void g(const char *&&) { printf("r "); }
static void h(int *const &) { printf("c "); } static void h(int *&&) { printf("r "); }
int main() { int i = 3; long l = 4; const long cl = 5; char b[4] = "ab"; int a[2] = {1, 2}; const char *p = b; f(i); f(l); f(cl); f(5); g(b); g(p); g("x"); h(a); int *q = a; h(q); g(q ? "l" : p); printf("\n"); return 0; }
