extern "C" int printf(const char *, ...);
struct T { int v; T(int x) : v(x) {} ~T() { printf("~%d ", v); } }; struct U { T t; int k; }; U mk(int x) { return U{T(x), x}; }
int one(int x) { printf("o "); return x; }
int main() {
  const T &r = (mk(1), mk(2).t); printf("m ");
  int &&q = (mk(3), mk(4).k); printf("%d %d\n", r.v, q);
  const T &s = (one(1), mk(5).t); printf("n %d\n", s.v);
  const T &t = (T(6), mk(7).t); printf("p %d\n", t.v);
  const T &u = (one(2), (mk(8), mk(9).t)); printf("q %d\n", u.v);
}
