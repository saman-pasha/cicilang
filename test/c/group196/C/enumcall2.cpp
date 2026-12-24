#include <cstdio>
constexpr int sq(int x) { return x * x; }
struct A { enum class F { u = sq(3), v = u * 2 }; enum P { w = sq(2), x }; static constexpr int k = (int)F::v; int arr[(int)F::u]; struct B { enum class F { u = sq(5) }; }; };
template <class T> struct TC { enum class F { u = sq(sizeof(T)) }; enum { w = sq(7) }; };
enum class G : unsigned char { u = sq(4), top = u + 1 }; enum { u = sq(6) }; static_assert((int)G::u == 16 && u == 36 && (int)A::F::u == 9, "");
int main() { printf("%d %d %d %d %d %zu %d\n", (int)A::F::u, (int)A::F::v, A::w, A::x, A::k, sizeof(A), (int)A::B::F::u); printf("%d %d %d %d\n", (int)TC<int>::F::u, (int)TC<char>::F::u, TC<int>::w, (int)G::top + u); return 0; }
