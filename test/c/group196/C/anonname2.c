#include <stdio.h>
#include <string.h>
struct anon { int anon; struct anon *next; }; union uu { struct anon anon; }; typedef struct { int a; } plain;
int anon(int x) { return x + (int)strlen(__func__); } extern int (*const pf)(int); int (*const pf)(int) = anon;
static int use(struct anon *anon) { return anon->anon; } enum e { first, second };
#define STR(x) #x
#define GET(o) (o).anon
int loop(void) { int anon = 0; for (int i = 0; i < 3; i++) { int anon = i; if (anon == 1) goto anon; } anon: return ++anon; }
extern int other(int) __asm__("anon");
int main(void) { if (other(2) != 6) return 1; struct anon a = { .anon = 4 }; a.next = &a; union uu u = { { 1, 0 } }; struct { int z; } none = { 3 }; printf("%d %d %d %d %s %d %d\n", anon(1), use(&a), pf(2), GET(a), STR(anon), u.anon.anon + none.z, loop()); return 0; }
