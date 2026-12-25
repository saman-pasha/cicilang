// ... its elements const, its count (1.6.214)
void f() { auto &[c, d, e] = "xy"; c = 'z'; }
void g() { auto [c, d] = "xy"; }
void h() { const auto [c, d] = "x"; c = 1; }
