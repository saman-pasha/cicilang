extern "C" int printf(const char *, ...);
int at, cnt;
int tick(int k) { if (++cnt == at) { printf("T%d ", k); throw k; } return k; }
struct A { int v; A(int k) : v(tick(k)) { printf("+%d ", v); } ~A() { printf("-%d ", v); } };
int two(int n) {
  int s = 0; A x(1);
  for (int i = 0; i < 2; i++) {
    try { A y(10); s += tick(11); } catch (int e) { printf("a%d ", e); A y(20); s += tick(21); if (e == 11) throw; }
    try { A y(30); s += tick(31); { A y(32); s += tick(33); } } catch (int e) { printf("b%d ", e); A y(40); s += tick(41); }
    try { try { A z(50); s += tick(51); } catch (char) { s++; } } catch (int e) { printf("c%d ", e); A y(60); s += tick(61) + n; }
  }
  try { A y(70); s += tick(71); } catch (char) { printf("never "); }
  { A y(80); s += tick(81); }
  return s;
}
int none(int n) noexcept { int s = 0; try { A y(1); s = tick(2); } catch (...) { printf("d "); } { A y(3); s += n; } return s; }
int main() {
  for (at = 0; at < 30; at++) { cnt = 0; try { printf("=%d\n", two(1)); } catch (int e) { printf("!%d\n", e); } }
  for (at = 0; at < 3; at++) { cnt = 0; printf("=%d\n", none(1)); }
  return 0;
}
