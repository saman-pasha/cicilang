// a const object that its scope drops says no word of the drop's parameter, and a struct's that holds ones is dropped (1.6.214)
#include <vector.pl>
#include <stdio.h>
static vector<int> row(int a, int b) { vector<int> v; push(v, a); push(v, b); return v; }
struct bag { int k; vector<int> v; };
int main(void) { const struct bag b = {1, row(5, 6)}; printf("%d\n", b.v[1]); const vector<int> u = row(7, 1); printf("%d\n", u[0]); const vector<int> w[2] = {row(1, 2), row(3, 4)}; printf("%d\n", w[1][0]); return 0; }
