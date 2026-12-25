/* a tag's scope ends with its block, its function or its prototype (C17 6.2.1/4) */
int f1(void) { { struct s1 { char c[9]; } x; x.c[0] = 1; }
 struct s1 y;
 return 0; }
int f2(void) { { struct s2 { char c[9]; } x; x.c[0] = 1; }
 struct s2 *y = 0;
 return y->c[0]; }
int f5(void) { { enum e5 { A = 3 }; }
 enum e5 x; return 0; }
int f10(void) { { struct s10 { char c[9]; } x; }
 return ((struct s10 *)0)->c[0]; }
int f12(struct s12 { int a; } *p);
int g12(void) { return sizeof(struct s12); }
void g13(void) { struct s13 { int a; }; }
int h13(void) { return sizeof(struct s13); }
int main(void) { return 0; }
