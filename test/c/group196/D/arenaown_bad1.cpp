#include <new>
extern "C" int printf(const char *, ...); extern "C" void *malloc(unsigned long); extern "C" void free(void *);
struct Tk { int k; Tk(int a) : k(a) {} }; Tk *mk() { void *p = malloc(sizeof(Tk)); return new (p) Tk(3); } Tk *pl(void *p) { return new (p) Tk(4); }
int main() { Tk *t = mk(); printf("%d\n", t->k); return 0; }
