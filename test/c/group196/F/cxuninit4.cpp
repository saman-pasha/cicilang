constexpr int nr(int a) {
  while (a > 3) --a;
  switch (a) { case 1: return 1; default: throw 1; }
}
constexpr int ok = nr(1);
constexpr int x6 = nr(5);
