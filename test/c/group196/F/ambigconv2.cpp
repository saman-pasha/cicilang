struct G { int v; G(int x) : v(x) {} };
struct D : G { using G::G; };
int bs(const G &) { return 1; }
int bs(const D &) { return 2; }
int main() { return bs({3}); }
