// A FUNCTION TEMPLATE'S CONST LOCAL OF ITS PARAMETER'S TYPE (1.6.83), at the body's line
struct S { int v; int get() { return v; } };
template <class T>
int f(T t) {
  const T c = t;
  return c.get();
}
int main() {
  S s{};
  return f(s);
}
