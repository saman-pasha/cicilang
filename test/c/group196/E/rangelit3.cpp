using A3 = int[3];
constexpr int s1() { int s = 0; int a[3] = {1, 2, 3}; for (int x : a) s += x; return s; }
constexpr int s2() { int s = 0; A3 a = {1, 2, 3}; for (int x : a) s += x; return s; }
constexpr int s3() { int s = 0; A3 a{1, 2, 3}; for (int x : a) s += x; return s; }
constexpr int s4() { int s = 0; for (int x : A3{1, 2, 3}) s += x; return s; }
constexpr int s5() { int s = 0; int a[] = {1, 2, 3}; for (int x : a) s += x; return s; }
constexpr int s6() { int s = 0; for (int x : (int[]){1, 2, 3}) s += x; return s; }
constexpr int s7() { int s = 0; for (int x : (int[3]){1, 2, 3}) s += x; return s; }
static_assert(s1() == 6);
static_assert(s2() == 6);
static_assert(s3() == 6);
static_assert(s4() == 6);
static_assert(s5() == 6);
static_assert(s6() == 6);
static_assert(s7() == 6);
