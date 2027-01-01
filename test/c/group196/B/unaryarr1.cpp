// a unary operator over an array, which is a pointer there (1.6.214)
char line[128]; int im[2][3]; struct s { int a; char b[4]; } sa[2];
int f() { int x = 0; x += -line; x += ~line; return x; }
int g(s *q) { return ~q->b; }
int h() { return -im; }
int i() { return ~sa; }
