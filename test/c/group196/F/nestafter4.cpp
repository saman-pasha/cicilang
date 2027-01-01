struct O { struct I; int q; I *p; O() : q(7) {} }; struct O::I { O o; int v() const { return o.q; } }; int main() { O::I i; return i.v() - 7; }
