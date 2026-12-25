template <class T> struct Inc { typename T::type x; int v; };
template <class U> struct Out { int k; Inc<U> in; };
template <class U> struct Arr { Inc<U> in[2]; };
template <class U> struct Ptr { Inc<U> *p; Inc<U> &r; Inc<U> f(Inc<U>); static Inc<U> s; };
template <class U> struct Der : Inc<U> { };
struct Good { typedef int type; };
Out<char> *op;
int f0(Ptr<char> *q) { return sizeof(*q); }
int f1() { return sizeof(Out<Good>) + sizeof(Arr<Good>); }
int f2() { Out<char> o; return 0; }
int f3() { return op->k; }
int f4() { Arr<long> a; return 0; }
int f5() { return sizeof(Der<short>); }
Out<unsigned> gu;
int main() { return 0; }
