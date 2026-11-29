template <class T> T *g(T a) {
  return a;
}
int main() { return g(1) ? 0 : 1; }
