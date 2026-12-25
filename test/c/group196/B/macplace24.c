#define MYNULL ((void *) 0)
#define THREE 3
#define P2 (&g)
int g; int fact(int n); int fp(int *p);
void a1(void) { fact("a"); fact(MYNULL); }
void a2(void) { fact(1.5); fact(MYNULL); fact(&g); }
void a3(void) { fact(MYNULL); fact(MYNULL); fact(&g); }
void a4(void) { int x = MYNULL; x = "a"; x = MYNULL; }
void a5(void) { fp("a"); fp(THREE); fp(1.5); }
int a6(int n) { if (n) return "a"; return MYNULL; }
#define MYSTR ((char *) 0)
void b1(void) { fact(MYNULL); fact(MYSTR); }
