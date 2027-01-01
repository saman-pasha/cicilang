/* the errors of a sizeof operand in what the read folds: a file's object, a bound, a width, an enumerator, an assertion (1.6.196) */
struct S { int x; } t[2]; int i; int *p; void vf(void);
int n = sizeof t["z"];
int m = sizeof(undecl), k = 1 + sizeof(*i);
int c = sizeof(vf() + 1);
unsigned long h[2] = { sizeof(i & 1 == 2), sizeof(!t[0]) };
int l[sizeof t["z"]];
struct Q { int b : sizeof(t[0].y); int c : sizeof(t[0].x); };
enum { E1 = sizeof(t[0].y), E2 }; int al = __alignof__(t[0].z);
_Static_assert(sizeof(t[0].y) == 4, "no");
int ok[sizeof(t[0].x) + sizeof(struct Q) + E2];
int main(void) { static int s = sizeof(t[0].y); return 0; }
