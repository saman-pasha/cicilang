_Alignas(struct T9 { int a; } *) int y; struct T9 z;
_Alignas(sizeof(struct T8 { int a[2]; })) int y2; struct T8 z2;
struct T9 k = { sizeof(struct T7 { int j; }) }; struct T7 z3 = { 3 };
int a[sizeof(struct T6 { int j[3]; })]; struct T6 z4;
extern int printf(const char *, ...);
int main(void) { printf("%d %d %d %d %d\n", (int)_Alignof(y), (int)_Alignof(y2), k.a + z3.j, (int)sizeof a, (int)sizeof z4); return 0; }
