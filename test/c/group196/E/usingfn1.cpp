#include <cmath>
long double abs(long double x) { return x; }
int fabs(float);
float sin(float), cos(float);
namespace n { float sqrt(float x) { return x; } }
extern "C" float exp(float);
static float floor(float x) { return x; }
template <class T> T ceil(T x) { return x; }
int main() { return (int)sin(1.0f); }
