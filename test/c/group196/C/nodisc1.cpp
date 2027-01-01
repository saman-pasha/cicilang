struct [[nodiscard]] S { int a; S(int x = 0) : a(x) {} };
struct [[nodiscard("lost")]] R { int a; };
struct P { [[nodiscard]] P(int); [[nodiscard("cc")]] P(char, char); P(); [[nodiscard]] operator int(); [[nodiscard]] P operator+(int); };
enum class [[nodiscard("e")]] E { A }; enum [[nodiscard]] E2 { B };
S mk(); S &mr(); S *mp(); const S mc(); R r1(); E ge(); E2 g2(); [[nodiscard("fn")]] R both(); [[nodiscard]] int *pp(); [[nodiscard]] int &rr();
struct Q { S m(); static R s(); virtual E v(); [[nodiscard]] virtual int w(); [[nodiscard("st")]] static int st(); [[nodiscard]] int c() const; };
template <class T> [[nodiscard]] T tf(T t) { return t; }
[[nodiscard]] int ov(int); int ov(char);
void f(Q q, Q *p, S s, P o, const Q &r) {
  mk(); mr(); mp(); mc(); r1();
  ge(); g2(); both(); pp(); rr();
  q.m(); Q::s(); q.v(); p->v();
  p->w();
  q.w();
  S(1);
  S();
  S{2};
  R{3};
  R();
  P(2);
  P('a', 'b');
  P(); (void)mk(); static_cast<void>(mk());
  o + 1;
  mk(), 1;
  s.a ? mk() : mk();
  auto l = []() -> S { return S(1); };
  l();
  S t = mk();
  for (;;) { mk(); break; }
  if (s.a) mk(); else r1();
  p->st(); Q::st(); r.c(); tf(3); tf('a'); ov(1); ov('a');
}
int main() { return 0; }
