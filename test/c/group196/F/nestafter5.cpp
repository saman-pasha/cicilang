struct O { struct J { J() : j(3) {} int j; }; struct I : J { int v() const { return j; } }; struct K { J k[2]; }; I i; K k; }; int main() { O o; return o.i.v() - o.k.k[1].j; }
