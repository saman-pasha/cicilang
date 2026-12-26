template <class T> struct Q { static_assert(sizeof(T) == 8, "big"); T t; };
struct S { Q<int> m(int); int v; };
int main() { S x{1}; x.m(3); return x.v - 1; }
