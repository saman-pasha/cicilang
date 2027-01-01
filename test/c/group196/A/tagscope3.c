/* a record that an enumerator's value defines is the scope's around, and is declared for the lines after it (C17 6.2.1/4 and /7) */
#include <stdio.h>
enum { Z = sizeof(struct s { char x[7]; }) };
struct s i;
enum e { Y, X = sizeof(struct r { int k[3]; }), W = sizeof(union u { char c[5]; }) } v; struct r q; union u uu;
typedef enum { K = sizeof(struct s) + Z } et;
int f(void) { enum { Q = sizeof(struct b { char x[9]; }) };
  struct b l; enum { R = sizeof(struct b) }; return sizeof l + Q + R; }
int main(void) { printf("%d %zu %d %zu %d %zu %d %d\n", Z, sizeof i, X, sizeof q, W, sizeof uu, K, f()); return 0; }
