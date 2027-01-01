struct A {
  void f() = default;
  A(int) = default;
  A(const A &, int) = default;
  A &operator=(int) = default;
  void operator+=(A) = default;
  operator int() = default;
  static void g() = default;
  A(A &&) = default;
  ~A() = default;
  A() = default;
  A &operator=(const A &) = default;
  bool operator==(const A &) const = default;
};
template <class T> struct B {
  void f() = default;
  B(T) = default;
  B(const B &) = default;
  B &operator=(B &&) = default;
};
