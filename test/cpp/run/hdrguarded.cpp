// The program's own headers as the run kept them (1.6.72): a header whose guard the file defined first, beside the file's own
// definition of its function, which the desugaring took twice
#define G_H
#include "hdrguarded_g.h"
int gf(int x) { return x + 2; }
int main() { return gf(1) - 3; }
