/* AN AUTO VARIABLE NAMED IN A STATEMENT EXPRESSION OF ITS INITIALIZER (1.6.219) */
int f(int c) { { __auto_type s = 2; (void) s; } return s; }
int g(int c) { { __auto_type s = 2; (void) s; } return (int) sizeof(s); }
int g1(int c) { { __auto_type s = 2; (void) s; } int k = sizeof(s); return k; }
int g2(int c) { { int s = 2; (void) s; } int k = sizeof(s); return k; }
int g3(int c) { for (__auto_type s = 2; s; ) break; int k = sizeof(s); return k; }
int g4(int c) { for (int s = 2; s; ) break; __auto_type k = sizeof(s); return k; }
int g5(int c) { __auto_type s = 2; { __auto_type s = 3 + s; } return s; }
