int h(int e);
void k(void) { int h(long e); }
int h2(int e) { return e; }
void k2(void) { int h2(long e); }
void k3(void) { int g(int *p); }
void k4(void) { int g(long *p); }
void k5(void) { int g(int *p); }
void a0(void) { int gw(int *p); int gw(int *q); }
long gw(int *p);
void a3(void) { extern int x; int g3(int); }
int g3(int a) { return a; }
int g3(long a);
void a4(void) { int g4(void); }
static int g4(void) { return 1; }
typedef int T;
void a5(void) { typedef long T; { typedef char T; int g5(const T *); } int g6(T); { typedef T U; int g7(U); } }
int g5(const char *); int g6(long); int g7(long); int g7(int);
int main(void) { return 0; }
