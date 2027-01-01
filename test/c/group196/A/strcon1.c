/* a string literal in a static constant: a truth value past its first element, an integer that holds its address (1.6.218) */
#include <stdio.h>
#include <string.h>
int x; long l = (long)"abc", m = (long)("abc" + 1), n = (long)&x; unsigned long r = (unsigned long)L"ab"; struct s { long a; char *b; } y = { (long)"xyz", "q" }; long z[] = { (long)"one", (long)"two" };
int main(void) { static long k = (long)"kk"; puts((char *)l); puts((char *)m); puts((char *)y.a); puts((char *)z[1]); puts((char *)k); printf("%d\n", n == (long)&x); return 0; }
