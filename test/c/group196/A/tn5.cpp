// a call whose arguments are literals, beside one that waits for its arguments' types
template <class T> int t(T x) {
  T y = other(x);
  return y + later(1);
}
int main() { return 0; }
