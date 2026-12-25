extern "C" int printf(const char *, ...);
typedef int row_t[2];
static int two(int **p) { return (*p)[1]; } template <class T> int sz(T *) { return sizeof(T); }
static int f(int a[8], row_t r, const char s[4], int m[][2]) { int **pa = &a; int *const *pr = &r; const char **ps = &s; int (**pm)[2] = &m; pa = &r; *pa += 0;
  auto q = &a; return **pa + (*pr)[1] + (*ps)[0] + (*pm)[1][0] + two(&a) + sz(&a) + (q == &a) + (int)(sizeof *&a); }
int main() { int k[8] = {3, 4}, m[2][2] = {{1, 2}, {3, 4}}; printf("%d\n", f(k, k, "abc", m)); }
