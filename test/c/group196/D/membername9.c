// a record's own name where a typedef has its tag's (1.6.196)
typedef struct node { int v; } node;
typedef struct Q { int v; } Q_t;
int a(node *n) { return n->w; }
int b(Q_t *n) { return n->w; }
int c(node n) { return n.w; }
int d(struct node n) { return n.w; }
