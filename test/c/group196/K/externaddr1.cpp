extern int gg;
extern "C" int gc;
extern int ga[4];
struct R { int *a; int *b; };
int *q = &gg;
int *q2 = ga + 1;
struct R r = {&gc, &ga[2]};
namespace n { extern double d; }
double *pd = &n::d;
struct K { static int s; };
int *ps = &K::s;
int gd = 5;
int *pq = &gd;
extern int later;
int *pl = &later;
int later = 6;
static R t = {&gg, &later};
int f() { static int *z = &gc; return *z + *t.a + *pl + *pq; }
int use();
