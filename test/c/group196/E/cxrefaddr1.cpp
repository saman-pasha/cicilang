int g1; constexpr int &gr = g1; static_assert(&gr == &g1); constexpr int *gp = &gr; static_assert(gp == &g1); static_assert(gp == &gr);
static int si[3] = {7, 8, 9}; struct PO { int *a; }; constexpr int *p2 = si + 2; static_assert(p2 == &si[2]);
constexpr PO po1{&g1}; static_assert(po1.a == &g1); constexpr PO po2{&si[2]}; static_assert(po2.a == &si[2]); constexpr PO po3{si + 2}; static_assert(po3.a == &si[2]);
int main() { return 0; }
