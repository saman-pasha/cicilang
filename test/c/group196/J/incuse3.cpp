// sizeof of an object of a class that is not complete (1.6.214)
template<class T> struct Inc { typename T::type x; };
int f(Inc<long> *p) { return sizeof(*p); }
struct I; template<class T> struct TF;
int g(I *p, TF<int> *q) {
  int a = sizeof(*p);
  int b = sizeof(*q);
  return a + b + sizeof(p); }
