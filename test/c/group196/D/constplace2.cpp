extern "C" int printf(const char *, ...);
int a(int *) { return 1; } int a(const int *) { return 2; }
int b(int &) { return 1; } int b(const int &) { return 2; }
struct C { int z; int y[2]; };
int main() { C c; const C &r = c; const C cc = { 1 }; const C *p = &c; const int k = 1; const int m[2] = { 1, 2 };
  printf("%d %d %d %d %d %d\n", a(&r.z), a(&cc.z), a(&p->z), a(&k), a(m), a(r.y)); printf("%d %d %d %d %d %d\n", b(r.z), b(cc.z), b(p->z), b(k), b(m[0]), b(r.y[1]));  return 0; }
