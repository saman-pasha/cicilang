// the stops of the parser, a statement each, and what follows each (1.6.214)
struct S { int a; int *b; };
int gf(int a, int b);
int f0(int p, int *q, struct S *s) {
  int v = 1;
  if (v) }
  return zz0;
}
int f1(int p, int *q, struct S *s) {
  int v = 1;
  while () ;
  return zz1;
}
int f2(int p, int *q, struct S *s) {
  int v = 1;
  while (v ;
  return zz2;
}
int f3(int p, int *q, struct S *s) {
  int v = 1;
  do v++; v--;
  return zz3;
}
int f4(int p, int *q, struct S *s) {
  int v = 1;
  do { v++; } v--;
  return zz4;
}
int f5(int p, int *q, struct S *s) {
  int v = 1;
  do v++ while (v);
  return zz5;
}
int f6(int p, int *q, struct S *s) {
  int v = 1;
  for (;;;) ;
  return zz6;
}
int f7(int p, int *q, struct S *s) {
  int v = 1;
  for (;v) ;
  return zz7;
}
int f8(int p, int *q, struct S *s) {
  int v = 1;
  for (int i = 0, i < 3; i++) ;
  return zz8;
}
int f9(int p, int *q, struct S *s) {
  int v = 1;
  for (int i = 0; i < 3, i++) ;
  return zz9;
}
int f10(int p, int *q, struct S *s) {
  int v = 1;
  for ;
  return zz10;
}
int f11(int p, int *q, struct S *s) {
  int v = 1;
  switch (v) case 1 v = 1;
  return zz11;
}
int f12(int p, int *q, struct S *s) {
  int v = 1;
  switch (v) { case 1 v = 1; }
  return zz12;
}
int f13(int p, int *q, struct S *s) {
  int v = 1;
  switch (v) { case: v = 1; }
  return zz13;
}
int f14(int p, int *q, struct S *s) {
  int v = 1;
  switch (v) { default v = 1; }
  return zz14;
}
int f15(int p, int *q, struct S *s) {
  int v = 1;
  switch v { }
  return zz15;
}
int f16(int p, int *q, struct S *s) {
  int v = 1;
  goto ;
  return zz16;
}
int f17(int p, int *q, struct S *s) {
  int v = 1;
  break v;
  return zz17;
}
int f18(int p, int *q, struct S *s) {
  int v = 1;
  return v v;
  return zz18;
}
int f19(int p, int *q, struct S *s) {
  int v = 1;
  return v; }
  return zz19;
}
int f20(int p, int *q, struct S *s) {
  int v = 1;
  return (v;
  return zz20;
}
int f21(int p, int *q, struct S *s) {
  int v = 1;
  v = 1 v = 2;
  return zz21;
}
int f22(int p, int *q, struct S *s) {
  int v = 1;
  int a = ;
  return zz22;
}
int f23(int p, int *q, struct S *s) {
  int v = 1;
  int a = 1 2;
  return zz23;
}
int f24(int p, int *q, struct S *s) {
  int v = 1;
  int a b;
  return zz24;
}
int f25(int p, int *q, struct S *s) {
  int v = 1;
  int a, ;
  return zz25;
}
int f26(int p, int *q, struct S *s) {
  int v = 1;
  int ,a;
  return zz26;
}
int f27(int p, int *q, struct S *s) {
  int v = 1;
  int a[3] = {1 2};
  return zz27;
}
int f28(int p, int *q, struct S *s) {
  int v = 1;
  struct { int a } u;
  return zz28;
}
int f29(int p, int *q, struct S *s) {
  int v = 1;
  struct { int a b; } u;
  return zz29;
}
int f30(int p, int *q, struct S *s) {
  int v = 1;
  struct { int ; int b } u;
  return zz30;
}
int f31(int p, int *q, struct S *s) {
  int v = 1;
  enum { A B };
  return zz31;
}
int f32(int p, int *q, struct S *s) {
  int v = 1;
  enum { A, , B };
  return zz32;
}
int f33(int p, int *q, struct S *s) {
  int v = 1;
  enum { A = };
  return zz33;
}
int f34(int p, int *q, struct S *s) {
  int v = 1;
  v ? 1 : ;
  return zz34;
}
int f35(int p, int *q, struct S *s) {
  int v = 1;
  v ? : 1 ;
  return zz35;
}
