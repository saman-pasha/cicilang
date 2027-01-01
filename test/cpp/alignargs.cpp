/* alignargs.cpp: an alignment's argument that clang++ refuses, in its words and its notes, and the forms that it takes, for the
   driver gate (1.6.175): a const integer of a constant initializer is a constant in C++, a variable that is not const says the
   constant evaluation's two notes, a const one of no constant initializer its own, a floating variable none */
enum { E3 = 3, E8 = 8 };
constexpr int K6 = 6;
constexpr int K16 = 16;
int g = 8;
const int c5 = 5;
const int c4 = 4;
double d = 2.0;
const double cd = 4.0;
static int sg = 16;
long lg = 32, lh = 3;
int fn();
const int ci = sg;
struct alignas(3) S1 { int a; };
struct S2 { int b __attribute__((aligned(12))); };
struct alignas(E8) S3 { int c; };
int x1 __attribute__((aligned(E3)));
alignas(K6) int x2;
int x3 __attribute__((aligned(g)));
int x4 __attribute__((aligned(c5)));
alignas(0) int x5;
int x6 __attribute__((aligned(1.5)));
[[gnu::aligned(8589934592)]] int x7;
int x8 __attribute__((aligned(-4)));
int y1 __attribute__((aligned(d)));
int y2 __attribute__((aligned(cd)));
alignas(sg) int y4;
int y5 __attribute__((aligned(lh)));
int y6 __attribute__((aligned("x")));
int y7 __attribute__((aligned(fn)));
int y8 __attribute__((aligned(ci)));
int y9 __attribute__((aligned(lg + 1)));
alignas(K16) int ok1;
int ok2 __attribute__((aligned(c4)));
int ok3 __attribute__((aligned(E8 * 2)));
typedef long LT;
alignas(LT) int ok4;
alignas(S2) int ok5;
alignas(double) int ok6;
int main() { return ok1 + ok2 + ok3 + ok4 + ok5 + ok6; }
