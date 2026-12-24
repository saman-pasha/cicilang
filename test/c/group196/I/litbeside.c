#include <stdio.h>
#include <stdlib.h>
#include <vector.pl>
#include <map.pl>
typedef struct pt { int x, y; } pt;
static int insert(vector<int> *v, size_t at, pt p) { insert(*v, at, p.x); insert(*v, at + 1, p.y); return -1; }
static int drop_first(vector<int> *v) { erase(*v, 0); return (int)len(*v); }
int main(void) {
    vector<double> d = [1, 2]; printf("%d %d %d\n", d == [1, 2], [1, 3] == d, d < [2]); map<int, double> m = [1: 2]; printf("%d\n", m == [1: 2]);
    vector<int> v = [5]; pt p = {7, 8}; printf("%d\n", insert(&v, 0, p)); insert(v, 1, 9); for (size_t i = 0; i < len(v); i++) printf("%d ", v[i]); printf("%d\n", drop_first(&v)); return 0; }
