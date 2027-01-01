#include <cstdio>
#include <map>
namespace a { class Item; } namespace b { class Item; }
struct Reg { std::map<int, b::Item> m; std::map<int, a::Item> t; Reg(); ~Reg(); };
namespace b { class Item { public: int k; Item(int k = 3) : k(k) {} ~Item() { std::printf("~i%d ", k); } }; }
template <class T> struct Mid { int x; }; struct Bad { Mid<int> m; };
namespace a { class Item { public: int k; Item(int k = 3) : k(k) {} ~Item() { std::printf("~a%d ", k); } }; }
Reg::Reg() { m[1].k = 4; t[2].k = 8; } Reg::~Reg() { std::printf("Reg "); }
int main() { Reg r; std::printf("%d. ", (int)(r.m.size() + r.t.size())); }
