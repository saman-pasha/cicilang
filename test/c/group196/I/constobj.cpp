// const objects of a struct that holds instances, and arrays of them, dropped where their scope ends (1.6.214)
#include <vector.pl>
#include <stdio.h>
struct cnt { int k; vector<int> v; int m; };
static vector<int> row(int a, int b) { vector<int> v; push(v, a); push(v, b); return v; }
static cnt mc(int k) { return {1, row(k, 2), 3}; }
int main() { const cnt u = mc(7); const cnt w = {4, row(5, 6), 7}; const cnt cs[2] = {{1, row(1, 2), 3}, mc(4)}; static const cnt s = mc(8); printf("%d %d %d %d\n", u.v[0], w.v[1], cs[1].v[0], s.v[0]); return 0; }
