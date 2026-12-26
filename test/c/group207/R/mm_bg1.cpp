struct S { S(int); S(); };
struct F8 { F8(const S &); F8(S *); };
struct F9 { F9(S); F9(const F9 &); };
struct G1 { G1(S); G1(int, int); };
struct H { F8 f; H() : f({1}) {} };
F8 g({1});
void t() {
  F8 a({1});
  F8({1});
  F9 b({1});
  new F8({1});
  G1 c({1});
  G1 d({});
  F8 e({});
}
