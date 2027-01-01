template <class T> int f(T t) {
  return later(t,
               2);
}
int later(int a, int b) { return a + b; }
int main() { return f(1) - 3; }
