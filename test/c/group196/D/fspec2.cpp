extern "C" int printf(const char *, ...);
typedef int *ip;
template <class T> int f(T) { return 1; }
template <class T> int f(T *) { return 2; }
template <class T> int f(T &, int) { return 3; }
template <> int f(ip) { return 4; }
template <> int f<int>(int) { return 5; }
template <> int f(double *) { return 6; }
template <> int f<char *>(char *) { return 7; }
int main() { int i = 0; double d; char c; float g; printf("%d %d %d %d %d %d\n", f(i), f(&i), f(&d), f(&c), f(&g), f(i, 2)); return 0; }
