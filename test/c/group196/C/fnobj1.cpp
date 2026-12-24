void a(int);
int *p1 = a;
int *p3 = &a;
int main() { int *p = a; int *q; q = &a; char *r = a; return 0; }
