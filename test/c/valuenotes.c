// a value's note is the macro's that writes THAT value: a macro at another value's place on the line writes none
#include <stdio.h>
#include <stdbool.h>
#define BIG 300
#define ONE 1
struct B { int one : 1; int two : 2; int one2 : 1; };
struct B g1 = { true, 1, 1 };
struct B g2 = { .one2 = true, .one = 1 };
struct B g3 = { ONE, 0, 1 };
struct B g4 = { 1, 0, ONE };
struct B g5 = { .one = ONE, .one2 = 1 };
struct B g6 = { (ONE), 0, (true) };
char c1[2] = { EOF, 300 };
char c2[2] = { BIG, 1 };
char c3[2] = { ONE, 300 };
char c4 = BUFSIZ;
char c5[2] = { EOF, BUFSIZ };
int main(void) { return g1.one + g2.one + g3.one + g4.one + g5.one + g6.one + c1[0] + c2[0] + c3[0] + c4 + c5[0]; }
