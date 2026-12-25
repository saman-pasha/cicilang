struct B { int f() & { return 1; } int f() && { return 2; } virtual int g() & { return 3; } virtual int g() && { return 4; } virtual int g() const & { return 5; } }; struct D : B { int g() & override { return 30; } int g() && override { return 40; } int g() const & override { return 50; } };
#include <stdio.h>
int main() { B b; B &r = b; printf("%d %d %d\n", r.f(), static_cast<B &&>(r).f(), B().f()); D d; B &q = d; const B &c = d; printf("%d %d %d %d\n", q.g(), static_cast<B &&>(q).g(), c.g(), D().g()); }
struct O { B b; B &rb; }; B &&mv(B &b) { return static_cast<B &&>(b); } template <class T> int fw(T &&t) { return static_cast<T &&>(t).f(); }
struct Z { Z() { B b; O o{b, b}; O q[2] = {{b, b}, {b, b}}; printf("%d %d %d %d ", static_cast<O &&>(o).b.f(), static_cast<O &&>(o).rb.f(), o.b.f(), static_cast<O &&>(q[1]).b.f()); printf("%d %d %d %d\n", mv(b).f(), fw(b), fw(B()), (true ? mv(b) : B()).f()); } } z;
