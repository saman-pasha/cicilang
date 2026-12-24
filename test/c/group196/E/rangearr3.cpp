struct P { int a; int get() const { return a; } void set() { a = 1; } };
int f1() { int is[2] = {1, 2}; for (const auto &x : is) x = 3; return is[0]; }
int f2() { int is[2] = {1, 2}; for (const auto x : is) x = 3; return is[0]; }
int f3() { P is[2] = {{1}, {2}}; for (const auto &x : is) x.set(); return is[0].a; }
int f4() { const P is[2] = {{1}, {2}}; for (auto &x : is) x.set(); return is[0].a; }
int f5() { P is[2] = {{1}, {2}}; for (auto x : is) x.nope(); return 0; }
int f6() { P is[2] = {{1}, {2}}; for (auto *x : is) x->get(); return 0; }
int f7() { const int is[2] = {1, 2}; for (auto &x : is) x = 3; return is[0]; }
int f8() { const int *is[2] = {}; for (auto x : is) *x = 3; return 0; }
int m1() { P q{1}; auto *x = q; return 0; }
int m2() { int q = 1; auto *x = q; return 0; }
int m3() { P q[2] = {}; for (auto *x : q) x->a = 1; return 0; }
int m4() { int q[2] = {}; for (auto *x : q) *x = 1; return 0; }
