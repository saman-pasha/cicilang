extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 : C0 { };
struct C2 : virtual C0 { virtual int f2() { return 102; } };
struct C3 : C2, virtual C1, C0 { int m3_0 = 30; int m3_1 = 31; virtual int f3() { return 103; } };
struct C4 : virtual C3, virtual C1, C0 { int m4_0 = 40; };
int main() { C4 o_, *p = &o_; printf("size %d\n", (int)sizeof(C4));
  { C1 *q = p; printf("C1 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f2()); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); q->m3_0 += 1; printf(" %d", q->m3_0); q->m3_1 += 1; printf(" %d", q->m3_1); printf(" %d", q->f3()); printf("\n"); }
  return 0; }
