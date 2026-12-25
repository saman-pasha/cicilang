// ... to an element of an array member, to one of an own array and to its member; delete[] over a class whose member owns (1.6.214)
#include <cstdio>
#include <vector.pl>
struct Bag { vector<int> v; int n; void add(int x) { push(v, x); n++; } };
struct Row { Bag bs[2]; Bag in; int k; Bag &at(int i) { return bs[i]; } Bag &one() { return in; } const Bag &c(int i) const { return bs[i]; } };
struct Rows { own Row *d; int n; Rows() : d(new Row[2]{}), n(2) {} ~Rows() { delete[] d; } Row &operator[](int i) { return d[i]; } Bag &b(int i) { return d[i].in; } };
int main() { Row r = {}; r.at(1).add(3); r.one().add(4); r.one().add(5); std::printf("%d %d %d\n", r.bs[1].n, r.in.n, r.c(1).n); Rows q; q[1].at(0).add(1); q.b(1).add(2); std::printf("%d %d\n", q[1].bs[0].n, q.b(1).n); return 0; }
