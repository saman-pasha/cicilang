/* the value of a chained assignment: a clone; and a type with none */
#include <stdio.h>
#include <string.pl>
#include <vector.pl>
int main(void) { string a, b, c = "x"; a = b = c; printf("[%s] [%s] [%s]\n", c_str(a), c_str(b), c_str(c)); push(b, 'y'); printf("%s %s\n", c_str(a), c_str(b)); vector<int> v = [1, 2], w, z; z = w = v; push(z, 3); printf("%d %d\n", (int)len(w), (int)len(z)); string t = (a = b); printf("%s %s\n", c_str(t), c_str(a)); return 0; }
