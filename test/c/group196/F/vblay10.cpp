extern "C" int printf(const char *, ...);
struct C0 { };
struct C1 { };
struct C2 : virtual C0, virtual C1 { };
struct C3 : virtual C2, C1, virtual C0 { };
int main() { C3 o_, *p = &o_; printf("size %d\n", (int)sizeof(C3));
  { C0 *q = p; printf("C0 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  { C2 *q = p; printf("C2 at %d", (int)((char *)q - (char *)p)); printf("\n"); }
  return 0; }
