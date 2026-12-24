extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 : C0 { virtual int f1() { return 101; } };
struct C2 { virtual int f2() { return 102; } };
struct C3 : virtual C0, virtual C1, virtual C2 { };
struct C4 : C0, virtual C1 { virtual int f4() { return 104; } };
struct C5 { virtual int f5() { return 105; } };
struct C6 : virtual C4, virtual C3, virtual C2 { virtual int f6() { return 106; } };
int main() { C6 o_, *p = &o_; printf("size %d\n", (int)sizeof(C6));
  { C1 *q = p; printf("C1 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f1()); printf("\n"); }
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f2()); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C4 *q = p; printf("C4 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f4()); printf("\n"); }
  return 0; }
