struct H { int v = 1; H() = default; H(int a) : v(a) {} };
struct Q { int q; };
int f() { Q q; H h("x"); return 0; }
int g() { Q q; H h(q); H k(1, 2); return 0; }
struct In { H h; In() : h(nullptr) {} };
