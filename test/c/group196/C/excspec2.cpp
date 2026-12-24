#include <cstdio>
template <class T> struct Q { int m(T); int n(T) noexcept; ~Q(); Q(int) noexcept; };
template <class T> int Q<T>::m(T) { return 1; }
template <class T> int Q<T>::n(T) noexcept { return 1; }
struct S { S() noexcept; ~S(); int a() const noexcept; int a() noexcept(sizeof(int) == 4); static int s(int); friend int fr(S) noexcept; int o(int) const; int o(int) noexcept; };
S::S() noexcept {} S::~S() {} int S::a() const noexcept { return 1; } int S::a() noexcept(sizeof(int) == 4) { return 2; } int S::s(int) { return 1; }
int S::o(int) const { return 1; } int S::o(int) noexcept { return 2; }
int fr(S) noexcept { return 1; }
namespace a { int f(int) noexcept; inline namespace b { int f(int); } } namespace c { int f(int); int f(int); } int f(int);
template <class T> int t(T) noexcept; template <class T> int t(T *); int t(int);
extern "C" int puts(const char *); extern "C" int ec(int) noexcept; extern "C" int ec(int) noexcept { return 1; }
int main() { S s; printf("%d %d\n", s.a(), noexcept(s.a())); }
