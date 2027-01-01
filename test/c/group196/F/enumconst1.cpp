enum class Col : unsigned char { R = 1 }; enum class Ci { R = 1 }; enum Pc : char { PR = 1 }; enum Pl { P1 = 1 };
int id(Col c) { return (int)c; } int ii(Ci c) { return (int)c; } int ip(Pc c) { return c; } int il(Pl c) { return c; }
int main() { const Col a = Col::R; const Ci b = Ci::R; const Pc c = PR; const Pl d = P1; Col e = a; volatile Ci f = Ci::R; static const Col g = Col::R; return id(a) + ii(b) + ip(c) + il(d) + id(e) + ii(f) + id(g) - 7; }
