// a reference as a template argument in a parameter's type: matched with one of its kind
extern "C" int printf(const char *, ...);
template <class T> struct V { V() {} }; template <class T> const char *n() { return __PRETTY_FUNCTION__; }
template <class T> const char *a(V<const T &>) { return __PRETTY_FUNCTION__; } template <class T> const char *b(V<T &>) { return __PRETTY_FUNCTION__; } template <class T> const char *c(V<T &&>) { return __PRETTY_FUNCTION__; }
template <class T> const char *d(V<const T>) { return __PRETTY_FUNCTION__; } template <class T> const char *e(V<T *&>) { return __PRETTY_FUNCTION__; } template <class T> const char *f(V<T>) { return __PRETTY_FUNCTION__; }
int main() { V<const int &> x; V<int &> y; V<int &&> z; V<const int> w; V<const char *&> u; printf("%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n%s\n", a(x), b(y), b(x), c(z), d(w), e(u), f(x), f(z), f(w)); return 0; }
