extern "C" int printf(const char *, ...);
namespace a { namespace p { enum class K : unsigned char { a, b, none }; } namespace q { enum class K : unsigned char { c, none }; enum U { u0 = 7, none }; } }
struct C { using Q = a::q::K; enum { r = (int)Q::none }; int k; };
struct C2 { using Q = a::q::K; enum { r2 = (int)Q::none }; int f() { return r2; } };
struct D { enum class E { x = 3, none }; using F = E; static constexpr int v = (int)F::none; };
struct D2 { enum class E { x = 3, none }; using F = E; int f() { return (int)F::none; } };
int main() { printf("%d\n", C::r); printf("%d %d\n", C2::r2, C2().f()); printf("%d\n", D::v); printf("%d\n", (int)D::F::none); printf("%d %d\n", (int)D2::F::none, D2().f()); printf("%d %d\n", (int)D::E::none, (int)D::F::x); return 0; }
