// hidden friends of one name in several classes, a namespace's, a nested class's and each instance's of a class template, and
// several of one name in a class; the instances' and the nested class's by clang++'s symbols (1.6.196)
extern "C" int printf(const char *, ...);
struct A { int k; friend void swap(A &a, A &b) { int t = a.k; a.k = b.k; b.k = t; } friend int area(const A &a) { return a.k; } };
struct B { long k; friend void swap(B &a, B &b) { long t = a.k; a.k = b.k; b.k = t; } friend int area(const B &a) { return (int)a.k * 2; } };
namespace geo { template <class T, int N> struct V { T a[N];
    friend bool operator==(const V &x, const V &y) { for (int i = 0; i < N; i++) if (x.a[i] != y.a[i]) return false; return true; }
    friend V operator+(V x, const V &y) { for (int i = 0; i < N; i++) x.a[i] += y.a[i]; return x; }
    friend void swap(V &x, V &y) noexcept { V t = x; x = y; y = t; }
    friend T dot(const V &x, const V &y) { T s = 0; for (int i = 0; i < N; i++) s += x.a[i] * y.a[i]; return s; }
    struct In { T q; friend T peek(const In &i) { return i.q; } }; };
  struct P { int x; friend void swap(P &a, P &b) noexcept { int t = a.x; a.x = b.x; b.x = t; } friend int dot(const P &a, const P &b) { return a.x * b.x; } }; }
void swap(int &a, int &b) { int t = a; a = b; b = t; }
struct Out { struct Mid { int m; friend int peek(const Mid &x) { return x.m; } }; int o; friend int peek(const Out &x) { return x.o; } };
struct Only { int k; friend int only(Only o) { return o.k; } friend int only(Only o, int i) { return o.k + i; } friend int only(Only o, const char *s) { return o.k - *s; } };
template <class T> int both(T a, T b) { swap(a, b); return dot(a, b); }
int peek_mid(const Out::Mid &) asm("_Z4peekRKN3Out3MidE");
double dot_v(const geo::V<double, 3> &, const geo::V<double, 3> &) asm("_ZN3geo3dotERKNS_1VIdLi3EEES3_");
int main() {
    A a{3}, a2{5}; B b{4}, b2{6}; swap(a, a2); swap(b, b2); printf("%d %ld %d %d\n", a.k, b.k, area(a), area(b));
    geo::V<int, 2> x{{1, 2}}, y{{3, 4}}; geo::V<double, 3> c{{1, 2, 3}}, d{{4, 5, 6}}; geo::P p{3}, q{5}; int i = 1, j = 2;
    swap(x, y); swap(c, d); swap(p, q); swap(i, j);
    printf("%d %d %g %d %d %g\n", x.a[0], x == y, dot(c, d), dot(p, q), i, dot_v(c, c));
    printf("%d %d %g\n", (x + y).a[1], both(p, q), both(c, d)); geo::V<long, 1>::In in{9}; Out o{4}; Out::Mid m{6};
    printf("%ld %d %d %d\n", peek(in), peek(o), peek(m), peek_mid(m)); Only n{3}; printf("%d %d %d\n", only(n), only(n, 4), only(n, "\1"));
}
