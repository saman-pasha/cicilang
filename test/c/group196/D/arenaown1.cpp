#include <new>
extern "C" int printf(const char *, ...);
struct Tk { int k; double v; Tk(int a, double b) : k(a), v(b) {} };
class Ar { char *b; unsigned long n, u = 0; public: Ar(char *p, unsigned long k) : b(p), n(k) {} void *get(unsigned long s) { unsigned long p = u; if (p + s > n) return nullptr; u = p + s; return b + p; }
  Tk *mk(int k) { void *p = get(sizeof(Tk)); return p ? new (p) Tk(k, 1) : nullptr; } int *mi(int k) { return new (get(sizeof(int))) int(k); } template <class T, class... A> T *make(A... a) { void *p = get(sizeof(T)); return ::new (p) T(a...); } };
int main() { alignas(16) char buf[256]; Ar a(buf, sizeof buf); Tk *t = a.mk(4); int *i = a.mi(5); Tk *u = a.make<Tk>(6, 2.5); printf("%d %d %d\n", t->k, *i, u->k); }
