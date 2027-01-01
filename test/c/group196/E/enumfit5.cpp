constexpr int f(int k) { return 300 - k; }
enum A : unsigned char {
  a = f(100),
  b = f(50),
  c = f(1)
};
template <class U, int N>
struct Q {
  enum G : U {
    v = 1,
    w = N, x
  };
  int k;
};
Q<int, 1000> k; Q<short, 1000> s;
int main() { Q<unsigned char, 1000> q; return 0; }
