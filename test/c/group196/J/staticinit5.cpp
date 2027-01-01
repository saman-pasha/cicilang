// a name that nothing declares in a class template's static data member's definition, a default member initializer and a specialization's, each at its line (1.6.214)
template <class T> struct A { static int undeclared; T t; };
template <class T> int A<T>::undeclared = zz + 1;
template <class T> struct C {
  int first = yy;
  int second = 2;
};
template <class T> struct S { static T w; };
template <> struct A<int> {
  int third = uu;
  int f() { return third; }
};
template <> char S<char>::w = xx;
int main() { return 0; }
