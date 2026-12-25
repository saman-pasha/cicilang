template <class T> struct Inc { typename T::type x; };
template <class U> struct Out { Inc<U> in[2]; };
int f(Out<int> *p) { return sizeof(*p); }
