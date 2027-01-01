#include <stdio.h>
#include <string.h>
/* a small runtime of the ABI, enough for the copies: its memory a pool, its pointers integers */
typedef unsigned long W;
static char pool[8192]; static W used; static W grab(W n) { W p = (W)(pool + used); used += (n + 15) & ~15UL; return p; }
void *_NSConcreteStackBlock[32]; void *_NSConcreteGlobalBlock[32]; void *_NSConcreteMallocBlock[32];
struct Desc { W reserved, size; void (*copy)(void *, const void *); void (*dispose)(const void *); };
struct Lit { W isa; int flags, reserved; W fn; struct Desc *d; };
struct Byref { W isa, fwd; int flags, size; void (*keep)(void *, void *); void (*destroy)(void *); };
void *_Block_copy(const void *a) { const struct Lit *b = a; if (!a) return 0; if (b->flags & (1 << 28)) return (void *)(W)a; struct Lit *m = (struct Lit *)(W)a; if (b->flags & (1 << 24)) { m->flags += 2; return (void *)(W)a; }
  W w = grab(b->d->size); struct Lit *r = (struct Lit *)w; memcpy(r, b, b->d->size); r->flags = (b->flags & ~0xffff) | (1 << 24) | 2; r->isa = (W)_NSConcreteMallocBlock; if (b->flags & (1 << 25)) b->d->copy(r, b); return (void *)w; }
void _Block_release(const void *a) { struct Lit *b = (struct Lit *)(W)a; if (!b || !(b->flags & (1 << 24))) return; b->flags -= 2; if (!(b->flags & 0xfffe)) { if (b->flags & (1 << 25)) b->d->dispose(b); printf("freed\n"); } }
void _Block_object_assign(void *d, const void *s, const int f) { int k = f & 15; W v = (W)s;
  if (k == 8) { struct Byref *b = (struct Byref *)(W)s; if (b->fwd == (W)b && !(b->flags & (1 << 24))) { W w = grab(b->size); struct Byref *c = (struct Byref *)w; memcpy(c, b, b->size); c->flags |= (1 << 24) | 4; c->fwd = w; b->fwd = w; if (b->flags & (1 << 25)) b->keep(c, b); printf("byref moved\n"); } else ((struct Byref *)b->fwd)->flags += 2; v = b->fwd; }
  else if (!(f & 128)) v = (W)_Block_copy(s);
  *(W *)d = v; }
void _Block_object_dispose(const void *s, const int f) { int k = f & 15; if (k == 8) { struct Byref *b = (struct Byref *)((const struct Byref *)s)->fwd; if (!(b->flags & (1 << 24))) return; b->flags -= 2; if (!(b->flags & 0xfffe)) { if (b->flags & (1 << 25)) b->destroy(b); printf("byref freed\n"); } } else if (!(f & 128)) _Block_release(s); }
#define Block_copy(...) ((__typeof__(__VA_ARGS__))_Block_copy((const void *)(__VA_ARGS__)))
#define Block_release(...) _Block_release((const void *)(__VA_ARGS__))
typedef int (^Counter)(int);
static Counter make(int start) { __block int n = start; Counter c = ^(int d) { n += d; return n; }; return Block_copy(c); }
int main(void) {
  Counter a = make(10), b = make(100); printf("%d %d %d\n", a(1), a(2), b(5));
  void (^both)(void) = ^{ printf("both %d %d\n", a(1), b(1)); }; void (^kept)(void) = Block_copy(both); kept(); Block_release(kept);
  Block_release(a); Block_release(b);
  __block int (^fact)(int); fact = ^(int k) { return k < 2 ? 1 : k * fact(k - 1); }; printf("%d\n", fact(5));
  __block struct { int x, y; } pt = {1, 2}; void (^mv)(int, int) = ^(int dx, int dy) { pt.x += dx; pt.y += dy; }; mv(3, 4); mv(1, 1); printf("%d %d\n", pt.x, pt.y);
  __block int early = 1; for (int i = 0; i < 2; i++) { __block int in = i; void (^s)(void) = ^{ in += early; early++; }; s(); void (^h)(void) = Block_copy(s); h(); printf("%d %d\n", in, early); Block_release(h); if (i == 5) return 1; }
  return 0; }
