/* a negative width of a bit-field in a struct that is used (1.6.214) */
struct BF {
  int c : 3;
  int z : -1;
};
struct BF bf;
int f(struct BF *p) { return p->c; }
struct B2 { int c : 3; int z : -1; int y; };
struct B2 b2 = { 1, 2, 3 };
int f2(struct B2 *p) { return p->c + p->y; }
struct B3 { int c : 3; int z : -40; } b3 = { .c = 1 };
struct B4 {
  int z : -1;
};
struct B4 g(struct B4 p) { return p; }
