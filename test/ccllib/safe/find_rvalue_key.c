/* a lookup by a key that is no lvalue: the call takes its address */
#include <set.pl>
#include <string.pl>
static string word(void) { string w = "x"; return w; }
int main(void) {
    set<string> s;
    return (int)contains(s, word());
}
