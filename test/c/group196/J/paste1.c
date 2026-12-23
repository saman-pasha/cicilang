// two tokens that `##' makes no token of (1.6.196)
#define P(a, b) a ## b
#define Q(x) P(x, .)
#define V(f, ...) f(0, ## __VA_ARGS__)
#define W(x) L ## x
#define R(a, b, c) a ## b ## c
int g(int, ...);
int x = P(+, -) 1;
int y = P(1, 2) + P(0x, 1);
P(int,) z = 3;
int f(void) { return V(g) + V(g, 1); }
int s = sizeof W("a") + sizeof W('b') + P(, 3);
int q(int a) { a P(<, <=) 2; a P(+, +); return a P(|, |) a R(+, -, 3); }
int main(void) { return P(x, ) P(-, !) 3; }
