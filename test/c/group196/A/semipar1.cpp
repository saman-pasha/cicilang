// ... in C++, a default member initializer too, and a group before a name, which is no suffix of a literal (1.6.218)
#define SQ(x) ((x) * (x))
int f(int);
struct s { int k = (3) int c; };
int g = SQ(2) static int h;
int n = sizeof(int) int o;
int m1(void) { int x = SQ(5) return x; }
int m2(void) { int x = f(5) int y; return x; }
int m3(void) { int x = 1; x = f(5) + (3) return x; }
int m4(void) { int x = 1; if (x) return (3) else return 2; }
int m5(void) { int x = 1; switch (3) { case 1: x = (1) break; default: x = f(2) break; } return 0; }
int m6(void) { int x = (5), y = (6) while (y) y--; return x; }
int m7(void) { int x; x = 2 + (int) return 2; }
int m8(void) { int x = f((3) return 1); }
int m9(void) { int x[] = {(5) return x[0]; }
int m10(void) { int x = 1; if ((x) return 2; return 1; }
int m11() { int x = (3) x = 4; return x; }
