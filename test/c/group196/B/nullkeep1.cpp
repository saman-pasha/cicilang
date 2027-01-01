// NULL where a pointer is asked: calls, members, the library's classes, conditionals (1.6.214)
#include <cstddef>
#include <cstdio>
#include <cstdlib>
#include <memory>
#include <string>
#include <vector>
#include <map>
#include <ctime>
#include <cstring>
struct N { N *next; const char *s; int v; };
int ov(int) { return 1; } int ov(char *) { return 2; }
int ol(long) { return 1; } int ol(char *) { return 2; }
template <class T> int sz(T) { return sizeof(T); }
template <class T> const char *kind(T) { return __is_same(T, long) ? "long" : "other"; }
int vf(const char *f, ...) { return 0; }
void out(int *p = NULL, const char *q = NULL) { printf("%d %d\n", p == NULL, q == NULL); }
int *ret() { return NULL; }
struct C { int *p; void (*fn)(int); C(int *q = NULL) : p(q), fn(NULL) {} C &operator=(const C &) = default; };
int main() {
  N n = { NULL, NULL, 3 }; N *l = NULL; l = &n; l->next = NULL; N arr[2] = { { NULL, "a", 1 }, { &arr[0], NULL, 2 } };
  printf("%d %d %s\n", ol(NULL), sz(NULL), kind(NULL));
  std::unique_ptr<int> u; std::shared_ptr<int> sp(static_cast<int *>(NULL)); u.reset(NULL);
  printf("%d %d\n", u == NULL, sp == NULL);
  std::vector<int *> v; v.push_back(NULL); v.push_back(ret()); v.emplace_back((int *)NULL); printf("%zu %d\n", v.size(), v[0] == NULL);
  std::map<int, char *> m; m[1] = NULL; printf("%d\n", m[1] == NULL);
  time_t t = time(NULL); printf("%d\n", t > 0); char *e; long k = strtol("12x", &e, 10); k += strtol("5", NULL, 10); printf("%ld\n", k);
  out(); out(NULL); out(&n.v, NULL); C c; C d(NULL); c = d; printf("%d %d\n", c.p == NULL, c.fn == NULL);
  int (*fp)(int) = NULL; if (fp != NULL) fp(1); void *vp = NULL; if (!vp) puts("null"); vf("x", NULL, 1);
  const char *s = n.s == NULL ? "none" : n.s; puts(s); int N::*mp = NULL; printf("%d\n", mp == NULL);
  char *p1 = true ? NULL : (char *)"x"; printf("%d %d\n", p1 == NULL, arr[1].next->next == NULL); auto x = NULL; x = 7; printf("%ld\n", x);
  int *const q = NULL; const int *r = NULL; r = q; while (r != NULL) r = NULL; delete q; free(NULL); static int *si = NULL; printf("%d\n", si == r);
  int *&&rr = NULL; int *const &cr = NULL; printf("%d %d %d\n", rr == nullptr, cr == NULL, NULL == nullptr);
  return 0;
}
