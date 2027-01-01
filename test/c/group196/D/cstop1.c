// jumps with no semicolon, a list and a bracket that nothing closes, a do with no while (1.6.196)
int f0(int t) {
  switch (t) {
    case 1: return 1;
    default: break
  }
  return 0;
}
int f1(int t) {
  while (t) { break }
  return 0;
}
int f2(int t) {
  while (t) { continue }
  return 0;
}
int f3(int t) {
  switch (t) { case 1: t++ }
  return 0;
}
int f4(int n) {
  goto end
  end: return 0;
}
int f5(int n) {
  if (n) { return 1; } else return 2
}
int f6(int n) {
  int a[3] = { 1, 2, 3 ;
  return zz;
}
int f7(int n) {
  if (n = 1) return 1;
  if n > 2 return 2;
  return 0;
}
int f8(int n) {
  int a[] = { 1, 2 3 };
  return a[0;
}
int f9(int n) { n->; n.; return 0; }
int f10(int n) { do { n--; } return 0; }
int f11(int n) { return n ? 1 : ; }
int last(void) { return zz; }
