// two function templates that differ in their result alone, each with a default of its own, defined and declared (1.6.214)
template <bool B, class T = void> struct EnIf {}; template <class T> struct EnIf<true, T> { using type = T; };
template <class T, int N = 1> typename EnIf<(sizeof(T) > 4), int>::type kind(T) { return N; } template <class T, int N = 2> typename EnIf<(sizeof(T) <= 4), int>::type kind(T) { return N; }
template <class T, int N = 5> typename EnIf<(sizeof(T) > 4), int>::type far(T); template <class T, int N = 9> typename EnIf<(sizeof(T) <= 4), int>::type far(T);
template <class T, int N> typename EnIf<(sizeof(T) > 4), int>::type far(T) { return N; } template <class T, int N> typename EnIf<(sizeof(T) <= 4), int>::type far(T) { return N; }
int main() { return kind(1) + kind(1L) - 3 + (far(1) * 10 + far(1L) - 95); }
