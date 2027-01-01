struct A { int a; A(int x) : a(x) {} }; struct L { A z; int k = 9; int *p = nullptr; }; struct M { int k = 9; const char *p = "x"; };
L mk(int n) { return { n }; } M mm() { return { 4 }; }
int main() { L a = mk(5); M m = mm(); return a.k + m.k - 13; }
