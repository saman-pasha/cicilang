// objects that externdef_a.cpp defines with `extern' and an initializer of the run time, read by their Itanium names (1.6.172)
#include <cstdio>
struct Pt { int x, y; };
extern const int dyn;
extern const Pt dp;
namespace n { extern const int nd; }
int main() { printf("%d %d %d\n", dyn, dp.x, n::nd); }
