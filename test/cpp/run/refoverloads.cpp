#include <stdio.h>
struct S { int v; };
S gs = {7};
S pick(double) { S t = {2}; return t; }
S &pick(int) { return gs; }
S pick(const char *) { S t = {4}; return t; }
int main() {
    S &r = pick(1);
    r.v++;
    const S &c = pick(1.5);
    S &&m = pick("x");
    printf("%d %d %d\n", gs.v, c.v, m.v);
    return 0;
}
