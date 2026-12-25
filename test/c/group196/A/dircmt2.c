/* ... of each directive (1.6.218) */
#if 1 /* one
 two */ && 1
enum { E = 1 };
#else /* one
*/
enum { E = 2 };
#endif /* a
int wrong; */
#define F(x) /* the
 body */ ((x) /* another
one */ + 1) /* and
 the last */
#define S "/* no comment" /* yes
"it's" */ "tail"
#include /* what
 now */ <stdio.h>
#undef /* a
*/ E2
/* a comment with
#define NOT 1 /* in it
*/
#ifdef NOT
#error no
#endif
#define L1 __LINE__ /* a
b */
int main(void) { int l = L1; printf("%d %d %s %d %d\n", E, F(3), S, l, __LINE__); return 0; } /* the
 end */
