extern "C" int printf(const char *, ...);
struct E { union Un { int x = 7; char c; } un; int y; }; struct B { union Un { int x = 3; char c; } un; int x; B() : x(4) {} }; struct C { union V { long l; char c = 5; }; V v; int k; C() : k(2) {} };
int main() { E f; B b; C c; printf("%d %d %d\n", f.un.x, b.un.x, c.v.c); return 0; }
