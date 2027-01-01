extern "C" int printf(const char *, ...);
int main() { struct T { int a; } a = { 1 }, b = { 2 }; auto c = b; printf("%d\n", c.a); }
