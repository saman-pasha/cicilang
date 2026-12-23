#define SETIF(a, b) if (a = b) a = 1
#define PREC(a, b) (a & b == 1)
#define ASG =
#define COND(x) x
#define SHP(a) (a << 1 + 2)
#define EMP(a) if (a);
#define BOTH(a, b) (a || b && a)
int f(int a, int b) {
  if (a ASG b) a = 2;
  if (COND(a = b)) a = 3;
  if (COND(a) = b) a = 3;
  while (COND(a = b)) a = 3;
  a += COND(a & b == 1);
  a += SHP(b);
  a += 1 << COND(1) + 2;
  EMP(a)
  if (COND(a)) ;
  a += BOTH(a, b);
  SETIF(a, b); return PREC(a, b); }
int main(void) { return 0; }
