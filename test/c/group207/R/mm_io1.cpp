template <class T> int in(T a) { T x = 300; return a + x; }
template <class T> struct S { T v; auto m() { T q = 700; return in((signed char)v) + q; } };
template <class T> int o3(T a) { S<T> s{a}; T y = 800; return s.m(); }
int main() { return o3('c'); }
