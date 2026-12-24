int n = 1, m = 2; int &rn = n; int *pn = &rn; int *const cp = &rn; static int &sr = m; int *ps = &sr; int a[3]; int &ra = a[1]; int *pa = &ra;
int f() { return 4; } int &fr = a[f() - 2]; int *pf = &fr;
const int &t = 5; const int *pt = &t; constexpr int k = 3; const int &rk = k; const int *pk = &rk;
int main() { int &l = m; int *q = &l; *q = 9; *pn = 7; *ps += 1; *pa = 4; *pf += 3; return n + m + a[1] + a[2] + *pt + *pk + *cp; }
