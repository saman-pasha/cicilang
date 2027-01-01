/* an enumeration that no definition completes, a file's (1.6.196; C17 6.9.2/3) */
enum later x; enum later { LA, LB }; enum fixed : long; enum fixed fx; enum { AN } an; typedef enum tdl tdl; tdl *tp; enum gone *gp; extern enum gone ge;
enum gone2 g;
int f(enum gone a); enum gone r(void);
int main(void) { return x + fx + an + zz; }
