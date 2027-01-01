struct A { int a, b; }; int c[2] = {4, 5}; A g = {1, 2};
const int d[2] = {4, 5}; const A cg = {1, 2}; constexpr int e[2] = {6, 7}; constexpr A xg = {1, 2};
constexpr int k1 = d[1];
constexpr int k2 = cg.b;
constexpr int k3 = e[1];
constexpr int k4 = xg.b;
constexpr const int *p = &e[1]; constexpr const A *q = &xg; constexpr const int *r = &xg.b; constexpr const int *u = e; constexpr const char *s = "abc";
constexpr int k5 = *p + p[-1] + q->a + (*q).b + *r + u[1] + *u + s[1] + *s;
static_assert(*p == 7 && q->a == 1 && s[1] == 'b');
int arr[*p];
const int n = 3; constexpr const int *pn = &n; constexpr int k6 = *pn;
int main() { return k5; }
