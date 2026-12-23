// ... a reference's parameter, and a const object's member that is not const (1.6.196)
struct U { int x; };
struct S { void r(int &); void rr(int &&); void ur(U &q); void cc(const char *&); void get(); int two(); int two() volatile; };
void w3() { S s; s.r(3); }
void w6() { S s; const int c = 0; s.r(c); }
void w7(const S s) { s.get(); }
void w8(const S *s) { s->two(); }
void w9() { S s; double d = 0; s.r(d); }
