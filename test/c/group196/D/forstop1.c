/* the slips of a for header and of a statement that an operator begins, the read going on after each (1.6.196) */
int g(int);
int f1(int n) {
  int j = 0;
  for (j = 0; < 3; j++) g(j);
  return z1;
}
int f2(int n) {
  int j = 0;
  < 3;
  return z2;
}
int f3(int n) {
  int j = 0;
  for (;;;) { }
  return z3;
}
int f4(int n) {
  int j = 0;
  for (int i = 0; i < 3, i++) { g(i); }
  return z4;
}
int f5(int n) {
  int j = 0;
  for (j = 0, j < n; j++) g(j);
  return z5;
}
int f6(int n) {
  int j = 0;
  for (int i = 0; i < n) g(i);
  return z6;
}
int f7(int n) {
  int j = 0;
  for (int i = 0; i < n; i++;) g(i);
  return z7;
}
int f8(int n) {
  int j = 0;
  for (j = 0: j < n; j++) g(j);
  return z8;
}
int f9(int n) {
  int j = 0;
  for (int i = 0, i < 3; i++) { }
  return z9;
}
int f10(int n) {
  int j = 0;
  for (int i = 0, k = 2, i < 3; i++) { }
  return z10;
}
int f11(int n) {
  int j = 0;
  g(1 2);
  return z11;
}
int f12(int n) {
  int j = 0;
  switch (n) { case 1 g(1); }
  return z12;
}
int f13(int n) {
  int j = 0;
  int k = n ? 1; g(k);
  return z13;
}
