struct Zr { int &q; }; struct K4 { Zr z; K4() {} };
struct K5 { Zr z; K5(int) {} };
struct Zc { const int q; }; struct K6 { Zc z; K6() {} };
struct Zd { const int q; int r() { return q; } }; struct K7 { Zd z; K7() : z() {} };
struct Ze { Ze() = delete; Ze(int); }; struct K8 { Ze z; K8() : z() {} };
struct K9 { Ze z[3]; K9() {} };
struct Zf { int &q; int r() { return q; } }; struct Ka { Zf z; Ka() {} };
union U { const int q; }; struct Kb { U u; Kb() {} };
