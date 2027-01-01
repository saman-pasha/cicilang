extern "C" int printf(const char *, ...); template <class T> int f(T *const &) { return 1; } template <class T> int f(T *) { return 2; } int main() { int x; printf("%d\n", f(&x)); return 0; }
