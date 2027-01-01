struct A { double v; auto operator<=>(const A &) const = default; };
struct B { int k; double v; auto operator<=>(const B &) const = default; };
struct C { auto operator<=>(const C &) const = default; };
struct D { int k; int operator<=>(const D &) const = default; };
template <class T> struct G { T k; auto operator<=>(const G &) const = default; };
G<int> g; G<double> h;
int main() { return g < g; }
