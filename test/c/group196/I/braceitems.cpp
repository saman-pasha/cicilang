// the items of a braced list that own, one of them made by a call that throws, and a list assigned to an element, a reference and a pointer's object (1.6.214)
#include <string.pl>
#include <vector.pl>
#include <pair.pl>
#include <stdio.h>
struct two { string first; vector<int> second; };
static string word(const char *s) { string r = s; return r; }
static vector<int> row(int a, int b) { if (a == 9) throw 3; vector<int> v; push(v, a); push(v, b); return v; }
static two mk(int k) { return {word("mk"), row(k, 2)}; }
int ow5(); int main() { ow5(); two p = {word("a"), row(1, 2)}; pair<string, vector<int>> q = {word("pair"), row(1, 2)}; two t[2]; t[1] = {word("y"), row(3, 4)}; two u; u = {word("z"), row(5, 6)};
 try { two r = {word("b"), row(9, 2)}; printf("no %d\n", (int)len(r.second)); } catch (int e) { printf("caught %d\n", e); }
 printf("%s %d %s %d %s %d %s %s\n", c_str(p.first), (int)len(p.second), c_str(q.first), q.second[1], c_str(t[1].first), t[1].second[0], c_str(u.first), c_str(mk(4).first)); return 0; }
int ow5() { two t[2]; t[1] = {word("y"), row(3, 4)}; two u; u = {word("z"), row(5, 6)}; two &r = t[0]; r = {word("q"), row(1, 1)}; two *p = &t[0]; *p = {word("w"), row(2, 2)};

 printf("%s %s %s\n", c_str(t[1].first), c_str(u.first), c_str(t[0].first)); return 0; }
