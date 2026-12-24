// a type that a type specifier, a parameter's type or a function's result defines (1.6.204)
int a = sizeof(struct s { int a; });
int b = (int)sizeof(struct { int a; });
int c = (enum e { A, B })1;
int f() { return sizeof(union y { int k; }) + alignof(struct z2 { int c; }) + static_cast<enum e3 { Q }>(1); }
int g(struct pp { int a; } p);
int g2(int q, struct { int a; } *p, enum { K2 } r);
int i = sizeof(enum : int { M });
