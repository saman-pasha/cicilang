// what 1.6.68's NULL keeps, each as clang++ builds it: C++'s NULL is __null, as clang's header gives it, a null pointer
// constant for a pointer of any type, in a comparison, a call and a global's initializer, and the zero of an integer
#include <cstddef>
#include <cstdio>
int g(int *p) { return p ? 1 : 0; }
int *gp = NULL;
int main() {
  int *p = NULL; int x = 0; p = NULL; void *v = NULL; char *c = 0; const char *s = NULL;
  std::printf("%d %d %d %d %d %d\n", p == NULL, g(NULL), NULL == p, v == NULL, gp == NULL, s == NULL);
  p = &x; std::printf("%d %d\n", p != NULL, c == NULL);
  int i = NULL; long l = NULL; i = NULL; std::printf("%d %ld\n", i, l);
  return 0;
}
