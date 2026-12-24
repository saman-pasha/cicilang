/* a call's value for a parameter that the function writes: `swap(s, make())' trades an object that the end of the statement
   drops, where std::swap takes no rvalue. A lookup by a call's value, `contains(s, word())', which was refused here, is C++'s
   since 1.6.214 */
#include <set.pl>
#include <string.pl>
static set<string> make(void) { set<string> t = ["x"]; return t; }
int main(void) {
    set<string> s;
    swap(s, make());
    return (int)len(s);
}
