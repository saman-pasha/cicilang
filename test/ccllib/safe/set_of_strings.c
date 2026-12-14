/* refused: a set's element is a key, a value with no pointer in it -- a key that owns waits (1.6.141 takes owning
   elements and a map's owning values, and no key) */
#include <set.pl>
#include <string.pl>
int main(void) {
    set<string> s;
    return (int)len(s);
}
