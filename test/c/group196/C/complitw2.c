/* cicilang 1.6.214: the conversions of a compound literal's items at file scope, and a block's literal in a static object's initializer, which is no constant */
struct P { char a; int b; };
char *gp = (char[]){300, 1};
int *ip = (int[]){1.5, 2};
struct P *sp = &(struct P){300, 2.5};
struct P pa = (struct P){301, 2};
struct P pb = {302, 2};
char ga[2] = {303, 1};
char gs = (char){304};
struct Q { struct P *p; } q = { &(struct P){305} };
int f(void) { static char *s = (char[]){306}; static struct P *t = &(struct P){307}; return s[0] + t->a; }
unsigned char *up = (unsigned char[]){-1, 256};
_Bool *bp = (_Bool[]){2};
float *fp = (float[]){1e300, 16777217};
char *hp = (char[]){200, -129};
char hq[] = {200, -129};
struct P *tb[] = { &(struct P){310}, &(struct P){311} };
int *np = &((int[]){1.5, 2.5})[1];
struct Q nq = { (struct P[]){{312}, {313}} };
