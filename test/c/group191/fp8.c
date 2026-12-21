float x = 1.5f;
int f(int *x) { int *p = x; return *p; }
int main(void) { int v = 0; return f(&v); }
