template <typename T> concept Small = sizeof(T) <= 4;
template <typename T, int N> concept Fits =
    sizeof(T) < N
    && Small<T>;
template <typename T>
  requires Fits<T, 16> &&
           (sizeof(T) != 8)
T twice(T x) { return x; }
template <typename T, typename U>
T conv(U u)
  requires Small<T> || Small<U>
{ return (T)u; }
struct Big { char c[20]; };
template <typename T> requires Fits<T, 4> struct Holder { T t; };
template <Small... Ts> void all(Ts... ts) { }
template <typename... Ts> requires (Small<Ts> && ...) void every(Ts... ts) { }
template <typename T> concept Has = T::value;
struct V0 { static constexpr bool value = false; };
template <Has T> void has(T) { }
template <typename T> concept Sum = requires(T a) { a.x.y; } || requires(T a) { a(); };
template <Sum T> void sum(T) { }
void pl(int);
void pl(Small auto, Small auto);
int main() {
  twice(1.5);
  twice(Big());
  conv<double>(2.5);
  Holder<int> h;
  Holder<Big> *hp;
  all(1, 2.5);
  every(1, 'c', 2.5, 3.5);
  has(1);
  has(V0());
  sum(Big());
  pl("a", 1.5);
  pl(1, 1.5);
  return 0;
}
