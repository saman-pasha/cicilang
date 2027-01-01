int f(char c, int *v, signed char s, unsigned char u) { int x = 1; volatile int y = 2; x = x; y = y; v = v; return v[c] + v[s] + v[u] + v['a'] + c[v] + x + y; }
