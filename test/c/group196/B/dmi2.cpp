// ... by new, a value, a base, a member, a global and a class that nothing constructs (1.6.196)
struct A { signed char c = 300; int d = 1.5; };
int g;
struct G { signed char c; G(signed char x = 31) : c(x) {} int k = 7.5; };
A *f() { return new A; }
A f3() { return A(); }
A f5() { return A{1}; }
struct H : A { int z = 8.5; };
H h;
struct U { signed char u = 311; } un;
static A sa;
struct Unused { signed char v = 312; int w = 9.5; };
int main() { G g1; return 0; }
