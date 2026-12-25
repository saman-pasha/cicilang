/* a negative width of a bit-field in a struct that is used (1.6.214) */
struct BF {
  int c : 3;
  int z : -1;
};
struct BF bf;
int f(struct BF *p) { return p->c; }
