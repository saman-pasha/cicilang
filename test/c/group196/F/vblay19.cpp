extern "C" int printf(const char *, ...);
struct A {}; struct B : virtual A { virtual int f1() { return 101; } }; struct C : virtual B, A {};
int main() { C o, *p = &o; printf("size %d", (int)sizeof(o)); { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f1()); printf("\n"); return 0; }
