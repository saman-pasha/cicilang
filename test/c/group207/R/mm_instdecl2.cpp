template <class T> struct Q { static_assert(sizeof(T) == 8, "big"); T t; };
struct S { Q<int> m(Q<char>); static Q<int> s; int v; };
int main() { S x{1}; return x.v - 1; }
