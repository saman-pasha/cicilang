/* refused (1.6.141): a pointer read out of a vector of own pointers borrows the vector's buffer, and clear drops the
   element that it points to */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
int main(void) {
    vector<own char *> v;
    own char *p = malloc(4);
    strcpy(p, "ab");
    push(v, p);
    char *s = v[0];
    clear(v);
    printf("%c\n", s[0]);
    return 0;
}
