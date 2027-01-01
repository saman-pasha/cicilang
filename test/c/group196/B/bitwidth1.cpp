/* a bit-field whose width a constexpr function gives (1.6.196) */
constexpr int f8(int c) { return c; }
struct Y { int bf : f8(3); int dm; };
struct Y2 { int bf : f8(3); int dm; int g() { return dm; } };
template <int N> struct K { static constexpr int v = N; };
struct Y3 { int bf : K<3>::v; int dm = 5; };
struct Z { int bf : 3; int dm = f8(300); };
struct W { int bf : f8(3) + 1; int dm = 5; };
int main() { Z zz; W ww; ww.bf = 7; if (zz.dm + ww.dm + ww.bf != 312) return 1; Y y; y.dm = 3; Y2 z; z.dm = 4; return y.dm + sizeof(Y) + z.g() + Y3().dm; }
