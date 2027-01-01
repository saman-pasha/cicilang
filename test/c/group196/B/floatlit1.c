/* a floating literal that the narrower operand's type cannot hold (1.6.214) */
int g(float f, double d, long double ld, const float cf, int i) {
  int r = 0;
  r += f == 0.1; r += 0.1 != f; r += f == 0.5; r += (double)f == 0.1; r += (float)d == 0.1;
  r += d == 0.1L; r += d == 0.1; r += ld == 0.1; r += f == 0.1f; r += f == -0.1; r += (f) == (0.1);
  r += f == 0.1L; r += f == 1e300; r += f < 0.1; r += i == 0.1; r += (double)i == 0.1; r += cf == 0.2;
  r += f == 1e-50; r += f + 1 == 0.3; r += (f ? f : 2.0f) == 0.7;
  while (f == 0.3) f++;
  if (f != 0.7) return 1;
  return f == 0.9 ? r : 0;
}
struct S { float x; } s; int h(void) { return s.x == 3.14; }
