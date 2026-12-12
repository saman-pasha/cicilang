// A PLAIN UNION'S MEMBER TYPE (1.6.132; [class.nest]/1; the record of 1.6.131): a union of data members alone stays C's union,
// and a named class that its member's declaration defines is named through the union -- `V::In', a parameter's type, a
// result's, a pointer's and sizeof's operand, a union's and a struct's, behind an array's and a pointer's declarator. `V::In
// x;' was `not lowered yet: no_member_type('V','In')', where clang++ builds it
#include <cstdio>
union V { struct In { int a, b; } in; long l; };
union G { union Half { short lo; char c[2]; } halves[2]; int all; struct Tail { int t; } *tail; };
static int sum(V::In v) { return v.a + v.b; }
static V::In make(int a) { V::In r = { a, a + 1 }; return r; }
int main() {
    V::In x = { 3, 4 };
    V u;
    u.in = x;
    V::In *p = &u.in;
    G::Half h;
    h.lo = 0x0102;
    G::Tail t = { 9 };
    G g;
    g.tail = &t;
    std::printf("%d %d %d %d %d %d %d\n", sum(x), p->b, (int)sizeof(V::In), sum(make(5)), h.c[0], g.tail->t, (int)sizeof(G::Half));
    return 0;
}
