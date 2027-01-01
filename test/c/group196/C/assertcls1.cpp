// 1.6.214: each false static assertion of a class and of its nested ones, the class whole for what follows, and the types of the requirement with their scopes
struct A {
  struct S { int v; }; typedef short T; using U = S; enum E { e1 }; union W { int i; };
  static_assert(sizeof(S) == 16, "own");
  static_assert(sizeof(const S *[2]) == sizeof(E), "own");
  static_assert(sizeof(U) + sizeof(W) == 1);
  struct I {
    static_assert(sizeof(S) == 1);
    struct J { int k; };
    static_assert(sizeof(J) == 1);
  };
  int f() {
    static_assert(sizeof(S) == 16, "in");
    static_assert(sizeof(T) == 16, "in");
    return 0;
  }
};
static_assert(sizeof(A::S) == 1);
static_assert(sizeof(A::T) == 1);
static_assert(sizeof(A::I::J) == 4);
namespace n {
  struct Q {
    struct R { int a; };
    static_assert(sizeof(R) == 1);
    enum class E { x };
    static_assert(sizeof(E) == 1);
  };
  static_assert(sizeof(Q::R) == 1);
  struct NP { int i; };
  static_assert(sizeof(NP) == 1);
  namespace { struct An { int k; }; }
}
static_assert(sizeof(n::An) == 1);
struct B : A { static_assert(sizeof(S) == 2); };
int main() {
  struct L {
    static_assert(sizeof(int) == 25);
    int q;
    static_assert(sizeof(int) == 26);
  };
  L l;
  l.nosuch = 1;
  static_assert(sizeof(L) == 7);
  return 0;
}
