/* a union's member has no drop: its memory leaks with no word */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../run/autodrop.pl"
struct V { int k; union { track<int> t; int n; } u; };
int main(void) { struct V v = {0}; v.k = 1; v.u.t = tracked<int>("u", 3); printf("%d\n", v.u.t.val); return 0; }
