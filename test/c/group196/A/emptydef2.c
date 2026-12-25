/* ... an old-style definition before a declaration that has a prototype, and after one (1.6.218) */
int a() { return 1; }
int a(int);
int b(x) int x; { return x; }
int b(int);
int c(x) int x; { return x; }
int c(void);
int d(char);
int d(x) char x; { char e = 300; return x; }
