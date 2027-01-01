struct D { int x; D() {} D &operator=(const D &) = default; };
void i(D &p) { D d = p; }
struct M { D d; int k; };
void j(M &m) { M n = m; }
D k(D &a) { return a; }
