extern "C" int printf(const char *, ...);
#include <typeinfo>
template <class F> int call(F f) { return f(); }
inline int f() { auto g = [](auto x) { struct L { int v; int cnt() { static int n; return ++n * 10; } } l{int(x)}; auto h = [] { static int n; return ++n; }; return h() + l.cnt() + call([] { static int n; return ++n * 100; }); }; return g(3) + g(4) + g(2.5) + g('c'); }
int main() { printf("%d %d\n", f(), f()); auto t = [](auto x) { struct Q { decltype(x) a; }; auto l = [](int) {}; printf("%s %s\n", typeid(Q).name(), typeid(l).name()); return sizeof(Q); }; return t('a') + t(2.0); }
