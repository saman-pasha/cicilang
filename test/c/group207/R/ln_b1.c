int g(int);
struct EC { int k; };
int f(struct EC e) {
 return g(1)
  + g(e);
}
int h(struct EC e) {
 int a = 1,
  b = g(e);
 return a +
  b + e;
}
int k(struct EC e) {
 int a = e.k +
   e.q + 
  g();
 a = 1 +
   zz;
 return a;
}
