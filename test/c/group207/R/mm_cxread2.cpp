int c[2] = {4, 5}; int s = 3; struct A { int a, b; } g = {1, 2}; const A cg = {1, 2}; constexpr A xg = {1, 2};
constexpr int *p = &c[1]; constexpr int *t = &s; constexpr A *ga = &g; constexpr const A *gx = &xg; constexpr const A *gc = &cg; constexpr int *gb = &g.b;
constexpr int k1 = *p;
constexpr int k4 = *t;
constexpr int k5 = ga->a;
constexpr int k6 = gx->b;
constexpr int k7 = gc->b;
constexpr int k8 = *gb;
static_assert(*p == 5);
