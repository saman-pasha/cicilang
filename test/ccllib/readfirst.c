/* <string.pl>: a change of a string whose source lies in the string itself (1.6.138; the owner's decision of
   2026-12-14). The C text of basic_string.pl marks a source `read_first', and the change reads the source before it
   replaces the block, so the safe part takes a borrow of the string there: c_str(s) and a view of s */
#include <stdio.h>
#include <string.pl>
#include <string_view.pl>
int main(void) {
    string s = "abc";
    append(s, c_str(s) + 1);
    printf("%s %zu\n", c_str(s), len(s));
    string_view v = s;
    append(s, v);
    printf("%s %zu\n", c_str(s), len(s));
    insert(s, 0, c_str(s) + 3);
    printf("%s %zu\n", c_str(s), len(s));
    replace(s, 0, 2, c_str(s) + 4, 2);
    printf("%s %zu\n", c_str(s), len(s));
    string_view w = s;
    append(s, w, 3);
    printf("%s %zu\n", c_str(s), len(s));
    string_view x = s;
    insert(s, 1, x, 2, 3);
    printf("%s %zu\n", c_str(s), len(s));
    append(s, c_str(s), 2);
    printf("%s %zu\n", c_str(s), len(s));
    assign(s, c_str(s) + 1);
    printf("%s %zu\n", c_str(s), len(s));
    string t = "0123456789abcdefghij";
    for (int i = 0; i < 4; i++) append(t, c_str(t) + i);
    printf("%zu %.12s\n", len(t), c_str(t) + 40);
    return 0;
}
