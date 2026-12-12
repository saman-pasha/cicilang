// A CALL BY NAME AND AN OPERATOR OVER A DATA MEMBER THAT IS AN INSTANCE'S OBJECT, IN A MEMBER FUNCTION (1.6.130): the
// reader types a class's data member in a member's body, as it does for the format macros (1.6.73), so `len(items)',
// `push_back(this->items, x)', `items[i]', `if (p)', `!p' and `*p' there are the instance's calls. They were read as
// they were written, and the safe part refused what it was handed (`a borrowed struct's own field not whole at the
// return'). A local of the member's name is the local
#include <cstdio>
#include <vector.pl>
#include <memory.pl>
#include <string.pl>
#include <string_view.pl>
struct Bag {
    vector<int> items;
    int base;
    Bag() : base(100) {}
    void add(int x) { push_back(items, x); }
    void add_this(int x) { push_back(this->items, x); }
    int count() const { return (int)len(items); }
    int at(int i) { return items[i] + base; }
    int sum() { int s = 0; for (size_t i = 0; i < len(items); i++) s += items[i]; return s; }
    void set_first(int x) { items[0] = x; }
    int local_wins() { int items = 7; return items + base; }
    ~Bag() { vector_int_drop(&items); }
};
struct Holder {
    unique_ptr<int> p;
    int tag;
    Holder() : tag(1) {}
    bool has() { return p ? true : false; }
    bool none() { return !p; }
    int value_or(int d) { if (p) return *p; return d; }
    ~Holder() { unique_ptr_int_drop(&p); }
};
struct Label {
    string name;
    string_view suffix;
    Label() { suffix = "-end"; }
    void finish() { append(name, suffix); name += suffix; }
    int length() { return (int)size(name); }
    ~Label() { basic_string_char_drop(&name); }
};
int main() {
    Bag b;
    b.add(3);
    b.add_this(4);
    b.add(5);
    std::printf("%d %d %d %d\n", b.count(), b.at(1), b.sum(), b.local_wins());
    b.set_first(30);
    Bag c;
    c.add(30);
    c.add(4);
    c.add(5);
    std::printf("%d %d %d\n", b.at(0), b.items == c.items ? 1 : 0, b.items != c.items ? 1 : 0);
    Holder h;
    std::printf("%d %d %d\n", h.has() ? 1 : 0, h.none() ? 1 : 0, h.value_or(9));
    unique_ptr<int> q = make_unique<int>(42);
    swap(h.p, q);
    std::printf("%d %d %d\n", h.has() ? 1 : 0, h.none() ? 1 : 0, h.value_or(9));
    if (int k = 2; h.p) std::printf("init %d\n", k);
    if (int k = 3; q) std::printf("init %d\n", k); else std::printf("moved %d\n", k);
    Label l;
    l.finish();
    std::printf("%d %s\n", l.length(), c_str(l.name));
    return 0;
}
