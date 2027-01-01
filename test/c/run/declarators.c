/* declarations of several objects that the autodrop drops (1.6.144): each declarator stands in a declaration of its
   own, followed by its object's drop, so that the next initializer -- a call, which may throw in C++ -- runs where the
   object before it is dropped on every way out. Built as C and as C++ */
#include <stdio.h>
#include <string.pl>
#include <vector.pl>
static string word(const char *s) { string w = s; append(w, "-of-a-long-name"); return w; }
static vector<int> three(void) { vector<int> v; push(v, 1); push(v, 2); push(v, 3); return v; }
int main(void) {
    string a = word("b"), b = word("a");
    vector<int> e, f = three();
    string *p = &a, c = word("c");
    printf("%s %s %zu %zu %s %s\n", c_str(a), c_str(b), len(e), len(f), c_str(*p), c_str(c));
    for (int i = 0; i < 2; i++) {
        string x = word("x"), y = word("y");
        printf("%d %s %s\n", i, c_str(x), c_str(y));
    }
    return 0;
}
