// ... in C++ (1.6.196)
struct pt { int x; }; typedef struct pt pt_t; typedef union { int a; } un_t; typedef union uu { int a; } uu_t;
int g(void);
int f(pt_t a, un_t b, uu_t c, struct pt **p, pt_t **q) {
  int i = a + 1; i = b + 1; i = c * 2;
  p->x = 1; q->x = 2; q.x = 3;
  g += 1; g -= 2L;
  return 0;
}
