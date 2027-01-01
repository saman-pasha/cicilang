extern "C" int printf(const char *, ...);
struct C0 { virtual int f0() { return 100; } };
struct C1 { virtual int f1() { return 101; } };
struct C2 : virtual C1, virtual C0 { virtual int f2() { return 102; } };
struct C3 : C0 { virtual int f3() { return 103; } };
struct C4 : virtual C3, virtual C1, virtual C0 { int m4_0 = 40; virtual int f4() { return 104; } };
struct C5 : virtual C4, virtual C3, virtual C0 { virtual int f5() { return 105; } };
struct C6 : virtual C5 { };
int main() { C6 o_, *p = &o_; printf("size %d\n", (int)sizeof(C6));
  { C1 *q = p; printf("C1 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f1()); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f3()); printf("\n"); }
  { C4 *q = p; printf("C4 at %d", (int)((char *)q - (char *)p)); q->m4_0 += 1; printf(" %d", q->m4_0); printf(" %d", q->f4()); printf("\n"); }
  { C5 *q = p; printf("C5 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f5()); printf("\n"); }
  return 0; }
