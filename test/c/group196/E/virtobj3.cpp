#include <stdio.h>
#include <functional>
#include <algorithm>
struct O { int id; O(int i) : id(i) {} virtual int f(int k) const { return id + k; } virtual ~O() {} }; struct P : O { using O::O; int f(int k) const override { return id * k; } };
int calls; O mk(int i) { ++calls; return O(i); } P b(3); const O &pick() { ++calls; return b; } struct H { O &operator*() const { ++calls; return b; } O *operator->() const { ++calls; return &b; } };
int main() { int (O::*pm)(int) const = &O::f; int k = (mk(1).*pm)(5); printf("%d %d\n", k, calls); k = mk(2).f(6); printf("%d %d\n", k, calls); k = (pick().*pm)(5); printf("%d %d\n", k, calls); k = std::invoke(pm, pick(), 7); printf("%d %d\n", k, calls); H h; k = (*h).f(2) + h->f(3); printf("%d %d\n", k, calls); k = std::mem_fn(&O::f)(b, 4); printf("%d\n", k); const O &c = calls ? pick() : b; k = (calls ? pick() : b).f(9); printf("%d %d %d\n", k, calls, c.id); }
