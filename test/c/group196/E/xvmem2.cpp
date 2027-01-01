extern "C" int printf(const char *, ...); namespace std { template <class T> struct rr { using type = T; }; template <class T> struct rr<T &> { using type = T; }; template <class T> typename rr<T>::type &&move(T &&t) { return static_cast<typename rr<T>::type &&>(t); } }
struct S { int e[2] = {8, 9}; int k = 4; }; struct SS { S s; int j = 1; }; void g(int &&x) { x += 10; }
int main() { S s; int v = 1; int &&a = std::move(v); a = 3; 
 int b = std::move(s).k;
 int &&c = std::move(s.k); c += b;
 g(std::move(s).k);
 SS t; auto w = std::move(t).s.k; const int &r = std::move(t).j;
 printf("%d %d %d %d %d\n", v, b, s.k, w, r); return 0; }
