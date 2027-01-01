/* an error of the desugaring's and the words of its line, a body's late words after them (1.6.196) */
void h(int) {}
void hh(const char *);
int f(int k, bool b) { signed char c = 300; h({{2}}); h({3}); int x{{4}}; c = 400; return x + c; }
int g(int k, bool b) { h({3}); hh(k); c2 = 3; int y = {{3}}; return y; }
int m(int k, bool b) {
  h({3});
  hh(k);
  int y = {{3}}; return y; }
