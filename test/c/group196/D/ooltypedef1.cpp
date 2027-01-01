// members, a constructor, operators, a namespace's function and a class template's members declared by a typedef and defined by its type: each was an undefined reference (1.6.196)
typedef int my_int; typedef unsigned long ulong_t;
int f(my_int); int f(ulong_t); namespace n { int g(my_int); }
struct S { typedef int value; int v; S(value); S(my_int, my_int); int operator()(value) const; static int st(value); int ov(value); int ov(char); virtual int vv(my_int); };
S::S(int a) : v(a) { } S::S(int a, int b) : v(a + b) { }
int S::operator()(int a) const { return a + v; }
int S::st(int a) { return a; }
int S::ov(int a) { return 1; } int S::ov(char a) { return 2; }
int S::vv(int a) { return a; }
int f(int a) { return a; } int f(unsigned long a) { return 7; } int n::g(int a) { return a; }
template <class T> struct D { typedef T vt; T h(vt); int k(my_int); };
template <class T> T D<T>::h(T a) { return a; }
template <class T> int D<T>::k(int a) { return a; }

struct K { typedef const char *str; int a(str, my_int *); int a(my_int &) const; int a(my_int &); static long s(ulong_t, ulong_t); K &operator=(my_int); int v; }; typedef char byte_t;
int K::a(const char *p, int *q) { return *p + *q; } int K::a(int &r) const { return r + 1; } int K::a(int &r) { return r + 2; } long K::s(unsigned long a, ulong_t b) { return (long)(a * b); } K &K::operator=(int k) { v = k; return *this; }
namespace n { namespace m { int h(my_int, byte_t *); int h(byte_t); } } int n::m::h(int a, char *p) { return a + *p; } int n::m::h(char c) { return c; }
extern "C" int printf(const char *, ...);
int main() {
  S a(1), b(2, 3); D<int> d; K k; const K ck = K(); int five = 5; char c = 'c'; k = 6;
  printf("%d %d %d %d %d %d %d %d %d\n", a(1), b.v, S::st(4), a.ov(4), a.ov('c'), a.vv(6), f(3), f(1ul), n::g(8));
  printf("%d %d %d %d %d %ld %d %d %d\n", d.h(9), d.k(10), k.a("a", &five), ck.a(five), k.a(five), K::s(6, 7), k.v, n::m::h(1, &c), n::m::h('b'));
}
