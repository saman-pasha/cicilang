struct A {}; struct B {};
template <class... Ts, bool F = false> constexpr int get() { return sizeof...(Ts) + 10 * F; }
template <int... Is, class T = char> constexpr int num(T = 0) { return sizeof...(Is) + 10 * sizeof(T); }
int main() { return get<A, B>() + get<int, long, char>() + num<1, 2>() + num<3, 4, 5>(1); }
