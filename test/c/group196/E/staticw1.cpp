struct S { static const int a = 1; static const int b; static constexpr int c = 3; static inline const int d = 4; }; const int S::b = 5; namespace N { const int e = 6; struct T { static const int f = 7; }; }
template <class T> struct V { static const T r; static constexpr T k = 2; }; template <class T> const T V<T>::r = 1;
int main() { S::a = 2;
 S::b = 2; S s;
 s.c = 1;
 S::d++;
 N::e = 3;
 N::T::f = 1;
 V<int>::r = 3;
 V<char>::k += 1; return 0; }
