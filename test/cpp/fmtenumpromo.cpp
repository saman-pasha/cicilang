// a C++ unscoped enumeration of no written type for %lc and the integers, held first at the type that it promotes to (1.6.170)
extern "C" int printf(const char *, ...);
enum E { E0, E1 }; enum B { B0 = 0x80000000 }; enum U : unsigned { U0 }; enum L { L0 = 0x100000000 }; enum N { N0 = -1 }; enum S : short { S0 };
int main() {
  E e = E0; B b = B0; U u = U0; L l = L0; N n = N0; S s = S0;
  printf("%lc\n", e);
  printf("%lc\n", b);
  printf("%lc\n", u);
  printf("%lc\n", l);
  printf("%lc\n", n);
  printf("%lc\n", s);
  printf("%d %u %ld %hd\n", e, e, e, e);
  printf("%d %u %ld\n", b, b, b);
  printf("%d %u %lu\n", l, l, l);
  printf("%c %s\n", e, e);
  return 0;
}
