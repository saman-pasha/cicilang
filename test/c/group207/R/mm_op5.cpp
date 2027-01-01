int two(int n) { { int q[2] = {n, 1}; int &a = q[0]; a++; n += q[0]; } { int *a = new int(n); int *b = a; n += *b; delete b; delete a; } return n; }
