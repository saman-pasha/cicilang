int arr1[3], arr2[3];
int arrcmp(void) { return arr1 == arr2; }
int cc(void) { return arr1 < arr2; }
int ne(void) { return arr1 != arr2; }
int self(void) { return arr1 == arr1; }
int el(void) { return &arr1[0] == &arr2[0]; }
struct S { int a[2], b[2]; } s, t;
int mem(void) { return s.a == s.b; }
int mem2(struct S *p) { return p->a == p->b; }
int mem3(void) { return s.a == t.a; }
int f(int x[2], int y[2]) { return x == y; }
