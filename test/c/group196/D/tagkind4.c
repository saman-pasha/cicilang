struct S { int a; };
int f(union S *p) { return 0; }
int main(void) { union S { int b; } u; return 0; }
