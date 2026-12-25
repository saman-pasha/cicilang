int f4(int p) {
  p.d = 1;
  switch (p) {
    case 1: ;
    default: ;
    default: ;
  }
  return 1;
}
int f5(int p) {
  p.d = 1;
  l: ;
  l: ;
  case 2: return 1;
}
int f6(int p) {
  p.d = 1;
  goto x;
  int q = 1;
  x: return q;
}
int f8(int p, int q) {
  int p;
  q.d = 1;
  float q;
  return p;
}
int f9(int p) {
  p.d = 1;
  { int b;
    char b; }
  void g(int);
  int g(int);
  return p;
}
int f4b(int p) {
  switch (p) {
    default: ;
    default: ;
  }
  return 1;
}
int f6b(int p) {
  goto x;
  int q = 1;
  x: return q;
}
int g3(int p) { p.d = 1; goto no; return p.e; }
int g4(int p) { goto no; return p; }
int g5(int p) { goto no; p.d = 1; goto no2; return p; }
int g6(int p) { p.d = 1; l: p++; l: p--; return p; }
