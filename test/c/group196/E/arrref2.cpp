int cr(const char (&a)[4]) { return sizeof(a); } int cr(const char *) { return 0; }
int f() { return cr("abc"); }
int d(int (&)[3]) { return 1; } int d(int *) { return 2; }
int g() { int x[3]; return d(x); }
int e(const int (&)[3]) { return 1; } int e(int *) { return 2; }
int h() { int x[3]; return e(x); }
int i() { int x[4]; return e(x) + d(x) + cr("abcd"); }
int main() { return 0; }
