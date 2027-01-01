// abs of an enumeration, whose integer type is unsigned where no value is negative (1.6.196)
#include <cstdlib>
enum F { f1 }; enum G { g1 = -1, g2 }; enum H : int { h1 }; enum I : unsigned char { i1 }; F f; G g; H h; I i;
int main() { return abs(f1) + abs(f) + abs(g1) + abs(g) + abs(h1) + abs(h) + abs(i1) + abs(i); }
