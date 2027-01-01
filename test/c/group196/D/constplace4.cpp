extern "C" int printf(const char *, ...);
int a(int *) { return 1; } int a(const int *) { return 2; } int a(const void *) { return 3; } int a(void *) { return 4; }
int b(int &) { return 1; } int b(const int &) { return 2; } int b(int &&) { return 3; }
struct C { int z; int y[2]; char s[4]; };
int s(char *) { return 1; } int s(const char *) { return 2; }
int f(const C &r, C &c, bool t) { return a(t ? &r.z : &c.z) * 1000 + a(t ? &c.z : &c.y[0]) * 100 + b(t ? r.z : c.z) * 10 + b(t ? c.z : c.y[1]); }
int main() { C c = {}; const C &r = c; const C *p = &r; char ch = 'x'; const char k = 'y'; printf("%d %d\n", f(c, c, true), f(c, c, false)); printf("%d %d %d %d %d %d\n", s(r.s), s(c.s), s(p->s), s(&r.s[1]), s(p->s + 1), s(&*r.s));
  printf("%d %d %d %d\n", a(&ch), a(&k), a(&r.s), a(&c.s)); printf("%d %d %d\n", b(r.z + 1), b((int) r.z), b(*&r.z)); printf("%d %d\n", a(&*&r.z), a(&(&r)->z)); return 0; }
