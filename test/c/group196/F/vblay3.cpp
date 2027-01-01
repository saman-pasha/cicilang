extern "C" int printf(const char *, ...);
struct A {}; struct B : A { virtual int f1() { return 101; } }; struct C : A, virtual B { }; struct D : virtual C { };
int main() { D o, *p = &o; printf("size %d", (int)sizeof(o)); { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f1()); printf("\n"); return 0; }
