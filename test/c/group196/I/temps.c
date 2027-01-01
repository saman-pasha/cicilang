/* THE TEMPORARIES OF THE INSTANCES (1.6.214): a value of an instance is an operand and an argument, made in an object of
   the full expression and dropped at its end; a literal in a conditional, a comma, a call and an operator; a value made an
   instance at an argument, a key and an assignment */
#include <stdio.h>
#include <vector.pl>
#include <string.pl>
#include <set.pl>
#include <map.pl>
static size_t total(vector<int> *v) { return len(*v); }
static size_t size_of(vector<int> v) { return len(v); }
static string word(const char *p) { string s = p; return s; }
static size_t count(string a, string b) { return len(a) + len(b); }
#define SHOW(...) printf("%s = %d\n", #__VA_ARGS__, (int)(__VA_ARGS__))
int main(void) {
    vector<int> v = [1, 2];
    SHOW(v == [int; 1, 2]); SHOW([1, 2] == v); SHOW([int; 1, 2, 9] == [int; 1, 2, 9]); SHOW(v < [2]);
    v = v; 
    SHOW(len([int; 3, 4, 5])); SHOW([7, 8, 9][1]); SHOW(size_of([4, 5, 6, 7]));
    string a = "ab", b = "cd";
    SHOW(len(a + b + a)); SHOW((a + b) == word("abcd")); SHOW(a + b < b + a);
    int n = len(a + b) > 3 ? (int)len(word("x") + a) : (int)len(b + b + b);
    SHOW(n);
    for (size_t i = 0; i < len(word("abc") + a); i++) { if (len(a + b) == i) continue; if (i == 4) break; printf("%zu ", i); }
    printf("\n");
    size_t k = 0; while (k < len(a + "xyz")) k++; do { k--; } while (k > len(word("xy")));
    SHOW(k);
    switch (len(a + b)) { case 4: SHOW(4); break; default: SHOW(0); }
    if (a == word("ab") && b != word("ab")) SHOW(1); else SHOW(0);
    SHOW(count("one", "three")); SHOW(count(a + b, word("q")));
    SHOW(len(a)); SHOW(sizeof(len(b + "x")));
    printf("%s|%s|%s\n", c_str(word("p") + "q"), c_str(word("1")), c_str("<" + word("m") + ">"));
    word("dropped"); (void)word("dropped too"); word("c"), printf("comma\n");
    set<string> s; insert(s, "k1"); insert(s, word("k2") + "z"); insert(s, "k1");
    SHOW(len(s)); SHOW(contains(s, "k1")); SHOW(contains(s, "k3")); SHOW(contains(s, word("k2") + 'z'));
    map<string, int> m; insert(m, "abc", 3); m["d"] = 4; m[word("e") + "f"] = 5; m["abc"] += 10;
    SHOW(m["abc"]); SHOW(m["d"]); SHOW(m["ef"]); SHOW(len(m));
    vector<string> w; push(w, "x"); push(w, word("yy") + "z"); push(w, n > 1 ? "t" : "f"); SHOW(len(w)); SHOW(len(w[1]));
    string c = n > 100 ? word("big") : "small"; printf("%s\n", c_str(c));
    printf("%d\n", (int)len(c + "!")); return 0;
}
