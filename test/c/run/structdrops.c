/* A STRUCT OF THE PROGRAM THAT HOLDS INSTANCES DROPS EACH MEMBER THAT HAS A DROP (1.6.137; the owner's decision of
   2026-12-14), as a C++ destructor destroys its members: where its scope ends, the last member first, a member of a
   member and an array member's elements too, the last first; a struct of no tag by its typedef's name; a block's array
   of such objects element by element; an object moved whole, returned or handed by value, as an instance's is. AN
   ASSIGNMENT THROUGH A POINTER, A MEMBER OR AN ELEMENT DROPS THE OLD VALUE FIRST. A GLOBAL OF SUCH A TYPE IS DROPPED
   AFTER main, the last defined first, and a literal at file scope makes one. Nothing is dropped by hand. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "autodrop.pl"
#include <vector.pl>
typedef struct pair2 { track<int> a; int n; track<int> b; } pair2;
typedef struct { pair2 ps[2]; track<int> last; } many;
struct inner { int k; track<int> t; };
struct outer { double d; struct inner in[2]; };
static pair2 make(const char *a, const char *b, int n) { pair2 p; p.a = tracked<int>(a, 1); p.n = n; p.b = tracked<int>(b, 2); return p; }
static int take(pair2 p) { return p.n + p.a.val; }
static void put(track<int> *slot, const char *tag) { *slot = tracked<int>(tag, 9); }
track<int> g1 = { 0 };
vector<int> lit = [4, 5, 6];
static pair2 g2;
typedef struct gonly { int k; track<int> t; } gonly;
gonly g3;
track<int> garr[2];
int main(void) {
    g1 = tracked<int>("g1", 1);
    g2 = make("g2.a", "g2.b", 3);
    g3.t = tracked<int>("g3.t", 3);
    garr[0] = tracked<int>("garr0", 4); garr[1] = tracked<int>("garr1", 5);
    {
        pair2 p = make("p.a", "p.b", 5);
        printf("block %d\n", p.n);
    }
    {
        many m; m.ps[0] = make("m0.a", "m0.b", 0); m.ps[1] = make("m1.a", "m1.b", 1); m.last = tracked<int>("m.last", 7);
        printf("many %d\n", m.ps[1].n);
    }
    {
        struct outer o = { 1.5, { { 1 }, { 2 } } }; o.in[0].t = tracked<int>("o.in0", 1); o.in[1].t = tracked<int>("o.in1", 2);
        printf("outer %d\n", o.in[1].k);
    }
    {
        pair2 arr[2]; arr[0] = make("arr0.a", "arr0.b", 0); arr[1] = make("arr1.a", "arr1.b", 1);
        printf("array %d\n", arr[1].n);
    }
    {
        pair2 a = make("a.a", "a.b", 6);
        pair2 b = a;
        printf("moved %d\n", b.n);
        printf("taken %d\n", take(b));
    }
    {
        pair2 s = make("s.a", "s.b", 8);
        s.a = tracked<int>("s.a2", 3);
        put(&s.b, "s.b2");
        pair2 *q = &s;
        q->a = tracked<int>("s.a3", 4);
        pair2 two[2]; two[0] = make("t0.a", "t0.b", 0); two[1] = make("t1.a", "t1.b", 1);
        two[1] = make("t1.a2", "t1.b2", 2);
        printf("assigned %d %d\n", s.a.val, two[1].n);
    }
    g1 = tracked<int>("g1.2", 2);
    printf("lit %zu %d\n", len(lit), lit.data[2]);
    printf("main ends\n");
    return 0;
}
