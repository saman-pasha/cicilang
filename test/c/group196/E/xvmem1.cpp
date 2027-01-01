extern "C" int printf(const char *, ...); namespace std { template <class T> struct rr { using type = T; }; template <class T> struct rr<T &> { using type = T; }; template <class T> typename rr<T>::type &&move(T &&t) { return static_cast<typename rr<T>::type &&>(t); } }
struct S { int e[2] = {8, 9}; int k = 4; };
int main() { S s; int &&k = std::move(s).k; auto &&k2 = std::move(s).k; k++; k2++; printf("%d\n", s.k); 
 int (&&r)[2] = std::move(s).e; auto &&r2 = std::move(s).e; auto &&r3 = static_cast<S &&>(s).e; printf("%d %d %d\n", r[1], r2[0], r3[1]); return 0; }
