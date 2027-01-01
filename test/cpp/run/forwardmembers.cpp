// A MEMBER OF AN XVALUE IS AN XVALUE (1.6.135; [forward]/2, [expr.ref]/6.2): `std::forward<A>(a).val' for an rvalue argument
// binds an rvalue reference result, an `auto &&' and a `decltype(auto)' one, and for an lvalue an lvalue reference
#include <utility>
#include <type_traits>
#include <cstdio>
struct alt { double val; int n; };
template <class A> auto &&t5(A &&a) { return std::forward<A>(a).val; }
template <class A> decltype(auto) t1(A &&a) { return (std::forward<A>(a).val); }
template <class A> decltype(auto) t2(A &&a) { return (std::forward<A>(a).n); }
double &&m1(alt &&a) { return std::move(a).val; }
double &&m2(alt &&a) { return static_cast<alt &&>(a).val; }
int main() {
    alt a{1.5, 4};
    double &&x = t5(std::move(a));
    double &&y = t1(std::move(a));
    double &l = t5(a);
    int &&k = t2(std::move(a));
    l += 1.0;
    std::printf("%g %g %g %g %g %d\n", x, y, l, m1(std::move(a)), m2(std::move(a)), k);
    std::printf("%d %d %d\n", (int)std::is_same_v<decltype(t5(a)), double &>, (int)std::is_same_v<decltype(t5(std::move(a))), double &&>,
                (int)std::is_same_v<decltype(t1(std::move(a))), double &&>);
    return 0;
}
