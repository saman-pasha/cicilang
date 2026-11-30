// the members that the rules of a member's faults keep in C++ (1.6.90): a nested class's member, a static member of a class declared
// only, a pointer to one, a vector of a class defined later, a template's members of its own type's pointer and of a dependent bit-field
#include <cstdio>
#include <vector>
struct I;
struct Node;
struct M {
  struct In { int x; };
  In in;
  int a;
  static I *sp;
  I *p;
};
template <class T> struct V { T t; V *next; T bits : 4; };
struct G { std::vector<Node> nodes; M m[2]; V<int> v; };
struct Node { int v; };
struct I { int z; };
I *M::sp = nullptr;
int main() {
  G g; g.nodes.push_back(Node{3}); g.m[1].in.x = 4; g.v.t = 5; g.v.bits = 6; g.v.next = nullptr;
  std::printf("%d %d %d %d %d\n", g.nodes[0].v, g.m[1].in.x, g.v.t, (int)g.v.bits, M::sp == nullptr);
  return 0;
}
