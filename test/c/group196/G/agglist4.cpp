// clang++'s note of each implicit constructor of a plain struct (1.6.196)
struct P { int a, b; };
int main() { P p(1, 2); return p.a; }
