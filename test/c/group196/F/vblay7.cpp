extern "C" int printf(const char *, ...);
struct A {}; struct B : A { int m = 1; virtual int f1() { return 101; } }; struct C : B, virtual A { int x = 2, y = 3; virtual int f2() { return 102; } }; struct D : C, virtual B, A { int z = 4; }; struct E : virtual D, virtual B, virtual A { virtual int f5() { return 105; } };
int main() { E o, *p = &o; printf("size %d", (int)sizeof(o)); { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } { D *q = p; printf(" D@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f5()); printf("\n"); return 0; }
