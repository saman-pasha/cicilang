#include <stdint.h>
typedef unsigned char byte; typedef byte byte2; struct S { uint8_t u; byte b : 3; const int8_t c; volatile short vs; };
int a1(int8_t s, uint8_t u, byte2 b, const uint8_t cu, struct S *p, int16_t *q, uint8_t arr[]) {
  if (s > 300) return 1;
  for (uint8_t i = 0; i < 256; i++) ;
  if (b == -1) return 1;
  if (cu >= 256) return 1;
  if (p->u > 255) return 1;
  if (p->u > 256) return 1;
  if (p->b > 8) return 1;
  if (p->c == 128) return 1;
  if (p->vs < -40000) return 1;
  if (*q > 40000 || q[1] < -40000 || arr[2] == 300) return 1;
  if ((uint8_t) s == 300) return 1;
  if (300 == u) return 1;
  if ((u, s) == 300) return 1;
  if ((s ? u : u) == 300) return 1;
  return (byte) s > 256;
}
