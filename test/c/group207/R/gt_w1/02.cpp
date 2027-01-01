extern "C" int printf(const char *, ...); template <class T> int f(T *&) { return 1; } template <class T> int f(T *) { return 2; } int main() { int x; int *p = &x; printf("%d\n", f(p)); return 0; }
