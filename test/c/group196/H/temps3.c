/* the value of a chained assignment: a clone; a temporary as a call's argument and an operator's operand */
#include <stdio.h>
#include <string.pl>
#include <vector.pl>
#include <set.pl>
static string word(const char *w) { string t = w; return t; }
static string str2(const char *w) { return word(w); }
int main(void) { string a, b, c = "x"; a = b = c; printf("[%s] [%s]\n", c_str(a), c_str(b)); push(b, 'y'); printf("%s %s\n", c_str(a), c_str(b)); vector<int> v = [1, 2], w, z; z = w = v; push(z, 3); printf("%d %d\n", (int)len(w), (int)len(z)); string t = (a = b); printf("%s %s\n", c_str(t), c_str(a)); set<string> s; insert(s, word("k")); printf("%d%d\n", (int)contains(s, word("k")), (int)contains(s, word("l"))); string d = a + str2("-") + t; printf("%s\n", c_str(d)); return 0; }
