typedef int I3[]; typedef I3 J3; J3 j = {1, 2};
extern I3 w; int f(void) { return sizeof w; }
int g(void) { return sizeof(J3); }
void h(J3 p, I3 *q) { int k = q; J3 z; }
