// a braced list for an aggregate with an empty base (1.6.214)
struct B { }; struct C { int q; }; struct E : B { int x; }; struct F : B, C { int y; };
extern "C" int printf(const char *, ...);
int main() { E e; e = {{}, 2}; printf("%d ", e.x); e = E{{}, 3}; printf("%d ", e.x); B b; e = {b, 4}; printf("%d ", e.x); e = {b}; printf("%d ", e.x); F f; f = {{}, {5}, 6}; printf("%d %d ", f.q, f.y); f = F{{}, 7, 8}; printf("%d %d\n", f.q, f.y); return 0; }
