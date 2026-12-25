// ... the library's: a map, a list and a set that a call gives, each whose nodes point back into it
#include <cstdio>
#include <list>
#include <map>
#include <string>
struct Node { std::map<std::string, Node> kids; int v = 0; std::string str() const { std::string r = std::to_string(v) + "{"; bool f = true; for (const auto &[k, j] : kids) { if (!f) r += ","; f = false; r += k + ":" + j.str(); } return r + "}"; } };
static Node leaf(int v) { Node n; n.v = v; return n; }
static Node tree() { Node n; n.v = 1; n.kids["b"] = leaf(2); n.kids["a"] = leaf(3); return n; }
static std::list<int> three() { std::list<int> l; for (int i = 0; i < 3; i++) l.push_back(i * i); return l; }
static int sum(const std::list<int> &l) { int s = 0; for (int x : l) s += x; return s; }
int main() { std::printf("%s\n", tree().str().c_str()); std::printf("%d %d %d\n", sum(three()), three().back(), tree().kids.rbegin()->second.v); return 0; }
