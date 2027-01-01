/* cicilang 1.6.214: a compound literal's items checked as an object's: pointers and integers, excess items, overridden ones */
struct P { char a; int b; };
struct Q { struct P *p; int *q; };
struct Q a = { &(struct P){ "x", 1 }, (int[]){ "y" } };
int *b = (char[]){1, 2};
char *c = (int[]){1};
struct P *d = &(struct P){1, 2, 3};
int *e = (int[2]){1, 2, 3};
int g(void); int *h = (int[]){g()};
const char **s = (const char *[]){"a", "b", 0};
char **t = (const char *[]){"a"};
int *u = (int[]){[5] = 1, 1.5};
struct P *v = &(struct P){.b = 1.5, .a = 300, .b = 2.5};
int w(void) { static struct Q z = { &(struct P){1, 2} }; return z.p->a; }
