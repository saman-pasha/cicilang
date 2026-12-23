// the other argument's word beside a list with an anonymous struct's braces (1.6.196)
struct P { int a; struct { int b; int *c; }; const char *d; };
int g(P p, int *k); extern char sb[2];
int main() { return g({ 1, { 2 }, sb }, 4.5); }
