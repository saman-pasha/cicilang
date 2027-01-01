#include <cstdio>
namespace n { struct X { int v; }; void println(X x) { std::printf("n::println %d\n", x.v); } void print(const X *p) { std::printf("n::print %d\n", p->v); } X make() { return X{6}; } namespace in { struct Y { int k; }; int format(Y y) { return y.k * 2; } Y two() { return Y{9}; } } }
typedef n::X TX; using UX = n::X; typedef TX TTX; typedef n::X *PX;
struct D : n::X { }; const TX ctx{11};
int main() { TX a{4}; println(a); UX b{5}; println(b); println(n::make()); println(TX{7}); auto c = n::make(); println(c); TTX d{8}; println(d); PX p = &a; print(p); print(&b); n::in::Y y{3}; n::in::Y z{4}; auto w = n::in::two(); std::printf("%d %d %d %d\n", format(y), format(z), format(n::in::two()), format(w)); println(ctx); }
