struct S { int z; };
int f(S (&ar)[2]) { int n = 0; for (const auto c : ar) { c.z++; n += c.z; } return n; }
