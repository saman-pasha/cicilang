extern "C" int printf(const char *, ...);
inline int f(int a) { static int n = 1; auto l = [](int k) { return n += k; }; { static int n; n++; auto m = [] { return ++n; }; m(); } return l(a); }
template <class T> T g(T t) { static T s; auto l = [](T k) { return s += k; }; return l(t); }
struct S { int m() { static int z = 5; auto l = [](int k) -> int { static int y; y += k + z; return y; }; return l(1); } };
int main() { static int n = 1; auto i = [] { return ++n; }; printf("%d %d %d %d\n", i(), f(2), g(3L) > 0, S().m()); return 0; }
