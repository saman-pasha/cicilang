// clang++ -std=c++17 (any strict level) says -Wvla-cxx-extension by default, ours only under -Wall; and neither in a template pattern and its instance
template <class T> int h(T n) {
  int k = n;
  char a[k];
  return sizeof a;
}
struct S { int m(int n) { char a[n]; return sizeof a; } int o(int); };
int S::o(int n) { char a[n]; return sizeof a; }
int main() { return h(3) + S().m(2); }
