extern "C" int printf(const char *, ...);
struct A { int a = 0; }; struct B : virtual A {}; struct C : virtual B, A {}; struct D : C { int m = 3; }; struct E : virtual D, virtual A { int k = 5; virtual int f5() { return 105; } };
int main() { E o, *p = &o; printf("size %d", (int)sizeof(o)); { D *q = p; printf(" D@%d", (int)((char *)q - (char *)p)); } { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f5()); printf("\n"); return 0; }
