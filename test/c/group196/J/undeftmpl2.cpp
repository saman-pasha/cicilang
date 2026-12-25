// an instance of a class template declared alone as an object, a parameter, a result, a member and a base (1.6.214)
template<class T> struct TF;
template<class T> class TG { public: int a; };
TF<int> a1;
int f(TF<int> *p) {
  TF<double> b;
  p->x = 1;
  return sizeof(TF<char>);
}
struct M { TF<int> m; };
struct N : TF<long> { };
TF<short> r();
int g() { r(); return nosuch; }
int h(TF<int> q) { return 0; }
