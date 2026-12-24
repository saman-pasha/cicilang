template <class T> int in(T a) { T x = 300; return a + x; }
template <class T> int out(T a) { int r = in(a); T y = 400; return r + y; }
template <class T> auto au(T a) { T x = 500; return a + x; }
template <class T> int o2(T a) { int r = au(a) + in((signed char)a); T y = 600; return r + y; }
template <class T> struct S { T v; int m() { T q = 700; return in(v) + q; } };
template <class T> int o3(T a) { S<T> s{a}; T y = 800; return s.m() + out((signed char)y); }
int main() { return out('a') + o2('b') + o3('c'); }
