extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 : C0 { };
struct C2 { };
struct C3 : C0, C1, virtual C2 { virtual int f3() { return 103; } };
struct C4 : virtual C3, virtual C2, C0 { int m4_0 = 40; int m4_1 = 41; virtual int f4() { return 104; } };
int main() { C4 o_, *p = &o_; printf("size %d\n", (int)sizeof(C4));
  { C1 *q = p; printf("C1 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f3()); printf("\n"); }
  return 0; }
