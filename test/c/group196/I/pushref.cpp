// ... and the copy that clone makes, of a string and of a vector (1.6.218)
#include <vector.pl>
#include <string.pl>
extern "C" int printf(const char *, ...);
template <class T> struct box { vector<T> v; void put(const T &x) { push(v, clone(x)); } int n() const { return (int)len(v); } };
int main() { box<string> s; string a = "a text that is on the heap, past fifteen"; s.put(a); s.put(string("a second text that is on the heap")); a[0] = 'A'; printf("%d %s %s %s\n", s.n(), c_str(s.v[0]), c_str(s.v[1]), c_str(a));
  box<vector<int>> w; vector<int> r = [int; 1, 2, 3]; w.put(r); r[0] = 9; printf("%d %d %d\n", w.n(), w.v[0][0], r[0]); return 0; }
