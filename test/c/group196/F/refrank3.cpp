extern "C" int printf(const char *, ...);
template <class T> int a(const T *) { return 1; } template <class T> int a(T &&) { return 2; } 
template <class T> int b(const T *) { return 1; } template <class T> int b(T &&) { return 2; } template <class T, int N> int b(const T (&)[N]) { return 3; }
template <class T> int c(T *) { return 1; } template <class T> int c(const T &) { return 2; }
template <class T> int d(T &&) { return 2; } template <class T, int N> int d(const T (&)[N]) { return 3; }
template <class T> int e(const T &) { return 2; } template <class T, int N> int e(const T (&)[N]) { return 3; } template <class T, int N> int e(T (&)[N]) { return 4; }
int main() { int i = 0; const int *pi = &i; int ar[2] = {}; const int car[2] = {}; printf("%d%d%d%d\n", a(pi), a(&i), a(ar), a(car)); printf("%d%d%d\n", b(pi), b(&i), b(ar)); printf("%d%d%d%d\n", c(pi), c(&i), c(ar), c(car)); printf("%d%d%d\n", d(pi), d(ar), d(car)); printf("%d%d%d\n", e(pi), e(ar), e(car)); }
