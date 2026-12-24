/* the K-th bit-field word of a value on a line stands at its K-th item (1.6.214) */
struct T { int two : 2; int one2 : 1; };
#define M 300
struct T b = { .one2 = M, .two = 301 };
int f(void) { struct T c = { .one2 = 1, .two = 300 }; struct T d = { .one2 = 5, .two = M }; return c.two + d.two; }
int g(void) {
 struct T d = { .one2 = 5, .two = M }; return d.two; }
int h(void) { struct T c = { .two = 300 }; struct T d = { .two = M }; return d.two + c.two; }
int k(void) { struct T c, d; c.two = 300; d.two = M; return d.two + c.two; }
int l(void) { signed char c = 300, d = M; c = M; d = 300; return d + c; }
int main(void) { return 0; }
int m2(void) { struct T c = { .two = 1 }; struct T d = { .two = 300 }; struct T e = { .two = 300 }, f = { .two = M }; return d.two + c.two; }
int m3(void) { struct T c = { 300, 1 }; struct T d = { M, 1 }, e = { 1, M }; struct T g = { 1 + 299, 7 };
  struct T h = { .two = M
    + 0 }; return d.two + c.two; }
int n2(int q) { if (q) { struct T c = { .two = 300 }; q = c.two; } struct T g2 = { .two = M }; return q + g2.two; }
