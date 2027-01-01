int f(int); int (*p)(int) = f; void t(int **); typedef int (*fp)(int); fp q = f;
int main() { int **a = &p; t(&q); fp *b = &p; fp *c = &q; int (**d)(int) = b; void (**e)(int) = b; const fp *g = &p; return a == 0 && c == b && d == c; }
