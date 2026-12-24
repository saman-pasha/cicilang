int t = 9, k = 2; int g(int);
int f1() { enum { t = 5, u = t * k }; return u; }
int f2() { enum { t = 5, u = 4 / (t - 5) }; return u; }
int f3() { enum { t = 5, u = t + g(1) }; return u; }
int n1 = 7; int f6() { enum { h1 = 3 }; enum { n1, w = 8 / n1 }; return h1 + w; }
int main() { return f1() + f2() + f3(); }
