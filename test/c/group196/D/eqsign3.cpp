// ... in C++, a member among them (1.6.196)
struct S {
  int x;
  void h(int k) {
    x =- k;
    this->x =+ k;
  }
};
int f(int n) {
  S s;
  s.x =+ n;
  int &r = n;
  r =- 2;
  int a[2];
  a[1] =- 4;
  for (n =+ 1; n; n =- 1) { }
  return n;
}
