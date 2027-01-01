extern "C" int printf(const char *, ...);
struct A {}; struct B : A {}; struct C : virtual B, A { virtual int f2() { return 102; } };
int main() { C o, *p = &o; printf("size %d", (int)sizeof(o)); { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f2()); printf("\n"); return 0; }
