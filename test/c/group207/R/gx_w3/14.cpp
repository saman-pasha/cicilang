struct N { int v; };
int operator-(const N &, int);
int operator-(const N &, long) = delete;
void d5(N &n) { n - 3; n - 3L; }
