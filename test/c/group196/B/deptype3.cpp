// a deprecated class of a namespace among the library's templates, other names like it and its own members (1.6.196)
#include <vector>
#include <map>
namespace a { struct [[deprecated]] Old { int v = 0; Old() = default; explicit Old(int x) : v(x) {} bool operator<(const Old &o) const { return v < o.v; } static int cnt; struct Nest { int n; }; enum Col { red, blue }; }; int Old::cnt = 0;
  struct User { Old o; std::vector<Old> v; Old get() const; void set(const Old &x, int n = Old::cnt); friend class Old; User(Old); ~User(); };
  Old User::get() const { return o; }
  void User::set(const Old &x, int n) { o = x; for (const Old &e : v) n += e.v; }
  User::User(Old x) : o(x) {}
  User::~User() {} }
namespace b { struct Old { int w; }; Old z; int k(Old q) { return q.w; } }
enum class [[deprecated("use N")]] Mode : unsigned char { on = 1, off };
constexpr Mode dm = Mode::on;
template <Mode M> struct Sw { static constexpr int v = (int)M; };
template <class T> int gen(T t) { return sizeof(T); }
int sw(Mode m) {
  switch (m) {
    case Mode::on: return 1;
    case Mode::off: return Sw<Mode::off>::v;
  }
  return 0;
}
typedef void (*Fp [[deprecated]])(int);
Fp fp = nullptr;
struct Holder { a::Old *p; a::Old::Nest n; using T = a::Old; T t; int c = a::Old::red; };
[[deprecated]] inline a::Old mk() { a::Old t; return t; }
[[deprecated]] a::Old mk2(a::Old);
extern "C" { struct [[deprecated]] CS { int i; }; int cf(struct CS *p); }
int cf(CS *p) { return p ? p->i : 0; }
int main() {
  a::Old *q = new a::Old[2];
  delete[] q;
  std::map<int, a::Old> m;
  m[1] = a::Old(3);
  auto it = m.find(1);
  b::Old bo{1};
  using a::Old;
  Old u, w(4);
  if (Old c; c.v == 0) u = c;
  auto f = [&](const Old &x) -> int { return x.v + bo.w; };
  int s = gen<Old>(u) + gen(w) + f(u) + static_cast<int>(sizeof(Old));
  { struct Old { int l; } lo{2}; s += lo.l; }
  s += it->second.v + sw(dm) + (fp == nullptr);
  const Old &r = u, *pr = &w;
  return s + r.v + pr->v + b::k(bo);
}
