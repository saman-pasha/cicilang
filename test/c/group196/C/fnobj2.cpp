void a(int); void g(int *);
struct S { int *m; S() : m(a) { } };
int main() { int *q; q = a; g(a); int *r[2] = { a, 0 }; }
int *h() { return a; }
