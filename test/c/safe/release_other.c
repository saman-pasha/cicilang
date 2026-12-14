/* an element of an own array whose own(fn) names fclose, freed by free (1.6.138, ck_release_fits/3) */
#include <stdio.h>
#include <stdlib.h>
static own(fclose) FILE *files[2];
int main(void) {
    files[0] = fopen("/dev/null", "r");
    free(move(files[0]));
    return 0;
}
