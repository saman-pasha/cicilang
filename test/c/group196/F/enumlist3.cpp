extern "C" int printf(const char *, ...);
enum class C { x, y }; enum E : unsigned char { q }; struct S { C c; }; 
int main() { C c; c = {5}; E e; e = {7}; S s; s.c = {6}; C a[2]; a[1] = {4}; c = {}; int i; i = {3}; printf("%d %d %d %d %d\n", (int)c, (int)e, (int)s.c, (int)a[1], i); return 0; }
