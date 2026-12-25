struct D { int who() { return 1; } int v; static int s; }; struct B { int k; };
int f5(B *q) { return (*q).D::who(); }
int f8(B *q) { return q->zz::nope(); }
int f9(B *q) { return q->zz::nope; }
