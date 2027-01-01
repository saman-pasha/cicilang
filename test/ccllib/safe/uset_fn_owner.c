/* an unordered set of strings with the names of a hash and an equality: each would take the keys by value */
#include <unordered_set.pl>
#include <string.pl>
static unsigned long long h(string a) { return len(a); }
static int e(string a, string b) { return a == b; }
int main(void) {
    unordered_set<string, h, e> s;
    return (int)len(s);
}
