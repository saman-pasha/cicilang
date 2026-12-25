// a typedef's struct whose members' types a namespace has (1.6.214)
extern "C" int printf(const char *, ...);
namespace n { struct P { int x, y; }; }
typedef struct nd { int k; n::P val; n::P *q; } nd;
void put(nd *m, n::P v) { m->val = v; m->q = &m->val; }
int main() { nd a; n::P p = { 1, 2 }; put(&a, p); printf("%d %d %d\n", a.val.y, a.q->x, (int)sizeof(nd)); return 0; }
