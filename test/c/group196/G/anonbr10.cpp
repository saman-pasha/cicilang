// the other argument's word beside a list with an anonymous struct's braces (1.6.196)
struct P { int a; struct { int b; const char *c; }; int d; };
int g(P p, int *k);
int main() { return g({ 1, { 2 }, 3 }, 4.5); }
