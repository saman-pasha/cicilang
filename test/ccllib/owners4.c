/* sets and maps whose keys own (1.6.144; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): the keys of a
   set, a multiset, a map and a multimap, and of their four unordered kin, are strings, moved in by insert, found by
   their address, dropped where their entry leaves and copied by clone. The twin moves where C does */
#include <stdio.h>
#include <set.pl>
#include <map.pl>
#include <unordered_set.pl>
#include <unordered_map.pl>
#include <vector.pl>
#include <string.pl>
static string word(const char *s) { string w = s; append(w, "-of-the-long-name"); return w; }
static string num(int i) { char b[16]; snprintf(b, 16, "n%03d", i); string w = b; append(w, "-of-the-long-name"); return w; }
int main(void) {
    set<string> s;
    insert(s, word("pear"));
    insert(s, word("apple"));
    int dup = insert(s, word("pear"));
    printf("dup %d\n", dup);
    string k = word("apple");
    printf("contains %d count %zu\n", contains(s, k), count(s, k));
    for (size_t p = begin(s); p != end(s); p = next(s, p)) printf("key %s\n", c_str(*key(s, p)));
    set<string> t = clone(s);
    printf("eq %d lt %d\n", s == t, s < t);
    size_t er = erase(s, k);
    printf("erase %zu len %zu %zu\n", er, len(s), len(t));
    erase_at(t, find(t, k));
    printf("erase_at %zu\n", len(t));
    for (int i = 0; i < 200; i++) insert(s, num(i));
    for (int i = 0; i < 200; i += 2) { string w = num(i); erase(s, w); }
    string n7 = num(7);
    printf("big %zu %d first %s\n", len(s), contains(s, n7), c_str(*key(s, begin(s))));
    clear(s);
    printf("clear %zu\n", len(s));
    map<string, int> m;
    m[k] = 3;
    m[k] += 1;
    insert_or_assign(m, word("kiwi"), 7);
    insert(m, word("kiwi"), 9);
    put(m, word("fig"), 1);
    insert_or_assign(m, word("kiwi"), 8);
    printf("at %d len %zu\n", at(m, k), len(m));
    for (size_t p = begin(m); p != end(m); p = next(m, p)) printf("%s=%d\n", c_str(*key(m, p)), value(m, p));
    map<string, int> m2;
    insert(m2, word("kiwi"), 2);
    insert(m2, word("plum"), 5);
    merge(m, m2);
    printf("merge %zu %zu\n", len(m), len(m2));
    map<string, vector<int>> mv;
    vector<int> v;
    push(v, 1);
    insert(mv, word("k"), v);
    string kk = word("k");
    push(mv[kk], 2);
    printf("map of vectors %zu\n", len(mv[kk]));
    multiset<string> ms = [word("x"), word("x"), word("y")];
    string x = word("x");
    size_t cx = count(ms, x);
    size_t ex = erase(ms, x);
    printf("multiset %zu erased %zu left %zu\n", cx, ex, len(ms));
    multimap<string, string> mm;
    insert(mm, word("q"), word("1"));
    insert(mm, word("q"), word("2"));
    insert(mm, word("r"), word("3"));
    string q = word("q");
    for (size_t p = lower_bound(mm, q); p != upper_bound(mm, q); p = next(mm, p)) {
        string w = value(mm, p);
        printf("multimap %s\n", c_str(w));
    }
    printf("multimap count %zu\n", count(mm, q));
    map<string, int> lm = [word("one"): 1, word("two"): 2, word("one"): 3];
    string one = word("one");
    printf("literal %zu %d\n", len(lm), at(lm, one));
    set<string> sl = [word("b"), word("a"), word("b")];
    printf("set literal %zu %s\n", len(sl), c_str(*key(sl, begin(sl))));
    unordered_set<string> us;
    insert(us, word("pear"));
    insert(us, word("apple"));
    int udup = insert(us, word("pear"));
    printf("unordered dup %d contains %d\n", udup, contains(us, k));
    unordered_set<string> ut = clone(us);
    int ueq = us == ut;
    size_t uer = erase(us, k);
    printf("unordered eq %d erase %zu %zu\n", ueq, uer, len(us));
    for (int i = 0; i < 300; i++) insert(us, num(i));
    for (int i = 0; i < 300; i += 2) { string w = num(i); erase(us, w); }
    rehash(us, 2048);
    printf("unordered big %zu %d\n", len(us), contains(us, n7));
    unordered_map<string, int> um;
    um[k] = 4;
    um[k] += 1;
    insert_or_assign(um, word("kiwi"), 7);
    insert(um, word("kiwi"), 9);
    insert_or_assign(um, word("kiwi"), 6);
    string kiwi = word("kiwi");
    printf("unordered map %d %d %zu\n", at(um, k), at(um, kiwi), len(um));
    unordered_map<string, int> um2;
    insert(um2, word("kiwi"), 2);
    insert(um2, word("plum"), 5);
    merge(um, um2);
    printf("unordered merge %zu %zu\n", len(um), len(um2));
    unordered_set<string> ul = [word("u"), word("v"), word("u")];
    string u = word("u");
    erase_at(ul, find(ul, u));
    printf("unordered literal %zu\n", len(ul));
    unordered_multiset<string> ums = [word("x"), word("x"), word("y")];
    erase_at(ums, find(ums, x));
    printf("unordered multiset %zu %zu\n", count(ums, x), len(ums));
    unordered_multimap<string, vector<int>> umm;
    vector<int> v1;
    push(v1, 1);
    vector<int> v2;
    push(v2, 2);
    push(v2, 3);
    insert(umm, word("q"), v1);
    insert(umm, word("q"), v2);
    unordered_multimap<string, vector<int>> umm2 = clone(umm);
    size_t uc = count(umm, q);
    int umeq = umm == umm2;
    size_t ume = erase(umm, q);
    printf("unordered multimap %zu %d erased %zu\n", uc, umeq, ume);
    return 0;
}
