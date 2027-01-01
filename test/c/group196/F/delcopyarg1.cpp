struct NC { NC(); NC(const NC &) = delete; int k; }; void g(NC); struct NM { NM(); NM(NM &&); int k; }; void gm(NM);
void f0(NC &d) { throw d; }
void f1(NC &d) { new NC(d); }
void f2(NC &d) { NC e(d); }
void f3(NC &d) { g(d); }
void f4(NM &d) { throw d; }
void f5(NM &d) { gm(d); }
NC f6(NC &d) { return d; }
NM f7(NM &d) { return d; }
struct H { NC n; }; void gh(H); void f8(H &h) { gh(h); H k = h; throw h; }
struct NR { const NC &r; int &i; }; void gr(NR); void f9(NR &h) { gr(h); NR k = h; throw h; }
struct NC2 { NC2() {} NC2(const NC2 &) = delete; NC2(NC2 &&) {} }; void g2(NC2); void f10(NC2 &d) { g2(NC2()); g2(static_cast<NC2 &&>(d)); g2(d); }
NC f11() { NC d; return d; }
NM f12() { NM d; return d; } NM f2(NM d) { return d; } NM f3(NM &&d) { return static_cast<NM &&>(d); }
struct K { NC n; int j; NC &g() { return n; } NC c() { return n; } }; auto f13(NC &d) { return d; }
