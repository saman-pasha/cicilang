// A `mutable' OWN MEMBER IS WRITTEN IN A CONST MEMBER FUNCTION (1.6.129; [dcl.stc]/9): the member itself and a member of a
// mutable record member; a const member function of a class with no mutable owner keeps its caller's borrows
#include <cstdio>
#include <cstdlib>
struct Cache {
    mutable own int *cache;
    int n;
    void refill() const { free(cache); cache = (int *)malloc(sizeof(int)); if (cache) *cache = n; }
    int get() const { if (!cache) refill(); return cache ? *cache : -1; }
    ~Cache() { free(cache); }
};
struct Inner { own int *p; };
struct Holder {
    mutable Inner in;
    int n;
    void refill() const { free(in.p); in.p = (int *)malloc(sizeof(int)); if (in.p) *in.p = n + 1; }
    ~Holder() { free(in.p); }
};
struct Plain {
    own int *data;
    int n;
    int size() const { return n; }
    ~Plain() { free(data); }
};
struct Counted {                      // a mutable member that holds no owner: a const call replaces nothing
    own int *data;
    mutable int hits;
    int size() const { hits++; return hits; }
    ~Counted() { free(data); }
};
int main() {
    Counted k{(int *)malloc(sizeof(int)), 0};
    if (!k.data) return 1;
    int *kp = k.data;
    *kp = 8;
    int ks = k.size();
    std::printf("%d %d\n", *kp, ks);
    Cache c{nullptr, 3};
    std::printf("%d\n", c.get());
    c.refill();
    std::printf("%d\n", c.get());
    Holder h{{nullptr}, 4};
    h.refill();
    std::printf("%d\n", h.in.p ? *h.in.p : -1);
    Plain b{(int *)malloc(sizeof(int)), 6};
    if (!b.data) return 1;
    int *p = b.data;                  // a borrow of the field
    *p = 7;
    int s = b.size();                 // a const member function of a class with no mutable owner: the borrow stays
    std::printf("%d %d\n", *p, s);
    return 0;
}
