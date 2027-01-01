/* AN ELEMENT THAT [] GIVES AS A VALUE, ASSIGNED WHERE THE VALUE IS TAKEN (1.6.214): the call that writes it, then its value */
#include <stdio.h>
#include "../../run/topers2.pl"
int main(void) {
    bits<8> b = {4}; b[1] |= 1; printf("%d %d\n", b[1], b[2]); int x = (b[0] |= 1), j = 3; printf("%d\n", x);
    int y = (b[j++] |= 1), z = b[j] = 1; printf("%d %d %d %d\n", y, z, j, b[4]); if ((b[5] = 0)) printf("wrong\n"); b[6] = b[7] = 1; printf("%d %d\n", b[6], b[7]);
    return 0;
}
