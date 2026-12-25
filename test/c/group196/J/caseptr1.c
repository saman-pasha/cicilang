// a case value of a pointer, an array and a record, and a pointer returned as a truth value (1.6.214)
struct S { int a; } s;
int f(int x) { switch (x) { case "a": break; case &x: ; case (char *)0: break; } return 0; }
int g(int x) { switch (x) { case s: return 1; case (int *)2: ; case 3: ; } return zz; }
int h(int x) { switch (x) { case (char *)1: break; } return 0; }
