/* a key moved into a set and read after */
#include <stdio.h>
#include <set.pl>
#include <string.pl>
int main(void) {
    set<string> s;
    string a = "apple-of-a-long-name-past-sixteen";
    insert(s, a);
    printf("%s\n", c_str(a));
    return 0;
}
