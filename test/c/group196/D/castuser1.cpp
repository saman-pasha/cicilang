#include <cstdio>
#include <string>
#include <string_view>
#include <vector>
struct L { std::string_view s; explicit L(std::string_view q) : s(q) {} int next() const { return (int)s.size(); } };
class Par { L l; int t; public: explicit Par(std::string_view s) : l(s), t(l.next()) {} int e() const { return t; } };
struct Id { int v; Id(int x) : v(x) {} };
struct Box { Id i; explicit Box(Id x) : i(x) {} };
struct Box2 { Id i; Box2(const Id &x) : i(x) {} };
struct Nm { std::string n; Nm(const std::string &s) : n(s) {} };
struct Gives { operator Id() const { return Id(70); } };
int use(const Box2 &b) { return b.i.v; }
Par mk(const char *s) { return Par(s); }
int main() {
  for (const char *s : {"ab", "cde"}) printf("%d\n", Par(s).e());
  const char *q = "abcd"; Par p(q); printf("%d %d\n", p.e(), Par("x").e());
  printf("%d %d %d %d\n", static_cast<Par>(q).e(), ((Par)q).e(), Par{q}.e(), mk("hello!").e());
  Par *n = new Par("xyz"); printf("%d\n", n->e()); delete n;
  printf("%d %d %d %d\n", Box(3).i.v, Box2(4).i.v, use(Box2(5)), Box('a').i.v);
  printf("%s %s\n", Nm("nm").n.c_str(), Nm{"braces"}.n.c_str());
  printf("%d %d\n", Box(Gives()).i.v, Box(Id(8)).i.v);
  std::vector<Par> v; v.emplace_back("four"); v.push_back(Par("fives")); int t = 0; for (const Par &x : v) t += x.e(); printf("%d\n", t);
}
