template <class T> struct Box { };
struct S { int size(); int operator<(S); };
template <typename T> concept Q1 = requires(T a, T b) { { a < b } -> Boolean; };
template <typename T> concept Q2 = requires(T a) { { a.size() } -> Box<int>; };
template <typename T> concept Q3 = requires(T a) { { a.size() } -> int; };
template <typename T> concept Q4 = requires(T a) { { a.size() } -> S; };
template <typename T> concept Ok = requires(T a) { a.size(); };
static_assert(Ok<S>);
int main() { return 0; }
