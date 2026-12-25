// ... and the calls that one of them takes (1.6.214)
#include <cstdlib>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <algorithm>
double f(double); int f(int); long f(long);
void put(const char *); void put(char); void put(int);
extern "C" int cc(long); int cc(char *);
namespace n { int q(long); int q(int); }
using n::q; int q(char);
int main() { f(3); f(2.5f); f('a'); f(3L); put('a'); put("x"); put(0); put(true); std::abs(-3); std::abs(3L); abs(4); std::max(3, 4); std::floor(3); std::pow(2, 3.0f); q(3); q(3L); q('a'); std::strchr("a", 0); cc(3); return 0; }
