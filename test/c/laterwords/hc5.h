#define MAXV 9
static int mv(void) { return MAXV; }
static int pv(int a) { int b = a; enum { E1 = 2 }; return a + b + E1; }
extern int gx;
static int *gp = &gx;
