struct S { int n; friend int fr(S) { return 1; } };
int a1() { return fr(1.0); }
int fr(double) { return 100; }
