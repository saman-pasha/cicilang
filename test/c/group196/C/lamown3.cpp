struct P { int x; int v[2]; };
int main() {
  int n = 2; P p{1, {}}; int w[2] = {};
  auto a = [n] { ++n; };
  auto b = [=](int k) { p.x = k; return n; };
  auto c = [n](auto k) { n = k; };
  auto d = [m = n] { m += 1; };
  auto e = [n](auto k) { n = 4; };
  auto f = [=] { p.v[0] = 1; };
  auto g = [=] { w[1]++; };
  auto h = [=] { ++p.x; };
}
