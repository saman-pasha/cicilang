struct R { int k; }; int g = 3; const int cg = g; int fn();
int main() { int k = 2; const int ck = 4; const int dk = k; static int sk = 5; R r = { 1 };
  enum { Q = k };
  enum class E { R1 = k };
  enum { Q2 = ck, Q3 = dk };
  enum { Q4 = sk };
  enum class E2 { R4 = sk };
  enum { Q5 = r.k };
  enum class E3 { R5 = 5 + r.k };
  return 0; }
