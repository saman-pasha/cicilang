struct Q { Q(char, char); Q(char); int m(); };
struct A2 { char c; int k; };
int g(Q q); int ga(A2 a);
Q q1(int n) { return Q{ n, 'a' }; }
Q q2(int n) { return { n, 'a' }; }
void f(int n) {
  Q a = Q{ n, 'a' };
  Q b{ n, 'a' };
  Q c = { n, 'a' };
  g(Q{ n, 'a' });
  g({ n, 'a' });
  Q d[2] = { { n, 'a' }, { 'b', 'c' } };
  Q *e = new Q{ n, 'a' };
  Q{ n, 'a' }.m();
  auto h = Q{ n, 'a' };
  Q i{ n };
  Q j = Q{ n };
  Q k(Q{ n });
  a = Q{ n, 'a' };
  a = { n, 'a' };
  const Q &r = Q{ n, 'a' };
  Q{ n, 'a' };
  (void)Q{ n };
  n ? Q{ n, 'a' } : a;
  A2 z = A2{ n, 1 };
}
int gn; Q g2{ gn, 'a' };
Q g3 = Q{ gn, 'a' };
