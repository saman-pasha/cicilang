/* GCC's #pragma pack and its kin (1.6.82): the cap, its stack, a header's, the operator form, bitfields under it; the macro
   stack of push_macro and pop_macro; C's features asked by __has_feature and __has_extension */
#include <stdio.h>
#include <stddef.h>
#include <string.h>
#include "pragmapack_h.h"
#pragma pack(push, 1)
struct a { char c; int i; double d; };
#pragma pack(push, 4)
struct b { char c; double d; long long ll; };
union u { char c; double d; };
union u2 { char c[9]; double d; };
#pragma pack(pop)
struct c { short s; int i; struct { char x; int y; } in; };
typedef struct { char k; long v; } t;
struct b1 { char c; int x : 4; int y : 30; char z; };
#pragma pack(pop)
struct d { char c; int i; };
#pragma pack(2)
struct e { char c; int i; char z; };
struct f { char c; struct d d; };
struct b4 { char c; long long v : 40; };
#pragma pack()
struct g { char c; int i; };
_Pragma("pack(push, 1)")
struct p { char c; int i; };
_Pragma("pack(pop)")
#define PACK_BEGIN _Pragma("pack(push, 2)")
#define PACK_END _Pragma("pack(pop)")
PACK_BEGIN
struct q { char c; double d; };
PACK_END
#define FOO 1
#pragma push_macro("FOO")
#undef FOO
#define FOO 2
static int foo_inner = FOO;
#pragma pop_macro("FOO")
static int foo_outer = FOO;
#define BAR 10
#pragma push_macro("BAR")
#undef BAR
#pragma pop_macro("BAR")
#pragma push_macro("NONE")
#define NONE 3
#pragma pop_macro("NONE")
#ifdef NONE
#define NONE_SEEN 1
#else
#define NONE_SEEN 0
#endif
struct a arr[3] = { {1, 2, 3.0}, {4, 5, 6.0}, {7, 8, 9.0} };
int main(void) {
  printf("%zu %zu %zu | %zu %zu %zu %zu | %zu\n", sizeof(struct a), offsetof(struct a, i), offsetof(struct a, d), sizeof(struct b), offsetof(struct b, d),
         offsetof(struct b, ll), _Alignof(struct b), sizeof(union u));
  printf("%zu %zu %zu %zu | %zu %zu | %zu %zu %zu | %zu %zu | %zu %zu %zu %zu | %zu %zu\n", sizeof(struct c), offsetof(struct c, i), offsetof(struct c, in), sizeof(t),
         sizeof(struct d), _Alignof(struct d), sizeof(struct e), offsetof(struct e, z), _Alignof(struct e), sizeof(struct f), offsetof(struct f, d), sizeof(struct g),
         sizeof(struct ph), sizeof(struct b1), sizeof(struct b4), sizeof(struct p), sizeof(struct q));
  struct a *ap = &arr[1]; ap->d += 0.5; ap->i *= 3;
  struct c cc = { 1, 2, { 3, 4 } }; struct e ee = { 'a', 77, 'z' }; struct b1 bb = { 1, 5, 100000, 9 }; struct b4 b4v = { 1, 0x123456789LL };
  printf("%d %g %d %d %c %d %c %d %d %d %lld\n", arr[1].i, arr[1].d, arr[2].i, cc.in.y, ee.c, ee.i, ee.z, bb.x, bb.y, bb.z, (long long)b4v.v);
  printf("%d %d %d %d\n", foo_inner, foo_outer, BAR, NONE_SEEN);
  printf("%zu %zu %d %d\n", sizeof(union u2), _Alignof(union u2), __INCLUDE_LEVEL__, strstr(__BASE_FILE__, "pragmapack.c") != 0);
  printf("%d %d %d %d\n", __has_feature(c_static_assert), __has_extension(c_generic_selections), __has_feature(c_alignas), __has_feature(c_thread_local));
  return 0;
}
