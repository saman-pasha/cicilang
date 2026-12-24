extern "C" int printf(const char *, ...);
struct W { int k; }; template <class T> int operator,(T a, W w) { return 1000 + w.k; } void nothing() {}
struct G { int k; template <class T> int operator,(T a) { return k * 2; } };
int main() { W w{4}; G g{8}; printf("%d %d\n", (nothing(), w).k, (3, w)); printf("%d\n", (g, 1)); (g, nothing()); }
