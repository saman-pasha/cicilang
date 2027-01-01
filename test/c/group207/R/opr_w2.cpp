struct S{
  int operator%(...)const;
  int operator+(...);
  int operator-(int, ...);
  int operator==(int, ...) const;
  int operator()(...);
  int operator[](...);
  int operator[](int, ...);
  int operator!(...);
  friend int operator/(S, S, ...);
};
int operator*(S, ...);
int operator*(S, S, ...);
