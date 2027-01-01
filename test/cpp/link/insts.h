// the declarations that insts_helper.cpp (clang++) and insts_main.cpp (cicilang++) share (1.6.148)
#ifndef INSTS_H
#define INSTS_H
#include <cstddef>
template <class T> T twice(T x);
template <class T> T thrice(T x);
extern template int thrice<int>(int);
extern template double twice<double>(double);
template <class T> struct Cell { T v; static int made; Cell(T x); ~Cell(); T get() const; T dbl() const; };
extern template struct Cell<int>;
template <class T> struct Pair2 { T a, b; static int tag; T sum() const { return a + b; } T diff() const { return a - b; } };
template <class T> int Pair2<T>::tag = 5;
extern template struct Pair2<long>;
struct H { int v; friend int peek(const H &h); friend bool operator==(const H &a, const H &b); friend int poke(H &h); };
struct A { int v; static int made; static void *operator new(std::size_t n); static void operator delete(void *p); };
struct B { int v; static int made; static void *operator new(std::size_t n); static void operator delete(void *p); };
namespace geo { extern int hv; extern int mv; struct S { static int k; static const char *name; }; struct G { int x; friend int gpeek(const G &g); }; }
int helper_side();
#endif
