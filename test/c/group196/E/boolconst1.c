#include <stdio.h>
_Bool bt = 5, bd = 0.5, bn = -1, ba[] = {5, 0, 2}; struct G { _Bool b; _Bool f : 1; } g = {5, 4}; const _Bool cb = 7; _Bool bl = 0x10000000000ll; _Bool bc = (_Bool)9; _Bool bu = 256; _Bool bp = &bt; union U { _Bool b; int i; } u = {8};
int main(void) { static _Bool s = 6; _Bool l = 5; printf("%d %d %d %d %d %d %d %d %d %d %d %d %d %d %d %d\n", bt, bd, bn, ba[0], ba[1], ba[2], g.b, g.f, cb, bl, bc, bu, bp, u.b, s, l); }
