/* ... in C++, and a raw string's lines, which are none (1.6.218) */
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


const char *raw = R"(one
#define X /* two
 three)";
#define Y 3 /* four
 five */ + 1
int main() { printf("%s %d %d %d %s\n", raw, Y, E, F(2), S); return 0; }
