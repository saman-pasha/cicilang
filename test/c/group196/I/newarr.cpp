// arrays of objects that own in a new-expression: new T[n], its values, a struct's, arrays of arrays, placement, a template's; delete[] drops each (1.6.214)
#include <new>
#include <vector.pl>
#include <string.h>
#include <string.pl>
#include <new>
extern "C" int printf(const char *, ...);
struct H { vector<int> v; int k; };
template <class T> int cnt(int n) { vector<T> *p = new vector<T>[n]; push(p[n - 1], (T)3); int r = (int)len(p[n - 1]) + (int)len(p[0]); delete[] p; return r; }
struct bag { vector<int> v; int n; bag() : n(3) {} ~bag() { printf("~bag %d\n", (int)len(v)); } };
void more() { vector<int> (*p)[3] = new vector<int>[2][3]; push(p[1][2], 4); push(p[0][1], 4); printf("%d %d\n", (int)len(p[1][2]), (int)len(p[1][1])); delete[] p;
  bag *b = new bag[2]; push(b[1].v, 4); printf("%d %d\n", b[0].n, (int)len(b[1].v)); delete[] b;
  alignas(8) char m[80]; memset(m, 7, 80); vector<int> *v = new (m) vector<int>[2]; push(v[0], 1); push(v[1], 5); push(v[1], 6); printf("%d %d\n", (int)len(v[0]), (int)len(v[1])); drop(v[0]); drop(v[1]); }
int main() { int n = 4; string *s = new string[n]; append(s[1], "abc"); s[2] = "defghijklmnopqrstuvwxyz"; printf("%d %d %s\n", (int)len(s[0]), (int)len(s[1]), c_str(s[2])); delete[] s;
  H *h = new H[2]; push(h[1].v, 4); push(h[0].v, 5); printf("%d %d\n", h[1].v[0], h[0].k); delete[] h; printf("%d\n", cnt<double>(3));
  vector<int> *z = new (std::nothrow) vector<int>[2](); push(z[0], 1); delete[] z; vector<int> *q = nullptr; delete[] q;
  vector<int> *y = new vector<int>[3]{[int; 1, 2], [int; 5]}; push(y[2], 9); printf("%d %d %d\n", (int)len(y[0]), y[1][0], y[2][0]); delete[] y; string *w = new string[2]{"ab", "cd"}; printf("%s%s\n", c_str(w[0]), c_str(w[1])); delete[] w; more(); return 0; }
