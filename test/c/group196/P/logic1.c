/* chains of logical operators (1.6.196): which operand clang's sequence checker walks and which its CFG takes for dead, at each level of a
   chain, and the words of what no path reaches */
#include <stdio.h>
int a, b, c, d;
int g1(void) { int i = 0; return (a && b && (i = i++)) + (1 && 0 && (i = i++)) + (0 || 1 || (i = i++)); }
int g2(void) { int i = 0; if (a > 3 && a < 2 && (i = i++)) return 1; if (a != 1 || a != 2 || (i = i++)) return 2; return i; }
int g3(void) { int i = 0; if (!a && a && (i = i++)) return 1; if (a && b && 0 && (i = i++)) return 2; if (a || b || 1 || (i = i++)) return 3; return i; }
int g4(void) { int i = 0; if (a > 3 && a < 9 && (i = i++)) return 1; if ((a && 0) || (b && 0) || (i = i++)) return 2; return i; }
int g5(void) { int i = 0; return ((a && b) && (c && (d && (i = i++)))) + (a && (0 && (i = i++))) + ((a || 1) && (b || 0) && (i = i++)); }
int g6(void) { int i = 0; return a && b ? (i = i++) : c && 0 ? (i = i++) : 1 && 0 ? (i = i++) : 2; }
#define C(n) a != n && b != n &&
#define C5(n) C(n##0) C(n##1) C(n##2) C(n##3) C(n##4)
int g7(void) { int i = 0; return C5(1) C5(2) C5(3) C5(4) (i = i++); }
int main(void) { a = 2; printf("%d %d %d %d %d %d %d\n", g1(), g2(), g3(), g4(), g5(), g6(), g7()); return 0; }
