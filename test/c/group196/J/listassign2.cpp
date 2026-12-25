// braced lists assigned, valid (1.6.214)
struct B { int q = 2; }; struct E : B { int x; }; struct S { int a; const char *b; };
extern "C" int printf(const char *, ...);
int main() { E e; e.q = 1; e.x = 7; B b; b.q = 5; e = {{}, 1}; printf("%d %d\n", e.q, e.x); e = {b, 3}; printf("%d %d\n", e.q, e.x); E e2 = {b, 4}; e = {e2}; printf("%d %d\n", e.q, e.x);
 S s = {1, "a"}, t; t = {s}; t = {2, "b"}; s = {t}; printf("%d %s\n", s.a, s.b); int k; k = {3}; k += {4}; k *= {2}; k -= {}; short h; h = {5}; h += {1}; float f; f = {1.5f}; f += {0.1}; printf("%d %d %.9g\n", k, h, f); int *p; p = {&k}; p = {}; char c; c = {65}; c += {1}; printf("%d %c\n", p == nullptr, c); return 0; }
