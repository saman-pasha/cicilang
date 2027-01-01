/* a set of own pointers: an element that owns is an instance's object */
#include <set.pl>
int main(void) {
    set<own char *> s;
    return (int)len(s);
}
