struct N { int v; };
int operator-(const N &, int) = delete;
void d5(N &n) { n - 3; }
