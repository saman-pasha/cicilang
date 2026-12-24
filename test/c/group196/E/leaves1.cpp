extern "C" int printf(const char *, ...);
struct T { int a; } g1 = { 6 };
auto g2 = g1;
int main() { printf("%d\n", g2.a); }
