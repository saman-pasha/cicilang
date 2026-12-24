extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 : virtual C0 { };
struct C2 : C0, virtual C1 { };
int main() { C2 o_, *p = &o_; printf("size %d\n", (int)sizeof(C2));
  { C1 *q = p; printf("C1 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  return 0; }
