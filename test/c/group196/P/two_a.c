/* two files of one command (1.6.196): what the first one's tables hold is not the second's */
#include <stdio.h>
enum { P0, P1, P2 }; typedef int shared_t; struct st { int a; char b[8]; }; int both(int);
static const char *local[] = { "one", "two", "a" }; static int same(int x) { return x + P2; }
shared_t count = 3; int use_a(void) { struct st s = { P1, "a" }; goto l; l: return both(same(s.a)) + (int)sizeof s + local[2][0]; }
extern int use_b(void); extern const char *names_b[];
int main(void) { printf("%d %d %s %s\n", use_a(), use_b(), names_b[0], names_b[1]); return 0; }
