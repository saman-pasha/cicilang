struct S { int k; S() : k(1) {} };
int main() { int a; char b[8]; int *p = new (&a) int(3); S *s = new (b) S; int *q = new (&a) int[1]; return 0; }
