int i;
enum { A = _Generic(1, int: 2, default: 1 << 40) };
enum { A1 = _Generic(1, int: 2, default: 1 / 0) };
enum { A2 = _Generic(1, int: 2, default: 1 << -1) };
enum { A3 = _Generic(1, int: 2, default: 3 << 31), A4 = _Generic(i++, int: 2, default: i || 2) };
_Static_assert(_Generic(1, int: 2, default: 1 / 0) == 2, "x");
struct s { int b : _Generic(1, int: 2, default: 1 << 40); };
_Alignas(_Generic(1, int: 8, default: 1 << 40)) int al;
int a[_Generic(1, int: 2, default: 1 << 40)];
int f(int n) { int b[_Generic(1, int: 2, default: 1 << 40)]; switch (n) { case _Generic(1, int: 2, default: 1 << 40): ; } return sizeof(1 << 40) + _Generic(1, int: 2, default: 1 << 40) + b[0]; }
int g(int n) { return sizeof(int[n = 2.5]) + n; }
int h(int n) { char c[sizeof(int[2]) + (n = 2.5)]; n = 1.5; return sizeof c; }
int o1 = sizeof(1 << 40) + _Generic(1, int: 2, default: 1 / 0);
int o2 = _Generic(1, int: 2, default: 3 << 31);
int o3 = sizeof(1 / 0) + sizeof(3 << 31);
int o4 = 1 ? 2 : (1 << 40);
int o5 = 0 ? (1 << 40) : 3;
int o6 = 0 && (1 << 40);
int o7 = 1 || (1 / 0);
int o8 = 1 && (1 << 40);
int o9 = 1 ? 2 : (3 << 31);
int p1 = 0 ? 2147483647 + 1 : 3;
int p2 = 0 ? -1 << 3 : 4;
int p3 = 1 ? -1 << 3 : 4;
int p4(void) { static int s = sizeof(1 << 40) + 1; return _Generic(1, int: 2, default: 3 << 31) + s; }
int p5 = sizeof(undecl++);
int p6(void) { return sizeof(undecl2++); }
