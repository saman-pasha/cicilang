#include <new>
extern "C" int printf(const char *, ...); extern "C" void free(void *);
static char buf[64]; struct Tk { int k; Tk(int a) : k(a) {} }; Tk *mk() { return new (buf) Tk(3); }
int main() { Tk *t = mk(); printf("%d\n", t->k); free(t); return 0; }
