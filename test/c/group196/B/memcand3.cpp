// ... over a const object (1.6.196)
struct S { void g(int) const; void g(double) const; void h(char *) const; };
void w1(const S &s) { s.g("a"); }
void w2(const S &s) { s.h(3); }
void w3(const S &s) { s.g(); }
