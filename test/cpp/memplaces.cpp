// A MEMORY BUILTIN'S SIZE WARNING IN C++ NAMES THE BUILTIN WHEREVER THE CALL STANDS, for the driver gate (1.6.167): a function
// template's instance, a member function, a lambda's body, a loop's body and a global's initializer
extern "C" { void *memcpy(void *, const void *, unsigned long); }
struct R { int a, b; };
template <class T> void cp(T *d, const T *s) { __builtin_memcpy(d, s, sizeof d); }
struct K { R r; void z(R *q) { __builtin_memset(q, 0, sizeof q); } };
R g1;
void *gp = __builtin_memcpy(&g1, &g1, sizeof &g1);
void f(const char *s, char *b, R *r, R *q, int n) {
  for (int i = 0; i < n; i++) __builtin_memcpy(b, s, sizeof s);
  auto l = [](R *x, R *y) { __builtin_memmove(x, y, sizeof x); };
  l(r, q);
  cp(r, q);
  memcpy(r, q, sizeof(R *));
}
