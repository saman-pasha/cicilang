#include <cstdio>
#include <list>
#include <map>
#include <string>
#include <utility>
#include <vector>
template <class A, class B> struct pr { A first; B second; pr(const A &a, const B &b) : first(a), second(b) {} };
template <class T> struct hold { T *p; hold(T *q = nullptr) : p(q) {} T copy(const T &x) const { return x; } bool none() const { return !p; } };
template <class T> struct opt { T v; int k; };
template <class T> struct two { pr<int, T> a[1]; two(const T &t) : a{pr<int, T>(7, t)} {} };
namespace n {
class Tok; class Never; class Emp;
struct Pr {
  std::list<std::pair<int, Tok>> st; std::map<int, Tok> mp; std::vector<std::pair<Tok, int>> vc; hold<pr<int, Tok>> h; hold<two<Tok>> tw; hold<Never> *nv = nullptr; opt<Emp> *oe = nullptr; opt<opt<Emp>> *oo = nullptr;
  int f(); void add(int, const char *); Pr(); ~Pr();
};
class Tok { public: int t; std::string v; Tok(int t, std::string v) : t(t), v(v) {} ~Tok() { std::printf("~%d%s ", t, v.c_str()); } };
class Emp { public: int e; Emp() : e(6) {} ~Emp() { std::printf("~E "); } };
}
n::Pr::Pr() {}
n::Pr::~Pr() { std::printf("Pr "); }
void n::Pr::add(int k, const char *s) { st.emplace_back(k, Tok(k, s)); mp.emplace(k, Tok(k + 10, s)); vc.push_back({Tok(k + 20, s), k}); }
int n::Pr::f() {
  std::pair<int, Tok> d = this->st.front();
  for (std::pair<int, Tok> e : this->st) if (e.first > d.first) d = e;
  int s = d.first + (int)d.second.v.size();
  for (auto &x : mp) s += x.second.t;
  for (auto &x : vc) s += x.first.t * x.second;
  pr<int, Tok> q(1, Tok(2, "q")); pr<int, Tok> c = h.copy(q); s += c.second.t + h.none();
  two<Tok> w(Tok(4, "w")); two<Tok> z = tw.copy(w); s += z.a[0].second.t + z.a[0].first;
  opt<Emp> o; s += o.v.e; opt<opt<Emp>> o2; s += o2.v.v.e;
  return s;
}
int main() { n::Pr p; p.add(1, "a"); p.add(3, "bcd"); int r = p.f(); std::printf("\n%d\n", r); }
