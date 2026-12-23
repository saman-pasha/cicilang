// EXPECT: 7 / n=5 / 8 ; the global macro println beside a class's names (clang++ has no global println: only the member calls are its own)
#include <cstdio>
template<class T> struct B { int n = 5; void print(int k) const { std::printf("%d\n", k); } };
struct D : B<int> { void show() const { print(7); } };
template<class T> struct H { using type = B<T>; };
struct E : H<int>::type { void show() const { print(8); } };
struct F : B<B<int>> { void show() const { print(9); } };
template<class A> struct G : A { void show() const { this->print(10); } };
int main() { D{}.show(); E{}.show(); F{}.show(); G<B<int>>{}.show(); }
