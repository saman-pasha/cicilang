extern "C" int printf(const char *, ...);
struct T { int a = 4; } a, *p = &a;
int main() { auto c = a; c.a = 1; printf("%d %d\n", c.a, p->a); }
