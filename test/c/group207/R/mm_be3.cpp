struct B { int b; };
int f(B &); int f(const B &);
int g(const B &); int h(B); int k(B &&);
struct M { int m(B &); int m(const B &); int n(B, int); int p(char, unsigned char); int p(int, ...); };
int p(char, unsigned char); int p(int, ...);
void t(M m, short sh, long l) {
  p({1}, {1});
  m.p({1}, {1});
}
