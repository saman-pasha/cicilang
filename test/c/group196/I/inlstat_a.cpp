// a static local with a drop in an inline function, a template's instance and a class's member, in two units: one object, dropped once (1.6.214)
#include "inlstat.h"
int main() { cnt(5); tcnt(3); K k; k.go(1); int o = other(); printf("%d %d %d %d\n", o, cnt(1), tcnt(2), k.go(4)); return 0; }
