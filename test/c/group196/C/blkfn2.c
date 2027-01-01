typedef long T;
int g(int);
int h(int *p, const int n, int a[3]);
typedef int FT(int);
void a(void) { typedef int T; int g(T); { typedef char T; int g2(const T *); } int g3(const T); }
void b(void) { int h(int p[], int n, int a[4]); int g2(const char *); int g3(int); }
void c(void) { FT u; int u(int); int g4(T); { extern long x; typedef T U; extern U x; } }
int g4(long v) { return v == 4; }
long x = 5;
int g(int v) { return v == 1; }
int main(void) { typedef int T; int g(T); extern int g3(T); T r = g(1); { typedef long T; int g4(T); r += g4((T)4); } return r == 2 && x == 5 ? 0 : 1; }
int g3(int v) { return v; }
