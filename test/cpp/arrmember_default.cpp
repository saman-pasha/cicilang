struct M { int v; M(int x) : v(x) {} };
struct H { M a[2]; int n; };
int main() { H h; return h.n; }
