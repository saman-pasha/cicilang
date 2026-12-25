template <class Q> int f4(Q q) { return get<2>(q); }
namespace ns { struct T { int v = 3; }; template <int N> int get(T t) { return t.v * N; } }
int main() { return f4(ns::T()) - 6; }
