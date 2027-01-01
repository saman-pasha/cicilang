// an undeclared function called in several blocks of one function (1.6.214)
int printf(const char *, ...);
int f(int a) { { foo(1); } foo(2); foo(3); return 0; }
int g(int a) { foo(1);
 { foo(2); } return 0; }
int h(int a) { if (a) { foo(1); }
 else { foo(2); }
 return 0; }
int i(int a) { if (a)  foo(1);
 else  foo(2);
 return 0; }
int j(int a) { for (int i = 0; a; i++) foo(1);
 foo(2);
 while (a) { foo(3); }
 return 0; }
int k(int a) { while (a) { bar(3); }
 do { bar(4); } while (bar(4));
 return bar(3); }
int l(int a) { switch (a) { case 1: { bar(1); break; }
 case 2: bar(3); break;
 case 3: bar(4); }
 return 0; }
int m(int a) { int x = ({ bar(1); });
 return bar(2); }
int n(int a) { int x = a ?: bar(1);
 return bar(2); }
int o(int a) { { printf("%s", foo(1)); }
 { char *p = foo(2); a = *p; }
 return sizeof(foo(3)) + a; }
int p(int a) { { puts("a"); }
 { puts("b"); } puts("c"); return 0; }
