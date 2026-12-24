extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 : C0 { virtual int f1() { return 101; } };
struct C2 : virtual C0, C1 { int m2_0 = 20; };
struct C3 : virtual C1, virtual C0 { };
struct C4 : virtual C3 { int m4_0 = 40; int m4_1 = 41; virtual int f4() { return 104; } };
int main() { C4 o_, *p = &o_; printf("size %d\n", (int)sizeof(C4));
  { C1 *q = p; printf("C1 at %d", (int)((char *)q - (char *)p)); printf(" %d", q->f1()); printf("\n"); }
  { C3 *q = p; printf("C3 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  return 0; }
