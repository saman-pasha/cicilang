void gone(int *); struct P { int a; }; struct Q { int a; ~Q(); }; struct R { int a; R(); }; struct V { virtual int f(); int a; }; struct Z { int a; Z(int); ~Z(); };
int f0(int p) { goto x;
  Z f(1);
  Q z[2];
  R w[2];
  int j = 1, k = 2;
  x: return p; }
int f1(int p) { goto x;
  int q = 1;
  int r = 2;
  x: return q + r; }
int f2(int p) { goto x;
  P a;
  Q b;
  R c;
  V d;
  int e;
  static int s = 3;
  x: return p; }
int f3(int p) { goto x;
  { int q = 1;
    int z;
    x: p++; }
  return p; }
int f4(int p) { goto x;
  try { x: p++; } catch (int e) { }
  return p; }
int f5(int p) { goto x;
  try { p++; } catch (int e) { x: ; }
  return p; }
int f6(int p) { goto x;
  if (int t = p) { x: ; }
  for (int i = 0; i < 3; i++) { y: ; }
  goto y;
  while (int t = p) { z: ; }
  goto z;
  return p; }
int f7(int p) { switch (p) {
  case 1:
    int q = 1;
    P m;
    int w = 3;
  case 2:
    return q;
  default: ; }
  return p; }
int f9(int p) { goto x;
  P a = { 1 };
  auto l = [] { return 1; };
  const int &r = p;
  int m[2] = { 1, 2 };
  x: goto x;
  return 1; }
int fb(int p) { goto x;
  int i __attribute__((cleanup(gone)));
  x: return 1; }
int fc(int p) { goto x; goto x;
  int i = 1; { int j = 2; x: ; }
  return 1; }
int fd(int p) {
  int i = 1; { int j = 2; x: ; }
  goto x;
  return 1; }
