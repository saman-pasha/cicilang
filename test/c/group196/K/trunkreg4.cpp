struct H { int p = 1; H(int) {} H() = default; };
int f() { H h(1, 2); return h.p; }
