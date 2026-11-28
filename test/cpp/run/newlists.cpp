// A braced new of a class with an initializer-list constructor takes the list first (1.6.62)
#include <cstdio>
#include <initializer_list>
#include <string>
#include <vector>
struct L { L(std::initializer_list<int> l) : n((int)l.size()), s(0) { for (int x : l) s += x; } L(int a, int b) : n(-a), s(-b) {} int n, s; };
struct K { K(int a, int b) : a(a), b(b) {} int a, b; };
int main() {
  std::vector<int> *v3 = new std::vector<int>{4, 5, 6};
  std::vector<int> *v1 = new std::vector<int>{3};
  std::vector<int> *vp = new std::vector<int>(3);
  std::vector<int> *v0 = new std::vector<int>{};
  std::string *s = new std::string{"ab"};
  L *l = new L{1, 2, 3};
  L *l2 = new L(1, 2);
  L *l3 = new L{7, 8};
  K *k = new K{5, 6};
  std::printf("%zu %zu %zu %zu %d\n", v3->size(), v1->size(), vp->size(), v0->size(), (*v3)[0] + (*v3)[2]);
  std::printf("%zu %d %d %d %d\n", s->size(), l->n, l->s, l2->n, l3->s);
  std::printf("%d %d\n", k->a, k->b);
  delete v3; delete v1; delete vp; delete v0; delete s; delete l; delete l2; delete l3; delete k;
  return 0;
}
