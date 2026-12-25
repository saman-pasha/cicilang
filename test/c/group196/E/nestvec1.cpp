#include <vector>
class Tree { struct Node { int k; int l = -1, r = -1; Node(int x) : k(x) {} }; std::vector<Node> ns; int n = 0;
public: int add(int k) { ns.push_back(Node(k)); return ++n; }
  template <class F> void walk(F &&f) const { struct W { F &f; const std::vector<Node> &v; void go(int i) { if (i < 0) return; go(v[i].l); f(v[i].k); go(v[i].r); } }; W{f, ns}.go(0); } };
int main() { Tree t; t.add(4); int s = 0; t.walk([&](int k) { s = s * 10 + k; }); return s - 4; }
