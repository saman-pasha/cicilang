template <class A, class B> struct Same { enum { value = 0 }; }; template <class A> struct Same<A, A> { enum { value = 1 }; };
int main() { static_assert(Same<int, int>::value && Same<char, char>::value); int x = Same<int, char>::value && Same<char, char>::value; return x; }
