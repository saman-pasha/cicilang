struct A { int a; };
int g3(A ca) { int *p = 5; A y(A(ca)); return 0; }
int g4(A ca) { int k = ca.b; A y(A(ca)); return 0; }
