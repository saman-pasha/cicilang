struct A; bool operator==(const A &, const A &);
bool f(A *p, A *q) { return *p == *q; }
struct A { };
