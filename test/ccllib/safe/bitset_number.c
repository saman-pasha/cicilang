/* A NUMBER IS NO OPERAND OF A BITSET'S `&', `|' AND `^' (0.286, narrowed at 1.6.132, which takes one as the right operand
   of `==', `!=', `&=', `|=' and `^=', C++'s member operators): `b & 5', whose operator is no member in C++, is refused
   by name, as C++ refuses it; `bitset<12> five = 5;' makes the set first */
#include <stdio.h>
#include <bitset.pl>
int main(void) {
    bitset<12> b = 5;
    bitset<12> c = b & 5;
    printf("%d\n", c == 5);
    return 0;
}
