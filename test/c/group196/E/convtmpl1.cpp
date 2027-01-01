// a conversion function template whose other parameters have defaults (1.6.219)
extern "C" int printf(const char *, ...);
struct Tg { static const int tag = 1; int v; }; struct T3 { static const int tag = 1; int v, w; };
struct S { template<class T, class = decltype(T::tag)> operator T() const { return T{42}; } }; struct S2 { template<class T, class U = T> operator T() const { return T{43}; } }; struct S3 { template<class T, int N = sizeof(T)> operator T *() const { static T t[N]; return t + N - 1; } };
int f(Tg t) { return t.v; }
int main() { S s; Tg t = s; T3 u = s; S2 s2; Tg w = s2; S3 s3; char *p = s3; Tg x(s); printf("%d %d %d %d %d %d %d\n", t.v, u.v, u.w, w.v, *p, x.v, f(s2)); }
