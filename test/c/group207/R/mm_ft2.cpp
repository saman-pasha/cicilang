#include <vector>
#include <map>
#include <cstdio>
struct Node { int v; std::vector<Node> more; std::map<int, Node> byid; };
int main() {
  Node root{1, {Node{2, {}, {}}}, {}};
  root.byid[9] = Node{6, {}, {}};
  std::printf("%d\n", root.byid[9].v);
}
