struct __attribute__((deprecated)) Old { int a; };
typedef struct Old Td;
typedef struct Old2 { int a; } __attribute__((deprecated)) Td2, *Tp2;
enum __attribute__((deprecated)) En { x1 };
typedef enum En Te;
typedef Td Tdd;
int f(Td *p, Te e) { Td2 v = { 1 }; Tp2 q = &v; Tdd w; (void)sizeof(Td); return p->a + q->a + e; }
int main(void) { return x1; }
struct R { Td a; Te b; };
Td gproto(Td2 x);
