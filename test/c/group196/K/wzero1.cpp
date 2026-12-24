#include <cstddef>
struct S { int *p; const char *q = 0; S() : p(0) {} S(int *a) : p(a) {} void m(int *a = 0); };
int *f(int *p, void (*fp)(int), int S::*mp) {
  int *a = 0; a = 0; a = NULL; a = nullptr; char *b = NULL;
  if (p == 0) return 0; if (0 != p) return NULL; if (p) return nullptr;
  fp = 0; mp = 0; f(0, 0, 0); f(NULL, nullptr, 0); S s(0); s.m(); s.m(0);
  int *arr[2] = {0, 0}; int *z = (int *)0; int *y = static_cast<int *>(0); int *x{}; int *w = {0};
  int k = 0; bool bb = 0; delete a; const char *t = k ? "a" : 0; void *v = p ? p : 0; int *c = 0L; (void)arr; (void)z;
  return a;
}
