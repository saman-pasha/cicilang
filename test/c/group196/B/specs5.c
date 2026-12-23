typedef int T; typedef int *P; typedef T TA[3]; typedef int F(void);
restrict int a; int restrict b, *c; T restrict d; P restrict e; restrict P e2; restrict T g, *h;
int f1(int restrict x, int *restrict y, restrict T z); restrict struct S { int a; } s; struct S2 { int restrict m; T restrict n; int *restrict o; };
#define R restrict
R int k;
void m(void) { restrict int i; int *restrict j; restrict TA q; for (restrict int l = 0; l < 1; l++) ; (void)sizeof(int restrict); (void)(restrict int)3; }
F restrict ff; int *restrict arr[2]; restrict unsigned long ul, *up; restrict enum E { e1 } en;
int
  restrict nl;
int main(void) { return 0; }
