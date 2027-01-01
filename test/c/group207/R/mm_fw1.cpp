template <class T> struct Bx { T *p = nullptr; T &operator[](int i) { return p[i]; } };
struct Node { int v; Bx<Node> byid; };
int main() { Node z[2]; Bx<Node> b; b.p = z; b[1] = Node{6, {}}; }
