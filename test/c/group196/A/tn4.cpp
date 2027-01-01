// a class whose base is of its own parameter: the base is not looked in
template <class T> struct Base { T v; };
template <class T> struct D : Base<T> { int h() { return zork1; } };
int main() { return 0; }
