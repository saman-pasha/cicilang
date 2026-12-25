// 1.6.214: a function declared again through a typedef is one function
extern "C" int printf(const char *, ...);
typedef unsigned long mysz; typedef const char *str_t;
int mine(mysz n); int mine(unsigned long n) { return (int)n; } extern "C" int cmine(mysz n, int k); int cmine(unsigned long n, int k) { return (int)n + k; }
long two(mysz, str_t); long two(unsigned long n, const char *s) { return n + s[0]; } int three(mysz); int three(double); int three(unsigned long n) { return (int)n; } int three(double d) { return (int)(d * 2); }
int main() { printf("%d %d %ld %d %d\n", mine(4), cmine(5, 6), two(1, "a"), three(7ul), three(1.5)); }
