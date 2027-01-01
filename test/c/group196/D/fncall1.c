int f(int); int f0(void); void v0(void); int *pp(void); double d0(void); _Bool b0(void); int old(); int va(int, ...);
int g(void) {
  int r = 0;
  if (f == 0) r++;
  if (f0 == 0) r++;
  if (v0 == 0) r++;
  if (pp == (void *)0) r++;
  if (d0 != 0) r++;
  if (b0 == 0) r++;
  if (old == 0) r++;
  if (va == 0) r++;
  if (b0) r++;
  if (f0) r++;
  if (!b0) r++;
  if (b0 && r) r++;
  if (old) r++;
  return r;
}
