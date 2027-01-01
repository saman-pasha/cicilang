static int f(void);
int f(void) { return 1; }
static int w;
extern int w;
int f2(void);
int main(void) { extern int f2(void); return f() - 1; }
