// A DELETE OF THE OTHER FORM THAN ITS NEW (1.6.219)
struct T { int v; T() : v(1) {} ~T() {} };
int f1() { T *p = new T[2]; int r = p[0].v; delete p; return r; }
int f2() { int *p = new int[2]; delete p; return 0; }
int f3() { int *p = new int; delete[] p; return 0; }
constexpr int f4() { int *p = new int[2]{1, 2}; int r = p[0]; delete p; return r; }
constexpr int f5() { int *p = new int(3); int r = *p; delete[] p; return r; }
int main() { return f1(); }
