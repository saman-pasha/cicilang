extern "C" int printf(const char *, ...);
template <class T> struct D { T a[3]; char c; }; template <class T> struct F { T v; F *n; }; struct Fwd;
int main() { D<int> *p = nullptr; F<long> *q = nullptr; D<char> **r = nullptr; printf("%d %d %d %d %d\n", (int) sizeof(*p), (int) sizeof(*q), (int) sizeof(**r), (int) sizeof(p[0]), (int) sizeof(*q->n)); }
