struct P { int x; P(int a = 0) : x(a) {} operator bool() const { return x; } P operator+(const P &o) const { return P(x + o.x); } bool operator==(const P &o) const { return x == o.x; } };
struct Q { int x; Q(int a = 0) : x(a) {} explicit operator bool() const { return x; } Q operator+(const Q &o) const { return Q(x + o.x); } }; struct R { int x; operator int() const { return x; } R operator+(const R &o) const { return R{ x + o.x }; } }; struct S { int x; S(int); operator int() const; }; S operator-(const S &, const S &);
int main() { P p(1); Q q(2); R r{ 3 }; S s(1); int k = (q + 4).x + (r + 4) + (p + p).x;
  k += (p + 4).x;
  k += p == 4;
  k += (s - 1);
  return k; }
