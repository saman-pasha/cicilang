template <class T> struct Inc { typename T::type x; };
template <class U> struct Out : Inc<U> { int k; };
int main() { Out<char> o; return 0; }
