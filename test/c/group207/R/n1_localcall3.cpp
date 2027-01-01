int f(int a) { return a; } int g(int a) { return a; } struct S { int k; };
int *q(int *f) { return f(1); }
int r(const int f) { return f(1); }
int s() { int &f = *new int; return f(1); }
int u() { enum E { A } f = A; return f(1); }
int v() { int f[3]; return f(1); }
int w() { int f = f(1); return f; }
int x() { auto f = 1; return f(1); }
int main() { return 0; }
