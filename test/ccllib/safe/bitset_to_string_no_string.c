/* A BITSET'S to_string GIVES A STRING OF CCLLIB'S (1.6.130): a unit that has no <string.pl> is told so by name. Through
   1.6.129 a bitset had no to_string at all (0.286) */
#include <stdio.h>
#include <bitset.pl>
int main(void) {
    bitset<8> b = 3;
    printf("%zu\n", to_string(b));
    return 0;
}
