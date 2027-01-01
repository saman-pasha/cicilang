/* refused: a list whose elements own takes no function that takes them by value -- remove_if would hand each element to
   the function, which would drop it (1.6.142) */
#include <list.pl>
#include <string.pl>
static int is_long(string s) { return len(s) > 4; }
int main(void) {
    list<string> l;
    string a = "alpha-of-the-long-name";
    push(l, a);
    return (int)remove_if(l, is_long);
}
