struct A { int a; };
int g3(A ca) { A y(A(ca)); 
 int *p = 5; return 0; }
int g5(A ca) { char c = 700; int *p = 5; return 0; }
int g6(A ca) { A y(A(ca)); return ca; }
