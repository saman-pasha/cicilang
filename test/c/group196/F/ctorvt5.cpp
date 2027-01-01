extern "C" int printf(const char *, ...);
struct A { int a = 1; virtual int f0() { return 100; } }; struct B : virtual A {}; struct C : virtual B, A {}; struct D : B {}; struct E : virtual C, virtual D {}; struct G : virtual E, virtual D {};
int main() { G o, *p = &o; printf("size %d", (int)sizeof(o)); { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } { D *q = p; printf(" D@%d", (int)((char *)q - (char *)p)); } { E *q = p; printf(" E@%d", (int)((char *)q - (char *)p)); } printf("\n"); return 0; }
