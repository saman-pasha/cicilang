// the twin of holders.c over std::vector, std::list, std::deque, std::map, std::optional, std::unique_ptr,
// std::shared_ptr and std::string
#include <cstdio>
#include <deque>
#include <list>
#include <map>
#include <memory>
#include <optional>
#include <string>
#include <utility>
#include <vector>
struct bag { std::vector<int> v; std::string name; int n; };
typedef struct { std::string label; int k; } box;
static bag make(int k) {
    bag b;
    b.v.push_back(k);
    b.v.push_back(k + 1);
    b.name = "bag-of-the-long-name";
    b.name += "!";
    b.n = k;
    return b;
}
int main() {
    std::vector<bag> bags;
    for (int i = 0; i < 5; i++) bags.push_back(make(i));
    printf("bags %zu first %zu last %d\n", bags.size(), bags[0].v.size(), bags[4].n);
    bag t = std::move(bags.back());
    bags.pop_back();
    printf("popped %d %s\n", t.n, t.name.c_str());
    bags.erase(bags.begin() + 1);
    printf("after erase %zu %d\n", bags.size(), bags[1].n);
    bags.insert(bags.begin(), make(20));
    printf("insert %zu %d\n", bags.size(), bags[0].n);
    std::list<bag> lb;
    lb.push_back(make(7));
    lb.push_back(make(8));
    bag f = std::move(lb.front());
    printf("list %zu %d\n", lb.size(), f.n);
    std::deque<bag> db;
    db.push_front(make(30));
    db.push_back(make(31));
    printf("deque %zu %d\n", db.size(), db[1].n);
    std::map<int, bag> mb;
    mb.insert({3, make(3)});
    mb.insert({3, make(4)});
    mb.insert_or_assign(5, make(5));
    mb.insert_or_assign(5, make(6));
    printf("map %zu %d %d\n", mb.size(), mb[3].n, mb[5].n);
    std::optional<bag> ob = make(9);
    bag ov = std::move(*ob);
    printf("optional %d %zu\n", ov.n, ov.v.size());
    std::unique_ptr<bag> ub = std::make_unique<bag>(make(11));
    printf("unique %d %zu\n", (*ub).n, (*ub).v.size());
    std::shared_ptr<bag> sb = std::make_shared<bag>(make(12));
    std::shared_ptr<bag> sb2 = sb;
    printf("shared %d %zu\n", (*sb2).n, (size_t)sb.use_count());
    std::vector<box> boxes;
    for (int i = 0; i < 3; i++) { box x; x.label = "box-of-the-long-name"; x.k = i; boxes.push_back(std::move(x)); }
    box last = std::move(boxes.back());
    boxes.pop_back();
    printf("boxes %zu %d %s\n", boxes.size(), last.k, last.label.c_str());
    bags.clear();
    printf("clear %zu\n", bags.size());
    return 0;
}
