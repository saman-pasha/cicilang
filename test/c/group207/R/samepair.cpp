// two operands of one type: its (aka ...) is said with the first alone (1.6.210)
typedef struct P { int a; } P; typedef struct { int b; } Q; typedef P R; typedef struct S0 { int c; } S1;
int main() {
  P p{1}, p2{2}; Q q{2}, q2{3}; R r{3}, r2{4}; S1 s{4}, s2{5};
  p < p2;
  q + q2;
  r < r2;
  s & s2;
  p == r;
  p < s;
  return 0;
}
