extern "C" int printf(const char *, ...);
namespace a { namespace p { enum class K : unsigned char { a, b, none }; } namespace q { enum class K : unsigned char { c, none }; enum U { u0 = 7, none }; } }
struct C { using P = a::p::K; using Q = a::q::K; static constexpr int v0 = (int)Q::none; enum class In { x = 4, none }; static constexpr int v1 = (int)In::none; int d = (int)Q::none; };
template <class T> struct X { using E = typename T::Q; static constexpr int v = (int)E::none; static constexpr E w = E::none; int m() { return (int)E::none; } int z = (int)E::none; enum { r = (int)E::none }; int arr[(int)E::none + 2]; };
template <class T> struct Z { using E = a::q::K; static constexpr int v = (int)E::none; };
template <class T> struct W { static constexpr int v = (int)T::Q::none; };
template <class T> int ft() { using E = typename T::Q; constexpr int k = (int)E::none; return k * 10 + (int)E::none; }
int main() { printf("%d %d %d\n", C::v0, C::v1, C().d); printf("%d %d %d %d %d\n", X<C>::v, (int)X<C>::w, X<C>().m(), X<C>().z, X<C>::r); printf("%d %d\n", Z<int>::v, W<C>::v); printf("%d %d\n", ft<C>(), (int)sizeof(X<C>().arr)); return 0; }
