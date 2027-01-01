/* 1.6.214: a block's declaration with linkage names the file's, a function or an object */
int x;
int g(void) {
  extern int g;
  return 0; }
int h(void) {
  int x(void);
  return zz1; }
int k(void) {
  extern int x;
  int x1(void);
  { extern int h;
  }
  return x; }
int m(int h) {
  int x = 1;
  { extern int h(void);
    return h(); } }
static long y[2];
int n(void) {
  extern int y(int);
  return zz2; }
