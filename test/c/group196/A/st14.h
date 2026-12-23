int helper() { return 1; }
static int hs() { return 2; }
inline int hi() { return 3; }
constexpr int hc(int a) { return a; }
template <class T> T ht(T a) { return a; }
int hv = 4;
struct C { int m(); int n() { return 1; } static int s; };
int C::m() { return 2; }
int C::s = 3;
inline int hiv = 3;
namespace nn { int nf() { return 1; } int nv = 2; }
int over(int) { return 1; }
int over(double) { return 2; }
int main() { C c; return hs() + hi() + hc(1) + ht(2) + c.m() + c.n(); }
