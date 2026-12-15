// declarations that 1.6.148's names met (1.6.148): a friend declared only in its class, called by its argument before its
// definition, in a namespace too, and a friend operator so, and one of a member typedef's type left in its class; a free operator's prototype before its definition; static data
// members that are neither const nor constexpr, an inline one and a class template's, stepped in a constructor; and the
// address of a class's operator delete for a plain `void (*)(void *)'
#include <cstdio>
#include <cstdlib>
#include <new>
struct H { int v; friend int peek(const H &h); friend bool operator==(const H &a, const H &b); friend void bump(H &h) noexcept; };
namespace geo { struct G { int x; friend int gpeek(const G &g); }; }
struct Q { int v; };
bool operator<(const Q &a, const Q &b);
struct Z { typedef long count_t; int z; friend int fy(const Z &, count_t); };
int early() { H a{4}, b{4}; geo::G g{6}; Q p{1}, q{2}; int nx = noexcept(bump(a)); bump(a); return peek(a) * 100 + (a == b) * 10 + gpeek(g) + (p < q) * 1000 + nx * 10000; }
int peek(const H &h) { return h.v; }
bool operator==(const H &a, const H &b) { return a.v == b.v; }
void bump(H &h) noexcept { h.v += 1; }
namespace geo { int gpeek(const G &g) { return g.x + 1; } }
bool operator<(const Q &a, const Q &b) { return a.v < b.v; }
int fy(const Z &z, Z::count_t k) { return z.z + (int)k; }
struct P { static inline int count = 5; P() { ++count; } };
template <class T> struct C { static int made; static int none; C() { made += 2; ++none; } };
template <class T> int C<T>::made = 10;
template <class T> int C<T>::none;
struct A { int v; static void *operator new(std::size_t n) { return std::malloc(n); } static void operator delete(void *p) { std::printf("del\n"); std::free(p); } };
int main() {
    Z zz{3};
    std::printf("%d %d\n", early(), fy(zz, 4));
    P a, b; C<int> c, d; C<long> e;
    std::printf("%d %d %d %d\n", P::count, C<int>::made, C<int>::none, C<long>::made);
    void (*dl)(void *) = &A::operator delete; void *(*nw)(std::size_t) = &A::operator new;
    A *x = new A; delete x;
    std::printf("%d\n", (int)(dl != nullptr && nw != nullptr));
    return 0;
}
