typedef int I3[];
static int t[]; static int t[] = {1, 2, 3}; I3 u; I3 u = {1, 2}; I3 v; extern I3 w; int f(void) { return t[0] + u[0] + v[0] + w[1]; }
int z[sizeof u == 8 ? 1 : -1];
static I3 tent; static I3 tent = {1, 2, 3, 4, 5}; int f2(void) { return tent[0]; }
