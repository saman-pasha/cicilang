/* <vector.pl>: a vector of borrows filled by a function of the program through its address, read after the source was freed (1.6.153) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
static void fill(vector<const char *> *v, const char *a) { push(*v, a); }
int main(void) {
    char *s = strdup("gone");
    vector<const char *> w;
    fill(&w, s);
    free(s);
    printf("%s\n", w[0]);
    return 0;
}
