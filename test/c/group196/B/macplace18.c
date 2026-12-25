#define ID(x) x
#define NOTHING
#define ADD(a, b) a + b
int f(int i) { return ADD(i, ); }
int f1(int i) { return ADD(i, *); }
int f2(int i) { return ID(i +); }
int f3(int i) { return ID(3 + ) + 1; }
int f4(int i) { return i + NOTHING; }
#define SEMI ;
int f5(int i) { return i + SEMI }
int f6(int i) { return ID(i + SEMI) }
