struct T { int k; volatile int m; }; T t; const volatile T z = {1, 2};
const int &a = t.m;
const int &b = z.k;
void f(const volatile T &q, T *p) { const int &a = q.k; const int &c = p->m; }
