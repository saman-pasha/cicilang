int printf(const char *, ...);
int g6 = (float)16777217 == 16777217; enum { M = (float)16777217 == 16777217 }; static int t = (float)16777217 != 16777217; int u = (float)16777217 > 16777216; int v = 16777217 == (float)16777216; int w = 16777217.0f == 16777217, x = 16777217 <= 16777216.0f;
int main(void) { int k = (float)16777217 == 16777217; int n = 16777217; int k2 = (float)n == n, k3 = (float)16777217 == n; printf("%d %d %d %d %d %d %d | %d %d %d\n", g6, M, t, u, v, w, x, k, k2, k3); return 0; }
