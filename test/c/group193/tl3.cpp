extern "C" int printf(const char *, ...);
struct T { T(); ~T(); int v; }; int cnt; T::T() : v(++cnt) {} T::~T() { printf("~%d ", v); }
template <class X> int tt() { thread_local X x; return x.v; } struct W { int m() { thread_local T t; return t.v; } static int s() { static thread_local T t[2]; return t[1].v; } }; inline int in() { thread_local T t; return t.v; }
int lm() { auto l = [] { thread_local T t; return ++t.v; }; l(); return l(); } int cp(int k) { if (k) { thread_local const T t; return t.v; } thread_local T u = T(); return u.v; }
int main() { W a, b; printf("%d ", tt<T>()); printf("%d ", a.m()); printf("%d ", b.m()); printf("%d ", W::s()); printf("%d ", in()); printf("%d ", lm()); printf("%d ", cp(1)); printf("%d ", cp(0)); printf("%d\n", cp(1)); }
