int n = 1; int &rn = n;
struct S { int *p; int k; }; S s = {&rn, 2}; int *v[2] = {&n, &rn}; int *w = &rn + 1; int *y = true ? &rn : 0;
int f() { static int *p = &rn; static S t = {&rn, 3}; return *p + *t.p; }
int main() { return *s.p + *v[1] + (w == &n + 1) + *y + f(); }
