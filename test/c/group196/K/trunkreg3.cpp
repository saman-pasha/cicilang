struct H { int p = 1; H() = default; H(int) {} };
int f() { H h("x"); return h.p; }
