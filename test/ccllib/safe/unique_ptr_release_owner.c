/* refused: a unique_ptr whose object owns gives no release -- a free of the pointer would drop nothing that the object
   owns (1.6.143) */
#include <stdlib.h>
#include <memory.pl>
#include <string.pl>
int main(void) {
    string a = "alpha-of-the-long-name";
    unique_ptr<string> u = make_unique<string>(a);
    own string *p = release(u);
    free(p);
    return 0;
}
