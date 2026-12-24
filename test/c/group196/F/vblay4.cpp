extern "C" int printf(const char *, ...);
struct Z { virtual int f0() { return 100; } }; struct E {}; struct S : E {}; struct T : virtual E, virtual Z {}; struct D : virtual T, virtual S { int a = 1; virtual int f6() { return 106; } };
int main() { D o, *p = &o; printf("size %d", (int)sizeof(o)); { Z *q = p; printf(" Z@%d", (int)((char *)q - (char *)p)); } { S *q = p; printf(" S@%d", (int)((char *)q - (char *)p)); } { T *q = p; printf(" T@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f0()); printf(" %d", p->f6()); printf("\n"); return 0; }
