#define P(n) __attribute__((pass_object_size(n)))
int two(void *const a P(0), void *const b P(1)) { return __builtin_object_size(a, 0) == 4 && __builtin_object_size(b, 1) == 8; }
int two(void *a P(0), void *b P(1));
int three(void *a P(0), int n, void *b P(0), void *c P(3)); int four(char *a P(1)), five(char *a P(1), char *b);
int main(void) { int x; double y; return two(&x, &y) ? 0 : 1; }
