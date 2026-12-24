int f(int, int);
#define INC(x) (x)++
#define PRE(x) ++(x)
#define BAD(x) ((x)++ + (x))
#define TWICE(e) ((e) + (e))
#define SUM(a, b) ((a) + (b))
#define ID(x) (x)
int t(int i, int *p, int j) {
  i = PRE(i) + i;
  f(SUM(PRE(i), i), 1);
  return SUM(INC(j), j);
}
int t2(int i, int *p, int j) {
  j = BAD(i);
  j = TWICE(i++);
  j = ID(i++ + i);
  j = ID(i++) + ID(i);
  j = ID(INC(i) + i);
  j = ID(BAD(i));
  j = SUM(ID(i++), ID(i));
  j = SUM(i, SUM(INC(i), 1));
  return j;
}
int main(void) { return 0; }
