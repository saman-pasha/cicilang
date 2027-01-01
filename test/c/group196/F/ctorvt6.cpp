extern "C" int printf(const char *, ...);
struct A { virtual int f0() { return 100; } }; struct B : virtual A {}; struct C : virtual B { virtual int f2() { return 102; } }; struct D : virtual A, virtual B, C {};
int main() { D o, *p = &o; printf("size %d", (int)sizeof(o)); { A *q = p; printf(" A@%d", (int)((char *)q - (char *)p)); } { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f0()); printf(" %d", p->f2()); printf("\n"); return 0; }
