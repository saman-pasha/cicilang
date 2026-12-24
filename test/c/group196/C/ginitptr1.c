/* cicilang 1.6.214: an address in a narrow integer has its word and is no constant; each item of a list is checked */
int g, a[2]; int f(void);
int x1 = "a";
int x2 = &g;
long x3 = &g;
char *x4 = 5;
int x5 = (void *)0;
int x6[2] = { "a", "b" };
char x7[] = { "a", "b" };
_Bool x8 = &g;
int x9 = f;
int xa = a;
struct P { int a; char *b; } xb = { "p", 3 }, xc = { &g };
int xd = (int *)8;
long long xe = "q";
int fn(void) { static int s = "a"; static struct P t = { "p" }; return s + t.a; }
