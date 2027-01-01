struct S{
  S&operator++(double);
  S &operator--(char);
  S operator++(int);
  S operator--(const int);
  S operator++(int &);
};
S operator++(S &, long);
S operator--(S &, S);
typedef int I; typedef unsigned U1;
struct T {
  T operator++(I);
  T operator--(U1);
};
template <class T> struct U {
  U operator++(T);
  U operator--(double);
};
