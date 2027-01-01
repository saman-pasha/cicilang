// ... and the defaults of a function template's parameters, by the declaration of its own result (1.6.214)
extern "C" int printf(const char *, ...);
template <bool B, class T = void> struct EnIf {}; template <class T> struct EnIf<true, T> { using type = T; };
template <class T> typename EnIf<(sizeof(T) > 4), int>::type par(T, int k = 5); template <class U> typename EnIf<(sizeof(U) <= 4), int>::type par(U, int k = 9);
template <class U> typename EnIf<(sizeof(U) > 4), int>::type par(U, int k) { return k; } template <class T> typename EnIf<(sizeof(T) <= 4), int>::type par(T, int k) { return k; }
int main() { printf("%d %d %d\n", par(1), par(1L), par(1, 3)); return 0; }
