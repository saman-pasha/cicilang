struct N { int v; N() = delete; N(int) = delete; };
int operator-(const N &, int) = delete;
void d5(N &n) { n - 3; }
