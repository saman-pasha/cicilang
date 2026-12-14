/* refused: a visitor that takes an alternative that owns by value would drop a copy of it -- it takes a pointer to it
   (1.6.142) */
#include <stdio.h>
#include <variant.pl>
#include <string.pl>
static void show_int(int x) { printf("%d\n", x); }
static void show_string(string s) { printf("%s\n", c_str(s)); }
int main(void) {
    variant<int, string> v;
    string a = "alpha-of-the-long-name";
    emplace<1>(v, a);
    visit<show>(v);
    return 0;
}
