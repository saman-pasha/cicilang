#include <stdbool.h>
enum { E0, E1, E2 };
#define ONE 1
#define TWO 2
void f(unsigned char c, int a, int b, _Bool t)
{
    int r;
    c == 256;
    (a < b) == 2;
    r = (a < b) == 2;
    r = 2 >= (a || b);
    r = (a < b) <= 1;
    r = (a < b) < 0;
    r = (a < b) >= 0;
    r = (a < b) > 1;
    r = (a < b) > 0;
    r = (a < b) == 1;
    r = !a != 3;
    r = +!a != 3;
    r = -!a != 3;
    r = ((a < b) | (a > b)) == 4;
    r = ((a < b) | a) == 4;
    r = (a, a < b) == 5;
    r = (r = a < b) == 6;
    r = (a ? a < b : !b) == 7;
    r = (a ? a < b : b) == 7;
    r = (a < b) == E2;
    r = (a < b) <= E1;
    r = (a < b) <= ONE;
    r = (a < b) == TWO;
    r = (a < b) <= true;
    r = (a < b) == -1;
    r = (a < b) != 2;
    r = (int)(a < b) == 2;
    r = t > 2;
    r = (a < b) == (int)sizeof(int);
    r = 0 > (a && b);
    r = 1 < (a && b);
    r = 1 >= (a && b);
    if ((a < b) == 2) r = 1;
    while ((a < b) > 3) { }
    r = (a < b) == 2 ? 1 : 0;
}
