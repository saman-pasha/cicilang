struct M { long c; friend int cmp(M a, M b) { return a.c < b.c ? -1 : a.c > b.c; } int k() { return c < 3 ? 1 : c > 4; } };
int f(M a, M b, int x) { return a.c < b.c ? -1 : a.c > b.c; } int g(M a, int x) { return a.c < x && x > 3; } int h(M *a, int x) { return a->c < x || x > (3); }
int main() { M a = { 1 }, b = { 2 }; return f(a, b, 1) + 1 + cmp(a, b) + 1; }
