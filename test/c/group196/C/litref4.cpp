void a(char &); void b(const char (&)[3]); void c(char (&)[2]); void d(int &); void e(const char *&); void g(char *);
struct S { S(int); S(const char *); }; void h(S &); void i(const S &); void j(S &&); void k(volatile S &); void l(const volatile S &);
struct M { void m(char &); void n(S &); void o(S &); void o(S &, int); };
int main() {
  a("x"); b("x"); c("x"); d("x"); e("x");
  h(1); h("x"); i(1); j(1); k(1); l(1); M m; m.m("x"); m.n(3); m.o(3);
  S s(1); const S cs(2); h(cs); j(s); k(cs); l(cs); i(1.5);
}
