[[deprecated]] int g;
[[deprecated("cc")]] constexpr int c = 3;
namespace [[deprecated("ns")]] old { int z; }
struct S { [[deprecated]] S(int); [[deprecated("dc")]] S(); operator int() __attribute__((deprecated)); S &operator+=(int) __attribute__((deprecated("op"))); };
int use() {
  int q = g + c;
  q += old::z;
  S s(1);
  S t;
  s += 2;
  int r = s;
  return q + r;
}
