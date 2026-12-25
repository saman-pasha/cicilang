// 1.6.214: an empty first base initialized beside a later base at the object's start
extern "C" int printf(const char *, ...);
struct Empty {};
template <int I, class T> struct Leaf { [[no_unique_address]] T v; };
struct T2 : Leaf<0, Empty>, Leaf<1, int> { constexpr T2(Empty e, int x) : Leaf<0, Empty>{e}, Leaf<1, int>{x} {} };
template <class... T> struct Tu;
template <class A, class B> struct Tu<A, B> : Leaf<0, A>, Leaf<1, B> { constexpr Tu() = default; constexpr Tu(A e, B x) : Leaf<0, A>{e}, Leaf<1, B>{x} {} };
template <int I, class T> constexpr T &at(Leaf<I, T> &l) { return l.v; }
int main() { T2 t(Empty{}, 5); Tu<Empty, int> u(Empty{}, 6); printf("%d %d %d\n", at<1>(t), at<1>(u), (int)sizeof(t)); }
