template <class T> auto f(T k) {
  return k.x;
}
struct S {
  template <class T> auto f(T k) {
    return k.x;
  }
};
namespace n { namespace m {
auto c = [](auto k) {
  int *p = k;
};
} }
int main() {
  f(3);
  S().f(2);
  n::m::c(3);
}
