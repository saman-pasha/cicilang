#define OV __attribute__((overloadable))
OV int sq(int a) { return a * a; } OV long sq(long a) { return a * a; }
_Static_assert(sizeof(sq(1L)) == 8, "x");
int main(void) { int i = 0; return sizeof(sq(i++)) + sizeof(sq(1 << 40)) + _Generic(i, int: 1, long: sq(1 << 33)); }
