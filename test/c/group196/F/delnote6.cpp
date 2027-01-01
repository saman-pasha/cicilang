struct Z { Z(int) {} };
namespace n { struct T { T(int, int) {} T(const T &) = delete; }; }
struct V {
  int a; Z z;
  V(int k);
};
V::V(int k) : a(k) {}
struct W : n::T {
  W() {}
};
struct U : Z {
  n::T t;
  U() : Z(), t(1, 2) {}
};
struct U2 {
  n::T t;
  U2() : t() {}
};
int main() { return 0; }
