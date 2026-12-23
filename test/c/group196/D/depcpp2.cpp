struct S { [[deprecated("no")]] int a; int b; [[deprecated]] void f(); [[deprecated]] static int s; };
int g(S &s) { s.f(); return s.a + s.b; }
int h(S *s) { return s->a + S::s; }
int main() { S s{1, 2}; int S::*p = &S::a; return s.*p; }
S s1 = {3,
  4}; S s2[2];
