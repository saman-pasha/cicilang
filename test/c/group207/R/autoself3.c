/* GNU'S __AUTO_TYPE NAMED IN ITS OWN INITIALIZER (1.6.219) */
__auto_type g = sizeof(g);
__auto_type h = h;
int f(void) { __auto_type s = sizeof(s); return 1; }
int f1(void) { __auto_type s = 1 + sizeof(s); return 1; }
int f2(void) { __auto_type s = s; return 1; }
int f3(void) { const __auto_type s = sizeof(s); return 1; }
int f7(void) { int s = 2; { __auto_type s = sizeof(s); } return s; }
