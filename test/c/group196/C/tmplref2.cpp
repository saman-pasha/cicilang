template <class T> struct Pt { T v; };
struct Node { int k; };
struct O { int o; };
void ins(Pt<Node> &t);
int &pick(Pt<int> &p);
void f() {
  O o; ins(o);
  const Pt<Node> c{}; ins(c);
  ins(Pt<Node>());
  Pt<int> q; ins(q); pick(q) = 3;
  int i = 0; ins(i);
}
