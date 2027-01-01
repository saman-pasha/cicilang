struct P { int a, b; }; struct S { int x[2]; int y; };
int main() { int v = 5; int &r = v; P p[2] = {r, 1, r, 3}; P q[] = {r, 1, r, 3}; S s[2] = {r, r, r, 1, 2, 3}; int m[2][2] = {r, r, r, r}; return p[1].a - 5 + (int)(sizeof q / sizeof *q) - 2 + s[1].y - 3 + m[1][1] - 5; }
