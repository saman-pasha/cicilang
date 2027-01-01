extern "C" int printf(const char *, ...);
struct Rg { int d[3] = {1, 2, 3}; Rg &self() { return *this; } Rg val() const { return *this; } }; Rg rg; Rg *pr() { return &rg; }
int main() { int n = 0;
  for (int x : rg.self().d) n += x;
  for (int &x : rg.self().d) x++;
  for (int x : pr()->d) n += x;
  for (int x : pr()->self().d) n += x;
  for (int x : rg.val().d) n += x;
  for (int x : Rg().d) n += x;
  auto &z = rg.self().d; int (&w)[3] = rg.self().d; int *q = rg.self().d; z[0] += w[1] + q[2];
 printf("%d %d %d %d\n", n, rg.d[0], rg.d[1], rg.d[2]); return 0; }
