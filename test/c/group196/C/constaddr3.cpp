// what an earlier initializer reads of a pointer that is a constant: the name of an array, a class's and a namespace's (1.6.214)
extern "C" int printf(const char *, ...);
int early();
int e = early();
int a[2] = {1, 2}; struct S { static int st[2]; }; int S::st[2] = {5, 6}; namespace n { int na[] = {7, 8}; }
int *p = a, *q = S::st, *r = n::na, *s = &a[1];
int early() { return (p != 0) + 2 * (q != 0) + 4 * (r != 0) + 8 * (s != 0); }
int main() { printf("%d %d %d %d %d\n", e, *p, *q, *r, *s); }
