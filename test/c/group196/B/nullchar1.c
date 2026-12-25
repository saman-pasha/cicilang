#include <stdlib.h>
#include <stddef.h>
int cp(const char **s, char *q, int *i) { return s[0] == '\0' || q == '\0' || s == '\0' || i != '\0' || '\0' == q; }
int cq(char *q) { return (q > '\0') + (q <= '\0') + (q > 0) + (q > 'a') + (q == 'a') + (q == L'\0'); }
int ex2(int a) { if (a) exit(1); }
int ex3(int a) { if (a) abort(); else a++; }
int ex4(int a) { while (a) exit(2); }
int ex5(int a) { switch (a) { case 1: exit(1); } }
int ex6(int a) { exit(a); }
int ex7(int a) { for (;;) { if (a) break; } }
int ex8(int a) { if (a) return 1; exit(1); }
int ex9(int a) { if (a) { return 1; } else exit(1); a = 2; }
struct L { int k; }; static struct L *mk(struct L **head) { struct L *n = 0; if (!n) { exit(1); } *head = n; }
int w1(void) { mk(0); }
int ea(int a) { if (a) return 1; else if (a > 2) exit(1); }
int eb(int a) { do { if (a) return 1; } while (a--); }
int ec(int a) { switch (a) { case 1: return 1; default: exit(1); } }
int ed(int a) { switch (a) { case 1: return 1; default: break; } }
