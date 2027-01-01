#include <stdio.h>
#include <stdlib.h>
#include <string.pl>
#include <vector.pl>
int main(void) {
    string a = "ab", b = "c"; int n = 1; printf("%zu %s %s\n", len(n ? a : b), c_str(a), c_str(b)); printf("%zu %s\n", len((n++, a)), c_str(a));
    vector<int> v = [1, 2], w = [3]; printf("%zu %d\n", len(n > 5 ? v : w), (n ? v : w)[1]); push(n ? v : w, 9); printf("%zu %zu\n", len(v), len(w)); printf("%d\n", a == (n ? a : b)); return 0; }
