template <typename T> concept Small = sizeof(T) <= 4;
template <typename T, typename U> concept Same = __is_same(T, U);
static_assert((Small<int>));
static_assert((Small<int>), "x");
static_assert((Small<int>) && (Same<int, int>));
static_assert(((Small<int>)));
template <typename T> requires (Small<T>) int f(T) { return 1; }
bool b = (Small<int>);
int main() { bool c = (Small<double>); if ((Same<int, int>)) c = !c; return c + (Small<int>) + ((Small<int>) ? 1 : 0) - f(1); }
