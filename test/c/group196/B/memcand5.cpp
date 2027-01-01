// ... over a const object whose const members the arguments misfit by number and type (1.6.214)
struct S { void m(int) const; void m(const char *, int) const; void k(int, int) const; void k(char *) const; };
void w1(const S &s) { s.m(2.5, 1); }
void w2() { const S s = {}; s.k(1, 2, 3); }
