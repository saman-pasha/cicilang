// the note of a static declaration after a definition (1.6.196)
int f(int a) { return a; }
static int f(int a) ;
int g(void)
{ return 1; }
static int g(void);
int o = 3;
static int o;
int t;
static int t;
extern int e;
static int e;
int main(void) { return 0; }
