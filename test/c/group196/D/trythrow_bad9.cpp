struct M { int v; M &operator=(const M &o) { if (o.v > 5) throw o.v; v = o.v; return *this; } }; struct H { M m; int k; };
int f(H &a, const H &b) { int *p = nullptr; try { a = (p = new int(1), b); delete p; } catch (int e) { return e; } return 0; }
int main() { H a, b; b.m.v = 7; b.k = 0; return f(a, b); }
