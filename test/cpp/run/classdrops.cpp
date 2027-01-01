// A CLASS'S DATA MEMBER THAT HOLDS AN INSTANCE'S OBJECT IS DESTROYED BY THE CLASS'S DESTRUCTOR (1.6.137; the owner's
// decision of 2026-12-14): an instance's object and a struct of C that holds one, by their drops, an array member's
// elements the last first, after the destructor's own body, the last member first -- a class with a constructor, a
// class with a destructor of its own, a class whose one such member is an array or a struct of C, an object made by
// new; a constructor's initializer makes a member, which holds nothing before; the program's assignment over such a
// member drops the old value first. A global of such a type is dropped after main, the last defined first. Nothing is
// dropped by hand.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../c/run/autodrop.pl"
struct In { int k; track<int> t; };
struct Named {
    track<int> a; int n; track<int> b;
    Named(const char *x, const char *y) : a(tracked<int>(x, 1)), n(3) { b = tracked<int>(y, 2); }
    void reset(const char *x) { a = tracked<int>(x, 5); }
};
struct Bag {
    In in; track<int> arr[2];
    Bag() { in.t = tracked<int>("bag.in", 1); arr[0] = tracked<int>("bag.arr0", 2); arr[1] = tracked<int>("bag.arr1", 3); }
    ~Bag() { printf("~Bag %d\n", in.t.val); }
};
struct Arr { track<int> ts[2]; int f() const { return 1; } };
struct Inner2 { int k; track<int> t; };
struct Holder2 { Inner2 in2; int f() const { return 2; } };
In gin;
track<int> gt = { 0 };
int main() {
    gin.t = tracked<int>("gin", 7);
    gt = tracked<int>("gt", 8);
    {
        Named a("a.a", "a.b");
        a.reset("a.a2");
        printf("named %d %d\n", a.n, a.a.val);
    }
    {
        Bag g;
        printf("bag %d\n", g.arr[1].val);
    }
    {
        Arr r; r.ts[0] = tracked<int>("arr.ts0", 1); r.ts[1] = tracked<int>("arr.ts1", 2);
        Holder2 h2; h2.in2.t = tracked<int>("h2.in2", 3);
        printf("arr %d %d\n", r.f(), h2.f());
    }
    Named *p = new Named("p.a", "p.b");
    p->reset("p.a2");
    delete p;
    printf("main ends\n");
    return 0;
}
