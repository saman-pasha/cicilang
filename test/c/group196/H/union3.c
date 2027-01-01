/* the program's tag tells which member is there: what one road gave the union is not known after the join */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct val { int k; union { own char *s; long n; } u; };
static int one(int k) { struct val x = { k, { 0 } }; if (k) x.u.s = strdup("one"); else x.u.n = 3; if (!k) return (int)x.u.n; puts(x.u.s); free(x.u.s); return 0; }
static int two(int k) { struct val x; x.k = k; x.u.s = 0; if (k) x.u.s = strdup("two"); if (x.k) { puts(x.u.s); free(x.u.s); x.u.n = 4; } return x.k ? (int)x.u.n : 5; }
int main(void) { printf("%d %d\n", one(0), one(1)); printf("%d %d\n", two(0), two(1)); return 0; }
