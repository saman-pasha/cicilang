/* Static initializers of every pointer form that C takes with no word (1.6.196, ir_ginit_ptr/2) */
#include <stdio.h>
#include <stddef.h>
#include <signal.h>
struct node { struct node *next; const char *name; int (*cmp)(const void *, const void *); void *data; char buf[4]; int v[2]; };
static int cmp(const void *a, const void *b) { return a == b; }
extern struct node n2;
struct node n1 = { &n2, "one", cmp, &n1, "abc", 1, 2 };
struct node n2 = { .name = "two", .next = &n1, .data = 0, .cmp = NULL, .v = { 3, 4 } };
const char *const names[] = { "a", "b", [4] = "e", NULL };
char *plain = "x"; int arr[3] = { 1, 2, 3 }; int *pa = arr, *pb = &arr[1], *pc = arr + 2; int (*parr)[3] = &arr;
void *vp = arr; const void *cv = &n1; int **pp = &pa; const int *ci = &arr[2];
unsigned long addr = (unsigned long)0; int zero = 0; int *zp = 0L, *zq = (void *)0; void (*handler)(int) = SIG_IGN; void (*h2)(int) = SIG_DFL;
struct u { union { int i; char *s; } u; int k; } us[] = { { { 5 }, 1 }, { { .s = "q" }, 2 } };
int mat[2][2] = { 1, 2, 3, 4 }; char strs[2][4] = { "ab", "cd" }; const char *q = strs[1]; typedef int fn_t(void); int f0(void) { return 7; } fn_t *fp = f0; fn_t *fq = &f0;
_Bool b = 1; enum e { A } en = A; enum e *ep = &en; size_t off = offsetof(struct node, name);
FILE *none; char *end = strs[0] + 1; long diff = sizeof(int);
int main(void) { static const char *const s[2] = { "u", "v" }; static struct node *np = &n1; int *lp = 0;
  printf("%s %s %d %d %s %s %d %zu %d %s\n", n1.name, n2.name, *pb, *pc, s[1], np->name, fp(), off, b, names[4]); return lp != 0; }
