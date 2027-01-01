struct S { int z; S(const S &); S(int); };
int f(S (&ar)[2]) { int n = 0; for (const auto c : ar) { c.z = 1; n += c.z; } for (const auto &c : ar) { c.z = 1; } return n; }
