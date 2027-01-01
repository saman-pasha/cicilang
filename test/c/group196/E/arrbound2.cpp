extern "C" int printf(const char *, ...);
template <class T> struct R { static T k[]; static const char s[]; static int n() { return (int)(sizeof(k) / sizeof(T)); } }; template <class T> T R<T>::k[] = {1, 2, 3, 4}; template <class T> const char R<T>::s[] = "hello";
struct H { static int w[]; static int m[][2]; }; int H::w[] = {1, 2, 3}; int H::m[][2] = {{1, 2}, {3}};
int main() { int s = 0; for (int x : H::w) s += x; for (int x : R<int>::k) s += x; printf("%d %d %d %d %d %d\n", R<short>::n(), (int)sizeof(R<int>::k), (int)sizeof(R<int>::s), R<long>::n(), s, (int)sizeof(H::m)); }
