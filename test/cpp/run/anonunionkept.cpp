// WHAT THE RULE OF A TYPE IN AN ANONYMOUS UNION KEEPS (1.6.129): an unnamed struct and an array among an anonymous union's
// members, and a named union whose member defines a class
#include <cstdio>
struct W {
    int tag;
    union {
        long l;
        struct { int a, b; } pair;
        int arr[2];
    };
    union Named { struct In { int x; } in; long l; } n;
    union Later { struct In2 { int y; } in2; long l2; };     // a named union declared alone
    Later later;
};
int main() {
    W w;
    w.pair.a = 1; w.pair.b = 2;
    w.n.in.x = 4;
    w.later.in2.y = 5;
    std::printf("%d %d %d %d %d\n", w.arr[0], w.arr[1], w.n.in.x, (int)sizeof(w.n), w.later.in2.y);
    return 0;
}
