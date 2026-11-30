struct S { static long *q; };
long *S::q = nullptr;
int main() { int a = 0; int *p = &a; return (int)(p - S::q); }
