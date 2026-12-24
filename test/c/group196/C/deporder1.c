int old1 __attribute__((deprecated)), new1 __attribute__((deprecated("n"))); int *op __attribute__((deprecated)); int fo(int) __attribute__((deprecated));
struct S { int m __attribute__((deprecated)); int n; } *sp __attribute__((deprecated)); char cc;
void k(void) {
  old1 = new1;
  old1 += new1 + old1;
  *op = old1;
  op[old1] = fo(new1);
  sp->m = old1;
  cc = old1 = 300;
  if ((old1 = fo(1))) old1++;
  old1 = fo(old1) + fo(new1);
  for (old1 = new1; old1 < new1; old1 += fo(2)) ;
}
