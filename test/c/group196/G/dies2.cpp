struct VB { virtual ~VB() {} virtual int f() const { return 0; } int vb = 1; };
struct VC { int c; };
struct M1 : virtual VB { int f() const override { return 1; } int m1 = 2; };
struct M3 : M1, virtual VB, protected virtual VC { int m3; };
struct M4 : M3 { int m4; };
int main() { M1 m; M3 n; M4 o; return m.f() + n.vb + o.m4 * 0 - 2; }
