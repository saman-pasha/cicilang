int g1(int *v) { return v > 1 ? v : 1; }
int g2(int *v) { return nope + (v > 1 ? v : 1); }
int g3(int *v) { return nope + nope3(1); }
int g4(int *v) { return sizeof(v > 1 ? v : 1); }
int g5(int *v) { while (nope) ; for (; nope;) ; if (nope) ; do ; while (nope); switch (nope) ; return 0; }
int *g6(int *v, const int *w, long *l) { int k; k = v == 3 ? (w = 4, v) : w == 5; return v > 1 ? (w == 2, v) : l; }
int g7(int *v) { return nope3(1) + nope5(1) + nope3(2) + nope6(1); }
