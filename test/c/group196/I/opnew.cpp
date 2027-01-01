#include <cstdio>
#include <cstdlib>
#include <new>
struct pool { static int n; static void *operator new(size_t k) { n++; return ::operator new(k); } static void operator delete(void *p) { n += 10; ::operator delete(p); }
  static void again() { void *p = operator new(8); operator delete(p); } };
int pool::n = 0;
int main() { void *raw = operator new(4096); ((char *)raw)[5] = 0x55; operator delete(raw); void *q = operator new[](8); operator delete[](q); pool::again(); printf("ok %d\n", pool::n); return 0; }
