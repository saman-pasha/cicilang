/* cicilang 1.6.214: a function's reference to a template's instance, its argument an object of it */
extern "C" int printf(const char *, ...);
template<class T> struct Pt { T *p; explicit Pt(T *q = nullptr) : p(q) {} Pt(const Pt &) = delete; Pt(Pt &&o) : p(o.p) {} T *operator->() const { return p; } explicit operator bool() const { return p; } };
struct Node { int v; Pt<Node> l, r; explicit Node(int v) : v(v) {} };
Node pool[8]{ Node(0), Node(0), Node(0), Node(0), Node(0), Node(0), Node(0), Node(0) }; int used;
Node *mk(int v) { pool[used].v = v; return &pool[used++]; }
void ins(Pt<Node> &t, int v) { if (!t) t.p = mk(v); else ins(v < t->v ? t->l : t->r, v); }
int depth(const Pt<Node> &t) { if (!t) return 0; int a = depth(t->l), b = depth(t->r); return 1 + (a > b ? a : b); }
int main() { Pt<Node> t; int vs[] = { 5, 2, 8, 1 }; for (int v : vs) ins(t, v); printf("%d %d\n", depth(t), t->l->v); return 0; }
