static const int d[2][2] = {4, 5, 6, 7};
struct P { int x, y[2]; };
static const struct P p[2] = {1, 2, 3, 4, 5, 6}, q = {7, 8, 9};
static const char s[2][4] = {"ab", "cd"};
static const int e[3][2] = {{4}, 6, 7};
enum { E = d[1][0], F = p[1].y[0], G = q.y[1], H = p[0].x, I = e[0][1] + 1, J = e[2][1] + 2, K = e[1][1] };
int a[d[0][1]];
struct B { int k : e[1][0]; };
int f(int n) { switch (n) { case d[1][1]: return 1; case p[1].x: return 2; } _Static_assert(q.y[0] == 8, ""); enum { L = q.x }; return L; }
int main(void) { struct B b = {31}; return E + F + G + H + I + J + K + sizeof(a) / 4 + b.k + f(7) * 100 + f(4) * 10 + f(0) - 193 + s[1][0] - 99 + 1; }
