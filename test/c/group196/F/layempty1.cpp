extern "C" int printf(const char *, ...);
struct A {}; struct B : A {}; struct C : A, B { int m = 4; virtual int f4() { return 104; } };
int main() { C o, *p = &o; printf("size %d", (int)sizeof(o)); { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f4()); printf("\n"); return 0; }
