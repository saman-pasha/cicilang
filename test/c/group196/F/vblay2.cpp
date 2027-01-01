extern "C" int printf(const char *, ...);
struct A {}; struct B : A {}; struct B2 : A {}; struct C : virtual B2, B { virtual int f3() { return 103; } };
int main() { C o, *p = &o; printf("size %d", (int)sizeof(o)); { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } { B2 *q = p; printf(" B2@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f3()); printf("\n"); return 0; }
