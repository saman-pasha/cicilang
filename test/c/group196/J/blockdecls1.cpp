// a block's class with a base twice, its operator over no class, a plain struct made of values in parentheses
struct S { int a; };
struct P { int x, y; };
int f1() { struct C : S, S { int b; }; return 0; }
int f2() { int operator+(int, int); return 0; }
int f3() { return S(1, 2).a; }
int f4() { return P(1, 2).x; }
