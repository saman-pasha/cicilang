// ... C++'s `'const char[2]'', in the desugaring's words of a pointer and of a record too, and a unary operator's `'const char *'' (1.6.218)
char a[3];
int f1() { return "a" * 2; }
int f2(int *p) { return "a" - p; }
int f3() { return L"ab" % 3; }
int f4() { int x = 2; x *= "a"; return x; }
int f5() { return -"a" + ~"b"; }
int f6(int *p) { p += "abc"; return p - a; }
int f7() { return "a" "bc" << 1; }
void f9(int *p, char *q) { p + "ab"; q - 1.5; "x" + nullptr; }
