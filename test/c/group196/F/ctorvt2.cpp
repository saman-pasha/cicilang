extern "C" int printf(const char *, ...);
struct A { int a = 1; }; struct B : A { virtual int f1() { return 101; } }; struct C : virtual B {}; struct D : virtual B, virtual C { int m = 3; }; struct E : virtual D {}; struct G : virtual E {};
int main() { E o, *p = &o; printf("size %d", (int)sizeof(o)); { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } { D *q = p; printf(" D@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f1()); printf("\n"); return 0; }
