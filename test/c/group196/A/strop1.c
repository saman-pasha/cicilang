/* A string literal and `__func__' under an operator that takes no pointer are named by their array's type, `'char[2]'' (1.6.218) */
char a[3];
struct s { int k; } w;
int f1(void) { return "a" * 2; }
int f2(void) { return 1.5 + "ab"; }
int f3(int *p) { return "a" - p; }
int f4(int *p) { return a - p; }
int f5(void) { return L"ab" % 3; }
int f6(void) { return __func__ * 2; }
int f7(void) { int x = 2; x *= "a"; return x; }
int f8(void) { return "a" "bc" << 1; }
int f9(void) { return "a" / w; }
int f10(void) { return ("abc" + 1) * 2; }
int f11(int *p) { p += "abc"; return p - a; }
