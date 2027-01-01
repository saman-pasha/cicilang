#include <cstdio>
#include <cstdlib>
#include <vector.pl>
struct shelf { vector<int> v; int k; };
static int ins(vector<int> &v, int x) { push(v, x); return len(v); }
static int ins(shelf &s, int x) { push(s.v, x); s.k = x; return len(s.v); }
static int look(const vector<int> &v) { return len(v); }
static int cnt(const vector<int> &v) { return len(v); }
static int cnt(int k) { return k; }
class bin {
  int n = 0;
public:
  int put(vector<int> &v, int x) { push(v, x); n += x; return n; }
  int put(int x) { n += x; return n; }
  int seen(const vector<int> &v) const { return n + len(v); }
  static int all(vector<int> &v) { int t = 0; for (int x : v) t += x; return t; }
};
struct eye { vector<int> &r; eye(vector<int> &v) : r(v) {} int size() { return len(r); } };
struct adder { int operator()(vector<int> &v) { push(v, 9); return len(v); } };
static int operator%(bin &b, vector<int> &v) { return b.put(v, 1); }
int main() {
  vector<int> v = [1, 2];
  shelf s = { [7], 3 };
  bin b;
  printf("%d %d %d\n", ins(v, 3), ins(s, 8), s.k);
  printf("%d %d %d\n", look(v), cnt(v), cnt(5));
  printf("%d %d %d %d\n", b.put(v, 4), b.put(6), b.seen(v), bin::all(v));
  eye e(v);
  adder a;
  auto l = [](vector<int> &w) { push(w, 11); return len(w); };
  int n1 = a(v), n2 = l(v);
  printf("%d %d %d\n", e.size(), n1, n2);
  printf("%d %d\n", b % v, (int)len(v));
  return 0;
}
