/* abs of an unsigned value over libc++'s overloads (1.6.196) */
#include <cstdlib>
int f(unsigned long u) { return std::abs(u) > 3; }
unsigned char uc; unsigned short us; bool b; long l; long long ll; float fl; double d; short s; enum E : unsigned { e }; enum F { f1 };
int main() { return abs(uc) + abs(us) + abs(b) + (int)abs(l) + (int)abs(ll) + (int)abs(fl) + (int)std::abs(d) + abs(s) + (abs)(3) + abs(f1) + abs((int)3u) + ::abs(-4); }
int g() { return abs(e); }
