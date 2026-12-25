void a4(const char &); void a5(const int &); void a6(int); void a7(const double &); void a8(char &&); void a9(const long &); void a9(int *);
struct S { void m(const char &); void n(const int &); S(const char &); }; struct U { U(const int &); };
void g(const char *c, int *i, S *s) { a4(c); a5(i); a6(i); a7(i); a8(c); a9(c); s->m(c); s->n(i); S t(c); S v = c; U u(i); U w = i; new U(c); const int &r = i; }
