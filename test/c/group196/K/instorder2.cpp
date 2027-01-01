template <class T> int in(T a) { T x = 300; return a + x; }
template <class T> constexpr int ce(T a) { T x = 301; return a + x; }
template <class T> decltype(auto) da(T a) { T x = 302; return a + x; }
template <class T> auto tr(T a) -> int { T x = 303; return a + x; }
template <class T> int o(T a) { T w = 401; return ce(a) + in(a) + da(a) + tr(a); }
template <class T> struct S { T v; auto m() { T q = 700; return in((signed char)v) + q; } template <class U> int n(U u) { T e = 500; return in(e) + tr(u); } };
template <class T> int o3(T a) { S<T> s{a}; T y = 800; return s.m() + s.n((signed char)y); }
int main() { return o('a') + o3('c'); }
