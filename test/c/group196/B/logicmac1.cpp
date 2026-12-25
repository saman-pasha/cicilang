// C++'s constant operand of a logical operator that a macro writes (1.6.214)
#define ONE 1
#define TWO 2
#define ZR 0
int f(int a) { a = a || ONE; a = a && ZR; a = a || TWO; a = a && 1; a = a || (ONE); a = a || (ONE + 0); return a; }
