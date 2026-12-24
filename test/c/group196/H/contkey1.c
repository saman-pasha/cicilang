/* the last element of ccllib's containers has a key of its own */
#include <stdio.h>
#include <vector.pl>
#include <stack.pl>
int main(void) {
    int a = 1; vector<int *> v; push(v, &a); { int b = 2; push(v, &b); printf("%d\n", *v[len(v) - 1]); pop(v); } printf("%d %d\n", *v[0], (int)len(v));
    stack<const char *> s; push(s, "x"); { char t[4] = "yy"; push(s, t); printf("%s\n", top(s)); pop(s); } printf("%s\n", top(s));
    return 0;
}
