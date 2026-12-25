#include <vector>
struct Node { int v; std::vector<Node> more; std::vector<Node> byid; };
int main() {
  Node root{1, {Node{2, {}, {}}}, {}};
  root.byid.resize(3);
  root.byid[1] = Node{6, {}, {}};
}
