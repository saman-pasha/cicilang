namespace ns { struct T { int v = 3; }; template <int N> int get(T t) { return t.v * N; } }
int main() { ns::T t; return get<2>(t); }
