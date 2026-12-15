/* <vector.pl>: a vector of two parameters' borrows returned under a tie to one of them (1.6.153) */
#include <stdio.h>
#include <vector.pl>
static vector<const char *> two(const char *a, const char *b) tie a {
    vector<const char *> v;
    push(v, a); push(v, b);
    return v;
}
int main(void) {
    vector<const char *> w = two("x", "y");
    printf("%zu\n", len(w));
    return 0;
}
