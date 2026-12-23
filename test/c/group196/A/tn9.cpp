// the names that a template's definition finds with no using in the program: a base's member in a local class and in a member template,
// the item's own names -- a parameter's, a local's, a binding's, a capture's, a later member's --, a member that offsetof names
#include <cstdio>
#include <cstddef>
struct Base { int basem = 3; int bf() { return 1; } enum { be = 9 }; };
template <class T> int a2(T t) { struct L : Base { int g() { return basem + bf() + be; } }; L l; return l.g() + (int)t; }
template <class T> struct B0 { int hid = 5; int hf() { return 2; } };
struct D1 : B0<int> { template <class U> int g(U u) { return hid + hf() + (int)u; } };
struct Rec { int one; int two; };
template <class T> int c3() { return (int)offsetof(Rec, two) + (int)__builtin_offsetof(T, two); }
template <class T> int owns1(T arg) { int loc = 1; Rec r = {1, 2}; auto [bx, by] = r; auto f = [cap = loc](int in) { return cap + in; }; for (int it = 0; it < 2; ++it) loc += it; return (int)arg + loc + bx + by + f(3); }
template <class T> struct Later { int g() { return after + fn(1); } int after = 1; int fn(int x) { return x; } };
struct Plain { template <class U> int m(U u) { return last + (int)u; } int last = 7; };
int main() { printf("%d %d %d %d %d %d\n", a2(2), D1().g(1), c3<Rec>(), owns1(4), Later<int>().g(), Plain().m(1)); }
