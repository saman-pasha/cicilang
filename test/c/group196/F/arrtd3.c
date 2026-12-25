typedef int A3[3];
typedef float vec4[4];
const A3 ca = {1, 2, 3};
struct S { const A3 m; A3 n; };
void f(struct S *s, const vec4 v) {
  ca[0] = 1;
  int *p = ca;
  s->m[0] = 3;
  s->n[0] = 4;
  v[2] = 5;
}
