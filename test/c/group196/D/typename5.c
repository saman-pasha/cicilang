// a statement's operand by its typedef (1.6.196)
typedef struct { int r; } rgb;
typedef struct node { int v; } node;
int f(rgb c, node n, node *p) { switch (c) { case 1: ; } switch (n) { default: ; } switch (p) { default: ; } if (c) return 1; do ; while (n); return c ? 1 : 2; }
