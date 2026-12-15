// the program's templates' instances, friends, a class's own allocation functions, its static data members and a
// namespace's objects by clang++'s Itanium names (1.6.148): declarations with asm labels name the symbols that clang++ gives
// them, so a definition by another name is an undefined symbol at the link -- a function template's instance, made by a call
// and by an explicit instantiation, a class template's explicit instantiation, which makes the members that nothing calls,
// a hidden friend and a friend declared only in its class, called before its definition, a class's operator new and
// delete, named by their symbols, a static data member and a namespace's objects; the local classes' and closures' are test/cpp/link/locals.cpp's
#include <cstdio>
#include <cstdlib>
#include <new>
template <class T> T twice(T x) { return x + x; }
template long twice<long>(long);
template <class T> struct Box { T v; T get() const { return v; } T dbl() const { return v + v; } };
template struct Box<short>;
struct H { int v; friend int peek(const H &h) { return h.v * 10; } friend int poke(H &h); };
int early(H &h) { return poke(h); }
int poke(H &h) { return ++h.v; }
struct A { int v; static int made; static void *operator new(std::size_t n) { ++made; return std::malloc(n); } static void operator delete(void *p) { --made; std::free(p); } };
int A::made = 0;
namespace geo { int hv = 11; struct S { static int k; }; int S::k = 7; }
extern "C" int c_twice_i(int) __asm__("_Z5twiceIiET_S0_");
extern "C" long c_twice_l(long) __asm__("_Z5twiceIlET_S0_");
extern "C" short c_box_dbl(const Box<short> *) __asm__("_ZNK3BoxIsE3dblEv");
extern "C" int c_peek(const H *) __asm__("_Z4peekRK1H");
extern "C" int c_poke(H *) __asm__("_Z4pokeR1H");
extern "C" void *c_a_new(std::size_t) __asm__("_ZN1AnwEm");
extern "C" void c_a_delete(void *) __asm__("_ZN1AdlEPv");
extern "C" int c_a_made __asm__("_ZN1A4madeE");
extern "C" int c_geo_hv __asm__("_ZN3geo2hvE");
extern "C" int c_geo_k __asm__("_ZN3geo1S1kE");
int main() {
    H h{4};
    std::printf("%d %ld %d %ld\n", twice(3), twice(4L), c_twice_i(5), c_twice_l(6));
    Box<short> b{7};
    std::printf("%d %d %d\n", b.get(), c_box_dbl(&b), (int)sizeof(Box<short>));
    std::printf("%d %d %d %d %d\n", peek(h), c_peek(&h), early(h), c_poke(&h), h.v);
    A *p = new A; int m = A::made; c_a_made += 5; int m2 = A::made; delete p;
    void *(*volatile nw)(std::size_t) = &c_a_new; void (*volatile dl)(void *) = &c_a_delete;
    std::printf("%d %d %d %d %d %d\n", m, m2, A::made, c_a_made, (int)(nw != nullptr), (int)(dl != nullptr));
    geo::hv += 1; geo::S::k += 2;
    std::printf("%d %d %d %d\n", geo::hv, c_geo_hv, geo::S::k, c_geo_k);
    return 0;
}
