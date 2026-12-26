#include <cstdio>
#include <deque>
#include <map>
#include <memory>
#include <set>
#include <string>
#include <unordered_map>
#include <vector>
namespace a { class Item; class Other; class Gone; }
namespace b { class Item; }
struct Reg {
  std::map<std::string, a::Item> m; std::unordered_map<int, b::Item> u; std::unique_ptr<a::Other> o; std::shared_ptr<a::Item> s; std::vector<std::map<int, a::Other>> v;
  std::map<int, std::unique_ptr<b::Item>> pu; std::map<int, a::Gone *> g; std::vector<a::Gone *> gv;
  Reg(); ~Reg(); int fill();
};
namespace a {
struct Base { virtual ~Base() { std::printf("~Base "); } virtual int id() const { return 0; } };
class Item : public Base { std::string n; public: Item(const char *s = "?") : n(s) {} ~Item() { std::printf("~a%s ", n.c_str()); } int id() const override { return (int)n.size(); } };
}
namespace b { class Item { public: int k; std::vector<a::Item> in; Item(int k = 3) : k(k), in(1, a::Item("in")) {} ~Item() { std::printf("~b%d ", k); } }; }
namespace a { class Other { public: b::Item bi; std::map<int, Item> mi; Other() : bi(9) { mi[4] = Item("four"); } ~Other() { std::printf("~o "); } }; }
Reg::Reg() : o(new a::Other) {}
Reg::~Reg() { std::printf("\n~Reg "); }
int Reg::fill() {
  m["x"] = a::Item("one"); u.emplace(1, b::Item(5)); s = std::make_shared<a::Item>("sh"); v.resize(1); v[0][7]; pu[2] = std::unique_ptr<b::Item>(new b::Item(8)); g[1] = nullptr; gv.push_back(nullptr);
  int r = 0; for (auto &x : m) r += x.second.id(); for (auto &x : u) r += x.second.k; r += s->id() + o->bi.k + v[0][7].mi[4].id() + pu[2]->k;
  return r + (int)gv.size();
}
int main() { Reg r; int k = r.fill(); std::printf("\n%d", k); }
