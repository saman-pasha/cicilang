// a class template's static data members, a variable template's value and a default member initializer, said at the definition where they depend on no parameter and once an instance where they do (1.6.214)
template <class T> struct A { static int *own_type; static T *dep; static T val; static T arr[2]; static int undeclared; };
template <class T> int *A<T>::own_type = 3;
template <class T> T *A<T>::dep = 3;
template <class T> T A<T>::val = "a";
template <class T> T A<T>::arr[2] = { 1, "a" };
template <class T> int A<T>::undeclared = zz + 1;
template <class T> struct C {
  int first = yy;
  static inline int *p = 3;
  static inline T *q = 3;
};
template <class T> int v = "a";
template <class T> struct S { static T w; };
template <> int S<int>::w = "a";
template <> char S<char>::w = xx;
int main() {
  int *k = A<int>::dep;
  int *j = A<int>::dep;
  char *c = A<char>::dep;
  int *o = A<int>::own_type;
  int n = A<int>::val + A<int>::arr[0];
  return *C<int>::q;
}
