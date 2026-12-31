struct A { void f() & {}
  void f() {}
  int g(int) const;
  int g(int) &&;
  template <class T> void h(T) &;
  template <class T> void h(T) const;
  static void s(int);
  void s(char) &; void t() &; void t() &&; void t() const &; };
