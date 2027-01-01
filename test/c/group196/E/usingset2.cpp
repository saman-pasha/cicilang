extern "C" int printf(const char *, ...);
namespace a { template <class T> int f(T) { return 1; } template <class T> int g(T *) { return 3; } int h(int) { return 5; } } namespace b { template <class T> int f(T *) { return 2; } template <class T> int g(T) { return 4; } template <class T> int h(T) { return 6; } }
int m1(int *p) { using a::f; using b::f; return f(1) * 10 + f(p); }
int m2(int *p) { using a::g; using b::g; return g(1) * 10 + g(p); }
int m3(int *p) { using a::h; using b::h; return h(1) * 100 + h(p) * 10 + h('c'); }
int m4(int *p) { using b::h; using a::h; return h(1) * 100 + h(p) * 10 + h('c'); }
int main() { int k = 0; printf("%d %d %d %d\n", m1(&k), m2(&k), m3(&k), m4(&k)); }
