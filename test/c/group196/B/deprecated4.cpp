// a deprecated function's call as a place and bound to a reference, a member through auto; a type of decltype has no attribute (1.6.196)
struct E { int a; };
[[deprecated]] int &r() { static int v; return v; }
[[deprecated]] E mk() { return E{1}; }
[[deprecated]] const E *pe();
int j(const int &);
template <class T> int kr(T &&) { return 1; }
struct S { [[deprecated]] int d = 8; int h = 1; };
[[nodiscard]] int h() { return 4; }
[[deprecated]] int g() { return 4; }
decltype(h()) k2();
auto k3() -> decltype(h());
int main() {
  int a = kr(g());
  S s;
  auto dd = s.d;
  auto &rd = s.d;
  s.d++;
  auto fq = &g;
  auto fh = &h, fh2 = h;
  fh(); fh2(); (*fh)(); k2(); k3(); fq();
  const int &cr = g();
  r() = 3;
  r()++;
  int k = mk().a;
  k += pe()->a;
  E e = mk();
  const E &f = mk();
  E &&g = mk();
  return k + a + dd + rd + cr + j(r()) + e.a + f.a + g.a;
}
