#include <cstdio>
enum Fix : short { fa = 1 }; enum Lo : unsigned char { la }; enum Pl { pa };
int u(short) { return 7; } int u(int) { return 8; } int v(unsigned char) { return 1; } int v(int) { return 2; } int v(long) { return 3; }
int w(int) { return 4; } int w(unsigned) { return 5; }
struct M { int u(short) { return 7; } int u(int) { return 8; } }; struct K { int k; K(short) : k(1) {} K(int) : k(2) {} };
int main() { M m; short s = 1; printf("%d %d %d %d %d %d %d %d\n", u(fa), u(s), u(pa), v(la), v(fa), w(pa), m.u(fa), K(fa).k); }
