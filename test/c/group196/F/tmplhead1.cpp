template <bool B, class T = void> struct EnIf {}; template <class T> struct EnIf<true, T> { using type = T; };
template <class T, typename EnIf<(sizeof(T) > 4), int>::type = 0> int kind(T) { return 1; } template <class T, typename EnIf<(sizeof(T) <= 4), int>::type = 0> int kind(T) { return 2; }
int main() { return kind(1) + kind(1L) - 3; }
