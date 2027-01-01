// an object that is not const takes the conversion function that is not first, whatever each gives
extern "C" int printf(const char *, ...);
struct A { operator int() { return 1; } operator long() const { return 2; } }; struct B { operator int() { return 0; } explicit operator bool() const { return true; } }; struct C { operator int *() { return nullptr; } explicit operator bool() const { return true; } };
int main() { A a; const A ca; long l = a, m = ca; int i = a; double d(a), e(ca); printf("%ld %ld %d %g %g\n", l, m, i, d, e); B b; const B cb; printf("%d %d %d\n", b ? 1 : 2, cb ? 1 : 2, !b); if (b) printf("b\n"); C c; const C cc; printf("%d %d\n", c ? 1 : 2, cc && true); }
