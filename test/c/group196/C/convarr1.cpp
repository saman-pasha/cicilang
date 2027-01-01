// 1.6.214: a literal for a class whose converting constructor is a template over an array, in a function template's call; a parameter that only a sizeof... of its pack makes dependent
extern "C" int printf(const char *, ...); using size = decltype(sizeof 0);
template <class T> struct ident { using type = T; };
struct Lit { int n; const char *p; template <int M> consteval Lit(const char (&s)[M]) : n(M - 1), p(s) {} };
template <size N> struct Fm { int n = 0; const char *p; template <size M> consteval Fm(const char (&s)[M]) : n(M - 1), p(s) { int holes = 0; for (char c : s) holes += c == '%'; if (holes != int(N)) throw "count"; } };
template <class T> int one(Lit l, const T &t) { return l.n * 10 + int(t); }
template <class... T> int direct(Fm<sizeof...(T)> f, const T &...t) { return f.n * 100 + (int(t) + ... + 0); }
template <class... T> int wrapped(typename ident<Fm<sizeof...(T)>>::type f, const T &...t) { const int a[sizeof...(T) + 1] = {int(sizeof(T))..., 0}; int s = 0; for (int x : a) s += x; return f.n * 100 + s; }
template <class T> int single(typename ident<Fm<sizeof(T) / 4>>::type f, T) { return f.n; } struct Ptr { const char *p; Ptr(const char *q) : p(q) {} }; template <class T> char byptr(Ptr p, T) { return p.p[1]; }
int main() { printf("%d %d %d %d\n", one("abc", 4), direct("% %", 1, 2.5), direct("none"), wrapped("%%%", 'a', 1, 2.0)); printf("%d %c\n", single("%", 3), byptr("xyz", 1)); }
