template <class... T> int f(T... t) {
  int a{t...};
  return a;
}
int main() { return f(1.5); }
