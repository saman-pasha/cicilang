template <class T> struct Inc { typename T::type x; };
template <class U> struct Out { Inc<U> in; };
Out<char> o;
