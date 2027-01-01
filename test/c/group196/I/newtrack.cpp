// delete[] drops each element of an instance's or of a struct that holds one, the last first, by the count that new[] kept (1.6.214)
#include "../../run/autodrop.pl"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
struct R { own char *p; int n; R() : p(0), n(0) {} ~R() { printf("~R %s\n", p ? p : "-"); free(p); } };
void kill(own R *p) { delete[] p; }
struct H { track<int> t; int k; };
void kill(own H *p) { delete[] p; }
int main() {
    track<int> *p = new track<int>[3]; p[0] = tracked<int>("a", 1); p[2] = tracked<int>("c", 3); delete[] p; printf("--\n");
    int n = 2; H *h = new H[n]; h[0].t = tracked<int>("h0", 1); h[1].t = tracked<int>("h1", 1); kill(h); printf("--\n");
    track<int> (*q)[2] = new track<int>[2][2]; q[0][1] = tracked<int>("q01", 1); q[1][0] = tracked<int>("q10", 1); delete[] q; R *r = new R[2]; r[1].p = strdup("x"); kill(r); return 0;
}
