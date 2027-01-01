struct X { int v; X(int x) : v(x) {} };
struct Y { int v; Y(const char *) : v(0) {} Y(long x) : v(x) {} };
int p(X, long) { return 1; }
int p(long, X) { return 2; }
int q(X, long, int) { return 1; }
int q(long, X, char) { return 2; }
int r(long, X) { return 1; }
int r(X, X) { return 2; }
int main() { int s = p(1, 1); s += q(1, 1, 1); s += r(1, 1); return s; }
