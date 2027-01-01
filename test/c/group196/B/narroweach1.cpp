struct P { char c; int k; }; struct Q { Q(char, char); }; int f(P p);
P r1(int n, double d) { return { n, d }; }
P r2(int n, double d) { return P{ n, d }; }
int c1(int n, double d) { return f(P{ n, d }); }
P *n1(int n, double d) { return new P{ n, d }; }
Q q1(int n) { return Q{ n, n }; }
Q *q2(int n) { return new Q{ n, n }; }
Q q3(int n) { return { n, n }; }
char *cs(int n) { return new char[2]{ n, n }; }
int v1(int n, double d) { P a[2] = { { n, d }, { n, d } }; P b{ n, d }; Q q{ n, n }; return 0; }
