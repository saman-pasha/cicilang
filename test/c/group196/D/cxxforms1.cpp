// an operator's parameters, default arguments over a function's declarations, a base twice, a member initialized twice, a try's handlers (1.6.196)
struct Z0 { }; struct Z1 : Z0, Z0 { };
struct Z2 { int a, b; Z2() : a(1), b(2), a(3) { } }; struct Z3 : Z0 { Z3() : Z0(), Z0() { } };
int operator+(int, int); int operator!(int *);
struct Z4 { int operator+(int, int); int operator!(int); int operator==(); int operator-(); int operator-(int); int operator->(int); };
int operator+(Z0); int operator+(Z0, Z0, Z0); int operator/(Z0); int operator=(Z0, Z0); int operator[](Z0, int);
int f1(int a = 1, int b);
int f2(int a, int b = 1); int f2(int a = 2, int b);
int f3(int a = 1); int f3(int a = 1);
struct Z5 { void m(int a = 1, int b); };
void t1() { try { } } void t2() { try { } catch (...) { } catch (int) { } } void t3() { try { } catch (int) { } catch (...) { } }
