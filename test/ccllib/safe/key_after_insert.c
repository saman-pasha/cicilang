/* a key read through key(s, p) after an insert that may move the tree's entries */
#include <stdio.h>
#include <set.pl>
#include <string.pl>
int main(void) {
    set<string> s;
    string a = "apple-of-a-long-name-past-sixteen";
    insert(s, a);
    const string *k = key(s, begin(s));
    string b = "pear-of-a-long-name-past-sixteen";
    insert(s, b);
    printf("%s\n", c_str(*k));
    return 0;
}
