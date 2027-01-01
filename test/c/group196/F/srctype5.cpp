#include <vector>
#include <memory>
#include <string>
#include <array>
struct S { typedef long *pointer; using vt = long; pointer get(); vt *data(); static pointer mk(); pointer f; vt one(); vt n; };
template <class T> struct V { using value_type = T; typedef T *pointer; value_type *data(); pointer get() const; static pointer make(); T *raw(); pointer m; };
struct D : S { };
int main() {
    int a[4]; int *p = a + 2; V<long> v; S s; S *ps = &s; D d; std::vector<long> w(2); std::unique_ptr<long> q; std::string z; std::array<long, 3> r{};
    bool b1 = p == s.get();
    bool b2 = p == ps->data();
    bool b3 = p == S::mk();
    bool b4 = p == s.f;
    bool b5 = p == ps->f;
    bool b6 = p == d.get();
    bool b7 = p == d.f;
    bool c1 = p == v.data();
    bool c2 = p == v.get();
    bool c3 = p == V<long>::make();
    bool c4 = p == v.m;
    bool c5 = p == v.raw();
    bool d1 = p == w.data();
    bool d2 = p == q.get();
    bool d3 = p == z.c_str();
    bool d4 = p == r.begin();
}
