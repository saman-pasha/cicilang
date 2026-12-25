void f(void) {
  { g(1); }
  g(2);
  if (g(3)) { g(4); h(1); }
  h(2);
  for (int i = q(1); i; ) { q(2); r(1); }
  q(3);
  r(2);
  while (s(1)) t(2);
  t(3); s(3);
}
void g2(void) { g(5); }
