extern "C" int printf(const char *, ...);
struct C0 {}; struct C1 : C0 {}; struct C2 : C1 { virtual int f2() { return 2; } }; struct C3 : C1, virtual C2 {}; struct C4 : C3, virtual C1 {};
int main() { C4 o; char *b = (char *)&o; printf("%d %d %d %d\n", (int)sizeof(C4), (int)((char *)(C3 *)&o - b), (int)((char *)(C2 *)&o - b), o.f2()); }
