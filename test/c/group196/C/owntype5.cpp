// 1.6.214: ... and the words of a bound, of a bit-field's width, of an enumerator and of a failed static_assert
struct S { double v; char w[8]; };
struct A {
  struct S { int v; };
  static_assert(sizeof(S) == 16, "own");
  char p[8 - (int)sizeof(S)];
  int b : sizeof(S) * 9;
  int c : sizeof(S) * 2;
  enum : signed char { E = sizeof(S) * 32 };
  enum : signed char { F = sizeof(S) * 8 };
  int q[sizeof(S) - 4 ? 1 : -1];
  int r[1 / (sizeof(S) - 4)];
};
struct B {
  struct S { char v[32]; };
  char p[(int)sizeof(S) - 20];
  int c : sizeof(S) - 1;
  int d : sizeof(S) + 1;
};
