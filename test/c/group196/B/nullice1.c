int g(int); int k; const int cz = 0;
int *p1 = 0 && 5;
int *p2 = 1 ? 0 : k;
int *p4 = 0 && (3, 4);
int *p5 = 1 ? 0 : (3, 4);
int *p6 = 1 ? 0 : 1 / 0;
int *p7 = 0 * (1 ? 2 : 3);
void f(void) { int *q; q = 0 && g(1); q = 0 && k; q = 1 ? 0 : k; q = 0 && (3, 4); q = 1 ? 0 : g(1); q = 0 * k; q = 1 ? 0 : (3, 4); q = 0 && 1; if (q == (0 && k)) q = 0; g(0 && k); }
int main(void) { return 0; }
