#include <stdio.h>
#include <stdlib.h>
#include <string.pl>
#include <vector.pl>

struct S { string a, b; int n; };
static int f(string p, string q) { return (int)(len(p) + len(q)); }
int main(void) { string s = "x", *p = &s, t = *p + "y"; string arr[2], u = t + s; for (string i = "a", j = i + "b"; len(j) < 5; push(j, 'c')) printf("%s ", c_str(j)); vector<int> v = [1], w = clone(v), z = clone(w);
  struct S x = {"a", "b", 1}; printf("%s %s %zu %zu %s %d\n", c_str(u), c_str(s), len(arr[1]), len(z), c_str(x.b), f("a", s + t)); { string s = "inner", t = s + "!"; printf("%s\n", c_str(t)); } return 0; }
