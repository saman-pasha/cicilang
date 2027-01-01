// a deprecated member's and a function's words on one line, names of one letter among them (1.6.196)
struct S { [[deprecated("no")]] int a; int b; [[deprecated]] void f(); [[deprecated]] static int s; };
int g(S &s) { s.f(); return s.a + s.b; }
int h(S *s) { return s->a + S::s; }
S s1 = {3,
  4}; S s2[2];
struct S3 { [[deprecated("no")]] int a; [[deprecated]] void f(); [[deprecated]] static int s; void h() { f(); a = 1; this->a = 2; s = 3; } };
int k(S3 s, S3 *p) { s.f(); p->a = s.a; p->f(); return S3::s + s.a; }
int main() { return 0; }
