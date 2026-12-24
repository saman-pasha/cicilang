extern "C" int printf(const char *, ...);
struct C0 { virtual int f0() { return 100; } };
struct C1 { };
struct C2 : C1 { };
struct C3 : virtual C1, virtual C0 { };
struct C4 : virtual C0, virtual C1, virtual C3 { int m4_0 = 40; };
struct C5 : virtual C3, virtual C1, virtual C0 { };
struct C6 : virtual C5, virtual C2 { int m6_0 = 60; int m6_1 = 61; virtual int f6() { return 106; } };
int main() { C6 o_, *p = &o_; printf("size %d\n", (int)sizeof(C6));
  { C0 *q = p; printf("C0 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f0()); printf("\n"); }
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C5 *q = p; printf("C5 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  return 0; }
