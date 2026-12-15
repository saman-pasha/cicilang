// members that the program's own header defines out of their class (1.6.149): an inline one, a virtual inline one that only
// the table names, overloads of one name, a namespace's class's, a static one, a constructor and a destructor
#ifndef HDRMEMBERS_H
#define HDRMEMBERS_H
#include <cstdio>
struct Nv { int c; Nv(int k) : c(k) {} inline int a() const; int z() const; int over(int k) const; int over(double d) const; static int twice(int k); };
inline int Nv::a() const { return c + 1; }
inline int Nv::z() const { return c + 2; }
inline int Nv::over(int k) const { return c + k; }
inline int Nv::over(double d) const { return c + (int)(d * 10); }
inline int Nv::twice(int k) { return k * 2; }
struct Ink { int c; Ink(int k); virtual inline int a() const; virtual int b() const; virtual ~Ink() {} };
inline Ink::Ink(int k) : c(k) {}
inline int Ink::a() const { return c + 100; }
inline int Ink::b() const { return c * 7; }
namespace geo { struct Pt { int x, y; int sum() const; }; }
inline int geo::Pt::sum() const { return x + y; }
struct Tick { int n; Tick(int k) : n(k) {} ~Tick(); };
inline Tick::~Tick() { std::printf("~Tick %d\n", n); }
#endif
