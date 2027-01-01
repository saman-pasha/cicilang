/* containers of structs that hold instances (1.6.145; the owner's decision of 2026-12-14, CCLLIB.md's decision 2): a
   struct of the program with a vector and a string is an element of a vector, a list and a deque, a map's value, an
   optional's value, a unique_ptr's and a shared_ptr's object, moved in and out and dropped by its drop's C name; and a
   struct of no tag that a typedef names, an element of a vector, dropped by its own C name. The twin moves where C
   does */
#include <stdio.h>
#include <vector.pl>
#include <list.pl>
#include <deque.pl>
#include <map.pl>
#include <optional.pl>
#include <memory.pl>
#include <string.pl>
typedef struct bag { vector<int> v; string name; int n; } bag;
typedef struct { string label; int k; } box;   /* no tag: its drop is __ccl_drop_typedef_box */
static bag make(int k) {
    bag b;
    push(b.v, k);
    push(b.v, k + 1);
    b.name = "bag-of-the-long-name";
    append(b.name, "!");
    b.n = k;
    return b;
}
int main(void) {
    vector<bag> bags;
    for (int i = 0; i < 5; i++) push(bags, make(i));
    printf("bags %zu first %zu last %d\n", len(bags), len(bags[0].v), bags[4].n);
    bag t = pop(bags);
    printf("popped %d %s\n", t.n, c_str(t.name));
    erase(bags, 1);
    printf("after erase %zu %d\n", len(bags), bags[1].n);
    insert(bags, 0, make(20));
    printf("insert %zu %d\n", len(bags), bags[0].n);
    list<bag> lb;
    push(lb, make(7));
    push(lb, make(8));
    bag f = front(lb);
    printf("list %zu %d\n", len(lb), f.n);
    deque<bag> db;
    push_front(db, make(30));
    push(db, make(31));
    printf("deque %zu %d\n", len(db), db[1].n);
    map<int, bag> mb;
    insert(mb, 3, make(3));
    insert(mb, 3, make(4));
    put(mb, 5, make(5));
    put(mb, 5, make(6));
    printf("map %zu %d %d\n", len(mb), mb[3].n, mb[5].n);
    optional<bag> ob = make(9);
    bag ov = value(ob);
    printf("optional %d %zu\n", ov.n, len(ov.v));
    unique_ptr<bag> ub = make_unique<bag>(make(11));
    printf("unique %d %zu\n", (*ub).n, len((*ub).v));
    shared_ptr<bag> sb = make_shared<bag>(make(12));
    shared_ptr<bag> sb2 = clone(sb);
    printf("shared %d %zu\n", (*sb2).n, use_count(sb));
    vector<box> boxes;
    for (int i = 0; i < 3; i++) { box x; x.label = "box-of-the-long-name"; x.k = i; push(boxes, x); }
    box last = pop(boxes);
    printf("boxes %zu %d %s\n", len(boxes), last.k, c_str(last.label));
    clear(bags);
    printf("clear %zu\n", len(bags));
    return 0;
}
