struct S { int a; const int b; int f() const { a = 3; return b; } };
const int g = 4;
void h(const int p, const S *q) {
  const int x = 1;
  x = 2;
  g = 5;
  p = 3;
  q->a = 4;
  S s{1, 2};
  s.b = 7;
  const auto [c, d] = s;
  c = 5;
  const int &r = x;
  r = 3;
  x++;
  ++p;
}
