struct N { N(double) = delete; N(int, int) {} };
void f(N);
N g() { return 2.5; }
int k() { N y = 1.5; f(1.5); N z = {1.5}; const N &w = 1.5; return 0; }
