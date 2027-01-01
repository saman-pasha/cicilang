// an enumeration of a lambda's body whose enumerator has an outer local's name (1.6.218)
int f1() { double R = 0.5; auto l = [] { enum M : short { R = 3 }; M r = R; return (int) sizeof(r) + r; }; return l() - 5; }
int f2() { double R = 0.5; auto l = [] { enum { R = 3, Q = R + 1 }; int r = R; return r + Q; }; return l() - 7; }
int f3() { double R = 0.5; auto l = [] { if (enum M : short { R = 3 } r = R; r) return (int)R; struct S { enum : short { K = 4 }; }; return (int)S::K; }; typedef int K; return l() - 3; }
int f4() { int R = 5; auto l = [] { { enum M : short { R = 3 }; } return R; }; return l(); }
int f5() { int R = 1; auto c = [] { { enum { R = 3 }; int q = R; } return R; }; return c(); }
