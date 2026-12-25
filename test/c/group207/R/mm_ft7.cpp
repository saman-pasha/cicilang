template <class T> struct Bx { T *p = nullptr; T &at(int); T &operator[](int i) { return p[i]; } };
struct Node { int v; Bx<Node> byid; };
int main() {
  Node root{1, {}};
  Node z[2];
  root.byid.p = z;
  root.byid[1] = Node{6, {}};
}
