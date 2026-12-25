template <typename T> struct X { static constexpr int v = 1; };
template <typename T> constexpr bool ok = sizeof(T) == 4;
static_assert((ok<int>));
int main() { return (ok<int>) - (ok<int>); }
