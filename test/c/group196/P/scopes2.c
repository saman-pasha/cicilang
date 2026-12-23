/* what a long scope's names say (1.6.196): a redefinition far below its first, an undeclared name, a block's name after its block */
#define L4(p) int p##0 = s, p##1 = s, p##2 = s, p##3 = s;
#define L16(p) L4(p##0) L4(p##1) L4(p##2) L4(p##3)
#define U4(p) s += p##0 + p##1 + p##2 + p##3;
#define U16(p) U4(p##0) U4(p##1) U4(p##2) U4(p##3)
#if K == 1
int f(int s) { int first = s; L16(a) L16(b) L16(c) int first = 2; U16(a) U16(b) U16(c) return s + first; }
#elif K == 2
int f(int s) { L16(a) L16(b) { L16(c) int inner = s; s += inner; U16(c) } U16(a) U16(b) return s + c00; }
#elif K == 3
int f(int s) { L16(a) L16(b) L16(c) { long a00 = 1; s += a00 != s; } U16(a) U16(b) U16(c) char *q = a01; return s + *q; }
#elif K == 4
int f(int s) { L16(a) L16(b) L16(c) U16(a) U16(b) return s; }
#endif
