// WHAT THE RULES OF 1.6.155 KEEP: a member stored through a library object's pointer, a holder copied and moved, std::generate's
// results, a local pointer that names one slot for good -- each over storage that outlives its use
#include <cstdio>
#include <memory>
#include <vector>
#include <algorithm>
struct B { int *q; };
struct Holder { std::vector<int *> v; };
struct H { int *p; };
static int g = 4;
std::unique_ptr<B> make() { auto b = std::make_unique<B>(); b->q = &g; return b; }
Holder keep() { Holder h; h.v.push_back(&g); Holder c = h; return c; }
std::vector<int *> gen() { std::vector<int *> v(2); std::generate(v.begin(), v.end(), [] { return &g; }); return v; }
std::vector<int> nums() { int k = 0; std::vector<int> v(3); std::generate(v.begin(), v.end(), [&] { return k++; }); return v; }
void point(H &h) { int **slot = &h.p; *slot = &g; }
int counted() { std::vector<int> v(3); { int k = 1; std::generate(v.begin(), v.end(), [&] { return k++; }); } return v[0] + v[2]; }
int main() {
    auto b = make(); int y = 2; auto c = std::make_unique<B>(); c->q = &y;
    std::vector<int> vi{1, 2}; auto p = std::make_unique<std::vector<int>>(vi); (*p)[0] = 5;
    Holder h = keep(); Holder a; a.v.push_back(&y); Holder bb = a; Holder m = static_cast<Holder &&>(bb);
    auto v = gen(); auto n = nums(); std::vector<int *> w(2); std::generate_n(w.begin(), 2, [&] { return &y; });
    H hh{nullptr}; point(hh);
    std::printf("%d %d %d\n", *b->q, *c->q, (*p)[0]);
    std::printf("%d %d %zu\n", *h.v[0], *m.v[0], a.v.size());
    std::printf("%d %d %d %d %d\n", *v[1], n[2], *w[0], *hh.p, counted());
    return 0;
}
