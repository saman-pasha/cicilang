#define F(a) a
#define G(a, b) a
#define Z() 1
struct s { int a, b; };
struct s s1 = F({1, 2});
struct s s2 = G({1, 2}, 3);
int a = F(1,
  2,
  3);
int b = Z(
  1);
int c = G(
 1
 );
int d = F(1,
);
int e = G(1,
 2,
 3
 );
void h(void) {
  struct s q = F((struct s){1,
   2});
  int i = Z(5
   , 6);
}
