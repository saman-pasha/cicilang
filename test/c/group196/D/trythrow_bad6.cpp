struct C { int v; C(int k) : v(k) {} C(const C &o) : v(o.v) { if (v > 5) throw v; } }; struct H { C c; H(int k) : c(k) {} };
int f(const H &b) { int *p = nullptr; try { p = new int(1); H h = b; *p = h.c.v; delete p; } catch (int e) { return e; } return 0; }
int main() { H b(7); return f(b); }
