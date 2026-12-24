// const objects of an instance at file scope and in a static local, made from a list (1.6.214)
#include <vector.pl>
#include <stdio.h>
const vector<int> gv = {1, 2, 3};
static const vector<int> gw = [int; 4, 5];
int main(void) { static const vector<int> sv = {7, 8}; const vector<int> lv = {9}; printf("%d %d %d %d %d\n", (int) len(gv), at(gv, 1), gw[1], sv[0], lv[0]); return 0; }
