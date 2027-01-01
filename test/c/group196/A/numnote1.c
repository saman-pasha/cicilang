/* A number that is no constant, in a macro's body: clang's note of each macro that writes it, the outer first; one that the macro is given has none (1.6.218) */
#define Q 0x1.g
#define R(x) 09 + x
#define S 1x2
#define T 1.5z
#define U Q
#define V W(08)
#define W(x) (x + 1)
#include "numnote1.h"
int x = Q;
int z = R(1);
int w = S;
double v = T;
int u = U;
int t = W(08);
int s = V;
int r = HDR;
int main(void) { return R(2) + 1; }
