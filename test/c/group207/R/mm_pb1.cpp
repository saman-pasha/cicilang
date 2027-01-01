#include <cstdio>
#include <iostream>
typedef long long num; typedef int *ip; using sh = short; enum col { red, green }; typedef col hue; typedef bool yes;
struct S { long long o; operator long long() const { return o; } }; template <class T> struct fp { T o; explicit operator T() const { return o; } operator col() const { return green; } };
struct Q { int v[2]; operator int *() { return v; } explicit operator bool() const { return v[0] > 1; } }; struct T0 { int a; }; typedef T0 t0; struct D : S { D() { o = 9; } operator T0() const { return T0{4}; } };
struct Z { typedef unsigned long sz; S s; sz f() { return sz(s) + num(s); } }; S mk(int k) { return S{k}; }
struct sb : std::basic_streambuf<char> { off_type pos(pos_type p) { return off_type(p) + std::streamoff(p); } };
int main() { S s{7}; fp<long> l{5}; Q q{{2, 3}}; D d; Z z{{6}}; sb b;
  printf("%lld %lld %d %d %d\n", num(s), num(mk(8)), (int)sh(s), (int)num(l), (int)hue(l)); printf("%d %d %lld %lu %lld\n", *ip(q), (int)yes(q), num(d), z.f(), (long long)b.pos(21)); }
