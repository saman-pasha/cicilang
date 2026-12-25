struct S { int k; explicit operator int() const { return k; } };
struct O { int k; }; struct OC { int k; OC(int a) : k(a) {} };
int f8(S s, int *a) { return a[s]; }
int f8b(O s, int *a) { return a[s]; }
int f8c(OC s, int *a) { return a[s]; }
int f9(O s, int a[]) { return *new int[s]; }
int f10(OC s) { return !s; }
int f13(OC s) { static_assert(S{1}); return 0; }
