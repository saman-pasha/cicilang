// a unary operator over an array, which is a pointer there (1.6.214)
typedef char line_t[80];
char line[128]; int im[2][3]; struct s { int a; line_t b; } sa[2]; line_t l; int fn(int);
int f0(const struct s *q) { return -q->b; }
int f(struct s *q) { int x = 0; x += -line; x += ~line; x += +line; -im; -sa; -fn; ~fn; -l; ~q->b; -"abc"; ~im[1]; return x; }
