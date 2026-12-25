extern "C" int printf(const char *, ...);
template <class T> int f1(const T &) { return 1; } template <class T> int f1(T &&) { return 2; }
template <class T> int f2(T &) { return 0; } template <class T> int f2(const T &) { return 1; } template <class T> int f2(T &&) { return 2; }
struct S { template <class T> int f3(const T &) { return 1; } template <class T> int f3(T &&) { return 2; } };
struct C { int k; }; C mk() { return C(); }
int main() { int i = 0; const int c = 1; C o; const C co{2}; printf("%d%d%d ", f1(i), f1(c), f1(3)); printf("%d%d%d ", f2(i), f2(c), f2(3)); printf("%d%d%d ", S().f3(i), S().f3(c), S().f3(3)); printf("%d%d%d ", f1(o), f1(co), f1(mk())); printf("%d%d%d\n", f2(o), f2(co), f2(mk())); }
