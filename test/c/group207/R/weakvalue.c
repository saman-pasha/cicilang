int w1(int a);
int t1(int a) { return a + 3; }
#pragma weak w1 = t1
typedef int (*F)(int);
int ap(F f) { return f(1); }
F g(void) { return w1; }
F tab[2] = { t1, w1 };
int main(void) { static F s = w1; F p; p = &w1; return ap(w1) + (p != 0); }
