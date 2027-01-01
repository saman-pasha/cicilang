struct C { int v; C(int v) : v(v) {} C operator+(const C &o) const { return C(v + o.v); } operator bool() const { return v; } };
struct D { int v; D operator+(double d) const { return *this; } operator int() const { return v; } bool operator==(double) const { return true; } };
int f(C c, D d) { C e = c + 3; D g = d + 3; return d == 4; }
