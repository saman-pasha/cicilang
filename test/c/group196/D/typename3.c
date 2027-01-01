// the errors of ordinary slips, each said (1.6.196)
#include <stdio.h>
struct P { int x, y; };
typedef struct P P_t;
enum col { RED, GREEN };
static int cnt;
int add(int a, int b);
int area(struct P *p) { return p->x * p.y; }
int two(P_t q) { q->x = 1; return q.z; }
void three(void) { printf("%d\n", "a"); prinft("%s", 1); }
int four(enum col c) { switch (c) { case RED: return 1; case BLUE: return 2; } return 0; }
int five(int n) { int a[n] = {1}; return a["x"]; }
int six(void) { return add(1); }
int seven(void) { cnt = add; return &cnt; }
int eight(void) { const int k = 1; k++; return k / 0; }
int nine(void) { P_t v = { 1, 2, 3 }; v = 3; return v; }
int ten(void) { int i; for (i = 0; i < 10; i++) { cnt += i +; } return i; }
int main(void) { return add(1, 2) + undefined_thing; }
