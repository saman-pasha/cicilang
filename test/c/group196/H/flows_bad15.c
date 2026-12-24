/* a vector made by a call whose result is tied to its text, read after the text was freed: the push stores in no text */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <vector.pl>
static vector<const char *> one(const char *a) tie a {
    vector<const char *> v;
    push(v, a);
    return v;
}
int main(void) {
    char *s = strdup("gone");
    vector<const char *> w = one(s);
    free(s);
    printf("%s\n", w[0]);
    return 0;
}
