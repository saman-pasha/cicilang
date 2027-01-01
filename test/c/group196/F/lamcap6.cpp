// a lambda that returns one whose body is refused has one error (1.6.214)
int f(int p) {
  auto l = [] {
    return [s = 2] {
      return [] { return s; };
    };
  };
  return 0;
}
