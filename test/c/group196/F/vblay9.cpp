extern "C" int printf(const char *, ...);
struct C0 { int m0_0 = 0; int m0_1 = 1; };
struct C1 { };
struct C2 : virtual C1 { int m2_0 = 20; int m2_1 = 21; };
struct C3 : virtual C2, C1 { };
int main() { C3 o_, *p = &o_; printf("size %d\n", (int)sizeof(C3));
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); q->m2_0 += 1; printf(" %d", q->m2_0); q->m2_1 += 1; printf(" %d", q->m2_1); printf("\n"); }
  return 0; }
