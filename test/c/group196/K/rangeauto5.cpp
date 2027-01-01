struct S { int z; S(const S &) = default; S(int k) : z(k) {} ~S() {} };
int f(const S (&ar)[2]) { int n = 0; for (auto c : ar) { c.z++; n += c.z; } return n; }
int main() { const S ar[2] = {S(4), S(5)}; return f(ar); }
