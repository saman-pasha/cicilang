// 1.6.214: a member that a typedef's record has not: the record by its name
typedef struct { int a; } Node, *NodePtr;
typedef struct Tg { int a; } Tn, *TnPtr;
struct { int c; } x1;
typedef struct { Node n; NodePtr p; } H;
typedef union { int a; } *UP;
int f(Node n, NodePtr p, Tn t, TnPtr q, H h, UP u) {
  int k = n.b;
  k = p->b;
  k = t.b;
  k = q->b;
  k = x1.b;
  k = h.n.b;
  k = h.p->b;
  k = (*p).b;
  k = u->b;
  Node l = { .z = 1 };
  k = __builtin_offsetof(Node, zz);
  k = p.a;
  k = n->a;
  Node *r = p;
  k = r->b;
  return n;
}
