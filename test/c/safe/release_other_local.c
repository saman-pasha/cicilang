/* an owner whose own(fn) names fclose, freed by free (1.6.138) */
#include <stdio.h>
int main(void) {
    own(fclose) FILE *one = fopen("/dev/null", "r");
    free(one);
    return 0;
}
