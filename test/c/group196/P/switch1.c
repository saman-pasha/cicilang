/* the words of a switch over an enumeration: values that two names have, negative ones, ranges, a case in a nested statement */
#include <stdio.h>
enum e { A = 3, B = 1, C = 3, D = -5, E2, F = 9, G = 9, H = 20, I = 21, J };
static int f0(enum e x) { switch (x) { case A: return 1; case D: return 2; } return 0; }
static int f1(enum e x) { switch (x) { case A: return 1; case D: return 2; case B: return 3; case H: return 4; case I: return 5; case J: return 6; case E2: return 7; } return 0; }
static int f2(enum e x) {
    switch (x) {
    case 100: return 1;
    case 7: return 9;
    case -9: return 2;
    case A: case B: case D: case E2: case F: case H: case I: case J: return 0;
    case 8: return 3;
    }
    return 0;
}
static int f3(enum e x) { switch (x) { case D ... A: return 1; case H ... J: return 2; } return 0; }
static int f4(enum e x) { switch (x) { case B: return 1; case A ... H: return 2; case D: return 3; default: return 4; case 55: return 6; } return 0; }
static int f5(int n, enum e x) {
    int k = 0;
    switch (x) {
    case A: do { k++; case B: k += 2; case D: k += 3; } while (n-- > 0); break;
    case H: { k = 9; case F: k--; } break;
    default: k = 7;
    }
    return k;
}
static int f8(enum e x) { switch (x) { case D ... H: return 1; case C ... B: return 2; case J: return 3; } return 0; }
static int f6(enum e x) { switch (x) { } return 0; }
static int f7(int x) { switch (x) { case 1: return 1; case 2: { switch (x + 1) { case 3: return 8; case 1: return 9; } } case 5: return 6; } return 0; }
int main(void) {
    printf("%d %d %d %d %d %d %d %d %d %d\n", f0(A), f1(D), f2(B), f3(I), f4(F), f5(2, B), f5(0, F), f6(A), f7(2), f8(F));
    return 0;
}
/* ranges that hold nothing, each at its line, by their low bounds */
int f9(int x) {
    switch (x) {
    case 7 ... 3: return 2;
    case 5 ... 1: return 1;
    case 9: return 3;
    default: return 0;
    }
}
