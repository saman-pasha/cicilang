// a try's handlers are entered from the calls that may throw: a pointer given back at the body's end, or before a throw, is no leak and no second free
#include <cstdio>
#include <cstdlib>
struct T { int n; T(int k) : n(k) { if (k > 9) throw k; } ~T() {} };
void work(int *p) { if (*p > 2) throw *p; }
void fill(int *p, int k) { p[0] = k; if (k > 2) throw k; }
int a(int k) { T *p = nullptr; try { p = new T(k); int r = p->n; delete p; return r; } catch (int e) { return -e; } }
int b(int k) { int *p = new int(k); try { work(p); } catch (int e) { delete p; return -e; } delete p; return 1; }
int c(int k) { int *p = nullptr, *q = nullptr; try { p = new int(k); q = new int(k + 1); work(p); work(q); delete p; p = nullptr; delete q; q = nullptr; } catch (...) { delete q; delete p; return -1; } return 1; }
int d(int k) { for (int i = 0; i < 3; i++) { int *p = nullptr; try { p = new int(k + i); work(p); delete p; } catch (int e) { delete p; if (e == 4) return e; } } return 0; }
int e(int k) { try { int *p = new int(k); try { work(p); } catch (long) { delete p; throw; } catch (int) { delete p; throw 7L; } delete p; } catch (long l) { return (int) l; } return 0; }
int f(int k) { int *p = nullptr; int r = 0; try { p = new int[4]; fill(p, k); r = p[0]; delete[] p; } catch (int e) { delete[] p; return e * 100; } return r; }
int g(int k) { int *p = new int[4]; int r = 0; try { fill(p, k); r = p[0]; } catch (...) { delete[] p; throw; } delete[] p; return r; }
int h(int k) { int *p = nullptr; int r = 0; try { p = (int *) malloc(4); if (!p) abort(); *p = k; r = *p; free(p); throw 5; } catch (int v) { return v + r; } }
int i() { FILE *f = nullptr; try { f = fopen("/dev/null", "w"); if (!f) throw 1; fputs("x", f); fclose(f); f = nullptr; throw 2; } catch (int e) { return e; } }
int main() { printf("%d %d\n", a(3), a(12)); printf("%d %d\n", b(1), b(4)); printf("%d %d %d\n", c(1), c(2), c(3)); printf("%d %d\n", d(0), d(2)); printf("%d %d\n", e(0), e(5));
  printf("%d %d %d\n", f(1), f(3), g(1)); try { g(4); } catch (int e) { printf("%d\n", e); } printf("%d %d\n", h(2), i()); return 0; }
