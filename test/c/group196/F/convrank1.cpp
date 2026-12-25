extern "C" int printf(const char *, ...);
struct A { operator int() const { return 1; } operator long() const { return 2; } operator bool() const { return true; } };
struct B { operator double() { return 2.5; } operator char() { return 99; } }; struct F { operator float() { return 1.5f; } operator int() { return 4; } };
struct P { int i = 7; operator int *() { return &i; } operator const int *() const { return &i; } }; struct R { int v = 3; operator int &() { return v; } operator const int &() const { return v; } };
struct X { explicit operator bool() const { return false; } operator int() const { return 9; } }; struct G { operator int() { return 1; } operator int() const { return 2; } };
struct Ba { operator int() { return 5; } }; struct De : Ba { operator int() { return 6; } }; enum E { e1 = 3 }; struct En { operator E() { return e1; } operator double() { return 8.5; } };
template <class T> struct W { T t; operator T() const { return t; } }; void f(int i) { printf("f%d ", i); } void f(const char *) { printf("s "); }
int main() {
  A a; int i = a; long l = a; bool b = a; printf("%d %ld %d %d\n", i, l, b, a ? 1 : 2); if (a) printf("yes\n");
  B x; int j = x; char c = x; double d = x; printf("%d %c %.1f\n", j, c, d); F g; double h = g; int k = g; float q = g; printf("%.1f %d %.1f\n", h, k, q);
  P p; printf("%d\n", *p); R r; int rv = r; r += 4; double rd = r; const R cr; int rw = cr; printf("%d %.1f %d %d\n", rv, rd, rw, r + 1);
  X y; int m = y; printf("%d %d %d\n", m, y ? 1 : 0, y + 1); G gg; const G cg; printf("%d %d %d\n", (int) gg, (int) cg, gg + 0);
  De de; int n = de; double dd = de; printf("%d %.0f %d\n", n, dd, de + 1); En en; int o = en; double od = en; printf("%d %.1f\n", o, od);
  W<int> w{4}; W<double> wd{4.5}; printf("%d %.1f %.1f\n", w + 1, wd * 2, (double) w); f(a); switch (w) { case 4: printf("four\n"); } int arr[5] = {1, 2, 3, 4, 5}; printf("%d\n", arr[w]);
}
