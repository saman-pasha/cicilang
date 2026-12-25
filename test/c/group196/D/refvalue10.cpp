// const references at file scope to a pointer's converted value
extern "C" int printf(const char *, ...);
int x = 3; int arr[3] = {4, 5, 6}; struct A { int a; }; struct B : A { int b; }; B b;
const void *const &r = &x; int *const &p = arr; const int *const &q = arr; A *const &ra = &b; const char *const &s = "ab"; void (*const &pf)() = nullptr; const long &l = 7; const double &d = 2;
int main() { b.a = 9; printf("%d %d %d %d %s %d %ld %g\n", *(const int *) r, p[1], q[2], ra->a, s, pf == nullptr, l, d); return 0; }
