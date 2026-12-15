/* a set of strings with a comparison's name: the function would take two keys by value */
#include <set.pl>
#include <string.pl>
static int later(string a, string b) { return len(a) < len(b); }
int main(void) {
    set<string, later> s;
    return (int)len(s);
}
