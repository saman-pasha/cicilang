extern "C" int printf(const char *, ...);
struct C0 { int m0_0 = 0; int m0_1 = 1; };
struct C1 { };
struct C2 : virtual C1 { };
struct C3 : C2, C1, virtual C0 { };
struct C4 : virtual C3, virtual C2, virtual C0 { };
struct C5 : C4, virtual C2, virtual C1 { };
struct C6 : C0, virtual C4 { virtual int f6() { return 106; } };
struct C7 : virtual C3, virtual C4, C5 { virtual int f7() { return 107; } };
int main() { C7 o_, *p = &o_; printf("size %d\n", (int)sizeof(C7));
  { C0 *q = p; printf("C0 at %d", (int)((char *)q - (char *)p)); q->m0_0 += 1; printf(" %d", q->m0_0); q->m0_1 += 1; printf(" %d", q->m0_1); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C5 *q = p; printf("C5 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  return 0; }
