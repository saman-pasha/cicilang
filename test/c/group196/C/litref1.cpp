struct S { S(const char *); int a; }; struct Q { int a; };
struct M { void m(char &); void a(char (&)[2]); void b(const char (&)[3]); void s(S &); void q(Q &); void w(const wchar_t (&)[2]); void p(const char *&); void pc(const char *const &); };
int main() {
  M m; m.m("x"); m.a("x"); m.b("x"); m.s("x"); m.q("x"); m.w("x"); m.p("x"); m.pc("x"); m.b("xy"); m.w(L"x");
  void (*fp)(char &) = nullptr; fp("x");
}
