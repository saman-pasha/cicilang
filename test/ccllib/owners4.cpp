// the twin of owners4.c over std::set, std::multiset, std::map, std::multimap, their four unordered kin,
// std::vector and std::string
#include <cstdio>
#include <iterator>
#include <map>
#include <set>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <utility>
#include <vector>
static std::string word(const char *s) { std::string w = s; w += "-of-the-long-name"; return w; }
static std::string num(int i) { char b[16]; snprintf(b, 16, "n%03d", i); std::string w = b; w += "-of-the-long-name"; return w; }
int main() {
    std::set<std::string> s;
    s.insert(word("pear"));
    s.insert(word("apple"));
    int dup = s.insert(word("pear")).second;
    printf("dup %d\n", dup);
    std::string k = word("apple");
    printf("contains %d count %zu\n", (int)s.contains(k), s.count(k));
    for (auto p = s.begin(); p != s.end(); ++p) printf("key %s\n", p->c_str());
    std::set<std::string> t = s;
    printf("eq %d lt %d\n", s == t, s < t);
    size_t er = s.erase(k);
    printf("erase %zu len %zu %zu\n", er, s.size(), t.size());
    t.erase(t.find(k));
    printf("erase_at %zu\n", t.size());
    for (int i = 0; i < 200; i++) s.insert(num(i));
    for (int i = 0; i < 200; i += 2) { std::string w = num(i); s.erase(w); }
    std::string n7 = num(7);
    printf("big %zu %d first %s\n", s.size(), (int)s.contains(n7), s.begin()->c_str());
    s.clear();
    printf("clear %zu\n", s.size());
    std::map<std::string, int> m;
    m[k] = 3;
    m[k] += 1;
    m.insert_or_assign(word("kiwi"), 7);
    m.insert({word("kiwi"), 9});
    m.insert_or_assign(word("fig"), 1);
    m.insert_or_assign(word("kiwi"), 8);
    printf("at %d len %zu\n", m.at(k), m.size());
    for (auto p = m.begin(); p != m.end(); ++p) printf("%s=%d\n", p->first.c_str(), p->second);
    std::map<std::string, int> m2;
    m2.insert({word("kiwi"), 2});
    m2.insert({word("plum"), 5});
    m.merge(m2);
    printf("merge %zu %zu\n", m.size(), m2.size());
    std::map<std::string, std::vector<int>> mv;
    std::vector<int> v;
    v.push_back(1);
    mv.insert({word("k"), std::move(v)});
    std::string kk = word("k");
    mv[kk].push_back(2);
    printf("map of vectors %zu\n", mv[kk].size());
    std::multiset<std::string> ms = {word("x"), word("x"), word("y")};
    std::string x = word("x");
    size_t cx = ms.count(x);
    size_t ex = ms.erase(x);
    printf("multiset %zu erased %zu left %zu\n", cx, ex, ms.size());
    std::multimap<std::string, std::string> mm;
    mm.insert({word("q"), word("1")});
    mm.insert({word("q"), word("2")});
    mm.insert({word("r"), word("3")});
    std::string q = word("q");
    for (auto p = mm.lower_bound(q); p != mm.upper_bound(q); ++p) {
        std::string w = std::move(p->second);
        printf("multimap %s\n", w.c_str());
    }
    printf("multimap count %zu\n", mm.count(q));
    std::map<std::string, int> lm = {{word("one"), 1}, {word("two"), 2}, {word("one"), 3}};
    std::string one = word("one");
    printf("literal %zu %d\n", lm.size(), lm.at(one));
    std::set<std::string> sl = {word("b"), word("a"), word("b")};
    printf("set literal %zu %s\n", sl.size(), sl.begin()->c_str());
    std::unordered_set<std::string> us;
    us.insert(word("pear"));
    us.insert(word("apple"));
    int udup = us.insert(word("pear")).second;
    printf("unordered dup %d contains %d\n", udup, (int)us.contains(k));
    std::unordered_set<std::string> ut = us;
    int ueq = us == ut;
    size_t uer = us.erase(k);
    printf("unordered eq %d erase %zu %zu\n", ueq, uer, us.size());
    for (int i = 0; i < 300; i++) us.insert(num(i));
    for (int i = 0; i < 300; i += 2) { std::string w = num(i); us.erase(w); }
    us.rehash(2048);
    printf("unordered big %zu %d\n", us.size(), (int)us.contains(n7));
    std::unordered_map<std::string, int> um;
    um[k] = 4;
    um[k] += 1;
    um.insert_or_assign(word("kiwi"), 7);
    um.insert({word("kiwi"), 9});
    um.insert_or_assign(word("kiwi"), 6);
    std::string kiwi = word("kiwi");
    printf("unordered map %d %d %zu\n", um.at(k), um.at(kiwi), um.size());
    std::unordered_map<std::string, int> um2;
    um2.insert({word("kiwi"), 2});
    um2.insert({word("plum"), 5});
    um.merge(um2);
    printf("unordered merge %zu %zu\n", um.size(), um2.size());
    std::unordered_set<std::string> ul = {word("u"), word("v"), word("u")};
    std::string u = word("u");
    ul.erase(ul.find(u));
    printf("unordered literal %zu\n", ul.size());
    std::unordered_multiset<std::string> ums = {word("x"), word("x"), word("y")};
    ums.erase(ums.find(x));
    printf("unordered multiset %zu %zu\n", ums.count(x), ums.size());
    std::unordered_multimap<std::string, std::vector<int>> umm;
    std::vector<int> v1;
    v1.push_back(1);
    std::vector<int> v2;
    v2.push_back(2);
    v2.push_back(3);
    umm.insert({word("q"), std::move(v1)});
    umm.insert({word("q"), std::move(v2)});
    std::unordered_multimap<std::string, std::vector<int>> umm2 = umm;
    size_t uc = umm.count(q);
    int umeq = umm == umm2;
    size_t ume = umm.erase(q);
    printf("unordered multimap %zu %d erased %zu\n", uc, umeq, ume);
    return 0;
}
