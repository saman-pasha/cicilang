extern "C" int printf(const char *, ...);
struct A { int a = 0; }; struct B : virtual A {}; struct C : virtual B, A {}; struct E : virtual C { int k = 5; };
int main() { E o, *p = &o; printf("size %d", (int)sizeof(o)); { C *q = p; printf(" C@%d", (int)((char *)q - (char *)p)); } { B *q = p; printf(" B@%d", (int)((char *)q - (char *)p)); } printf("\n"); return 0; }
