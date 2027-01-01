#include <stdio.h>
struct anon { int none; int anon; }; enum none { unknown, garbage, file = 5 };
int anon = 3; static int none(int unknown) { return unknown + 1; }
int init(int anon) { return anon * 2; } struct none2 { struct anon anon; } g = { { 1, 2 } };
int f(struct anon *anon, int none) { return anon->anon + none; }
int main(void) {
  struct anon a = { .none = 1, .anon = 2 }; int none_ = none(4), base = 1, ptr = 2, arr = 3, fn = 4, id = 5, str = 6, expr = 7, block = 8, member = 9, var = 10, param = 11, item = 12, function = 13, declaration = 14, include = 15;
  { int anon = 7; int unknown = anon + 1; int none = unknown; printf("%d %d\n", anon, none); } 
  printf("%d %d %d %d %d %d\n", a.none, a.anon, none_, anon, init(4), f(&a, 3)); printf("%d\n", base + ptr + arr + fn + id + str + expr + block + member + var + param + item + function + declaration + include);
  printf("%d %d %d\n", garbage, file, g.anon.anon); goto none; none: ; struct { int x; } anon2 = { 1 }; return anon2.x - 1;
}
