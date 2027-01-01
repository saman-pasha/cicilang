#include <string.h>
#include <stdint.h>
#include <stdlib.h>
#include <math.h>
typedef struct { uint8_t a[4]; uint16_t len; int8_t s; double w; float v; } P;
static uint8_t get(const P *p, int i) { return p->a[i & 3]; }
uint16_t crc(const uint8_t *d, size_t n) {
  uint16_t c = 0xffff;
  for (size_t i = 0; i < n; i++) {
    c ^= d[i] << 8;
    for (int k = 0; k < 8; k++) c = (c & 0x8000) ? (c << 1) ^ 0x1021 : c << 1;
  }
  return c;
}
int fill(P *p, const char *s, int n) {
  size_t l = strlen(s);
  int k = strlen(s);
  p->len = l;
  p->len = k;
  p->len += n;
  p->len = p->len + 1;
  p->s = s[0];
  p->a[0] = s[1];
  p->a[1] = n >> 8;
  p->a[2] = (n >> 8) & 0xff;
  p->a[3] = (uint8_t)n;
  p->w = sqrt(n);
  p->v = sqrt(p->v);
  p->v = sqrtf(p->w);
  p->v = p->v * 3.14;
  p->v = 1.0f / n;
  memset(p, n, n);
  memcpy(p, s, l > 4 ? 4 : n);
  char *q = malloc(n * sizeof *q);
  free(q);
  long off = s - (const char *)p;
  k = off;
  k = labs(off);
  k = abs(l);
  k = n * 1.5;
  k = (int)(n * 1.5);
  k = get(p, n) + l;
  k += l;
  k -= off;
  k = l - 1;
  k = -l;
  unsigned m = k ? -1 : 1;
  m = n < 0 ? -n : n;
  uint64_t h = 5381; while (*s) h = h * 33 + *s++;
  uint32_t h3 = h ^ (h >> 32);
  h3 = h & 0xffffffff; h3 = h >> 32; h3 = h % 7; h3 = h % n;
  uint32_t r = rand() % 10; r = rand();
  int16_t z = r % 100; z = r / 1000;
  const int cn = 5; char cc = cn; cc = cn * n;
  return h3 + m + z + cc;
}
enum Color { Red, Green }; enum Color next(enum Color c) { return c == Red ? Green : Red; } enum Color nx2(int c) { return c + 1; }
unsigned flags(void) { return ~0; } unsigned f2(void) { return ~1u & ~(1 << 3); } int f3(unsigned x) { return x & 7; } int f4(unsigned x) { return x & ~7; }
