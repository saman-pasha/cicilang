struct T { static constexpr int k = 3; int v = 2; enum { E = 4 }; static int s; static constexpr int f() { return 5; } constexpr int g() const { return 6; } };
T t; T *p = &t; T &r = t; constexpr const T *q = &t; T arr[2]; T *mk();
static_assert(t.k == 3);
static_assert(p->k == 3);
static_assert(p->E == 4);
static_assert(p->f() == 5);
static_assert((*p).k == 3);
static_assert(q->k == 3);
static_assert(arr[1].k == 3);
static_assert(arr->k == 3);
static_assert(mk()->k == 3);
static_assert(p->g() == 6);
int a1[p->k];
enum { X = p->k };
constexpr int c1 = p->E;
constexpr int c2 = mk()->k;
int main() {
  T l; T *lp = &l;
  static_assert(lp->k == 3);
  constexpr int z = lp->k;
  int a = 2, b = 3;
  a * b;
  static_assert(b == 3);
}
