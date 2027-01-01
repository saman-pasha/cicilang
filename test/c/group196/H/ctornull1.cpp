// a list whose nodes' constructor leaves a link null (1.6.214)
#include <cstdio>
#include <cstdlib>
struct Node { int v; own Node *next; Node(int x) : v(x), next(nullptr) {} ~Node() { delete next; } };
class List {
  own Node *head; int n;
public:
  List() : head(nullptr), n(0) {}
  ~List() { delete head; }
  List(const List &) = delete;
  void push(int v) { own Node *k = new Node(v); k->next = move(head); head = k; n++; }
  int sum() const { int s = 0; for (const Node *p = head; p; p = p->next) s += p->v; return s; }
  int size() const { return n; }
};
int main() { List l; for (int i = 0; i < 4; i++) l.push(i); std::printf("%d %d\n", l.sum(), l.size()); return 0; }
