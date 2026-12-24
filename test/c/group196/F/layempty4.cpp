extern "C" int printf(const char *, ...);
struct A { virtual int f0() { return 100; } }; struct E1 {}; struct E3 {}; struct C : A, E1, E3 {}; struct D : virtual C, E3 {};
int main() { D o, *p = &o; printf("size %d", (int)sizeof(o)); { A *q = p; printf(" A@%d", (int)((char *)q - (char *)p)); } { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } printf(" %d", p->f0()); printf("\n"); return 0; }
