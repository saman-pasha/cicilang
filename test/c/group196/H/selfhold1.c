/* a vector of vectors: an element pushed into, a copy, an element taken out, the two compared (test/ccllib/owners.c's line) */
#include <stdio.h>
#include <vector.pl>
static vector<int> row(int a) { vector<int> v; push(v, a); return v; }
int main(void) {
  vector<vector<int>> vv; push(vv, row(1)); push(vv, row(2)); push(vv[0], 9);
  vector<vector<int>> ww = clone(vv); vector<int> taken = at(vv, 1);
  printf("%zu %zu %d\n", len(taken), len(vv[1]), vv == ww);
  return 0;
}
