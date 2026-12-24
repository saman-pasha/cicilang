extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 : C0 { int m1_0 = 10; virtual int f1() { return 101; } };
struct C2 : C1, virtual C0 { int m2_0 = 20; int m2_1 = 21; virtual int f2() { return 102; } };
struct C3 : virtual C2, C1, virtual C0 { };
struct C4 : C2, virtual C1, C0 { int m4_0 = 40; };
struct C5 : virtual C4, virtual C1, virtual C0 { virtual int f5() { return 105; } };
int main() { C5 o_, *p = &o_; printf("size %d\n", (int)sizeof(C5));
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); q->m2_0 += 1; printf(" %d", q->m2_0); q->m2_1 += 1; printf(" %d", q->m2_1); printf(" %d", q->f2()); printf("\n"); }
  { C4 *q = p; printf("C4 at %d", (int)((char *)q - (char *)p)); q->m4_0 += 1; printf(" %d", q->m4_0); printf("\n"); }
  return 0; }
