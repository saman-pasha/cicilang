extern "C" int printf(const char *, ...);
struct I { int v; operator int() const { return v; } };
struct P { int *p; operator int *() const { return p; } };
struct Q { long k; int operator[](int i) const { return i * 10; } };
int main() { int a[3] = {4, 5, 6}; I i{1}; P p{a}; const Q q{2}; printf("%d %d %d %d %d %d %d\n", a[i], p[2], p[i], i[a], 2[p], q[3], q[i]); p[1] = 9; printf("%d\n", a[1]); }
