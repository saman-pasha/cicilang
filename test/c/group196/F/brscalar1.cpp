int h4(int *p) { return 1; }
int h(int *);
int h(int *, int);
int h3(int, char) { return 1; }
struct S { S(int *p) { } int m(int *p) { return 1; } static int s(char *p) { return 1; } };
struct P { int x; };
int h5(int);
int g(int, const int &);
int k(P p) { int i = 0; S s(&i);
  h4({1});
  h({1});
  h3({}, {"a"});
  S a({1});
  S t{{1}};
  s.m({1});
  S::s({2.5});
  return h5({p}) + g({1}, {p}); }
