struct { int n; int a; } t = { 3, 1 }; typedef struct { int k; } TD; TD td = { 0 };
int main() { auto y = t; auto z = td; TD w = td; return y.n - 3 + z.k + w.k; }
