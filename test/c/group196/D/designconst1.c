// a designator that is no constant or names nothing (1.6.196)
int t[3] = { [zz] = 1, [1] = 2 };
int main(void) { int u[3] = { [yy] = 1 }; int w = 1; int v[3] = { [w] = 1 }; return t[0] + u[0] + v[0]; }
