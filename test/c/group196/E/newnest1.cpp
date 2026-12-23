template <class T> struct List { struct Node { T v; Node *n; }; int c = 0; void mk(T v) { Node *h = new Node{v, nullptr}; ++c; delete h; } };
struct Base { int b = 1; }; struct Mul : Base, virtual List<int> { Mul() { mk(3); } };
int main() { List<int> l; l.mk(3); Mul m; return l.c + m.c - 2; }
