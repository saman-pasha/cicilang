// AN UNKNOWN NAME BEFORE THE TYPE OF AN OBJECT, A MEMBER AND A LOCAL (1.6.219)
nosuch int k = 5;
static nosuch int k2 = 6;
struct S { static nosuch int f() { return 1; } nosuch int g(); };
nosuch const int k3 = 2;
nosuch unsigned k4 = 3;
nosuch char *k5 = 0;
int main() { nosuch int b = 3; return k + k2 + k3 + b + S::f(); }
