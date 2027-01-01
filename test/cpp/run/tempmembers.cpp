// a call's class value under a member access and a member call is a temporary of its statement, destroyed at the statement's
// end as clang++ destroys it, and kept to the end of the scope where a reference binds its member (1.6.149), a functional
// cast's too (1.6.150)
#include <cstdio>
static int live = 0;
struct Q { int v; Q(int k) : v(k) { ++live; } Q(const Q &o) : v(o.v) { ++live; } ~Q() { --live; std::printf("~Q %d\n", v); } int get() const { return v * 2; } };
Q lit(int k) { return Q(k); }
int twice(int x) { return x * 2; }
int back(int k) { return lit(k).v + 1; }
int main() {
    int a = lit(9).v;
    int b = lit(4).get();
    int c = Q(5).v + Q(6).get();
    std::printf("%d %d %d live %d\n", a, b, c, live);
    if (lit(3).get() > 5) std::printf("big live %d\n", live);
    std::printf("%d %d live %d\n", twice(lit(2).v), back(11), live);
    {
        const int &r = lit(7).v;
        const int &s = Q(8).v;
        std::printf("%d %d live %d\n", r, s, live);
    }
    std::printf("end live %d\n", live);
    return 0;
}
