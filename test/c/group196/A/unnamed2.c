/* ... in C, a member's by its record too (1.6.218) */
struct s { struct { int a; } in; };
int g(struct s v) { int *p = v.in; return v.in.b; }
struct t { struct { union { int x; } u; } in; };
int h(struct t v) { struct { int q; } z; return v.in.u.b + z.r; }
