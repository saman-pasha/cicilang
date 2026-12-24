struct Big { char b[100]; }; struct Sm { int a, b; }; struct CC { CC(const CC &); CC(int); int z; ~CC(); };
int f(const CC (&ar)[2], Big (&bs)[3], Sm (&ss)[2]) {
  int n = 0;
  for (const Big b : bs)
    n += b.b[0];
  for (const Sm s : ss)
    n += s.a;
  for (const CC c : ar)
    n += c.z;
  for (const auto c : ar)
    n += c.z;
  for (const auto &c : ar)
    n += c.z;
  for (auto c : ar)
    n += c.z;
  return n; }
