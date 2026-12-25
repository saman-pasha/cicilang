extern "C" int printf(const char *, ...);
constexpr int sq(int x) { return x * x; }
struct A { static const int n = 3; int c[n]; enum { b = sizeof(c) }; };
struct B { static constexpr int w = 4, h = sq(w) - 1; static const int n = w * h; int c[n]; enum { b = sizeof(c) }; };
struct C { static constexpr int w = sq(3); int c[w]; enum { b = sizeof(c) / sizeof(c[0]), e = sizeof c + 1 }; char q[sizeof(c)]; };
template <int N, class T> struct D { T c[N * 2]; enum { b = sizeof(c) / sizeof(c[0]) }; char x[sizeof(c)]; static constexpr int z = sizeof(c); };
int main() { printf("%d %d %d %d %d\n", A::b, B::b, C::b, C::e, (int) sizeof(C)); printf("%d %d %d\n", D<5, int>::b, (int) sizeof(D<3, short>), D<2, char>::z); }
