template <class T> struct Inc { typename T::type x; };
template <class U> struct Mid { Inc<U> in; };
template <class U> struct Out { int a; Mid<U> m; };
int main() { Out<char> *p = 0; Out<char> o; return 0; }
