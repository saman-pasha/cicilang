extern "C" int printf(const char *, ...);
struct T { static constexpr int k = 3; int v = 2; enum { E = 4 }; static constexpr int f() { return 5; } };
T t; constexpr T *q = &t; constexpr const T *cq = &t; static T st;
static_assert(q->k == 3);
static_assert(cq->E == 4);
static_assert(q->f() == 5);
constexpr auto *aq = &st; static_assert(aq->k == 3);
#define CX constexpr
CX T *mq = &t; static_assert(mq->k == 3);
T arr[2]; static_assert(arr->k == 3 && arr[1].E == 4 && arr->f() == 5);
int main() { T l; T *lp = &l;
  static_assert(true || lp->k);
  static_assert(sizeof(lp->k) + decltype(lp->k)(1) == 5);
  static_assert(noexcept(lp->k));
  int n = lp->k; const int m = lp->E; printf("%d %d\n", n, m);
}
