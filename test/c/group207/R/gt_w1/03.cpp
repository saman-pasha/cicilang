extern "C" int printf(const char *, ...); template <class T> int f(T) { return 1; } template <class T> int f(const T &) { return 2; } int main() { int x = 0; printf("%d\n", f(x)); return 0; }
