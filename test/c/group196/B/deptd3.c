/* ... and a file's object its initializer's names before its type (1.6.214) */
#define D __attribute__((deprecated))
typedef int Td D;
typedef int Td2 D;
struct D Old { int a, b D; };
int of(void) D;
enum { E1 D = 3, E2 D };
Td gz = sizeof(Td2);
struct Old o1 = { .b = 2 };
struct Old o2 = { 1, 2 };
struct Old o3 = { E1, sizeof(Td2) }, o4 = { E2 };
Td (*fp)(void) = of;
Td arr[E1] = { E2, sizeof(Td2) };
static Td st = E1, su = E2;
extern Td ee;
struct Old *po = &o1; Td *pt = &gz;
Td *const pu = (Td2 *)0;
struct K { Td a; } k1 = { sizeof(Td2) };
struct D KK { int a; } kk1 = { sizeof(Td2) };
enum D OE { oe1 } oe = sizeof(Td2);
int main(void) { Td a = sizeof(Td2); struct Old z = { E1, 2 }; return a + z.a; }
