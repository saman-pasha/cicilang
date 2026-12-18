// a global name beside a namespace's and a deeper namespace's of the path's last name (1.6.171): `f', `a::f', `c::a::f' and
// `d::c::a::f' are four functions, each called by its own name from each scope, and so are the records and the objects of one name
extern "C" int printf(const char *, ...);
int f(int);
namespace a { int f(int x) { return x + 100; } int h(int x) { return f(x); } struct S { int v; }; int o = 7; }
namespace c { namespace a { int f(int x) { return x + 400; } int h(int x) { return f(x) + ::a::f(x) + ::f(x); } struct S { long v; }; int o = 8; }
  int k() { return a::f(3); } int k2() { a::S s{5}; return (int)sizeof(s) + a::o + ::a::o; } }
int f(int x) { return x + 200; }
struct S { char v; }; int o = 9;
int g(int x) { return f(x); }
namespace d { namespace c { namespace a { int f(int x) { return x + 800; } } } int k() { return c::a::f(1) + ::c::a::f(1); } }
int main() { a::S s1{1}; c::a::S s2{2}; S s3{3}; printf("%d %d %d %d %d %d %d %d %d %d\n", a::f(1), g(1), c::k(), c::a::f(1), a::h(1), c::a::h(1), c::k2(), (int)(sizeof s1 + sizeof s2 + sizeof s3), o + a::o + c::a::o, d::k()); return 0; }
